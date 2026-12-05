// Wires the modules together for one repository root.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { KrError, makePaths, readAgentId, writeAgentId, run, findExe } from './util.mjs';
import { makeGit } from './git.mjs';
import { makeDocs } from './docs.mjs';
import { makeCoord } from './coord.mjs';

// The server only ever works on the clone it lives in: tools/kr-mcp/src -> repository root.
export const OWN_ROOT = path.resolve(fileURLToPath(new URL('../../../', import.meta.url)));

export async function createCore(root = OWN_ROOT) {
  const gitExe = findExe('git', ['C:\\Program Files\\Git\\cmd\\git.exe']) || 'git';
  const top = await run(gitExe, ['rev-parse', '--show-toplevel'], { cwd: root });
  if (top.code !== 0 || path.resolve(top.stdout.trim()).toLowerCase() !== path.resolve(root).toLowerCase()) throw new KrError(`Not a git repository root: ${root}`);
  const ctx = { root, lastFetch: 0, ...makePaths(root) };
  ctx.agent = (required) => {
    const a = readAgentId(root);
    if (!a && required) throw new KrError('Agent identity not set. Call register_agent with agent 1, 2 or 3 (or run tools\\Setup-Developer.ps1).');
    return a;
  };
  ctx.setAgent = (a) => { if (![1, 2, 3].includes(a)) throw new KrError('agent must be 1, 2 or 3'); writeAgentId(root, a); };
  ctx.git = makeGit(ctx);
  ctx.docs = makeDocs(ctx);
  ctx.coord = makeCoord(ctx);
  ctx.reservationWarnings = (files) => ctx.coord.reservationWarnings(files);

  // Everything an agent needs at session start, in one call.
  ctx.projectContext = async () => {
    const agent = ctx.agent(false);
    let repo; try { repo = await ctx.git.fetch(); } catch (e) { repo = { fetch_error: e.message, ...(await ctx.git.status()) }; }
    const safe = async (f) => { try { return await f(); } catch (e) { return { unavailable: e.message }; } };
    const [tasks, messages, reservations, agents] = await Promise.all([
      safe(() => ctx.coord.activeTasks()), agent ? safe(() => ctx.coord.getMessages()) : [], safe(() => ctx.coord.checkReservations()), safe(() => ctx.coord.activeAgents()),
    ]);
    const state = ctx.docs.projectState().content;
    const approved = /Environment approved by project owner:\s*\**yes/i.test(state);
    const next = [];
    if (!agent) next.push('Identity missing: ask the user which agent this computer is, then call register_agent.');
    if (!repo.on_main) next.push(`This clone is on '${repo.branch}', not main. Call switch_to_main (clean tree only) before any work.`);
    if (repo.tracked_changes) next.push('Uncommitted changes exist; they may be the human\'s. Do not commit, discard or pull over them without asking.');
    if (repo.behind && !repo.tracked_changes) next.push(`origin/main has ${repo.behind} new commit(s) and your tree is clean: call pull_latest_changes.`);
    if (repo.behind && repo.tracked_changes) next.push(`origin/main has ${repo.behind} new commit(s) but your tree is dirty: do not pull; tell the user.`);
    if (repo.ahead) next.push(`${repo.ahead} local commit(s) not pushed yet: finish review, pull_latest_changes, then push_to_main.`);
    if (Array.isArray(messages) && messages.length) next.push(`Handle ${messages.length} open message(s) before new work.`);
    if (!approved) next.push('Gameplay development is blocked until the owner approves the environment (docs/Project State.md).');
    next.push('Then: read the docs for your task, register_agent, pick or create a task (claim_task or join_task), check_file_reservations, reserve_files, and work on main.');
    return {
      agent: agent ? `Agent ${agent}` : null,
      gameplay_approved: approved,
      instructions: fs.readFileSync(path.join(root, 'CLAUDE.md'), 'utf8'),
      repository: repo, active_agents: agents, active_tasks: tasks, inbox: messages, reservations,
      recent_logs: ctx.docs.recentLogs({ limit: 6 }),
      project_state: state,
      next_steps: next,
    };
  };
  return ctx;
}
