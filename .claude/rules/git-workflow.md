# Git workflow

- Use the keyboard-run MCP tools; they enforce these rules. GitHub Desktop sees everything they do.
- Start a task: `create_feature_branch` -> `aN/<task>-<name>` from `origin/develop`.
- Commit messages: `aN: <what changed> (#task)`, one topic per commit. A `Keyboard-Run-Agent` trailer is added automatically.
- Commit by path only (`commit_selected_changes`). Never stage files you did not change for this task.
- Bring in develop with `pull_latest_changes` (source `develop`) on a clean tree. Predicted conflicts stop it; resolve with the other author, never automatically.
- Push with `push_current_branch` (never force). Open a pull request into `develop` with `create_pull_request`. Another agent or the owner reviews; any agent may review and test.
- Releases `develop` -> `main` and tags `vX.Y.Z`: project owner only.
- Forbidden: force-push, `git reset --hard` on shared work, deleting other agents' branches, committing on `main` or `develop`.
