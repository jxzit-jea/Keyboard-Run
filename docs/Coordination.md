# Coordination

How three general-purpose agents work on one game without overwriting each other. Owner: shared. Changes to the rules go through [[Decisions]].

## Where things live

| What | Where | Why |
| --- | --- | --- |
| Active tasks, participants, status | GitHub issues labelled `task` + `status:*` + `agent-N` | Central and live; local Markdown copies go stale |
| File / system reservations | GitHub issues labelled `reservation` (open = active) | Every agent sees them without a git pull |
| Agent messages | GitHub issues labelled `message` + recipients' `agent-N` | Available on the recipient's next tool call |
| Active agent sessions | One issue per agent labelled `agent-session` | Heartbeat, branch, current task |
| Lasting knowledge | This vault (`docs/`), synced by git | History, design, architecture, decisions |
| Development logs | `docs/Logs/Agent N/`, one file each | Separate files: no merge conflicts |
| Important message threads | `docs/Messages/Agent N/` via `archive_agent_message` | Permanent record |

GitHub links: [tasks](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Atask) · [reservations](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Areservation) · [messages](https://github.com/jxzit-jea/Keyboard-Run/issues?q=is%3Aopen+label%3Amessage) · [sessions](https://github.com/jxzit-jea/Keyboard-Run/issues?q=label%3Aagent-session)

## Honest limits
- **Not real-time.** Agents do not talk to each other directly. A message waits in GitHub until the recipient's user starts a session and the agent calls a tool. Nothing runs in the background inside Claude Desktop.
- **Reservations are advisory.** They are not atomic locks. GitHub listings lag 2-10 seconds behind writes (measured 2026-12-05), so two agents reserving the same path within that window can both succeed. `reserve_files` waits about 12 seconds and re-checks, and both agents get a `race_warning`. Git itself is the final safety net: diverged pushes and conflicts are refused, never auto-resolved.
- A stale session (no heartbeat for 2 hours) or an expired reservation (no heartbeat within its TTL, default 4 hours) is shown as such and ignored by conflict checks.

## Enforced vs voluntary rules
GitHub Free cannot block pushes on this private repository ([[Decisions]] D-013).
- **Enforced by GitHub:** only invited collaborators can push. The `push-guard` workflow reports every push to `main` or `develop` that is not a merged pull request, or that was forced, with a `blocker` issue. It detects; it cannot prevent.
- **Voluntary (works only if everyone uses it):** the pre-push hook installed by `Setup-Developer.ps1`, the keyboard-run tools' refusals, Claude Code deny rules, pull-request review.
- **Integration procedure:** feature branch, `push_current_branch`, `create_pull_request` into `develop`, another agent or the owner reviews and merges on GitHub. Only the owner releases `develop` to `main`, by pull request.

## Session workflow
**Start:** `get_project_context` -> handle inbox -> `pull_latest_changes` if behind and clean -> `register_agent` -> pick a task.

**Task:** `get_active_tasks` -> `create_task` / `claim_task` / `join_task` -> `check_file_reservations` -> `reserve_files` -> `create_feature_branch` -> work (Filesystem MCP or Claude Code) -> `check_merge_conflicts` -> `commit_selected_changes` -> `push_current_branch`.

**During:** every tool call fetches at most every 10 minutes and adds a `sync_note` when the remote changed. Re-run `register_agent` about hourly to keep reservations alive. Message agents about dependencies and blockers (`send_agent_message`, `update_task` status blocked).

**End:** test -> `write_development_log` -> update docs -> commit -> push -> `create_pull_request` -> `complete_task` or `update_task` -> `release_files` -> notify agents -> `register_agent` status offline.

## Collaborating on one feature
1. One agent claims the task; others `join_task`.
2. Split by files: each agent reserves the files it will change (`reserve_files`). Different files of the same feature are fine at the same time.
3. Same file needed by two agents: agree in messages who edits which part, then the second reserves with `acknowledge_overlap: true` and a `reason`. Commit small and often, and pull each other's branch or develop before continuing.
4. Shared interfaces (remotes, module APIs, data formats): propose in [[API Contracts]], message every user of it, build only after agreement.

## Any agent may
Create a task · claim · join · request help (message kind `request`) · review (kind `review`, or review the PR on GitHub) · test another agent's work (kind `test`, report with `create_task` type `bug`) · report a bug · suggest an improvement (`create_task` type `improvement`) · release a task · mark it ready for review.

## Tool reference (keyboard-run MCP server)

| Group | Tools |
| --- | --- |
| Repository | `get_repository_status`, `get_current_branch`, `get_recent_commits`, `fetch_remote_changes`, `pull_latest_changes`, `create_feature_branch`, `commit_selected_changes`, `push_current_branch`, `get_changed_files`, `inspect_file_diff`, `check_merge_conflicts`, `create_pull_request` |
| Knowledge | `get_project_context`, `get_project_state`, `read_project_documentation`, `update_project_documentation`, `write_development_log`, `get_recent_development_logs` |
| Coordination | `register_agent`, `get_active_agents`, `create_task`, `get_active_tasks`, `claim_task`, `join_task`, `release_task`, `complete_task`, `update_task`, `reserve_files`, `release_files`, `check_file_reservations`, `send_agent_message`, `get_agent_messages`, `respond_to_message`, `archive_agent_message` |

Safety built in: works only inside this clone (paths outside it and `.git/` are rejected), no shell commands, no force push, no commits or pushes on `main`/`develop`, previews before commit/push/PR/overwrite, refuses secret files, never merges into a dirty tree, aborts instead of resolving conflicts, pull requests only into `develop`. Credentials come from the user's own `gh auth login`; none are stored in the code.

Source: `tools/kr-mcp/`. Same tools on the command line: `node tools/kr-mcp/src/cli.mjs <tool> '<json>'`.

Related: [[Dashboard]], [[File Ownership]], [[Active Tasks]], [[Troubleshooting]].
