#!/usr/bin/env node
// Adds the keyboard-run server to Claude Desktop's config WITHOUT touching any unrelated setting or server.
//   node tools/kr-mcp/src/install.mjs                   update every Claude Desktop config found (normal + Microsoft Store install)
//   node tools/kr-mcp/src/install.mjs --config X        update only file X (used by tests)
//   node tools/kr-mcp/src/install.mjs --dry-run         show what would change
//   node tools/kr-mcp/src/install.mjs --add-filesystem  also add a "filesystem" server for this clone IF no existing server already gives access to it
// Redundant copies of this same server (an older clone's kr-mcp under another name) are removed so only one "keyboard-run" remains.
// Each file is backed up first, the result is re-read and validated, and other servers are compared before/after.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

const SERVER = fileURLToPath(new URL('./server.mjs', import.meta.url));
const REPO = path.resolve(path.dirname(SERVER), '..', '..', '..');
const argv = process.argv.slice(2);
const dry = argv.includes('--dry-run');
const addFs = argv.includes('--add-filesystem');
const explicit = argv.flatMap((a, i) => (a === '--config' ? [argv[i + 1]] : []));

function configPaths() {
  if (explicit.length) return explicit;
  const found = [];
  const appdata = process.env.APPDATA && path.join(process.env.APPDATA, 'Claude', 'claude_desktop_config.json');
  if (appdata) found.push(appdata);
  const pk = process.env.LOCALAPPDATA && path.join(process.env.LOCALAPPDATA, 'Packages');
  if (pk && fs.existsSync(pk)) for (const d of fs.readdirSync(pk)) if (/^Claude_/i.test(d)) found.push(path.join(pk, d, 'LocalCache', 'Roaming', 'Claude', 'claude_desktop_config.json'));
  // Update files that exist; create one only if Claude Desktop has never written its config.
  const existing = found.filter((f) => fs.existsSync(f));
  if (existing.length) return existing;
  return [found.slice(1).find((f) => fs.existsSync(path.dirname(path.dirname(f)))) || appdata];
}

const norm = (p) => String(p).replace(/\\/g, '/').replace(/\/+$/, '').toLowerCase();
const isKrServer = (s) => (s?.args || []).some((a) => /(^|\/)tools\/kr-mcp\/src\/server\.mjs$/.test(norm(a)));
// A server "covers" the repository when one of its arguments is the repository folder or a parent of it (Filesystem MCP style).
const coversRepo = (s) => (s?.args || []).some((a) => { const n = norm(a); const r = norm(REPO); return n.length > 2 && (r === n || r.startsWith(n + '/')); });

const entry = { command: process.execPath, args: [SERVER] };
let failed = false;
for (const file of configPaths()) {
  try {
    const before = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '{}';
    let cfg;
    try { cfg = JSON.parse(before.replace(/^﻿/, '') || '{}'); } catch (e) { throw new Error(`existing file is not valid JSON (${e.message}); not modified. Fix or remove it, then rerun.`); }
    if (typeof cfg !== 'object' || Array.isArray(cfg) || cfg === null) throw new Error('existing config is not a JSON object; not modified.');
    const servers = cfg.mcpServers || {};
    const redundant = Object.keys(servers).filter((k) => k !== 'keyboard-run' && isKrServer(servers[k]));
    const others = Object.fromEntries(Object.entries(servers).filter(([k]) => k !== 'keyboard-run' && !redundant.includes(k)));
    const fsCovering = Object.keys(others).filter((k) => coversRepo(others[k]));
    const wantFs = addFs && !fsCovering.length && !others.filesystem;
    const nextServers = { ...others, 'keyboard-run': entry, ...(wantFs ? { filesystem: { command: 'npx', args: ['-y', '@modelcontextprotocol/server-filesystem', REPO] } } : {}) };
    const next = { ...cfg, mcpServers: nextServers };
    console.log(`Config: ${file}`);
    console.log(`  existing servers kept: ${Object.keys(others).join(', ') || '(none)'}`);
    if (redundant.length) console.log(`  redundant Keyboard Run copies to remove: ${redundant.join(', ')}`);
    console.log(`  file access to this clone: ${fsCovering.length ? fsCovering.join(', ') : wantFs ? 'adding "filesystem" for ' + REPO : others.filesystem ? 'WARNING: "filesystem" exists but does not include ' + REPO + ' (edit its folder list in Claude Desktop settings)' : 'none (Claude Desktop agents need it; rerun with --add-filesystem)'}`);
    if (isDeepStrictEqual(cfg.mcpServers, nextServers)) { console.log('  keyboard-run already configured; unchanged.'); continue; }
    if (dry) { console.log(`  would set keyboard-run -> ${entry.command} ${entry.args[0]}`); continue; }
    if (fs.existsSync(file)) {
      const stampStr = new Date().toISOString().replace(/[-:]/g, '').replace(/\..*/, '').replace('T', '-');
      fs.copyFileSync(file, `${file}.bak-${stampStr}`);
      console.log(`  backup: ${file}.bak-${stampStr}`);
    } else fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, JSON.stringify(next, null, 2) + '\n', 'utf8');
    const check = JSON.parse(fs.readFileSync(file, 'utf8'));
    const keptOthers = Object.fromEntries(Object.entries(check.mcpServers).filter(([k]) => k !== 'keyboard-run' && !(wantFs && k === 'filesystem')));
    const keptTop = Object.fromEntries(Object.entries(check).filter(([k]) => k !== 'mcpServers'));
    if (!isDeepStrictEqual(keptOthers, others) || !isDeepStrictEqual(keptTop, Object.fromEntries(Object.entries(cfg).filter(([k]) => k !== 'mcpServers')))) throw new Error('verification failed: other settings changed. Restore the backup.');
    console.log('  keyboard-run set; JSON valid; all other servers and settings unchanged.');
  } catch (e) { failed = true; console.error(`  ERROR ${file}: ${e.message}`); }
}
console.log(failed ? 'Install finished with errors.' : 'Done. Fully quit Claude Desktop (tray icon > Quit) and start it again to load the server.');
process.exitCode = failed ? 1 : 0;
