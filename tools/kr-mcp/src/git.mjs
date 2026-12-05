// Repository operations. Every git call runs inside the repository; no force pushes, no automatic conflict resolution.
import fs from 'node:fs';
import path from 'node:path';
import { run, findExe, KrError, SECRET_RE, slug } from './util.mjs';

const PROTECTED = new Set(['main', 'develop', 'HEAD']);
const CONFLICT_CODES = new Set(['DD', 'AU', 'UD', 'UA', 'DU', 'AA', 'UU']);

export function makeGit(ctx) {
  const { root, repoPath } = ctx;
  const gitExe = findExe('git', ['C:\\Program Files\\Git\\cmd\\git.exe']) || 'git';

  async function gitTry(args, opts = {}) { return run(gitExe, args, { cwd: root, ...opts }); }
  async function git(args, opts) {
    const r = await gitTry(args, opts);
    if (r.code !== 0) throw new KrError(`git ${args[0]} failed: ${(r.stderr || r.stdout).trim().split('\n').slice(-3).join(' ')}`);
    return r.stdout.replace(/\s+$/, '');
  }
  const refExists = async (ref) => (await gitTry(['rev-parse', '--verify', '--quiet', ref])).code === 0;
  const count = async (range) => { const r = await gitTry(['rev-list', '--count', range]); return r.code === 0 ? Number(r.stdout.trim()) : null; };

  async function branch() { return git(['rev-parse', '--abbrev-ref', 'HEAD']); }

  async function changes() {
    const out = await git(['status', '--porcelain=v1', '-z', '--untracked-files=all']);
    const toks = out.split('\0').filter(Boolean); const files = [];
    for (let i = 0; i < toks.length; i++) {
      const t = toks[i]; const code = t.slice(0, 2); const p = t.slice(3);
      const entry = { path: p, index: code[0], worktree: code[1], untracked: code === '??', conflict: CONFLICT_CODES.has(code) };
      if (code[0] === 'R' || code[0] === 'C') entry.from = toks[++i];
      files.push(entry);
    }
    return files;
  }

  async function status() {
    const b = await branch();
    const files = await changes();
    const up = await gitTry(['rev-parse', '--abbrev-ref', '--symbolic-full-name', '@{u}']);
    const upstream = up.code === 0 ? up.stdout.trim() : null;
    let ahead = 0, behind = 0;
    if (upstream) { [ahead, behind] = (await git(['rev-list', '--left-right', '--count', `HEAD...${upstream}`])).split(/\s+/).map(Number); }
    const hasDevelop = await refExists('refs/remotes/origin/develop');
    return {
      branch: b, upstream, ahead, behind,
      behind_develop: hasDevelop ? await count('HEAD..origin/develop') : null,
      ahead_of_develop: hasDevelop ? await count('origin/develop..HEAD') : null,
      merge_in_progress: fs.existsSync(path.join(root, '.git', 'MERGE_HEAD')),
      clean: files.length === 0,
      tracked_changes: files.filter((f) => !f.untracked).length,
      untracked: files.filter((f) => f.untracked).length,
      conflicts: files.filter((f) => f.conflict).map((f) => f.path),
      files: files.map((f) => `${f.index}${f.worktree} ${f.path}`),
    };
  }

  async function fetch() {
    const r = await gitTry(['fetch', '--prune', 'origin'], { timeout: 60000 });
    ctx.lastFetch = Date.now();
    if (r.code !== 0) throw new KrError(`Fetch failed (offline or git not logged in; run "gh auth login" then "gh auth setup-git"): ${r.stderr.trim()}`);
    return status();
  }

  // Throttled read-only fetch, run before tool calls so agents notice remote changes.
  async function autoSync(minutes = 10) {
    if (ctx.lastFetch && Date.now() - ctx.lastFetch < minutes * 60000) return null;
    const r = await gitTry(['fetch', '--prune', '--quiet', 'origin'], { timeout: 20000 });
    ctx.lastFetch = Date.now();
    if (r.code !== 0) return 'Background fetch failed (offline or not logged in); remote state may be stale.';
    const s = await status();
    const notes = [];
    if (s.behind) notes.push(`${s.upstream} has ${s.behind} new commit(s)`);
    if (s.behind_develop) notes.push(`origin/develop has ${s.behind_develop} commit(s) not in this branch`);
    return notes.length ? `Remote changes: ${notes.join('; ')}. Use pull_latest_changes when your tree is clean.` : null;
  }

  function validRef(ref) {
    if (typeof ref !== 'string' || !/^[A-Za-z0-9._/@{}~^-]+$/.test(ref) || ref.startsWith('-')) throw new KrError(`Invalid ref: ${ref}`);
    return ref;
  }

  async function recentCommits({ limit = 10, ref = 'HEAD' } = {}) {
    const out = await git(['log', `-n${Math.min(Math.max(1, limit), 100)}`, '--format=%h%x1f%an%x1f%aI%x1f%s', validRef(ref), '--']);
    return out ? out.split('\n').map((l) => { const [hash, author, date, subject] = l.split('\x1f'); return { hash, author, date, subject }; }) : [];
  }

  async function predictConflicts(target) {
    const r = await gitTry(['merge-tree', '--write-tree', '--name-only', '--no-messages', 'HEAD', target]);
    if (r.code > 1) throw new KrError(`Conflict check failed: ${r.stderr.trim()}`);
    return r.code === 0 ? [] : r.stdout.trim().split('\n').slice(1).filter(Boolean);
  }

  async function checkMergeConflicts({ target = 'origin/develop' } = {}) {
    validRef(target);
    if (!(await refExists(target))) throw new KrError(`Unknown target ${target}. Fetch first.`);
    const s = await status();
    const predicted = await predictConflicts(target);
    const changedThere = (await git(['diff', '--name-only', `HEAD...${target}`])).split('\n').filter(Boolean);
    const local = (await changes()).map((f) => f.path);
    return {
      target, current_conflicts: s.conflicts, merge_in_progress: s.merge_in_progress,
      predicted_conflicts_with_target: predicted,
      uncommitted_files_also_changed_on_target: local.filter((p) => changedThere.includes(p)),
      verdict: s.conflicts.length || predicted.length ? 'conflicts: coordinate with the other authors, resolve by hand' : 'no conflicts detected',
    };
  }

  async function pull({ source = 'upstream', confirm = false } = {}) {
    await fetch();
    const s = await status();
    if (s.merge_in_progress) throw new KrError('A merge is in progress. Finish or abort it by hand first.');
    if (s.tracked_changes) throw new KrError(`Not updating: ${s.tracked_changes} uncommitted tracked change(s). Commit or set them aside first (never merged into a dirty tree).`);
    if (source === 'upstream') {
      if (!s.upstream) throw new KrError('Branch has no upstream yet. Use source "develop" to bring in develop.');
      if (!s.behind) return { updated: false, message: 'Already up to date.' };
      if (s.ahead) throw new KrError(`Branch diverged from ${s.upstream} (ahead ${s.ahead}, behind ${s.behind}). Resolve by hand; nothing changed.`);
      await git(['merge', '--ff-only', '@{u}']);
      return { updated: true, message: `Fast-forwarded ${s.branch} by ${s.behind} commit(s).` };
    }
    if (source !== 'develop') throw new KrError('source must be "upstream" or "develop".');
    if (PROTECTED.has(s.branch)) throw new KrError(`Use source "upstream" on ${s.branch}.`);
    if (!s.behind_develop) return { updated: false, message: 'Branch already contains origin/develop.' };
    const predicted = await predictConflicts('origin/develop');
    if (predicted.length) return { updated: false, conflicts: predicted, message: 'Merging origin/develop would conflict. Nothing changed. Coordinate with the authors and resolve by hand.' };
    if (!confirm) return { updated: false, needs_confirmation: true, message: `Will merge ${s.behind_develop} commit(s) from origin/develop into ${s.branch} (merge commit, no conflicts predicted). Call again with confirm: true.` };
    const r = await gitTry(['merge', '--no-edit', 'origin/develop']);
    if (r.code !== 0) { await gitTry(['merge', '--abort']); throw new KrError('Merge failed and was aborted; working tree restored. Resolve by hand.'); }
    return { updated: true, message: `Merged origin/develop into ${s.branch}.` };
  }

  async function createBranch({ task, name, carry_changes = false }) {
    const agent = ctx.agent(true);
    if (!Number.isInteger(task) || task < 1) throw new KrError('task must be a GitHub issue number.');
    const b = `a${agent}/${task}-${slug(name)}`;
    if ((await gitTry(['check-ref-format', '--branch', b])).code !== 0) throw new KrError(`Invalid branch name ${b}`);
    await fetch();
    if (await refExists(`refs/heads/${b}`)) throw new KrError(`Branch ${b} already exists locally. Switch to it in GitHub Desktop or pick another name.`);
    const s = await status();
    if (s.tracked_changes && !carry_changes) throw new KrError(`You have ${s.tracked_changes} uncommitted change(s). Commit them first, or pass carry_changes: true to take them to the new branch.`);
    await git(['switch', '-c', b, '--no-track', 'origin/develop']);
    return { branch: b, base: 'origin/develop', message: `Created and switched to ${b}. Visible in GitHub Desktop.` };
  }

  function guardWorkBranch(b) {
    if (PROTECTED.has(b)) throw new KrError(`Refused on '${b}': commit and push only on feature branches (aN/<task>-<name>). main is production; develop changes only by pull request.`);
  }

  async function commit({ paths, message, confirm = false }) {
    const b = await branch(); guardWorkBranch(b);
    if (!Array.isArray(paths) || !paths.length) throw new KrError('Name the files to commit in paths. Unrelated changes are never staged automatically.');
    if (!message || !message.trim()) throw new KrError('message is required.');
    const rels = paths.map((p) => repoPath(p).rel);
    const secret = rels.filter((r) => SECRET_RE.test(r));
    if (secret.length) throw new KrError(`Refused secret or local files: ${secret.join(', ')}`);
    const changed = await changes();
    const under = (f, r) => r === '.' || f === r || f.startsWith(r.replace(/\/$/, '') + '/');
    const selected = changed.filter((f) => rels.some((r) => under(f.path, r)));
    if (!selected.length) throw new KrError('None of the given paths have changes.');
    const leaked = selected.filter((f) => SECRET_RE.test(f.path));
    if (leaked.length) throw new KrError(`Refused: selection includes secret or local files: ${leaked.map((f) => f.path).join(', ')}`);
    const others = changed.filter((f) => !selected.includes(f)).map((f) => f.path);
    const warnings = await ctx.reservationWarnings(selected.map((f) => f.path));
    const agent = ctx.agent(false);
    if (agent && !b.startsWith(`a${agent}/`)) warnings.push(`Branch ${b} does not use your prefix a${agent}/.`);
    if (!confirm) return { needs_confirmation: true, branch: b, will_commit: selected.map((f) => `${f.index}${f.worktree} ${f.path}`), left_uncommitted: others, warnings, message: 'Review the list, then call again with confirm: true.' };
    const files = [...selected.map((f) => f.path), ...selected.filter((f) => f.from).map((f) => f.from)]; // a rename also removes its old path
    const toAdd = selected.filter((f) => !(f.index === 'D' && f.worktree === ' ')).map((f) => f.path); // staged deletions need no add
    if (toAdd.length) await git(['add', '--', ...toAdd]);
    const args = ['commit', '-m', message];
    if (agent) args.push('--trailer', `Keyboard-Run-Agent: Agent ${agent}`);
    await git([...args, '--', ...files]);
    return { committed: files.length, branch: b, commit: await git(['rev-parse', '--short', 'HEAD']), left_uncommitted: others, warnings };
  }

  async function push({ confirm = false } = {}) {
    const b = await branch(); guardWorkBranch(b);
    await fetch();
    const remote = `refs/remotes/origin/${b}`;
    let pending;
    if (await refExists(remote)) {
      const ahead = await count(`${remote}..HEAD`); const behind = await count(`HEAD..${remote}`);
      if (behind && ahead) throw new KrError(`origin/${b} and your branch diverged (ahead ${ahead}, behind ${behind}). Not pushing; never force-push. Coordinate and merge by hand.`);
      if (behind) throw new KrError(`origin/${b} has ${behind} commit(s) you do not have. Run pull_latest_changes first.`);
      if (!ahead) return { pushed: false, message: 'Nothing to push.' };
      pending = await recentCommits({ limit: ahead, ref: 'HEAD' });
    } else {
      const n = (await count('origin/develop..HEAD')) ?? 1;
      pending = await recentCommits({ limit: Math.max(1, n), ref: 'HEAD' });
    }
    if (!confirm) return { needs_confirmation: true, branch: b, commits: pending, message: 'Call again with confirm: true to push (no force).' };
    await git(['push', '-u', 'origin', `HEAD:refs/heads/${b}`], { timeout: 120000 });
    return { pushed: true, branch: b, commits: pending.length };
  }

  async function diff({ path: p, staged = false }) {
    const { rel, abs } = repoPath(p);
    const f = (await changes()).find((c) => c.path === rel);
    if (f?.untracked) return { path: rel, untracked: true, content: fs.readFileSync(abs, 'utf8').slice(0, 40000) };
    return { path: rel, diff: await git(['diff', ...(staged ? ['--cached'] : []), '--', rel]) || '(no diff)' };
  }

  return { git, gitTry, branch, changes, status, fetch, autoSync, recentCommits, checkMergeConflicts, pull, createBranch, commit, push, diff, guardWorkBranch, refExists };
}
