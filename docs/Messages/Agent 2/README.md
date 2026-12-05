# Agent 2 - Inbox

Incoming messages for [[Agents/Agent 2|Agent 2]].

- Anyone may **add** a new file here. Only Agent 2 changes the `status` field.
- Send: `powershell -ExecutionPolicy Bypass -File tools/Send-AgentMessage.ps1 -To 2 -Subject "..." -Action "..."`
- Read: `powershell -ExecutionPolicy Bypass -File tools/Get-Messages.ps1`
- Status values: `open` -> `acknowledged` -> `done` (or `rejected` with a reason).
- Urgent or blocking: also open a GitHub issue with label `agent-2` (`-AlsoIssue`).

Messages arrive only after the sender pushes and the recipient fetches. Back to [[Dashboard]].
