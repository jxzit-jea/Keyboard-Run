---
name: checkpoint
description: Keyboard Run checkpoint - test, write the dev log, update docs, commit only this agent's files, push, update task and reservations, notify agents. Use at meaningful development checkpoints, at the end of a session, or when the Stop hook asks for a log.
---

# Checkpoint (keyboard-run MCP tools)

1. `get_repository_status`: confirm a feature branch `aN/...`, not `main`/`develop`. Separate your files from anything else; ask the user about unknown changes.
2. Run the available tests (`rojo build`, Studio playtest in your own place). Record only results you actually observed.
3. `write_development_log` with every field filled. Update affected docs with `update_project_documentation` (API Contracts, Known Bugs, Architecture, Testing).
4. `check_merge_conflicts`. Conflicts: stop and coordinate.
5. `commit_selected_changes` with your paths (preview, review, then `confirm: true`). Include the new log file.
6. `push_current_branch` (preview, then `confirm: true`). Divergence or failure: stop and tell the user; never force-push.
7. Task done: `create_pull_request` (closes the task), then `complete_task`. Not done: `update_task` with a progress note.
8. `release_files` you no longer need. `send_agent_message` (kind integration or completion) to agents affected.
9. Report to the user: log path, commit, push, PR link, task status, open blockers.
