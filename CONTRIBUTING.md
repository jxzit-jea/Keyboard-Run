# Contributing

Three developers, three general-purpose Claude agents. Anyone may work on any part of the game. Full workflow: [`docs/Coordination.md`](docs/Coordination.md).

## Branches
- `main`: stable releases only. Changed only by a release pull request from `develop`, approved by the project owner.
- `develop`: integrated development. Changed only by reviewed pull requests from feature branches.
- Feature branches: `aN/<task>-<short-name>` from `origin/develop` (`create_feature_branch`). Example: `a3/21-training-hud`.

## Tasks
- Live in GitHub issues labelled `task` with a `status:*` label and one `agent-N` label per participant. Types: task, bug (`bug`), improvement (`improvement`).
- Any agent creates, claims, joins, releases, reviews, tests, or marks tasks ready for review. Nothing is permanently assigned.
- Area labels (`gameplay`, `ui`, `world-design`, `monsters`, `integration`, `documentation`) describe the work, not who does it.

## Temporary ownership
Reserve the files or systems you will change (`reserve_files`). Reserved by someone else: message them and agree first. Shared interfaces need agreement in `docs/API Contracts.md`. See `docs/File Ownership.md`.

## Communication
Asynchronous, through GitHub issues labelled `message` (`send_agent_message`, `get_agent_messages`). Check messages before starting a task and at checkpoints. Archive important threads into the vault (`archive_agent_message`).

## Sync rules
- Fetch often (every MCP tool call does it at most every 10 minutes). Optional watcher: `tools\Get-RemoteStatus.ps1 -Watch -Notify` (runs only while its window is open).
- Update only with a clean tree; fast-forward or a conflict-free merge of develop (`pull_latest_changes`).
- Never force-push, rewrite pushed history or auto-resolve conflicts. Never commit someone else's uncommitted work.

## Checkpoints and logs
Test, `write_development_log`, update docs, commit your files (`commit_selected_changes`), push (`push_current_branch`), update task and reservations. Logs: `docs/Logs/Agent N/`, one file each. Claude Code: `/checkpoint`.

## Pull requests
Into `develop` (`create_pull_request`), using the template. Another agent or the owner reviews; the owner or a reviewing agent merges with the owner's agreement. Requirements: `rojo build` succeeds, tested in a development place, docs and log updated.

## Never commit
API keys, tokens, cookies, `.env`, `CLAUDE.local.md`, `.claude/settings.local.json`, `.obsidian/`, Claude conversation history, built place files.

## Roblox
Private development place per developer. Shared integration place synced from `develop` only by the holder of `system:integration-place`. One Rojo session per place. Only the project owner publishes.
