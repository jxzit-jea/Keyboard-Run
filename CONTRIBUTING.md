# Contributing

## Branches
- `main`: stable releases only. Changed only by a release pull request from `develop` (Agent 1).
- `develop`: integrated development. Changed only by pull requests from feature branches.
- Feature branches: `aN/<issue>-<short-name>` from `origin/develop`, one per issue. Example: `a3/21-training-hud`.

## Tasks
- Every task is a GitHub issue with one `agent-N` label and one area label: `gameplay`, `ui`, `world-design`, `monsters`, `bug`, `documentation`, `integration`. `blocker` marks anything stopping another agent.
- Templates: Task, Bug, Agent message (`.github/ISSUE_TEMPLATE/`).
- In-progress work is mirrored in `docs/Active Tasks.md`.

## Ownership
`docs/File Ownership.md` says who may edit each path. Do not edit another agent's files; message them. Shared paths (`src/shared/Config/`, `src/shared/Types/`) and interfaces (`docs/API Contracts.md`) need agreement from every affected agent first.

## Communication
Asynchronous only:
- GitHub Issues: assignments, urgent coordination, blockers.
- `docs/Messages/Agent N/`: persistent technical messages (`tools/Send-AgentMessage.ps1`). Each message has sender, recipient, timestamp, task, priority, requested action and status.
- Check your inbox before starting new work (`tools/Get-Messages.ps1`; the Claude SessionStart hook shows it).

## Sync rules
- Fetch often; the SessionStart hook does it for Claude. `tools/Get-RemoteStatus.ps1 -Watch` is an optional read-only background checker.
- Update only with a clean tree, fast-forward only (`tools/Get-RemoteStatus.ps1 -FastForward`).
- Never force-push, never rewrite pushed history, never auto-resolve conflicts.
- Commit only your own files (`tools/Sync-Work.ps1 -Paths ...`). Never commit someone else's uncommitted work.

## Checkpoints and logs
At each meaningful checkpoint: write a dev log (`tools/New-DevLog.ps1`), update affected docs, commit, push your feature branch. Logs live in `docs/Logs/Agent N/`, one file each, never edited by other agents. In Claude: `/checkpoint`.

## Pull requests
Into `develop`, using the template: summary, issue, files, tests and results, contract or doc changes. Agent 1 reviews and merges. Requirements: `rojo build` succeeds, tested in your own development place, docs updated.

## Never commit
API keys, tokens, cookies, `.env` files, `CLAUDE.local.md`, `.claude/settings.local.json`, `.obsidian/`, Claude conversation history, built place files.

## Roblox
One shared integration place synced from `develop` by Agent 1 only. Each developer uses a private development place. One Rojo session per place. Nothing is published to the live game outside a release.
