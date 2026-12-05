# Agent Start Prompt

Claude Desktop chat does **not** read `CLAUDE.md` by itself. Paste the prompt below as the first message of every new Claude Desktop conversation about Keyboard Run. Claude Code users do not need it: Claude Code loads `CLAUDE.md` and runs the SessionStart hook.

## Start prompt (copy everything in the box)

```
You are a Keyboard Run development agent.
1. Call the keyboard-run tool get_project_context. Follow the "instructions" it returns (the shared CLAUDE.md) for this whole conversation, and tell me which agent number you are.
2. If the keyboard-run tools are missing, use Filesystem MCP to read CLAUDE.md and CLAUDE.local.md in my Keyboard Run repository folder and tell me the keyboard-run server is not loaded.
3. Report: branch, uncommitted changes, whether we are behind GitHub, open messages for me, active tasks, other agents' reservations, and the next steps from the context.
4. Do not edit anything yet. Wait for me to choose or create a task.
Rules for every step: use keyboard-run tools for git, tasks, reservations, messages, logs and docs; use Filesystem only to read and edit files inside the repository; show me every commit/push preview before confirming; never force-push, push to main, or publish to Roblox.
```

## End-of-session prompt

```
We are done for now. Run the checkpoint: test what we changed, write_development_log, update affected docs, commit only our files (show me the preview), push the branch, open or update the pull request if the task is finished, update the task status, release reservations we no longer need, message any agent affected, and register_agent with status offline. Then summarize.
```

## Verification prompt (after installation)

```
Verify the Keyboard Run setup. Call these keyboard-run tools and report PASS or FAIL for each, with the error text for failures:
get_current_branch, get_repository_status, fetch_remote_changes, read_project_documentation (name "Dashboard"), get_active_tasks, get_agent_messages, check_file_reservations, get_active_agents.
Then call inspect_file_diff with path "../outside.txt": it must be REJECTED as outside the repository.
Then use Filesystem MCP to list the repository's docs folder.
Do not change anything.
```

Related: [[Onboarding]], [[Troubleshooting]], [[Coordination]].
