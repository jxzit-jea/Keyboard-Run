#!/usr/bin/env node
// Adds the keyboard-run server to Claude Desktop's config WITHOUT touching any other setting or server.
//   node tools/kr-mcp/src/install.mjs              update every Claude Desktop config found (normal + Microsoft Store install)
//   node tools/kr-mcp/src/install.mjs --config X   update only file X (used by tests)
//   node tools/kr-mcp/src/install.mjs --dry-run    show what would change
// Each file is backed up first, the result is re-read and validated, and other servers are compared before/after.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

const SERVER = fileURLToPath(new URL('./server.mjs', import.meta.url));
const argv = process.argv.slice(2);
const dry = argv.includes('--dry-run');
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

const entry = { command: process.execPath, args: [SERVER] };
let failed = false;
for (const file of configPaths()) {
  try {
    const before = fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '{}';
    let cfg;
    try { cfg = JSON.parse(before.replace(/^﻿/, '') || '{}'); } catch (e) { throw new Error(`existing file is not valid JSON (${e.message}); not modified. Fix or remove it, then rerun.`); }
    if (typeof cfg !== 'object' || Array.isArray(cfg) || cfg === null) throw new Error('existing config is not a JSON object; not modified.');
    const others = Object.fromEntries(Object.entries(cfg.mcpServers || {}).filter(([k]) => k !== 'keyboard-run'));
    const next = { ...cfg, mcpServers: { ...(cfg.mcpServers || {}), 'keyboard-run': entry } };
    const same = isDeepStrictEqual(cfg.mcpServers?.['keyboard-run'], entry);
    console.log(`Config: ${file}`);
    console.log(`  existing servers kept: ${Object.keys(others).join(', ') || '(none)'}`);
    if (same) { console.log('  keyboard-run already configured; unchanged.'); continue; }
    if (dry) { console.log(`  would set keyboard-run -> ${entry.command} ${entry.args[0]}`); continue; }
    if (fs.existsSync(file)) {
      const stampStr = new Date().toISOString().replace(/[-:]/g, '').replace(/\..*/, '').replace('T', '-');
      fs.copyFileSync(file, `${file}.bak-${stampStr}`);
      console.log(`  backup: ${file}.bak-${stampStr}`);
    } else fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, JSON.stringify(next, null, 2) + '\n', 'utf8');
    const check = JSON.parse(fs.readFileSync(file, 'utf8'));
    const keptOthers = Object.fromEntries(Object.entries(check.mcpServers).filter(([k]) => k !== 'keyboard-run'));
    const keptTop = Object.fromEntries(Object.entries(check).filter(([k]) => k !== 'mcpServers'));
    if (!isDeepStrictEqual(keptOthers, others) || !isDeepStrictEqual(keptTop, Object.fromEntries(Object.entries(cfg).filter(([k]) => k !== 'mcpServers')))) throw new Error('verification failed: other settings changed. Restore the backup.');
    console.log('  keyboard-run added; JSON valid; all other servers and settings unchanged.');
  } catch (e) { failed = true; console.error(`  ERROR ${file}: ${e.message}`); }
}
console.log(failed ? 'Install finished with errors.' : 'Done. Fully quit Claude Desktop (tray icon > Quit) and start it again to load the server.');
process.exitCode = failed ? 1 : 0;
