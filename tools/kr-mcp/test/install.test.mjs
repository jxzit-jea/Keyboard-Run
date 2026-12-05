// Installer must add keyboard-run and leave every other server and setting exactly as it was.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const installer = fileURLToPath(new URL('../src/install.mjs', import.meta.url));
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'kr-install-'));
const run = (...files) => spawnSync(process.execPath, [installer, ...files.flatMap((f) => ['--config', f])], { encoding: 'utf8' });

test('merges into an existing config and preserves Filesystem/Roblox servers', () => {
  const f = path.join(dir, 'friend.json');
  const original = { mcpServers: { filesystem: { command: 'npx', args: ['-y', '@modelcontextprotocol/server-filesystem', 'C:\\Users\\x\\Keyboard-Run'] }, Roblox_Studio: { command: 'cmd.exe', args: ['/c', 'x'], env: { A: '1' } } }, globalShortcut: 'Ctrl+Space' };
  fs.writeFileSync(f, JSON.stringify(original, null, 2));
  const r = run(f); assert.equal(r.status, 0, r.stderr);
  const after = JSON.parse(fs.readFileSync(f, 'utf8'));
  assert.deepEqual(after.mcpServers.filesystem, original.mcpServers.filesystem);
  assert.deepEqual(after.mcpServers.Roblox_Studio, original.mcpServers.Roblox_Studio);
  assert.equal(after.globalShortcut, 'Ctrl+Space');
  assert.equal(after.mcpServers['keyboard-run'].command, process.execPath);
  assert.ok(fs.existsSync(after.mcpServers['keyboard-run'].args[0]));
  const backups = fs.readdirSync(dir).filter((x) => x.startsWith('friend.json.bak-'));
  assert.equal(backups.length, 1);
  assert.deepEqual(JSON.parse(fs.readFileSync(path.join(dir, backups[0]), 'utf8')), original);
  assert.match(run(f).stdout, /already configured; unchanged/);
});

test('invalid JSON is reported and left untouched', () => {
  const f = path.join(dir, 'broken.json'); fs.writeFileSync(f, '{ broken');
  const r = run(f);
  assert.equal(r.status, 1);
  assert.match(r.stderr, /not valid JSON.*not modified/);
  assert.equal(fs.readFileSync(f, 'utf8'), '{ broken');
});

test('creates a config when none exists', () => {
  const f = path.join(dir, 'new', 'claude_desktop_config.json');
  assert.equal(run(f).status, 0);
  assert.deepEqual(Object.keys(JSON.parse(fs.readFileSync(f, 'utf8')).mcpServers), ['keyboard-run']);
});

test('removes redundant Keyboard Run copies from an old clone, keeps everything else', () => {
  const f = path.join(dir, 'dupe.json');
  const roblox = { command: 'cmd.exe', args: ['/c', 'x'] };
  fs.writeFileSync(f, JSON.stringify({ mcpServers: { 'keyboard-run-old': { command: 'node', args: ['D:\\Old\\Keyboard-Run\\tools\\kr-mcp\\src\\server.mjs'] }, Roblox_Studio: roblox } }));
  assert.equal(run(f).status, 0);
  const after = JSON.parse(fs.readFileSync(f, 'utf8')).mcpServers;
  assert.deepEqual(Object.keys(after).sort(), ['Roblox_Studio', 'keyboard-run']);
  assert.deepEqual(after.Roblox_Studio, roblox);
});

test('--add-filesystem adds access to this clone only when nothing covers it', () => {
  const repo = path.resolve(path.dirname(installer), '..', '..', '..');
  const f1 = path.join(dir, 'nofs.json'); fs.writeFileSync(f1, JSON.stringify({ mcpServers: {} }));
  assert.equal(spawnSync(process.execPath, [installer, '--config', f1, '--add-filesystem'], { encoding: 'utf8' }).status, 0);
  assert.deepEqual(JSON.parse(fs.readFileSync(f1, 'utf8')).mcpServers.filesystem.args.at(-1), repo);
  const f2 = path.join(dir, 'hasfs.json'); const mine = { command: 'npx', args: ['-y', '@modelcontextprotocol/server-filesystem', path.dirname(repo)] };
  fs.writeFileSync(f2, JSON.stringify({ mcpServers: { files: mine } }));
  spawnSync(process.execPath, [installer, '--config', f2, '--add-filesystem'], { encoding: 'utf8' });
  const after = JSON.parse(fs.readFileSync(f2, 'utf8')).mcpServers;
  assert.deepEqual(after.files, mine); assert.equal(after.filesystem, undefined, 'existing parent-folder access reused');
});

test.after(() => fs.rmSync(dir, { recursive: true, force: true }));
