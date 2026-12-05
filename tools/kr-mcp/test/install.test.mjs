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

test.after(() => fs.rmSync(dir, { recursive: true, force: true }));
