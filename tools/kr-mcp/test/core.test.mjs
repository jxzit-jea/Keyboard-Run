// Offline tests: a temporary bare "origin" plus two clones simulate two agents. No GitHub calls succeed here
// (origin is a local path), so coordination is covered by pure-function tests and the live test script.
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
let A, B, core;

before(async () => {
  g(tmp, 'init', '--bare', '-b', 'main', 'origin.git');
  A = path.join(tmp, 'a'); B = path.join(tmp, 'b');
  g(tmp, 'clone', '-q', path.join(tmp, 'origin.git'), A);
  for (const d of [A]) { g(d, 'config', 'user.name', 'Test'); g(d, 'config', 'user.email', 't@example.com'); }
  write(A, 'CLAUDE.md', '# rules\n'); write(A, 'docs/Project State.md', '# State\n## Status\nEnvironment approved by project owner: **no**\n');
  write(A, 'src/shared/Config.luau', 'return {}\n'); write(A, '.gitignore', 'CLAUDE.local.md\n');
  g(A, 'add', '-A'); g(A, 'commit', '-qm', 'init'); g(A, 'push', '-q', 'origin', 'main'); g(A, 'push', '-q', 'origin', 'main:develop');
  g(tmp, 'clone', '-q', path.join(tmp, 'origin.git'), B); g(B, 'config', 'user.name', 'B'); g(B, 'config', 'user.email', 'b@example.com');
  core = await createCore(A);
});
after(() => fs.rmSync(tmp, { recursive: true, force: true }));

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

test('feature branch, selective commit with preview, push without force', async () => {
  assert.equal((await core.git.createBranch({ task: 7, name: 'Test Branch!' })).branch, 'a1/7-test-branch');
  write(A, 'src/server/A.luau', 'print(1)\n'); write(A, 'src/server/Unrelated.luau', 'human\n'); write(A, 'secret.pem', 'x');
  await assert.rejects(core.git.commit({ paths: ['secret.pem'], message: 'x', confirm: true }), /secret/);
  const preview = await core.git.commit({ paths: ['src/server/A.luau'], message: 'a1: add A' });
  assert.equal(preview.needs_confirmation, true);
  assert.deepEqual(preview.will_commit, ['?? src/server/A.luau']);
  const done = await core.git.commit({ paths: ['src/server/A.luau'], message: 'a1: add A', confirm: true });
  assert.equal(done.committed, 1);
  assert.ok(done.left_uncommitted.includes('src/server/Unrelated.luau'), 'unrelated human change stays uncommitted');
  assert.match(g(A, 'log', '-1', '--format=%B'), /Keyboard-Run-Agent: Agent 1/);
  assert.equal((await core.git.push({})).needs_confirmation, true);
  assert.equal((await core.git.push({ confirm: true })).pushed, true);
  assert.equal(g(tmp, '--git-dir', path.join(tmp, 'origin.git'), 'rev-parse', 'a1/7-test-branch'), g(A, 'rev-parse', 'HEAD'));
});

test('refuses commit and push on main/develop', async () => {
  fs.rmSync(path.join(A, 'secret.pem')); fs.rmSync(path.join(A, 'src/server/Unrelated.luau'));
  g(A, 'switch', '-q', 'develop');
  await assert.rejects(core.git.commit({ paths: ['docs'], message: 'x', confirm: true }), /Refused on 'develop'/);
  await assert.rejects(core.git.push({ confirm: true }), /Refused on 'develop'/);
  g(A, 'switch', '-q', 'a1/7-test-branch');
});

test('divergence is refused, never force-pushed', async () => {
  g(B, 'fetch', '-q'); g(B, 'switch', '-q', 'a1/7-test-branch');
  write(B, 'src/server/A.luau', 'print("B")\n'); g(B, 'commit', '-qam', 'B edit'); g(B, 'push', '-q');
  write(A, 'src/server/A.luau', 'print("A")\n');
  await core.git.commit({ paths: ['src/server/A.luau'], message: 'A edit', confirm: true });
  await assert.rejects(core.git.push({ confirm: true }), /diverged/);
  await assert.rejects(core.git.pull({ source: 'upstream' }), /diverged/);
});

test('conflict prediction and dirty-tree protection', async () => {
  const c = await core.git.checkMergeConflicts({ target: 'origin/a1/7-test-branch' });
  assert.deepEqual(c.predicted_conflicts_with_target, ['src/server/A.luau']);
  write(A, 'src/shared/Config.luau', 'return {dirty=true}\n');
  await assert.rejects(core.git.pull({ source: 'develop' }), /uncommitted/);
  assert.equal(fs.readFileSync(path.join(A, 'src/shared/Config.luau'), 'utf8'), 'return {dirty=true}\n', 'dirty file untouched');
});

test('develop merge with predicted conflict changes nothing', async () => {
  g(A, 'checkout', '-q', '--', 'src/shared/Config.luau');
  g(B, 'switch', '-q', 'develop'); write(B, 'src/server/A.luau', 'print("dev")\n'); g(B, 'add', '-A'); g(B, 'commit', '-qm', 'dev'); g(B, 'push', '-q', 'origin', 'develop');
  const head = g(A, 'rev-parse', 'HEAD');
  const r = await core.git.pull({ source: 'develop', confirm: true });
  assert.equal(r.updated, false); assert.deepEqual(r.conflicts, ['src/server/A.luau']);
  assert.equal(g(A, 'rev-parse', 'HEAD'), head);
  assert.equal(fs.existsSync(path.join(A, '.git', 'MERGE_HEAD')), false);
});

test('commits staged deletions, worktree deletions and renames by path', async () => {
  write(A, 'src/client/X.luau', 'x\n'); write(A, 'src/client/Y.luau', 'y\n'); write(A, 'src/client/Z.luau', 'z\n');
  await core.git.commit({ paths: ['src/client'], message: 'add', confirm: true });
  g(A, 'rm', '-q', 'src/client/X.luau'); fs.rmSync(path.join(A, 'src/client/Y.luau')); g(A, 'mv', 'src/client/Z.luau', 'src/client/Z2.luau');
  const r = await core.git.commit({ paths: ['src/client'], message: 'remove and rename', confirm: true });
  assert.equal(r.committed, 4);
  assert.equal(g(A, 'ls-files', 'src/client'), 'src/client/Z2.luau');
  assert.equal(g(A, 'status', '--porcelain', '--', 'src/client'), '');
});

test('development log goes to own folder', async () => {
  const r = await core.docs.writeLog({ task: '#7 test', changes: 'c', tests: 't', results: 'ok', next: 'n' });
  assert.match(r.log, /^docs\/Logs\/Agent 1\/\d{4}-\d\d-\d\d \d{4} - 7-test\.md$/);
  assert.equal(core.docs.recentLogs({ limit: 1 })[0].file, r.log);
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
