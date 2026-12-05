// Live coordination through GitHub Issues (central, visible to every agent after one API call).
// Tasks, reservations, messages and sessions are issues with labels and a hidden JSON metadata block.
// Reservations are ADVISORY: GitHub offers no atomic lock, so two agents reserving at the same moment are
// detected after the fact (post-create check), not prevented.
import fs from 'node:fs';
import path from 'node:path';
import { run, findExe, KrError, stamp, slug, clip } from './util.mjs';

const META_RE = /<!-- kr-meta\n([\s\S]*?)\n-->/;
const STATUSES = ['status:open', 'status:in-progress', 'status:review', 'status:blocked'];
const KINDS = ['question', 'request', 'architecture', 'dependency', 'bug', 'review', 'test', 'integration', 'completion', 'info'];

export const readMeta = (body) => { try { return JSON.parse((body || '').match(META_RE)?.[1] ?? 'null'); } catch { return null; } };
export const withMeta = (body, meta) => `${(body || '').replace(META_RE, '').trimEnd()}\n\n<!-- kr-meta\n${JSON.stringify(meta)}\n-->\n`;

export function normEntry(e) {
  const s = String(e).trim().replace(/\\/g, '/');
  if (/^system:/i.test(s)) return s.toLowerCase();
  return s.replace(/\/\*\*$/, '').replace(/\/+$/, '').replace(/^\.\//, '') || '.';
}
// Paths overlap when equal or one contains the other; systems only when equal.
export function overlaps(a, b) {
  const x = normEntry(a).toLowerCase(), y = normEntry(b).toLowerCase();
  if (x.startsWith('system:') || y.startsWith('system:')) return x === y;
  return x === y || x === '.' || y === '.' || x.startsWith(y + '/') || y.startsWith(x + '/');
}

export function makeCoord(ctx) {
  const { root } = ctx;
  const ghExe = findExe('gh', ['C:\\Program Files\\GitHub CLI\\gh.exe', path.join(process.env.LOCALAPPDATA || '', 'Programs', 'GitHub CLI', 'gh.exe')]);
  let repoSlug = null;

  async function slugOf() {
    if (repoSlug) return repoSlug;
    const url = (await ctx.git.git(['remote', 'get-url', 'origin'])).trim();
    const m = url.match(/github\.com[/:]([^/]+\/[^/.]+?)(\.git)?$/i);
    if (!m) throw new KrError(`origin is not a GitHub repository: ${url}`);
    return (repoSlug = m[1]);
  }
  async function gh(args, input) {
    if (!ghExe) throw new KrError('GitHub CLI (gh) not found. Run tools\\Setup-Developer.ps1.');
    const r = await run(ghExe, [...args], { cwd: root, input, timeout: 60000 });
    if (r.code !== 0) throw new KrError(`GitHub request failed: ${(r.stderr || r.stdout).trim().split('\n').slice(-2).join(' ')}${/auth|login|401/i.test(r.stderr) ? ' (run: gh auth login)' : ''}`);
    return r.stdout.trim();
  }
  const R = async () => ['--repo', await slugOf()];
  // GitHub issue LISTINGS are eventually consistent (measured 2-10 s behind writes); fetching ONE issue by number is live.
  // So every issue this process touched in the last 2 minutes is re-read directly and merged into listings.
  // Other agents' writes can still appear a few seconds late.
  const touched = new Map();
  const touch = (n) => touched.set(n, Date.now());
  const rest = (i) => shape({ number: i.number, title: i.title, body: i.body || '', labels: i.labels, state: i.state.toUpperCase(), updatedAt: i.updated_at, createdAt: i.created_at, url: i.html_url });
  async function list(labels, state = 'open') {
    const out = await gh(['api', '-X', 'GET', `repos/${await slugOf()}/issues`, '-f', `labels=${labels.join(',')}`, '-f', `state=${state.toLowerCase()}`, '-f', 'per_page=100', '--paginate', '--slurp']);
    const items = new Map(JSON.parse(out || '[]').flat().filter((i) => !i.pull_request).map((i) => [i.number, rest(i)]));
    for (const [n, at] of touched) {
      if (Date.now() - at > 120000) { touched.delete(n); continue; }
      const f = await view(n);
      const match = labels.every((l) => f.labels.includes(l)) && (state === 'all' || f.state === state.toUpperCase());
      if (match) items.set(n, f); else items.delete(n);
    }
    return [...items.values()].sort((x, y) => y.number - x.number);
  }
  async function view(n) { return rest(JSON.parse(await gh(['api', `repos/${await slugOf()}/issues/${n}`]))); }
  function shape(i) { const labels = (i.labels || []).map((l) => l.name); return { ...i, labels, meta: readMeta(i.body), agents: labels.filter((l) => /^agent-[123]$/.test(l)).map((l) => Number(l.slice(6))) }; }
  async function create(title, body, labels) {
    const url = await gh(['issue', 'create', ...(await R()), '--title', title.slice(0, 250), '--body-file', '-', ...labels.flatMap((l) => ['--label', l])], body);
    const number = Number(url.match(/(\d+)\s*$/)[1]); touch(number);
    return { number, url };
  }
  async function edit(n, { add = [], remove = [], body } = {}) {
    touch(n);
    const args = ['issue', 'edit', String(n), ...(await R())];
    if (add.length) args.push('--add-label', add.join(','));
    if (remove.length) args.push('--remove-label', remove.join(','));
    if (body !== undefined) args.push('--body-file', '-');
    if (args.length > 5) await gh(args, body);
  }
  async function comment(n, text) { touch(n); await gh(['issue', 'comment', String(n), ...(await R()), '--body-file', '-'], text); }
  async function close(n, text) { if (text) await comment(n, text); touch(n); await gh(['issue', 'close', String(n), ...(await R())]); }
  const me = () => ctx.agent(true);
  const now = () => stamp().iso;
  const tag = () => `Agent ${me()}`;

  // ---------- sessions ----------
  async function registerAgent({ agent, status = 'active', task = null, note = '' } = {}) {
    const current = ctx.agent(false);
    if (agent && current && agent !== current) throw new KrError(`This computer is already Agent ${current} (CLAUDE.local.md). Change it only with tools\\Setup-Developer.ps1.`);
    if (agent && !current) ctx.setAgent(agent);
    const n = me();
    const branch = await ctx.git.branch();
    const existing = (await list(['agent-session', `agent-${n}`]))[0];
    const meta = { type: 'session', agent: n, status, branch, task, note, heartbeat: now(), started: status === 'active' && existing?.meta?.status !== 'active' ? now() : existing?.meta?.started ?? now() };
    const body = withMeta(`Live session record for **Agent ${n}**. Updated by the Keyboard Run MCP tool register_agent.\n\n- Status: ${status}\n- Branch: \`${branch}\`\n- Task: ${task ? '#' + task : 'none'}\n- Heartbeat: ${meta.heartbeat}\n- Note: ${note || '-'}`, meta);
    const issue = existing ? (await edit(existing.number, { body }), existing) : await create(`Session: Agent ${n}`, body, ['agent-session', `agent-${n}`]);
    const refreshed = await heartbeatReservations();
    return { agent: n, status, session_issue: issue.number, reservations_refreshed: refreshed };
  }
  async function activeAgents({ stale_minutes = 120 } = {}) {
    const cutoff = Date.now() - stale_minutes * 60000;
    return (await list(['agent-session'])).map((i) => i.meta).filter(Boolean).map((m) => ({
      agent: m.agent, status: m.status === 'active' && Date.parse(m.heartbeat) < cutoff ? 'stale' : m.status, branch: m.branch, task: m.task, heartbeat: m.heartbeat, note: m.note,
    }));
  }

  // ---------- tasks ----------
  function taskView(i) {
    const sect = (h) => (i.body.match(new RegExp(`## ${h}\\n([\\s\\S]*?)(\\n## |\\n<!--|$)`)) || [])[1]?.trim() || '';
    return { task: i.number, title: i.title, status: STATUSES.find((s) => i.labels.includes(s))?.slice(7) ?? 'open', participants: i.agents.map((a) => `Agent ${a}`),
      type: i.labels.includes('bug') ? 'bug' : i.labels.includes('improvement') ? 'improvement' : 'task', files_or_systems: sect('Files / systems'), dependencies: sect('Dependencies'),
      last_activity: i.updatedAt, url: i.url };
  }
  async function getTask(n) {
    const i = await view(n);
    if (!i.labels.includes('task')) throw new KrError(`#${n} is not a task issue (label "task").`);
    if (i.state !== 'OPEN') throw new KrError(`Task #${n} is closed.`);
    return i;
  }
  async function setStatus(i, s) { await edit(i.number, { add: [`status:${s}`], remove: STATUSES.filter((x) => x !== `status:${s}` && i.labels.includes(x)) }); }

  async function createTask({ title, description, acceptance_criteria = [], files = [], dependencies = [], type = 'task', claim = false }) {
    const list_ = (a) => (a.length ? a.map((x) => `- ${x}`).join('\n') : '- none');
    const body = withMeta(`${description}\n\n## Acceptance criteria\n${acceptance_criteria.map((x) => `- [ ] ${x}`).join('\n') || '- [ ] to define'}\n\n## Files / systems\n${list_(files)}\n\n## Dependencies\n${list_(dependencies)}\n\n## Related commits / PRs\n- none yet\n\nCreated by ${tag()} at ${now()}.`, { type, created_by: me() });
    const labels = ['task', 'status:open', ...(type === 'bug' ? ['bug'] : type === 'improvement' ? ['improvement'] : [])];
    const t = await create(title, body, labels);
    if (claim) await claimTask({ task: t.number });
    return { task: t.number, url: t.url, claimed: claim };
  }
  async function activeTasks({ include_blocked = true } = {}) {
    return (await list(['task'])).map(taskView).filter((t) => include_blocked || t.status !== 'blocked');
  }
  async function claimTask({ task, note = '' }) {
    const i = await getTask(task); const n = me();
    const others = i.agents.filter((a) => a !== n);
    if (others.length) throw new KrError(`Task #${task} already has ${others.map((a) => 'Agent ' + a).join(', ')}. Use join_task to collaborate, and message them first.`);
    await edit(task, { add: [`agent-${n}`] }); await setStatus(i, 'in-progress');
    await comment(task, `**${tag()} claimed this task** at ${now()}.${note ? '\n\n' + note : ''}`);
    return { task, status: 'in-progress', participants: [`Agent ${n}`], next: 'reserve_files for the files you will modify, then create_feature_branch.' };
  }
  async function joinTask({ task, note = '' }) {
    const i = await getTask(task); const n = me();
    await edit(task, { add: [`agent-${n}`] });
    if (!i.labels.includes('status:in-progress')) await setStatus(i, 'in-progress');
    await comment(task, `**${tag()} joined this task** at ${now()}.${note ? '\n\n' + note : ''}`);
    return { task, participants: [...new Set([...i.agents, n])].map((a) => `Agent ${a}`), next: 'Check reservations and coordinate file split with the other participants.' };
  }
  async function releaseTask({ task, note = '' }) {
    const i = await getTask(task); const n = me();
    if (!i.agents.includes(n)) throw new KrError(`You are not a participant of #${task}.`);
    await edit(task, { remove: [`agent-${n}`] });
    if (i.agents.length === 1) await setStatus(i, 'open');
    const released = await releaseFiles({ task });
    await comment(task, `**${tag()} released this task** at ${now()}.${note ? '\n\n' + note : ''}`);
    return { task, released_reservations: released.released, status: i.agents.length === 1 ? 'open' : 'in-progress' };
  }
  async function completeTask({ task, summary, pull_request = null, commits = [], tests = '' }) {
    const i = await getTask(task);
    await setStatus(i, 'review');
    const released = await releaseFiles({ task });
    await comment(task, `**${tag()} marked this ready for review** at ${now()}.\n\n${summary}\n\n- Pull request: ${pull_request ? '#' + pull_request : 'none'}\n- Commits: ${commits.join(', ') || 'none'}\n- Tests: ${tests || 'not stated'}`);
    return { task, status: 'review', released_reservations: released.released, next: 'The task closes when its pull request (with "Closes #N") merges into develop.' };
  }
  async function updateTask({ task, status, note }) {
    const i = await getTask(task);
    if (status) { if (!['open', 'in-progress', 'review', 'blocked'].includes(status)) throw new KrError('Invalid status.'); await setStatus(i, status); }
    if (note) await comment(task, `**${tag()}** (${now()}): ${note}`);
    return { task, status: status ?? taskView(i).status };
  }

  // ---------- reservations ----------
  async function reservations() {
    const out = [];
    for (const i of await list(['reservation'])) {
      const m = i.meta; if (!m) continue;
      const expires = Date.parse(m.heartbeat) + m.ttl_minutes * 60000;
      out.push({ issue: i.number, agent: m.agent, task: m.task, paths: m.paths, created: m.created, heartbeat: m.heartbeat, expires: new Date(expires).toISOString(), expired: Date.now() > expires, note: m.note || '' });
    }
    return out;
  }
  function conflictsFor(all, paths, agent) {
    return all.filter((r) => r.agent !== agent && !r.expired).map((r) => ({ ...r, overlapping: paths.filter((p) => r.paths.some((q) => overlaps(p, q))) })).filter((r) => r.overlapping.length);
  }
  function resBody(m) { return withMeta(`Advisory reservation by **Agent ${m.agent}** for task #${m.task}.\n\n${m.paths.map((p) => `- \`${p}\``).join('\n')}\n\nCreated ${m.created}. Heartbeat ${m.heartbeat}. Expires ${m.ttl_minutes} min after the last heartbeat. Closed = released.${m.note ? '\n\nNote: ' + m.note : ''}`, m); }

  async function reserveFiles({ task, paths, ttl_minutes = 240, note = '', acknowledge_overlap = false, reason = '' }) {
    const n = me();
    if (!paths?.length) throw new KrError('paths required (files, folders or system:<name>).');
    const entries = paths.map((p) => { const e = normEntry(p); if (!e.startsWith('system:')) ctx.repoPath(e); return e; });
    const all = await reservations();
    const conflicts = conflictsFor(all, entries, n);
    if (conflicts.length && !acknowledge_overlap) return { reserved: false, conflicts, advice: 'Another agent holds an active reservation on these paths. Message them (send_agent_message) and agree a split. Only after agreeing, call again with acknowledge_overlap: true and a reason.' };
    const mine = all.find((r) => r.agent === n && r.task === task);
    const meta = { type: 'reservation', agent: n, task, paths: [...new Set([...(mine?.paths || []), ...entries])], created: mine?.created || now(), heartbeat: now(), ttl_minutes: Math.min(Math.max(15, ttl_minutes), 1440), note: [mine?.note, note, acknowledge_overlap ? `Overlap agreed: ${reason}` : ''].filter(Boolean).join(' | ') };
    let issue;
    if (mine) { await edit(mine.issue, { body: resBody(meta) }); issue = mine.issue; }
    else issue = (await create(`[A${n}] #${task}: ${meta.paths.join(', ')}`.slice(0, 200), resBody(meta), ['reservation', `agent-${n}`])).number;
    // Listings lag a few seconds, so wait before looking for a simultaneous reservation by someone else.
    await new Promise((r) => setTimeout(r, ctx.raceCheckMs ?? 12000));
    const after = conflictsFor(await reservations(), entries, n).filter((c) => !conflicts.some((x) => x.issue === c.issue));
    return { reserved: true, issue, paths: meta.paths, expires_after_minutes: meta.ttl_minutes, acknowledged_overlap: conflicts.length ? conflicts : undefined,
      race_warning: after.length ? { message: 'Another agent reserved overlapping paths at the same moment. Coordinate now.', with: after } : undefined,
      note: 'Advisory reservation, not an atomic lock. Refresh with register_agent or reserve_files; release with release_files.' };
  }
  async function releaseFiles({ task, paths } = {}) {
    const n = me(); const released = []; const kept = [];
    for (const r of (await reservations()).filter((x) => x.agent === n && (task === undefined || x.task === task))) {
      const rest = paths?.length ? r.paths.filter((p) => !paths.some((q) => normEntry(q).toLowerCase() === p.toLowerCase())) : [];
      if (rest.length) { await edit(r.issue, { body: resBody({ type: 'reservation', agent: n, task: r.task, paths: rest, created: r.created, heartbeat: now(), ttl_minutes: Math.round((Date.parse(r.expires) - Date.parse(r.heartbeat)) / 60000), note: r.note }) }); kept.push({ issue: r.issue, paths: rest }); }
      else { await close(r.issue, `Released by ${tag()} at ${now()}.`); released.push(r.issue); }
    }
    return { released, kept };
  }
  async function heartbeatReservations() {
    const n = me(); let k = 0;
    for (const r of (await reservations()).filter((x) => x.agent === n)) {
      const ttl = Math.round((Date.parse(r.expires) - Date.parse(r.heartbeat)) / 60000);
      await edit(r.issue, { body: resBody({ type: 'reservation', agent: n, task: r.task, paths: r.paths, created: r.created, heartbeat: now(), ttl_minutes: ttl, note: r.note }) }); k++;
    }
    return k;
  }
  async function checkReservations({ paths } = {}) {
    const all = await reservations();
    if (!paths?.length) return { reservations: all, note: 'Advisory. Expired reservations are ignored by conflict checks.' };
    const n = ctx.agent(false);
    return { checked: paths, held_by_others: conflictsFor(all, paths.map(normEntry), n), yours: all.filter((r) => r.agent === n) };
  }
  // Used by commit_selected_changes: never blocks, only warns.
  async function reservationWarnings(files) {
    try {
      const hits = conflictsFor(await reservations(), files, ctx.agent(false));
      return hits.map((h) => `Agent ${h.agent} has an active reservation (task #${h.task}, issue #${h.issue}) on: ${h.overlapping.join(', ')}. Coordinate before committing.`);
    } catch (e) { return [`Reservation check unavailable: ${e.message}`]; }
  }

  // ---------- messages ----------
  async function sendMessage({ to, kind = 'info', subject, requested_action = '', body = '', task = null, priority = 'normal' }) {
    const n = me();
    if (!KINDS.includes(kind)) throw new KrError(`kind must be one of ${KINDS.join(', ')}`);
    const recipients = to === 'all' ? [1, 2, 3].filter((a) => a !== n) : [].concat(to).map(Number).filter((a) => [1, 2, 3].includes(a) && a !== n);
    if (!recipients.length) throw new KrError('to must be 1, 2, 3, a list of them, or "all" (not yourself).');
    const meta = { type: 'message', from: n, to: recipients, sent: now(), kind, priority, task, requested_action, status: 'open' };
    const text = withMeta(`**From:** Agent ${n}  **To:** ${recipients.map((a) => 'Agent ' + a).join(', ')}\n**Sent:** ${meta.sent}  **Kind:** ${kind}  **Priority:** ${priority}  **Task:** ${task ? '#' + task : 'none'}\n**Status:** open\n\n**Requested action:** ${requested_action || 'none'}\n\n${body}`, meta);
    const labels = ['message', ...recipients.map((a) => `agent-${a}`), ...(priority === 'urgent' || priority === 'high' ? ['blocker'] : [])];
    const m = await create(`[A${n} to ${recipients.map((a) => 'A' + a).join(',')}][${kind}] ${subject}`, text, labels);
    return { message: m.number, url: m.url, delivered: 'Visible to the recipients on their next get_agent_messages call (GitHub, no git push needed). Not real-time.' };
  }
  async function getMessages({ box = 'inbox', include_closed = false, include_bodies = false } = {}) {
    const n = me();
    const items = box === 'sent' ? (await list(['message'], include_closed ? 'all' : 'open')).filter((i) => i.meta?.from === n) : await list(['message', `agent-${n}`], include_closed ? 'all' : 'open');
    return items.filter((i) => i.meta && (box === 'sent' || i.meta.from !== n)).map((i) => ({ message: i.number, from: `Agent ${i.meta.from}`, to: i.meta.to.map((a) => `Agent ${a}`), kind: i.meta.kind, priority: i.meta.priority,
      subject: i.title.replace(/^\[[^\]]*\]\[[^\]]*\]\s*/, ''), requested_action: i.meta.requested_action, task: i.meta.task, status: i.state === 'OPEN' ? i.meta.status : 'closed', sent: i.meta.sent, last_activity: i.updatedAt,
      ...(include_bodies ? { body: clip(i.body.replace(META_RE, ''), 4000) } : {}), url: i.url }));
  }
  async function respondMessage({ message, text, status }) {
    const i = await view(message);
    if (!i.labels.includes('message') || !i.meta) throw new KrError(`#${message} is not an agent message.`);
    const n = me();
    if (i.meta.from !== n && !i.meta.to.includes(n)) throw new KrError('Only the sender or a recipient can respond.');
    if (text) await comment(message, `**Agent ${n}** (${now()}):\n\n${text}`);
    if (status) {
      if (!['acknowledged', 'done', 'rejected'].includes(status)) throw new KrError('status must be acknowledged, done or rejected.');
      const meta = { ...i.meta, status }; await edit(message, { body: withMeta(i.body.replace(/\*\*Status:\*\* \w+/, `**Status:** ${status}`), meta) });
      if (status !== 'acknowledged') await close(message, `Marked **${status}** by Agent ${n}.`);
    }
    return { message, status: status ?? i.meta.status };
  }
  async function archiveMessage({ message }) {
    const i = await view(message);
    if (!i.meta || i.meta.type !== 'message') throw new KrError(`#${message} is not an agent message.`);
    const t = stamp(new Date(i.createdAt));
    const rel = `docs/Messages/Agent ${i.meta.to[0]}/${t.date} ${t.hm} - #${message} - ${slug(i.title.replace(/^\[[^\]]*\]\[[^\]]*\]\s*/, ''))}.md`;
    const comments = JSON.parse(await gh(['api', `repos/${await slugOf()}/issues/${message}/comments`, '--paginate', '--slurp'])).flat();
    const thread = comments.map((c) => `### ${c.user?.login ?? 'unknown'} - ${c.created_at}\n${c.body}`).join('\n\n');
    const text = `---\nmessage: ${message}\nfrom: Agent ${i.meta.from}\nto: ${i.meta.to.map((a) => 'Agent ' + a).join(', ')}\nkind: ${i.meta.kind}\ntask: ${i.meta.task ?? 'none'}\nstatus: ${i.state === 'OPEN' ? i.meta.status : 'closed'}\nsource: ${i.url}\n---\n# ${i.title}\n\n${i.body.replace(META_RE, '').trim()}\n\n## Thread\n${thread || '_no replies_'}\n\nArchived from GitHub. Back to [[Dashboard]].\n`;
    const abs = ctx.repoPath(rel).abs; fs.mkdirSync(path.dirname(abs), { recursive: true }); fs.writeFileSync(abs, text, 'utf8');
    return { archived: rel, note: 'Commit it with commit_selected_changes.' };
  }

  async function createPullRequest({ title, body = '', task, closes = true, confirm = false }) {
    const b = await ctx.git.branch(); ctx.git.guardWorkBranch(b);
    if (!(await ctx.git.refExists(`refs/remotes/origin/${b}`))) throw new KrError('Push the branch first (push_current_branch).');
    const text = `${body}\n\n${task ? (closes ? 'Closes' : 'Refs') + ' #' + task : ''}\n\nAgent: Agent ${me()}`;
    if (!confirm) return { needs_confirmation: true, base: 'develop', head: b, title, message: 'Call again with confirm: true. Pull requests always target develop; main is released by the project owner.' };
    const url = await gh(['pr', 'create', ...(await R()), '--base', 'develop', '--head', b, '--title', title, '--body-file', '-', '--label', `agent-${me()}`], text);
    return { pull_request: url };
  }

  return { registerAgent, activeAgents, createTask, activeTasks, claimTask, joinTask, releaseTask, completeTask, updateTask, reserveFiles, releaseFiles, checkReservations, reservationWarnings, sendMessage, getMessages, respondMessage, archiveMessage, createPullRequest, available: () => !!ghExe };
}
