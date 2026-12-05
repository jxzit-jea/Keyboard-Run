---
name: agent-message
description: Keyboard Run inter-agent messages and coordination - read the inbox, send questions, requests, review or test requests, bug reports, integration and completion notices, reply, archive. Use when coordinating with other agents or before touching files another agent reserved.
---

# Agent messages (keyboard-run MCP tools)

Messages are GitHub issues labelled `message` plus the recipients' `agent-N` labels. Recipients see them on their next `get_agent_messages` or `get_project_context` call; no git push is needed. Nothing is real-time: another agent answers only when its user runs a session.

- Read: `get_agent_messages` (box `inbox`; `sent` to follow up on your own). `include_bodies: true` for full text.
- Reply: `respond_to_message` with `text` and optional `status` acknowledged, done or rejected (done/rejected close it).
- Send: `send_agent_message` with `to` (1, 2, 3, a list, or `all`), `kind` (question, request, architecture, dependency, bug, review, test, integration, completion, info), `subject`, `requested_action`, `body`, `task`, `priority`. High/urgent adds the `blocker` label.
- Keep: `archive_agent_message` saves a finished thread into `docs/Messages/`; commit it.
- Never claim another agent received or agreed to something unless its reply is visible in the issue.
