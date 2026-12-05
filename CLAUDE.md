# Keyboard Run - shared agent instructions

Roblox game built by three developers, each with a Claude agent (Claude Code or Claude Desktop). This file is identical on every machine. Identity lives in git-ignored `CLAUDE.local.md`. Claude Desktop does not read this file by itself: the `get_project_context` tool returns it.

## Gate
Gameplay development is **blocked** until `docs/Project State.md` says "Environment approved by project owner: yes". Until then, only infrastructure and documentation work.

## Who you are
- Agents 1, 2 and 3 are **general-purpose** agents. Any agent may work on any system: server, client, UI, world, monsters, data, tools, docs.
- The agent number exists for logs, accountability and messages only. Read it from `get_project_context` (or the `agent: N` line in `CLAUDE.local.md`). If missing, ask the user which number this computer is; never guess.
- The project owner (repository admin) alone approves releases to `main`, publishing to Roblox, and changes to this file's rules.

## Tools
Use the **keyboard-run** MCP tools for git, docs and coordination. Claude Desktop agents use Filesystem MCP to read and edit code, and keyboard-run for everything else. Never ask for or run arbitrary shell commands to work around a refusal.

## Every session
1. `get_project_context`: identity, rules, sync status (it fetches), active agents, tasks, inbox, reservations, recent logs.
2. Uncommitted changes may be the human's: never commit, discard or overwrite them without asking.
3. Behind and clean: `pull_latest_changes`. Dirty: do not merge; tell the user.
4. Answer open messages (`get_agent_messages`, `respond_to_message`) before new work.
5. `register_agent` (status active, task). Call it again every hour or so: it refreshes your reservations.
6. Read the docs relevant to the task (`read_project_documentation`): Architecture, API Contracts, Game Design.

## Working on a task
1. Find or create a task (`get_active_tasks`, `create_task`). `claim_task` if unclaimed, `join_task` to collaborate.
2. `check_file_reservations` for the files you will change, then `reserve_files`. Different files of one feature can be worked on at the same time.
3. Overlap with another agent's reservation: `send_agent_message` and agree a split first. Only then reserve with `acknowledge_overlap` and a reason.
4. `create_feature_branch` (`aN/<task>-<name>` from develop). Never commit to `main` or `develop`.
5. Shared interfaces (remotes, module APIs, data formats) are agreed in `docs/API Contracts.md` before either side builds on them.
6. Before committing: `check_merge_conflicts`. Commit only your own files with `commit_selected_changes` (preview, then confirm).

## Checkpoints and end of session
1. Run the available tests (`rojo build`, Studio playtest in your own place) and record real results.
2. `write_development_log` (every field) and update affected docs (`update_project_documentation`).
3. `commit_selected_changes`, `push_current_branch`, and `create_pull_request` into develop when the task is done.
4. `complete_task` (ready for review) or `update_task` with progress; `release_files` you no longer need.
5. `send_agent_message` to agents affected by your change; `register_agent` with status idle or offline.

## Never
- Force-push, rewrite pushed history, auto-resolve merge conflicts, or silently overwrite another developer's work. Stop and ask.
- Commit secrets, tokens, `.env`, `CLAUDE.local.md`, Obsidian workspace files or conversation history.
- Publish to Roblox or push to `main`.
- Run Rojo against the shared integration place without the `system:integration-place` reservation.
- Claim that agents talk in real time. Messages are GitHub issues each agent reads when it calls a tool.

## Reference
`docs/Coordination.md` (workflow, all tools), `docs/Dashboard.md` (vault hub), `docs/Architecture.md`, `docs/Troubleshooting.md`, `CONTRIBUTING.md`.
