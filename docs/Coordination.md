# Coordination

How three equal, general-purpose agents work on one game, on one branch (`main`), without overwriting each other. Shared note. Changes to the rules go through [[Decisions]] (D-014: single branch).

## Where things live

| What | Where | Why |
| --- | --- | --- |
| Code, assets, this vault, MCP server, scripts, rules | Branch `main` (the only branch) | One pull gives everyone everything |
| Active tasks, participants, status | GitHub issues labelled `task` + `status:*` + `agent-N` | Central and live; local Markdown copies go stale |
| File / system reservations | GitHub issues labelled `reservation` (open = active) | Every agent sees them without a git pull |
| Agent messages | GitHub issues labelled `message` + recipients' `agent-N` | Available on the recipient's next tool call |
| Active agent sessions | One issue per agent labelled `agent-session` | Heartbeat, current task |
| Lasting knowledge | This vault (`docs/`), tracked in git on main | History, design, architecture, decisions |
| Development logs | `docs/Logs/Agent N/YYYY-MM-DD HHMM - <task>.md`, one file each | Unique timestamped names: no merge conflicts |
| Important message threads | `docs/Messages/Agent N/YYYY-MM-DD HHMM - #<issue> - <subject>.md` via `archive_agent_message` | Permanent record |
| Old branches | Tags `archive/*` (made 2026-12-05) | Recoverable history |

GitHub links: [tasks](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Atask) · [reservations](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Areservation) · [messages](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Amessage) · [sessions](https://github.com/jxzit-jea/Keyboard-Run/issues?q=label%3Aagent-session)

## Honest limits
- **Not real-time.** Agents do not talk to each other directly. A message waits in GitHub until the recipient's user starts a session and the agent calls a tool. Nothing runs in the background inside Claude Desktop.
- **Reservations are advisory.** They are not atomic locks. GitHub listings lag 2-10 seconds behind writes (measured 2026-12-05), so two agents reserving the same path within that window can both succeed. `reserve_files` waits about 12 seconds and re-checks, and both agents get a `race_warning`. Git itself is the final safety net: a push behind origin/main and predicted conflicts are refused, never auto-resolved.
- A stale session (no heartbeat for 2 hours) or an expired reservation (no heartbeat within its TTL, default 4 hours) is shown as such and ignored by conflict checks.

## Enforced vs voluntary rules
GitHub Free cannot block pushes on this private repository ([[Decisions]] D-013).
- **Enforced by GitHub:** only invited collaborators can push. The `push-guard` workflow reports every forced push to `main` and every push to any other branch with a `blocker` issue. It detects; it cannot prevent.
- **Enforced by git itself:** a normal push that is behind `origin/main` is rejected, so nobody can overwrite another push without forcing.
- **Voluntary (works only if everyone uses it):** the pre-push hook installed by `Setup-KeyboardRun.cmd` (main only, no force, no deleting main or tags), the keyboard-run tools' refusals, Claude Code deny rules.

## Session workflow
**Start:** `get_project_context` (identity, fetch, status) -> `switch_to_main` if not on main -> `pull_latest_changes` if behind and clean -> read the shared docs for the task -> handle inbox -> `register_agent` -> pick a task.

**Task:** `get_active_tasks` -> `create_task` / `claim_task` / `join_task` -> `check_file_reservations` -> `reserve_files` -> work (Filesystem MCP or Claude Code) on main.

**During:** every tool call fetches at most every 10 minutes and adds a `sync_note` when main advanced on GitHub. At meaningful checkpoints, tell affected agents about important changes. Re-run `register_agent` about hourly to keep reservations alive. Message agents about dependencies and blockers (`send_agent_message`, `update_task` status blocked).

**Before pushing:** test -> `check_merge_conflicts` -> update docs -> `write_development_log` -> `commit_selected_changes` (only your files) -> `pull_latest_changes` if main advanced -> re-test if that brought code -> `push_to_main` -> `complete_task` or `update_task` -> `release_files` -> notify agents.

**If someone pushes first:** `push_to_main` refuses ("someone pushed first"). Run `pull_latest_changes`: with no conflicts it merges (merge commit, never a rebase); re-test; push again. With predicted conflicts it changes nothing and lists the files: message the other author and resolve together with the user.

**End:** checkpoint as above, then `register_agent` status offline.

## Collaborating on one feature
1. One agent claims the task; others `join_task`.
2. Split by files: each agent reserves the files it will change (`reserve_files`). Different files of the same feature are fine at the same time.
3. Same file needed by two agents: agree in messages who edits which part, then the second reserves with `acknowledge_overlap: true` and a `reason`. Commit small, push often, pull before continuing.
4. Shared interfaces (remotes, module APIs, data formats): propose in [[API Contracts]], message every user of it, build only after agreement.

## Any agent may
Develop any system · create a task · claim · join · request help (message kind `request`) · review (kind `review`, task status `review`) · test another agent's work (kind `test`, report with `create_task` type `bug`) · fix bugs · improve systems (`create_task` type `improvement`) · update docs · push reviewed changes to main · release a task · complete or close a task.

## Tool reference (keyboard-run MCP server)

| Group | Tools |
| --- | --- |
| Repository (main only) | `get_repository_status`, `get_current_branch`, `get_recent_commits`, `fetch_remote_changes`, `pull_latest_changes`, `switch_to_main`, `commit_selected_changes`, `push_to_main`, `get_changed_files`, `inspect_file_diff`, `check_merge_conflicts` |
| Knowledge | `get_project_context`, `get_project_state`, `read_project_documentation`, `update_project_documentation`, `write_development_log`, `get_recent_development_logs` |
| Coordination | `register_agent`, `get_active_agents`, `create_task`, `get_active_tasks`, `claim_task`, `join_task`, `release_task`, `complete_task`, `update_task` (status `done` closes), `reserve_files`, `release_files`, `check_file_reservations`, `send_agent_message`, `get_agent_messages`, `respond_to_message`, `archive_agent_message` |

Safety built in: works only inside this clone (paths outside it and `.git/` are rejected), no shell commands, commits and pushes only on main, never forced, previews before commit/push/merge/overwrite, refuses secret and conflicted files, never pulls into a dirty tree, aborts instead of resolving conflicts, commits any number of files (paths go through stdin). Credentials come from the user's own `gh auth login`; none are stored in the code.

Source: `tools/kr-mcp/`. Same tools on the command line: `node tools/kr-mcp/src/cli.mjs <tool> '<json>'`.

Related: [[Dashboard]], [[File Ownership]], [[Active Tasks]], [[Troubleshooting]].
