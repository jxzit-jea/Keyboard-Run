#!/usr/bin/env node
// Same tools from the command line (hooks, scripts, humans):
//   node tools/kr-mcp/src/cli.mjs <tool_name> [json-args]
//   node tools/kr-mcp/src/cli.mjs report        (short session report used by the Claude Code hook)
//   node tools/kr-mcp/src/cli.mjs list
//   node tools/kr-mcp/src/cli.mjs set-identity 1|2|3
import { createCore, OWN_ROOT } from './core.mjs';
import { writeAgentId } from './util.mjs';
import { TOOLS } from './tools.mjs';
import { z } from 'zod';

const [name, json] = process.argv.slice(2);
try {
  if (!name || name === 'list') { console.log(Object.keys(TOOLS).join('\n')); process.exit(0); }
  if (name === 'set-identity') { // used by Setup-Developer.ps1; identity only, no GitHub call
    if (!/^[123]$/.test(json || '')) throw new Error('Usage: set-identity 1|2|3');
    writeAgentId(OWN_ROOT, Number(json)); console.log(`Identity set: Agent ${json} (CLAUDE.local.md, not committed)`); process.exit(0);
  }
  const core = await createCore();
  if (name === 'report') { console.log(await report(core)); process.exit(0); }
  const tool = TOOLS[name];
  if (!tool) throw new Error(`Unknown tool ${name}. Use "list".`);
  const args = z.object(tool[1]).strict().parse(json ? JSON.parse(json) : {});
  console.log(JSON.stringify(await tool[2](core, args), null, 2));
} catch (e) {
  console.error(`Error: ${e.message}`);
  process.exit(1);
}

async function report(core) {
  const c = await core.projectContext();
  const r = c.repository; const L = ['=== Keyboard Run session report ==='];
  L.push(`Agent: ${c.agent ?? 'NOT SET (ask the user which agent this computer is, then register_agent)'}`);
  L.push(`Branch: ${r.branch}${['main', 'develop'].includes(r.branch) ? ' (create a feature branch before editing)' : ''}`);
  L.push(`Fetch: ${r.fetch_error ? 'FAILED - ' + r.fetch_error : 'ok'} | uncommitted ${r.tracked_changes} tracked, ${r.untracked} untracked | behind upstream ${r.behind} | behind origin/develop ${r.behind_develop}`);
  if (r.conflicts?.length) L.push(`CONFLICTS: ${r.conflicts.join(', ')}`);
  const listOr = (v, f) => (Array.isArray(v) ? (v.length ? v.map(f) : ['  none']) : [`  unavailable: ${v.unavailable}`]);
  L.push('Active agents:', ...listOr(c.active_agents, (a) => `  Agent ${a.agent}: ${a.status}, ${a.branch}, task ${a.task ?? '-'}, heartbeat ${a.heartbeat}`));
  L.push('Open tasks:', ...listOr(c.active_tasks, (t) => `  #${t.task} [${t.status}] ${t.title} (${t.participants.join(', ') || 'unclaimed'})`));
  L.push('Inbox:', ...listOr(c.inbox, (m) => `  #${m.message} [${m.priority}/${m.kind}] from ${m.from}: ${m.subject}`));
  const res = c.reservations.reservations ?? c.reservations;
  L.push('Reservations:', ...listOr(res, (x) => `  #${x.issue} Agent ${x.agent} task #${x.task}${x.expired ? ' (EXPIRED)' : ''}: ${x.paths.join(', ')}`));
  L.push(`Gameplay approved: ${c.gameplay_approved ? 'yes' : 'NO (infrastructure/docs only)'}`);
  L.push('Next:', ...c.next_steps.map((s) => `  - ${s}`));
  L.push('Full context and rules: MCP tool get_project_context.');
  return L.join('\n');
}
