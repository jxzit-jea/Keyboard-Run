# Agent 3 - Inbox

Incoming messages for [[Agents/Agent 3|Agent 3]].

- Anyone may **add** a new file here. Only Agent 3 changes the `status` field.
- Send: `powershell -ExecutionPolicy Bypass -File tools/Send-AgentMessage.ps1 -To 3 -Subject "..." -Action "..."`
- Read: `powershell -ExecutionPolicy Bypass -File tools/Get-Messages.ps1`
- Status values: `open` -> `acknowledged` -> `done` (or `rejected` with a reason).
- Urgent or blocking: also open a GitHub issue with label `agent-3` (`-AlsoIssue`).

Messages arrive only after the sender pushes and the recipient fetches. Back to [[Dashboard]].
