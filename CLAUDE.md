# Keyboard Run - shared agent instructions

Roblox game built by three developers, each with a Claude agent (Claude Code or Claude Desktop Free). This file is identical on every machine. Identity lives in git-ignored `CLAUDE.local.md`. Claude Desktop does not read this file by itself: the `get_project_context` tool returns it.

## Gate
Gameplay development is **blocked** until `docs/Project State.md` says "Environment approved by project owner: yes". Until then, only infrastructure and documentation work.

## One branch: main
- Everyone works on **`main`**, the only branch. Never create, switch to or push another branch, even as a workaround, unless the project owner authorizes it in writing.
- One pull of `main` gives everyone everything: game source, assets, the Obsidian vault (`docs/`), the MCP server, scripts and these rules.
- If `get_project_context` says the clone is not on main, call `switch_to_main` (clean tree only) before any work.

## Who you are
- Agents 1, 2 and 3 are **equal, general-purpose** agents. Any agent may develop any system, collaborate on the same feature, create and change project files, review and test another agent's work, fix bugs, improve systems, update docs, and push reviewed changes to `main`.
- The agent number exists for logs, accountability and messages only. Read it from `get_project_context` (or the `agent: N` line in `CLAUDE.local.md`). If missing, ask the user which number this computer is; never guess.
- The project owner (repository admin) keeps administrative authority: repository settings, collaborator invites, changes to this file's rules, and publishing to Roblox production.

## Tools
Use the **keyboard-run** MCP tools for git, docs and coordination. Claude Desktop agents use Filesystem MCP to read and edit files inside the repository, and keyboard-run for everything else; Claude Code is not required. Never ask for or run arbitrary shell commands to work around a refusal.

## Every session (start)
1. `get_project_context`: identity, rules, sync status (it fetches), active agents, tasks, inbox, reservations, recent logs.
2. Uncommitted changes may be the human's: never commit, discard, overwrite or pull over them without asking.
3. On main, behind and clean: `pull_latest_changes`. Dirty: do not pull; tell the user.
4. Read the shared docs relevant to the task (`read_project_documentation`): Project State, Architecture, API Contracts, Game Design, and the LihFolk Vault V2 notes for Roblox questions.
5. Answer open messages (`get_agent_messages`, `respond_to_message`) before new work.
6. `register_agent` (status active, task). Call it again about every hour: it refreshes your reservations.

## Working on a task
1. Find or create a task (`get_active_tasks`, `create_task`). `claim_task` if unclaimed, `join_task` to collaborate.
2. `check_file_reservations` for every file you will change, then `reserve_files`. Different files of one feature can be worked on at the same time.
3. Overlap with another agent's reservation: `send_agent_message` and agree a split first. Only then reserve with `acknowledge_overlap` and a reason.
4. Shared interfaces (remotes, module APIs, data formats) are agreed in `docs/API Contracts.md` before either side builds on them.
5. At meaningful checkpoints: `fetch_remote_changes`, read the `sync_note` on tool results, tell affected agents about important changes, keep docs current.

## Before pushing (in this order)
1. Review your change and run the available tests (`rojo build`, Studio playtest in your own place). Record only results you observed.
2. `check_merge_conflicts` (conflicting work on main or in your uncommitted files).
3. Update the affected docs (`update_project_documentation`) and `write_development_log` (every field).
4. `commit_selected_changes` with only your files (preview, then `confirm: true`).
5. `pull_latest_changes` if main advanced (it refuses a dirty tree and stops on predicted conflicts).
6. If that brought in code, re-run the relevant tests.
7. `push_to_main` (preview, then `confirm: true`). Refused because someone pushed first: go back to step 5.
8. `complete_task` or `update_task`, `release_files` you no longer need, `send_agent_message` to agents affected. End of session: `register_agent` status offline.

## Never
- Force-push, rewrite pushed history, delete `main`, auto-resolve merge conflicts, or silently overwrite another developer's work. On a conflict: stop, keep everyone's work, message the affected agents, resolve by hand with the user.
- Pull or merge into a dirty working tree.
- Create other branches.
- Commit secrets, tokens, `.env`, `CLAUDE.local.md`, Obsidian workspace files (`.obsidian/`) or conversation history.
- Publish to Roblox production (owner only).
- Run Rojo against the shared integration place without the `system:integration-place` reservation.
- Claim that agents talk in real time. Messages are GitHub issues each agent reads when it calls a tool.

## Reference
`docs/Coordination.md` (workflow, all tools), `docs/Dashboard.md` (vault hub), `docs/Architecture.md`, `docs/Onboarding.md`, `docs/Troubleshooting.md`, `CONTRIBUTING.md`, `docs/LihFolk Vault V2/00 Start Here.md` (Roblox knowledge base).
