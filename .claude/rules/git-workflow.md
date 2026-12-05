# Git workflow (single branch)

- One branch: `main`. Never create, switch to or push another branch without the project owner's written authorization.
- Use the keyboard-run MCP tools; they enforce these rules. GitHub Desktop sees everything they do.
- Not on main: `switch_to_main` (clean tree only).
- Bring in others' work with `pull_latest_changes` on a clean tree: fast-forward, or a merge commit after a conflict prediction. Predicted conflicts stop it; resolve with the other author, never automatically. Never rebase pushed work.
- Commit messages: `aN: <what changed> (#task)`, one topic per commit. A `Keyboard-Run-Agent` trailer is added automatically.
- Commit by path only (`commit_selected_changes`). Never stage files you did not change for this task.
- Push with `push_to_main` (never force). Someone pushed first: pull, re-test, push again.
- Production publishing to Roblox: project owner only. Release tags `vX.Y.Z` on main: project owner.
- Forbidden: force-push, `git reset --hard` on shared work, deleting `main` or tags, pulling into a dirty tree, committing secrets or `CLAUDE.local.md`.
