# Git workflow

- Start a task: `git fetch origin` then `git switch -c aN/<issue>-<name> origin/develop`.
- Commit messages: `aN: <what changed>` in the imperative, one topic per commit, reference the issue (`#12`).
- Stage files by path. Never `git add -A` unless every changed file is yours and part of this task.
- Update a feature branch from develop only with a clean tree: `git merge origin/develop` (merge, not rebase, once pushed). Conflicts in files you do not own: stop and message the owner.
- Push with `tools/Sync-Work.ps1`. It refuses `main`/`develop`, secrets and divergent branches.
- Pull requests go into `develop`, use the PR template, and list tests and results. Agent 1 merges after review.
- Releases: Agent 1 opens `develop` -> `main` PR and tags `vX.Y.Z`.
- Forbidden: force-push, `git reset --hard` on shared work, deleting other agents' branches, committing on `main` or `develop`.
