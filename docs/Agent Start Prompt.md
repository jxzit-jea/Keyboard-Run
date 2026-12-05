# Agent Start Prompt

Claude Desktop chat does **not** read `CLAUDE.md` by itself. Paste the prompt below as the first message of every new Claude Desktop conversation about Keyboard Run. Claude Code users do not need it: Claude Code loads `CLAUDE.md` and runs the SessionStart hook.

## Start prompt (copy everything in the box)

```
You are a Keyboard Run development agent.
1. Call the keyboard-run tool get_project_context. Follow the "instructions" it returns (the shared CLAUDE.md) for this whole conversation, and tell me which agent number you are.
2. If the keyboard-run tools are missing, use Filesystem MCP to read CLAUDE.md and CLAUDE.local.md in my Keyboard Run repository folder and tell me the keyboard-run server is not loaded.
3. If the branch is not main, call switch_to_main. If main is behind GitHub and there are no uncommitted changes, call pull_latest_changes. Never pull over uncommitted changes.
4. Read the shared docs the context points to (read_project_documentation: Project State, and those for my task).
5. Report: branch, uncommitted changes, whether we are behind GitHub, open messages for me, active tasks, other agents' reservations, and the next steps from the context.
6. Do not edit anything yet. Wait for me to choose or create a task.
Rules for every step: everyone works on the single branch main; never create another branch. Use keyboard-run tools for git, tasks, reservations, messages, logs and docs; use Filesystem only to read and edit files inside the repository; check and reserve files before editing them; show me every commit/push preview before confirming; never force-push or publish to Roblox.
```

## End-of-session prompt

```
We are done for now. Run the checkpoint in this order: test what we changed, check_merge_conflicts, update affected docs, write_development_log, commit only our files with commit_selected_changes (show me the preview), pull_latest_changes if main advanced (re-test if it brought code), push_to_main (show me the preview), complete_task or update_task, release reservations we no longer need, message any agent affected, and register_agent with status offline. Then summarize with the commit hash.
```

## Verification prompt (after installation)

```
Verify the Keyboard Run setup. Call these keyboard-run tools and report PASS or FAIL for each, with the error text for failures:
get_current_branch (must be main), get_repository_status, fetch_remote_changes, read_project_documentation (name "Dashboard"), get_active_tasks, get_agent_messages, check_file_reservations, get_active_agents.
Then call inspect_file_diff with path "../outside.txt": it must be REJECTED as outside the repository.
Then use Filesystem MCP to list the repository's docs folder.
Do not change anything.
```

Related: [[Onboarding]], [[Troubleshooting]], [[Coordination]].
