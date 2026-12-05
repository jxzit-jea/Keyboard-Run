---
name: checkpoint
description: Keyboard Run checkpoint - test, check conflicts, update docs, write the dev log, commit only this agent's files on main, pull if main advanced, re-test, push to main, update task and reservations, notify agents. Use at meaningful development checkpoints, at the end of a session, or when the Stop hook asks for a log.
---

# Checkpoint (keyboard-run MCP tools, single branch main)

1. `get_repository_status`: confirm branch `main` (else `switch_to_main`). Separate your files from anything else; ask the user about unknown changes.
2. Review the change and run the available tests (`rojo build`, Studio playtest in your own place). Record only results you actually observed.
3. `check_merge_conflicts`. Conflicts: stop, keep everyone's work, message the other author.
4. Update affected docs with `update_project_documentation` (API Contracts, Known Bugs, Architecture, Testing, Project State). `write_development_log` with every field filled.
5. `commit_selected_changes` with your paths (preview, review, then `confirm: true`). Include the new log file and docs.
6. `pull_latest_changes` (fetches; preview then `confirm: true` if it needs a merge). Predicted conflicts: stop and coordinate.
7. If the pull brought in code, re-run the relevant tests.
8. `push_to_main` (preview, then `confirm: true`). Rejected because someone pushed first: back to step 6. Never force-push.
9. Task done: `complete_task` (closes it, or `review: true` to ask another agent to check). Not done: `update_task` with a progress note.
10. `release_files` you no longer need. `send_agent_message` (kind integration or completion) to agents affected.
11. Report to the user: log path, commit hash, push result, task status, open blockers.
