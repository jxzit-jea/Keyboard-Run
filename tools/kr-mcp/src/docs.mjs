// Obsidian vault (docs/) access: read anything in docs/ plus a few root guides; write only docs/**/*.md.
import fs from 'node:fs';
import path from 'node:path';
import { KrError, slug, stamp, clip } from './util.mjs';

const ROOT_DOCS = ['CLAUDE.md', 'README.md', 'CONTRIBUTING.md', 'tools/kr-mcp/README.md'];

export function makeDocs(ctx) {
  const { root, repoPath } = ctx;
  const docsDir = path.join(root, 'docs');

  function resolveDoc(name) {
    const n = String(name).replace(/\\/g, '/').replace(/^\/+/, '');
    if (ROOT_DOCS.includes(n)) return repoPath(n);
    for (const c of [n, `docs/${n}`, `${n}.md`, `docs/${n}.md`]) {
      const r = repoPath(c);
      if ((r.rel.startsWith('docs/') || ROOT_DOCS.includes(r.rel)) && fs.existsSync(r.abs) && fs.statSync(r.abs).isFile()) return r;
    }
    throw new KrError(`Document not found: ${name}. Call read_project_documentation without a name to list documents.`);
  }

  function writable(p) {
    let n = String(p).replace(/\\/g, '/');
    if (!n.startsWith('docs/')) n = `docs/${n}`;
    if (!n.endsWith('.md')) n += '.md';
    const r = repoPath(n);
    if (!r.rel.startsWith('docs/') || !r.rel.endsWith('.md')) throw new KrError('Only Markdown files inside docs/ can be written.');
    if (/(^|\/)\.(obsidian|trash)\//.test(r.rel)) throw new KrError('Obsidian workspace files are local and not written.');
    const m = r.rel.match(/^docs\/Logs\/Agent (\d)\//);
    const me = ctx.agent(true);
    if (m && Number(m[1]) !== me) throw new KrError(`Refused: docs/Logs/Agent ${m[1]} belongs to Agent ${m[1]}. Write your own log with write_development_log.`);
    return r;
  }

  function list() {
    const out = [];
    (function walk(dir) {
      for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
        if (e.name.startsWith('.')) continue;
        const p = path.join(dir, e.name);
        if (e.isDirectory()) walk(p); else if (e.name.endsWith('.md')) out.push(path.relative(docsDir, p).split(path.sep).join('/'));
      }
    })(docsDir);
    const logs = out.filter((f) => f.startsWith('Logs/') && !f.endsWith('README.md')).length;
    return { documents: out.filter((f) => !(f.startsWith('Logs/') && !f.endsWith('README.md'))), development_logs: logs, root_guides: ROOT_DOCS };
  }

  function read({ name } = {}) {
    if (!name) return list();
    const r = resolveDoc(name);
    return { path: r.rel, content: clip(fs.readFileSync(r.abs, 'utf8'), 80000) };
  }

  function update({ path: p, mode, content = '', section, find, confirm = false }) {
    const r = writable(p);
    const exists = fs.existsSync(r.abs);
    let text = exists ? fs.readFileSync(r.abs, 'utf8').replace(/\r\n/g, '\n') : '';
    const body = String(content).replace(/\r\n/g, '\n');
    if (mode === 'create') { if (exists) throw new KrError(`${r.rel} exists; use append, replace_section or replace_text.`); text = body; }
    else if (!exists) throw new KrError(`${r.rel} does not exist; use mode "create".`);
    else if (mode === 'append') text = text.replace(/\n*$/, '\n\n') + body;
    else if (mode === 'replace_text') {
      if (!find) throw new KrError('replace_text needs find.');
      const n = text.split(find).length - 1;
      if (n !== 1) throw new KrError(`find must occur exactly once (found ${n}).`);
      text = text.replace(find, () => body);
    } else if (mode === 'replace_section') {
      if (!section) throw new KrError('replace_section needs section (heading text without #).');
      const lines = text.split('\n');
      const start = lines.findIndex((l) => /^#{1,6}\s/.test(l) && l.replace(/^#+\s*/, '').trim() === section.trim());
      if (start < 0) throw new KrError(`Section not found: ${section}`);
      const level = lines[start].match(/^#+/)[0].length;
      let end = start + 1;
      while (end < lines.length && !(lines[end].match(/^#+(?=\s)/)?.[0].length <= level)) end++;
      lines.splice(start + 1, end - start - 1, body.replace(/\n*$/, ''), '');
      text = lines.join('\n');
    } else if (mode === 'overwrite') {
      if (!confirm) return { needs_confirmation: true, message: `Overwriting replaces all of ${r.rel}. Call again with confirm: true.` };
      text = body;
    } else throw new KrError('mode must be create, append, replace_section, replace_text or overwrite.');
    fs.mkdirSync(path.dirname(r.abs), { recursive: true });
    fs.writeFileSync(r.abs, text.replace(/\n*$/, '\n'), 'utf8');
    return { written: r.rel, mode, note: 'Local change only. Commit it with commit_selected_changes.' };
  }

  async function writeLog(a) {
    const agent = ctx.agent(true);
    const now = new Date(); const t = stamp(now);
    const b = await ctx.git.branch();
    let files = a.files;
    if (!files?.length) {
      const d = await ctx.git.gitTry(['diff', '--name-only', 'origin/develop...HEAD']);
      files = [...new Set([...(d.code === 0 ? d.stdout.split('\n') : []), ...(await ctx.git.changes()).map((f) => f.path)])].filter((f) => f && !f.startsWith('docs/Logs/')).sort();
    }
    const dir = path.join(docsDir, 'Logs', `Agent ${agent}`);
    fs.mkdirSync(dir, { recursive: true });
    let name = `${t.date} ${t.hm} - ${slug(a.task)}.md`; let i = 2;
    while (fs.existsSync(path.join(dir, name))) name = `${t.date} ${t.hm} - ${slug(a.task)}-${i++}.md`;
    const sec = (h, v) => `## ${h}\n${(Array.isArray(v) ? v.map((x) => `- ${x}`).join('\n') : v) || 'none'}\n`;
    const text = `---\nagent: Agent ${agent}\ndate: ${t.iso}\ntask: ${a.task}\nbranch: ${b}\n---\n# ${a.task}\n\n- Agent: [[Agents/Agent ${agent}|Agent ${agent}]]\n- Date and time: ${t.iso}\n- Branch: \`${b}\`\n\n` +
      sec('Changes implemented', a.changes) + '\n' + sec('Files modified', files.map((f) => `\`${f}\``)) + '\n' + sec('Tests performed', a.tests) + '\n' +
      sec('Test results', a.results) + '\n' + sec('Dependencies', a.dependencies) + '\n' + sec('Blockers', a.blockers) + '\n' + sec('Next actions', a.next);
    fs.writeFileSync(path.join(dir, name), text, 'utf8');
    return { log: `docs/Logs/Agent ${agent}/${name}`, files_listed: files.length, note: 'Commit it with commit_selected_changes.' };
  }

  function recentLogs({ agent, limit = 5, include_content = false } = {}) {
    const all = [];
    for (const n of [1, 2, 3]) {
      if (agent && agent !== n) continue;
      const dir = path.join(docsDir, 'Logs', `Agent ${n}`);
      if (!fs.existsSync(dir)) continue;
      for (const f of fs.readdirSync(dir)) if (/^\d{4}-\d\d-\d\d \d{4} - .*\.md$/.test(f)) all.push({ agent: n, file: `docs/Logs/Agent ${n}/${f}`, name: f });
    }
    all.sort((x, y) => y.name.localeCompare(x.name));
    return all.slice(0, Math.min(limit, 30)).map((l) => ({ agent: l.agent, file: l.file,
      ...(include_content ? { content: clip(fs.readFileSync(path.join(root, l.file), 'utf8'), 8000) } : {}) }));
  }

  function projectState() { return { path: 'docs/Project State.md', content: fs.readFileSync(path.join(docsDir, 'Project State.md'), 'utf8') }; }

  return { read, update, writeLog, recentLogs, projectState, writable };
}
