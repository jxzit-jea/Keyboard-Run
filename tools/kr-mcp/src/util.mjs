// Shared helpers: process execution without a shell, repository path validation, identity.
import { execFile } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

export class KrError extends Error {}

const ENV = { ...process.env, GIT_TERMINAL_PROMPT: '0', GCM_INTERACTIVE: 'never', GH_PROMPT_DISABLED: '1', NO_COLOR: '1' };

// Runs a program directly (never through a shell), so arguments cannot inject commands.
export function run(file, args, { cwd, input, timeout = 60000 } = {}) {
  return new Promise((resolve) => {
    const child = execFile(file, args, { cwd, env: ENV, windowsHide: true, timeout, maxBuffer: 32 * 1024 * 1024, encoding: 'utf8' },
      (err, stdout, stderr) => resolve({ code: err ? (typeof err.code === 'number' ? err.code : 1) : 0, stdout: stdout ?? '', stderr: (stderr || (err && !stdout ? err.message : '')) ?? '' }));
    if (input !== undefined) { child.stdin.end(input); }
  });
}

export function findExe(name, extra = []) {
  const exts = process.platform === 'win32' ? ['.exe', '.cmd', ''] : [''];
  for (const dir of (process.env.PATH || '').split(path.delimiter)) {
    for (const ext of exts) {
      const p = path.join(dir, name + ext);
      if (dir && fs.existsSync(p)) return p;
    }
  }
  return extra.find((p) => fs.existsSync(p)) || null;
}

export const SECRET_RE = /(^|\/)(CLAUDE\.local\.md|\.env(\.[^/]*)?|[^/]*\.(pem|key|pfx|p12|secret|cookie)|credentials[^/]*\.json|settings\.local\.json)$|(^|\/)\.obsidian\//i;

export function makePaths(root) {
  const realRoot = fs.realpathSync(root);
  const inside = (base, p) => { const r = path.relative(base, p); return r === '' || (!r.startsWith('..') && !path.isAbsolute(r)); };
  // Resolve a user-supplied path; reject anything outside the repository or inside .git.
  function repoPath(p) {
    if (typeof p !== 'string' || !p.trim() || p.includes('\0')) throw new KrError('Invalid path.');
    const abs = path.resolve(root, p.trim());
    if (!inside(root, abs)) throw new KrError(`Rejected: path is outside the Keyboard Run repository: ${p}`);
    const rel = path.relative(root, abs).split(path.sep).join('/') || '.';
    if (/^\.git(\/|$)/i.test(rel)) throw new KrError(`Rejected: .git internals are not accessible: ${p}`);
    if (fs.existsSync(abs) && !inside(realRoot, fs.realpathSync(abs))) throw new KrError(`Rejected: path links outside the repository: ${p}`);
    return { abs, rel };
  }
  return { repoPath };
}

export function readAgentId(root) {
  const f = path.join(root, 'CLAUDE.local.md');
  if (fs.existsSync(f)) {
    const m = fs.readFileSync(f, 'utf8').match(/^agent:\s*([123])\s*$/m);
    if (m) return Number(m[1]);
  }
  return /^[123]$/.test(process.env.KR_AGENT || '') ? Number(process.env.KR_AGENT) : null;
}

export function writeAgentId(root, agent) {
  const text = `agent: ${agent}\n\n# Local agent identity (git-ignored, this computer only)\nYou are **Agent ${agent}** of Keyboard Run, a general-purpose development agent.\nThe number is for logs, accountability and messages only; it does not limit what you may work on.\nEveryone works on the single branch \`main\`. GitHub label: \`agent-${agent}\`. Logs: \`docs/Logs/Agent ${agent}/\`.\n`;
  fs.writeFileSync(path.join(root, 'CLAUDE.local.md'), text, 'utf8');
}

export const slug = (t) => (String(t).toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 40).replace(/-+$/, '') || 'note');
export const stamp = (d = new Date()) => {
  const p = (n) => String(n).padStart(2, '0');
  const off = -d.getTimezoneOffset(); const sign = off >= 0 ? '+' : '-';
  return { date: `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`, hm: `${p(d.getHours())}${p(d.getMinutes())}`,
    iso: `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}T${p(d.getHours())}:${p(d.getMinutes())}:${p(d.getSeconds())}${sign}${p(Math.floor(Math.abs(off) / 60))}:${p(Math.abs(off) % 60)}` };
};
export const clip = (s, n = 60000) => (s.length > n ? s.slice(0, n) + `\n... [truncated ${s.length - n} chars]` : s);
