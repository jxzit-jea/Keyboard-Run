// LIVE test against GitHub: simulates two agents (this clone + a temporary clone with another identity).
// Creates [TEST] issues and closes every one of them at the end. Touches no branch and pushes nothing.
// Usage: node tools/kr-mcp/test/live-coordination.mjs
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { createCore, OWN_ROOT } from '../src/core.mjs';
import { writeAgentId } from '../src/util.mjs';

const a = await createCore(OWN_ROOT);
const me = a.agent(true); const other = me === 1 ? 2 : 1;
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'kr-live-'));
const url = execFileSync('git', ['remote', 'get-url', 'origin'], { cwd: OWN_ROOT, encoding: 'utf8' }).trim();
execFileSync('git', ['clone', '-q', '--depth', '1', url, tmp]);
writeAgentId(tmp, other);
const b = await createCore(tmp);
const created = []; let failures = 0;
const check = (ok, label, detail = '') => { console.log(`${ok ? 'PASS' : 'FAIL'} ${label}${detail ? ' - ' + detail : ''}`); if (!ok) failures++; };

try {
  await a.coord.registerAgent({ status: 'active', note: 'live coordination test' });
  const t = await a.coord.createTask({ title: '[TEST] coordination self-test (auto-closed)', description: 'Created by tools/kr-mcp/test/live-coordination.mjs.', acceptance_criteria: ['test passes'], files: ['src/server/TestA'], claim: true });
  created.push(t.task); check(t.claimed, `A${me} created and claimed task #${t.task}`);
  const r1 = await a.coord.reserveFiles({ task: t.task, paths: ['src/server/TestA'], ttl_minutes: 30 });
  created.push(r1.issue); check(r1.reserved, `A${me} reserved src/server/TestA (#${r1.issue})`);

  const s2 = await b.coord.registerAgent({ status: 'active', note: 'live coordination test (simulated)' });
  created.push(s2.session_issue);
  await assertThrows(() => b.coord.claimTask({ task: t.task }), /already has/, `A${other} cannot claim a task A${me} holds`);
  const j = await b.coord.joinTask({ task: t.task, note: 'test join' });
  check(j.participants.length === 2, `A${other} joined task`, j.participants.join(', '));
  const clash = await b.coord.reserveFiles({ task: t.task, paths: ['src/server/TestA/Thing.luau'] });
  check(!clash.reserved && clash.conflicts[0].agent === me, `A${other} overlapping reservation refused`, `conflict with issue #${clash.conflicts?.[0]?.issue}`);
  const r2 = await b.coord.reserveFiles({ task: t.task, paths: ['src/server/TestB'] });
  created.push(r2.issue); check(r2.reserved, `A${other} reserved a different file of the same feature (#${r2.issue})`);
  await settle(); // other agent's writes reach listings after a few seconds
  const warn = await a.coord.reservationWarnings(['src/server/TestB/x.luau']);
  check(warn.length === 1, `A${me} commit warning for A${other}'s reservation`, warn[0]);
  const chk = await b.coord.checkReservations({ paths: ['src/server/TestA/Thing.luau'] });
  check(chk.held_by_others.length === 1, 'check_file_reservations finds holder');

  const m = await b.coord.sendMessage({ to: me, kind: 'question', subject: '[TEST] can you see this?', requested_action: 'Reply and close', task: t.task });
  created.push(m.message);
  await settle();
  const inbox = await a.coord.getMessages();
  check(inbox.some((x) => x.message === m.message), `A${me} received message #${m.message} from A${other}`);
  await a.coord.respondMessage({ message: m.message, text: 'Seen (test).', status: 'done' });
  const sent = await b.coord.getMessages({ box: 'sent', include_closed: true });
  check(sent.find((x) => x.message === m.message)?.status === 'closed', `A${other} sees the reply closed the message`);

  const agents = await a.coord.activeAgents();
  check([me, other].every((n) => agents.some((x) => x.agent === n && x.status === 'active')), 'get_active_agents shows both sessions');
  const tasks = await a.coord.activeTasks();
  const tv = tasks.find((x) => x.task === t.task);
  check(tv?.participants.length === 2 && tv.status === 'in-progress', 'get_active_tasks shows both participants', JSON.stringify(tv?.participants));

  const arch = await a.coord.archiveMessage({ message: m.message });
  const archAbs = path.join(OWN_ROOT, arch.archived);
  check(fs.existsSync(archAbs) && fs.readFileSync(archAbs, 'utf8').includes('Seen (test).'), 'archive_agent_message wrote the thread to the vault', arch.archived);
  fs.rmSync(archAbs);

  const [ra, rb] = await Promise.all([a.coord.reserveFiles({ task: t.task, paths: ['system:race-test'] }), b.coord.reserveFiles({ task: t.task, paths: ['system:race-test'] })]);
  created.push(...[ra.issue, rb.issue].filter(Boolean));
  check((ra.reserved && rb.reserved && ra.race_warning && rb.race_warning) || !ra.reserved || !rb.reserved, 'simultaneous reservation of the same system is detected', ra.race_warning || rb.race_warning ? 'race warning on both' : 'one was refused');
  // B leaves first: complete_task closes the task, after which it cannot be released.
  const rel = await b.coord.releaseTask({ task: t.task });
  check(rel.released_reservations.includes(r2.issue), `release_task released A${other}'s reservation`);
  const done = await a.coord.completeTask({ task: t.task, summary: 'test complete', tests: 'live test' });
  check(done.released_reservations.includes(r1.issue), `complete_task released A${me}'s reservation`);
  await settle();
  const left = (await a.coord.checkReservations()).reservations.filter((x) => [r1.issue, r2.issue].includes(x.issue));
  check(left.length === 0, 'no test reservations remain open');
} catch (e) {
  check(false, 'unexpected error', e.message);
} finally {
  for (const n of created) { try { execFileSync(findGh(), ['issue', 'close', String(n), '--comment', 'Closed by live coordination test cleanup.'], { cwd: OWN_ROOT, stdio: 'ignore' }); } catch { /* already closed */ } }
  await a.coord.registerAgent({ status: 'idle', note: '' }).catch(() => {});
  fs.rmSync(tmp, { recursive: true, force: true });
  console.log(failures ? `LIVE TEST FAILED (${failures})` : 'LIVE TEST OK'); process.exitCode = failures ? 1 : 0;
}

function settle() { return new Promise((r) => setTimeout(r, 12000)); }
async function assertThrows(fn, re, label) { try { await fn(); check(false, label, 'did not throw'); } catch (e) { check(re.test(e.message), label, e.message); } }
function findGh() { return ['C:\\Program Files\\GitHub CLI\\gh.exe'].find((p) => fs.existsSync(p)) || 'gh'; }
