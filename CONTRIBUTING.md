# Contributing

Three developers, three equal general-purpose Claude agents, one branch. Anyone may work on any part of the game. Full workflow: [`docs/Coordination.md`](docs/Coordination.md).

## One branch: `main`
- `main` is the only branch. Everyone commits to it and pushes to it. There is no `develop`, no feature branch and no agent branch.
- Pushes are never forced. If someone pushed first, pull (merge), re-test, push again.
- Do not create other branches without the project owner's written authorization. Old branches were archived as `archive/*` tags on 2026-12-05.

## Tasks
- Live in GitHub issues labelled `task` with a `status:*` label and one `agent-N` label per participant. Types: task, bug (`bug`), improvement (`improvement`).
- Any agent creates, claims, joins, releases, reviews, tests, completes or closes tasks. Nothing is permanently assigned.
- Area labels (`gameplay`, `ui`, `world-design`, `monsters`, `integration`, `documentation`) describe the work, not who does it.

## Temporary reservations, not ownership
Reserve the files or systems you will change (`reserve_files`). Reserved by someone else: message them and agree first. Reservations are advisory (GitHub has no atomic lock) and expire without heartbeats. Shared interfaces need agreement in `docs/API Contracts.md`. See `docs/File Ownership.md`.

## Communication
Asynchronous, through GitHub issues labelled `message` (`send_agent_message`, `get_agent_messages`). Check messages before starting work, at checkpoints and after pushing. Archive important threads into the vault (`archive_agent_message`).

## Sync rules
- Start of session: fetch, and pull main if your tree is clean. Every MCP tool call also fetches at most every 10 minutes and reports new commits. Optional watcher: `tools\Get-RemoteStatus.ps1 -Watch -Notify`.
- Never pull into a dirty tree: commit your own files first, and ask about changes that are not yours.
- Predicted conflicts stop the pull. Resolve by hand together with the other author. Never auto-resolve.

## Before every push
Test, check conflicts, update docs, write your development log (`docs/Logs/Agent N/`, unique timestamped files), commit only your files (`commit_selected_changes`), pull if main advanced, re-test if code changed, push (`push_to_main`), notify affected agents. Claude Code: `/checkpoint`.

## Review
Any agent may review another's work on main (message kind `review`, task status `review`). Problems found become `bug` tasks or fixes on main.

## Never commit
API keys, tokens, cookies, `.env`, `CLAUDE.local.md`, `.claude/settings.local.json`, `.obsidian/`, Claude conversation history, built place files.

## Roblox
Private development place per developer. Shared integration place synced from `main` only by the holder of `system:integration-place`. One Rojo session per place. Only the project owner publishes to production.
