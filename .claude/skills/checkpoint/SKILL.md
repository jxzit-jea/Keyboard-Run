---
name: checkpoint
description: Keyboard Run checkpoint - write the dev log, update affected docs, commit only this agent's files and push the feature branch. Use at meaningful development checkpoints or when the Stop hook asks for a log.
---

# Checkpoint

1. Read your agent number from `CLAUDE.local.md`. Confirm you are on an `aN/` feature branch, not `main` or `develop`.
2. Run `git status --porcelain`. Separate files you changed for this task from anything else. Never stage files you did not change; ask the user about unknown changes.
3. Create the log:
   `powershell -ExecutionPolicy Bypass -File tools/New-DevLog.ps1 -Task "<issue> <task>" -Changes "..." -Tests "..." -Results "..." -Dependencies "..." -Blockers "..." -Next "..."`
   Then open the created file and make every section accurate (tests actually run and their real results).
4. Update docs you affected: `docs/Active Tasks.md` (your row), `docs/API Contracts.md`, `docs/Known Bugs.md`, `docs/Agents/Agent N.md` current focus. Agent 1 also updates `docs/Project State.md` and `docs/Changelog.md`.
5. Commit and push your files only:
   `powershell -ExecutionPolicy Bypass -File tools/Sync-Work.ps1 -Message "aN: <summary> (#issue)" -Paths <file1>,<file2>,...`
   If it reports divergence or a failed push, stop and tell the user. Never force-push.
6. If the task is complete: `gh pr create --base develop --fill` (or GitHub Desktop), and message any agent who must react.
7. Report to the user: log path, commit, branch pushed, PR link, open blockers.
