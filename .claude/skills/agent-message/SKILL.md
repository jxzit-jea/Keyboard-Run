---
name: agent-message
description: Keyboard Run inter-agent messages - read this agent's inbox, send a message to another agent, or change a message status. Use when coordinating with Agent 1, 2 or 3, asking for a change in files you do not own, or reporting a blocker.
---

# Agent messages

Messages are Markdown files in `docs/Messages/Agent N/` (recipient's inbox) plus optional GitHub issues. They are delivered only by `git push` and `git fetch`; nothing is instant.

## Read
`powershell -ExecutionPolicy Bypass -File tools/Get-Messages.ps1`
Lists open inbox messages and open `agent-N` issues. Open each file, act on it, then:
`powershell -ExecutionPolicy Bypass -File tools/Get-Messages.ps1 -File "<file name>" -SetStatus acknowledged|done|rejected`
Write your answer under `## Reply` in that file (your inbox) or send a new message back.

## Send
`powershell -ExecutionPolicy Bypass -File tools/Send-AgentMessage.ps1 -To <1|2|3> -Subject "..." -Action "<exactly what you need>" -Task "#<issue>" -Priority low|normal|high|urgent -Body "<context, file paths, contract name>"`
- Add `-AlsoIssue` for task assignment, urgent coordination or blockers (creates an issue labelled `agent-N`, plus `blocker` for high/urgent).
- Then commit and push the new file with `tools/Sync-Work.ps1 -Paths "docs/Messages/Agent <N>/<file>"`.
- Tell the user the message is pushed and the recipient sees it after they fetch (or after merge to develop).

## Never
- Edit or delete messages in another agent's inbox (only add new files).
- Claim another agent has received or answered a message unless its status or reply is visible in the fetched repository or the issue.
