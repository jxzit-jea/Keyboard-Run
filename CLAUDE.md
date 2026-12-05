# Keyboard Run - shared agent instructions

Roblox game built by three developers, each with their own Claude agent. This file is identical on every machine: never put personal or machine-specific data here. Identity and local notes go in git-ignored `CLAUDE.local.md`.

## Gate
Gameplay development is **blocked** until `docs/Project State.md` says "Environment approved by project owner: yes". Until then, only infrastructure and documentation work.

## Identity
Your agent number is the `agent: N` line in `CLAUDE.local.md`. If it is missing, ask the user which agent this computer is (1, 2 or 3) and have them run `tools/Setup-Developer.ps1`. Never guess.
- Agent 1: core architecture, server gameplay, data saving, networking, integration, releases (lead).
- Agent 2: world design, keyboard terrain, stage generation, monsters, models, environment effects.
- Agent 3: UI, training systems, client effects, audio, animations, player experience.

## Start of every session
The SessionStart hook prints a sync report (identity, branch, uncommitted files, fetch result, ahead/behind, inbox, issues). If it is missing, run `tools/Get-RemoteStatus.ps1` and `tools/Get-Messages.ps1`. Then, in order:
1. Confirm identity and current branch.
2. Look at uncommitted changes. They may be the human's: never commit, stash, reset or discard them without asking.
3. If behind and the tree is clean, update with `tools/Get-RemoteStatus.ps1 -FastForward`. Never merge into a dirty tree.
4. Read `docs/Project State.md`, `docs/Active Tasks.md` and the docs relevant to the task.
5. Handle open inbox messages (`docs/Messages/Agent N/`) and `agent-N` issues before starting new work.
6. Check `docs/File Ownership.md` before editing any file.

## Rules
- Work on a feature branch `aN/<issue>-<name>` from `origin/develop`. Never commit to `main` or `develop` directly.
- Edit only paths your agent owns. Shared paths and other agents' paths: message the owner first (`docs/File Ownership.md`).
- Interfaces between agents are agreed in `docs/API Contracts.md` before either side builds against them.
- Never force-push, rewrite pushed history or auto-resolve merge conflicts. Stop and ask the user.
- Never commit secrets, tokens, `.env` files, `CLAUDE.local.md` or Claude conversation history.
- Never publish to Roblox. Only Agent 1 syncs Rojo into the shared integration place.
- Claude sessions on different computers cannot talk to each other. Communication is message files plus GitHub Issues, delivered only by git push and fetch. Never claim otherwise.

## Checkpoints
At each meaningful checkpoint:
1. `tools/New-DevLog.ps1 -Task "..."` and fill every section.
2. Update the docs you affected (Active Tasks, API Contracts, Known Bugs, your Agents note).
3. Commit only your own files and push: `tools/Sync-Work.ps1 -Message "..." -Paths <your files>`.
4. When the task is done, open a pull request into `develop`.
The Stop hook reminds you if project files changed without a log today. Agent 1 also maintains Project State, Dashboard, Changelog and Decisions.

## Reference
- Workflow details: `CONTRIBUTING.md`, `.claude/rules/`
- Skills: `/checkpoint`, `/agent-message`
- Vault hub: `docs/Dashboard.md`. Setup: `docs/Onboarding.md`. Architecture: `docs/Architecture.md`.
- Scripts run with `powershell -ExecutionPolicy Bypass -File tools/<Script>.ps1`.
