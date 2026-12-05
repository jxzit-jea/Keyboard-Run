// Offline tests: a temporary bare "origin" plus two clones simulate two developers working on main.
// No GitHub calls succeed here (origin is a local path), so coordination is covered by pure-function tests
// and the live test script.
import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { createCore } from '../src/core.mjs';
import { overlaps, normEntry, readMeta, withMeta } from '../src/coord.mjs';

process.env.KR_AGENT = '1';
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'kr-test-'));
const g = (cwd, ...a) => execFileSync('git', a, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const write = (dir, rel, text) => { fs.mkdirSync(path.dirname(path.join(dir, rel)), { recursive: true }); fs.writeFileSync(path.join(dir, rel), text); };
const origin = path.join(tmp, 'origin.git');
let A, B, core;

before(async () => {
  g(tmp, 'init', '--bare', '-b', 'main', 'origin.git');
  A = path.join(tmp, 'a'); B = path.join(tmp, 'b');
  g(tmp, 'clone', '-q', origin, A);
  g(A, 'config', 'user.name', 'A'); g(A, 'config', 'user.email', 'a@example.com');
  write(A, 'CLAUDE.md', '# rules\n'); write(A, 'docs/Project State.md', '# State\n## Status\nEnvironment approved by project owner: **no**\n');
  write(A, 'src/shared/Config.luau', 'return {}\n'); write(A, '.gitignore', 'CLAUDE.local.md\n');
  g(A, 'add', '-A'); g(A, 'commit', '-qm', 'init'); g(A, 'push', '-q', '-u', 'origin', 'main');
  g(tmp, 'clone', '-q', origin, B); g(B, 'config', 'user.name', 'B'); g(B, 'config', 'user.email', 'b@example.com');
  core = await createCore(A);
});
after(() => fs.rmSync(tmp, { recursive: true, force: true }));
const bPush = (rel, text, msg) => { g(B, 'pull', '-q', '--ff-only'); write(B, rel, text); g(B, 'add', '-A'); g(B, 'commit', '-qm', msg); g(B, 'push', '-q', 'origin', 'main'); };

test('rejects paths outside the repository and .git', () => {
  for (const p of ['../x', '..\\x', 'C:/Windows/win.ini', '/etc/passwd', '.git/config', '.GIT/HEAD', '']) assert.throws(() => core.repoPath(p), /Rejected|Invalid/);
  assert.equal(core.repoPath('src/shared/Config.luau').rel, 'src/shared/Config.luau');
});

test('docs writes are limited to docs/*.md and own logs', () => {
  assert.throws(() => core.docs.update({ path: '../src/x.md', mode: 'create', content: 'x' }), /Rejected|Only Markdown/);
  assert.throws(() => core.docs.update({ path: 'docs/Logs/Agent 2/x.md', mode: 'create', content: 'x' }), /belongs to Agent 2/);
  assert.equal(core.docs.update({ path: 'Notes', mode: 'create', content: '# N\n## A\nold\n## B\nkeep' }).written, 'docs/Notes.md');
  core.docs.update({ path: 'Notes', mode: 'replace_section', section: 'A', content: 'new' });
  assert.match(fs.readFileSync(path.join(A, 'docs/Notes.md'), 'utf8'), /## A\nnew\n\n## B\nkeep/);
  assert.equal(core.docs.update({ path: 'Notes', mode: 'overwrite', content: 'x' }).needs_confirmation, true);
});

test('selective commit on main with preview, then push to origin/main without force', async () => {
  assert.equal((await core.git.status()).on_main, true);
  write(A, 'src/server/A.luau', 'print(1)\n'); write(A, 'src/server/Unrelated.luau', 'human\n'); write(A, 'secret.pem', 'x');
  await assert.rejects(core.git.commit({ paths: ['secret.pem'], message: 'x', confirm: true }), /secret/);
  const preview = await core.git.commit({ paths: ['src/server/A.luau', 'docs/Notes.md'], message: 'a1: add A' });
  assert.equal(preview.needs_confirmation, true);
  assert.deepEqual(preview.will_commit.sort(), ['?? docs/Notes.md', '?? src/server/A.luau']);
  const done = await core.git.commit({ paths: ['src/server/A.luau', 'docs/Notes.md'], message: 'a1: add A', confirm: true });
  assert.equal(done.committed, 2); assert.equal(done.unpushed_commits, 1);
  assert.ok(done.left_uncommitted.includes('src/server/Unrelated.luau'), 'unrelated human change stays uncommitted');
  assert.match(g(A, 'log', '-1', '--format=%B'), /Keyboard-Run-Agent: Agent 1/);
  assert.equal((await core.git.push({})).needs_confirmation, true);
  assert.equal((await core.git.push({ confirm: true })).pushed, true);
  assert.equal(g(tmp, '--git-dir', origin, 'rev-parse', 'main'), g(A, 'rev-parse', 'HEAD'));
  assert.equal((await core.git.push({ confirm: true })).pushed, false, 'nothing left to push');
  fs.rmSync(path.join(A, 'secret.pem')); fs.rmSync(path.join(A, 'src/server/Unrelated.luau'));
});

test('thousands of paths commit without hitting the command-line limit', async () => {
  const dir = 'docs/Very Long Folder Name For Path Length Testing Of The Commit Tool';
  for (let i = 0; i < 1500; i++) write(A, `${dir}/Note number ${String(i).padStart(4, '0')} with a long descriptive title.md`, `n${i}\n`);
  const r = await core.git.commit({ paths: [dir], message: 'bulk', confirm: true });
  assert.equal(r.committed, 1500);
  assert.equal(g(A, 'status', '--porcelain'), '');
  await core.git.push({ confirm: true });
});

test('someone pushed first: push refused, pull merges, push succeeds', async () => {
  bPush('src/client/B.luau', 'print("B")\n', 'B work');
  write(A, 'src/server/A2.luau', 'print(2)\n');
  await core.git.commit({ paths: ['src/server/A2.luau'], message: 'A work', confirm: true });
  await assert.rejects(core.git.push({ confirm: true }), /someone pushed first/);
  const preview = await core.git.pull({});
  assert.equal(preview.needs_confirmation, true);
  assert.equal((await core.git.pull({ confirm: true })).merged, true);
  assert.ok(fs.existsSync(path.join(A, 'src/client/B.luau')), 'B\'s work arrived');
  assert.equal((await core.git.push({ confirm: true })).pushed, true);
  g(B, 'pull', '-q', '--ff-only');
  assert.ok(fs.existsSync(path.join(B, 'src/server/A2.luau')), 'A\'s work reached B');
});

test('clean tree and nothing local: pull fast-forwards', async () => {
  bPush('src/client/B2.luau', 'b2\n', 'B2');
  const r = await core.git.pull({});
  assert.equal(r.fast_forward, true);
});

test('dirty tree is never pulled into', async () => {
  bPush('src/client/B3.luau', 'b3\n', 'B3');
  write(A, 'src/shared/Config.luau', 'return {dirty=true}\n');
  const head = g(A, 'rev-parse', 'HEAD');
  await assert.rejects(core.git.pull({ confirm: true }), /uncommitted/);
  assert.equal(g(A, 'rev-parse', 'HEAD'), head);
  assert.equal(fs.readFileSync(path.join(A, 'src/shared/Config.luau'), 'utf8'), 'return {dirty=true}\n', 'dirty file untouched');
  const c = await core.git.checkMergeConflicts({});
  assert.deepEqual(c.uncommitted_files_also_changed_on_target, []);
  g(A, 'checkout', '-q', '--', 'src/shared/Config.luau');
  await core.git.pull({});
});

test('conflicting edits: pull changes nothing and reports the files', async () => {
  bPush('src/shared/Config.luau', 'return {b=1}\n', 'B config');
  write(A, 'src/shared/Config.luau', 'return {a=1}\n');
  await core.git.commit({ paths: ['src/shared/Config.luau'], message: 'A config', confirm: true });
  const head = g(A, 'rev-parse', 'HEAD');
  const r = await core.git.pull({ confirm: true });
  assert.equal(r.updated, false); assert.deepEqual(r.conflicts, ['src/shared/Config.luau']);
  assert.equal(g(A, 'rev-parse', 'HEAD'), head, 'local commit kept');
  assert.equal(fs.existsSync(path.join(A, '.git', 'MERGE_HEAD')), false, 'no half-finished merge');
  await assert.rejects(core.git.push({ confirm: true }), /someone pushed first/);
  assert.equal(g(tmp, '--git-dir', origin, 'show', 'main:src/shared/Config.luau'), 'return {b=1}', 'B\'s work on origin untouched');
  g(A, 'reset', '-q', '--keep', 'origin/main'); // test cleanup only: drop A's unpushed test commit
});

test('other branches: commit and push refused, switch_to_main moves back without losing work', async () => {
  g(A, 'switch', '-q', '-c', 'old-feature');
  write(A, 'src/server/Old.luau', 'old\n'); g(A, 'add', '-A'); g(A, 'commit', '-qm', 'old work');
  write(A, 'src/server/New.luau', 'x\n');
  await assert.rejects(core.git.commit({ paths: ['src/server/New.luau'], message: 'x', confirm: true }), /Refused to commit on 'old-feature'/);
  await assert.rejects(core.git.push({ confirm: true }), /Refused to push on 'old-feature'/);
  fs.rmSync(path.join(A, 'src/server/New.luau'));
  write(A, 'src/server/Old.luau', 'edited\n');
  await assert.rejects(core.git.switchToMain(), /uncommitted/);
  assert.equal(fs.readFileSync(path.join(A, 'src/server/Old.luau'), 'utf8'), 'edited\n', 'edit kept');
  g(A, 'checkout', '-q', '--', 'src/server/Old.luau');
  const r = await core.git.switchToMain();
  assert.equal(r.switched, true); assert.equal(r.previous_branch_commits_not_on_main, 1);
  assert.equal(await core.git.branch(), 'main');
  assert.equal(g(A, 'rev-parse', '--verify', 'old-feature').length > 0, true, 'old branch kept');
});

test('commits staged deletions, worktree deletions and renames by path', async () => {
  write(A, 'src/client/X.luau', 'x\n'); write(A, 'src/client/Y.luau', 'y\n'); write(A, 'src/client/Z.luau', 'z\n');
  await core.git.commit({ paths: ['src/client'], message: 'add', confirm: true });
  g(A, 'rm', '-q', 'src/client/X.luau'); fs.rmSync(path.join(A, 'src/client/Y.luau')); g(A, 'mv', 'src/client/Z.luau', 'src/client/Z2.luau');
  const r = await core.git.commit({ paths: ['src/client'], message: 'remove and rename', confirm: true });
  assert.equal(r.committed, 3);
  assert.ok(!g(A, 'ls-files', 'src/client').includes('src/client/X.luau'));
  assert.ok(g(A, 'ls-files', 'src/client').includes('src/client/Z2.luau'));
  assert.equal(g(A, 'status', '--porcelain', '--', 'src/client'), '');
});

test('development log goes to own folder with a unique timestamped name', async () => {
  const r = await core.docs.writeLog({ task: '#7 test', changes: 'c', tests: 't', results: 'ok', next: 'n' });
  assert.match(r.log, /^docs\/Logs\/Agent 1\/\d{4}-\d\d-\d\d \d{4} - 7-test\.md$/);
  const r2 = await core.docs.writeLog({ task: '#7 test', changes: 'c', tests: 't', results: 'ok', next: 'n' });
  assert.notEqual(r2.log, r.log);
  assert.equal(core.docs.recentLogs({ limit: 2 }).length, 2);
});

test('reservation overlap rules and metadata', () => {
  assert.ok(overlaps('src/server', 'src/server/Core/Game.luau'));
  assert.ok(overlaps('src/server/**', 'src/server/x.luau'));
  assert.ok(!overlaps('src/server', 'src/serverless/x'));
  assert.ok(!overlaps('src/client/a.luau', 'src/client/b.luau'));
  assert.ok(overlaps('system:Integration-Place', 'system:integration-place'));
  assert.ok(!overlaps('system:integration-place', 'src'));
  assert.equal(normEntry('.\\src\\gui\\'), 'src/gui');
  assert.deepEqual(readMeta(withMeta('hello', { a: 1 })), { a: 1 });
});
