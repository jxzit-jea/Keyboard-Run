// Tool registry shared by the MCP server and the CLI. Each tool: description, zod input shape, handler.
import { z } from 'zod';

const task = z.number().int().positive().describe('GitHub issue number of the task');
const confirm = z.boolean().optional().describe('Set true after reviewing the preview to actually perform the action');
const paths = z.array(z.string()).min(1).describe('Repository-relative files or folders, or system:<name> for a non-file system (e.g. system:integration-place)');
const agentNum = z.number().int().min(1).max(3);

export const TOOLS = {
  // ----- repository -----
  get_repository_status: ['Branch, upstream ahead/behind, commits behind origin/develop, changed files, conflicts. Read-only.', {}, (c) => c.git.status()],
  get_current_branch: ['Current branch name.', {}, async (c) => ({ branch: await c.git.branch() })],
  get_recent_commits: ['Recent commits on a ref (default HEAD).', { limit: z.number().int().min(1).max(100).optional(), ref: z.string().optional() }, (c, a) => c.git.recentCommits(a)],
  fetch_remote_changes: ['git fetch origin (never changes your files), then report status.', {}, (c) => c.git.fetch()],
  pull_latest_changes: ['Safely bring in remote changes. source "upstream" = fast-forward only; source "develop" = merge origin/develop into your feature branch (needs confirm). Refuses a dirty tree, divergence or predicted conflicts; never resolves conflicts.',
    { source: z.enum(['upstream', 'develop']).optional(), confirm }, (c, a) => c.git.pull(a)],
  create_feature_branch: ['Create aN/<task>-<name> from origin/develop and switch to it.', { task, name: z.string().min(1), carry_changes: z.boolean().optional() }, (c, a) => c.git.createBranch(a)],
  commit_selected_changes: ['Commit ONLY the listed paths on a feature branch. First call returns a preview; call again with confirm: true. Refuses main/develop and secret files; warns about other agents\' reservations.',
    { paths, message: z.string().min(1), confirm }, (c, a) => c.git.commit(a)],
  push_current_branch: ['Push the current feature branch (never force, never main/develop). Preview first, then confirm: true.', { confirm }, (c, a) => c.git.push(a)],
  get_changed_files: ['Uncommitted changes (porcelain).', {}, async (c) => ({ files: (await c.git.status()).files })],
  inspect_file_diff: ['Diff of one file (or content of a new untracked file).', { path: z.string(), staged: z.boolean().optional() }, (c, a) => c.git.diff(a)],
  check_merge_conflicts: ['Current conflicts plus predicted conflicts if target (default origin/develop) were merged now. Read-only.', { target: z.string().optional() }, (c, a) => c.git.checkMergeConflicts(a)],
  create_pull_request: ['Open a pull request from the current feature branch into develop. Preview first, then confirm: true.', { title: z.string().min(1), body: z.string().optional(), task: task.optional(), closes: z.boolean().optional(), confirm }, (c, a) => c.coord.createPullRequest(a)],
  // ----- project intelligence -----
  get_project_context: ['START HERE every session: identity, shared rules (CLAUDE.md), sync status (fetches), active agents, tasks, inbox, reservations, recent logs, project state, next steps.', {}, (c) => c.projectContext()],
  get_project_state: ['docs/Project State.md (status, milestones, blockers).', {}, (c) => c.docs.projectState()],
  read_project_documentation: ['Read a vault document by name (e.g. "Architecture", "Agents/Agent 2", "CLAUDE.md"). Without name: list documents.', { name: z.string().optional() }, (c, a) => c.docs.read(a)],
  update_project_documentation: ['Edit a Markdown file in docs/. modes: create, append, replace_section (section = heading text), replace_text (find must be unique), overwrite (needs confirm). Cannot write other agents\' logs.',
    { path: z.string(), mode: z.enum(['create', 'append', 'replace_section', 'replace_text', 'overwrite']), content: z.string(), section: z.string().optional(), find: z.string().optional(), confirm }, (c, a) => c.docs.update(a)],
  write_development_log: ['Create your timestamped log in docs/Logs/Agent N/ (branch and changed files filled in automatically).',
    { task: z.string(), changes: z.string(), tests: z.string(), results: z.string(), dependencies: z.string().optional(), blockers: z.string().optional(), next: z.string(), files: z.array(z.string()).optional() }, (c, a) => c.docs.writeLog(a)],
  get_recent_development_logs: ['Most recent logs of all agents (or one).', { agent: agentNum.optional(), limit: z.number().int().min(1).max(30).optional(), include_content: z.boolean().optional() }, async (c, a) => ({ logs: c.docs.recentLogs(a) })],
  // ----- coordination -----
  register_agent: ['Record your session (status, branch, task) on GitHub and refresh heartbeats of your reservations. Sets identity on first use.',
    { agent: agentNum.optional(), status: z.enum(['active', 'idle', 'offline']).optional(), task: task.optional(), note: z.string().optional() }, (c, a) => c.coord.registerAgent(a)],
  get_active_agents: ['Agent sessions with last heartbeat (stale after 120 min).', { stale_minutes: z.number().int().optional() }, async (c, a) => ({ agents: await c.coord.activeAgents(a) })],
  create_task: ['Create a task, bug or improvement issue anyone can claim.', { title: z.string().min(1), description: z.string(), acceptance_criteria: z.array(z.string()).optional(), files: z.array(z.string()).optional(), dependencies: z.array(z.string()).optional(), type: z.enum(['task', 'bug', 'improvement']).optional(), claim: z.boolean().optional() }, (c, a) => c.coord.createTask(a)],
  get_active_tasks: ['Open tasks with status, participants, files, dependencies, last activity.', {}, async (c) => ({ tasks: await c.coord.activeTasks() })],
  claim_task: ['Take an unclaimed task (status in-progress, you as participant).', { task, note: z.string().optional() }, (c, a) => c.coord.claimTask(a)],
  join_task: ['Join a task other agents already work on.', { task, note: z.string().optional() }, (c, a) => c.coord.joinTask(a)],
  release_task: ['Leave a task; releases your reservations for it.', { task, note: z.string().optional() }, (c, a) => c.coord.releaseTask(a)],
  complete_task: ['Mark ready for review with summary, PR, commits, tests; releases your reservations for it.', { task, summary: z.string(), pull_request: z.number().int().optional(), commits: z.array(z.string()).optional(), tests: z.string().optional() }, (c, a) => c.coord.completeTask(a)],
  update_task: ['Set task status (open, in-progress, review, blocked) and/or add a progress note.', { task, status: z.enum(['open', 'in-progress', 'review', 'blocked']).optional(), note: z.string().optional() }, (c, a) => c.coord.updateTask(a)],
  reserve_files: ['Advisory reservation of files/folders/systems for a task. Reports conflicts with other agents instead of reserving; overlap only after agreement (acknowledge_overlap + reason).',
    { task, paths, ttl_minutes: z.number().int().min(15).max(1440).optional(), note: z.string().optional(), acknowledge_overlap: z.boolean().optional(), reason: z.string().optional() }, (c, a) => c.coord.reserveFiles(a)],
  release_files: ['Release your reservations (all, one task, or specific paths).', { task: task.optional(), paths: z.array(z.string()).optional() }, (c, a) => c.coord.releaseFiles(a)],
  check_file_reservations: ['List reservations, or who holds reservations overlapping given paths.', { paths: z.array(z.string()).optional() }, (c, a) => c.coord.checkReservations(a)],
  send_agent_message: ['Message other agents through GitHub (question, request, architecture, dependency, bug, review, test, integration, completion, info).',
    { to: z.union([agentNum, z.array(agentNum), z.literal('all')]), kind: z.enum(['question', 'request', 'architecture', 'dependency', 'bug', 'review', 'test', 'integration', 'completion', 'info']), subject: z.string().min(1), requested_action: z.string().optional(), body: z.string().optional(), task: task.optional(), priority: z.enum(['low', 'normal', 'high', 'urgent']).optional() }, (c, a) => c.coord.sendMessage(a)],
  get_agent_messages: ['Your open messages (box inbox) or messages you sent (box sent).', { box: z.enum(['inbox', 'sent']).optional(), include_closed: z.boolean().optional(), include_bodies: z.boolean().optional() }, async (c, a) => ({ messages: await c.coord.getMessages(a) })],
  respond_to_message: ['Reply to a message and/or set status acknowledged, done or rejected (done/rejected close it).', { message: z.number().int(), text: z.string().optional(), status: z.enum(['acknowledged', 'done', 'rejected']).optional() }, (c, a) => c.coord.respondMessage(a)],
  archive_agent_message: ['Save a message thread into the Obsidian vault (docs/Messages/) for permanent reference.', { message: z.number().int() }, (c, a) => c.coord.archiveMessage(a)],
};
