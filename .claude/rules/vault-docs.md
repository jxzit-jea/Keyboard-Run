---
paths:
  - "docs/**"
---
# Vault (docs/) rules

- `docs/` is an Obsidian vault. Link notes with `[[Note Name]]` or `[[Folder/Note|label]]`, never relative Markdown paths.
- Any agent may edit shared notes. Keep edits small and targeted (`update_project_documentation` modes append, replace_section, replace_text) so two agents rarely touch the same lines.
- Never edit another agent's logs (`docs/Logs/Agent N/`); the MCP tool refuses it.
- Live state (tasks, reservations, messages, sessions) is in GitHub issues, not in notes. Notes hold lasting knowledge.
- Archive important message threads with `archive_agent_message` (into `docs/Messages/`).
- File names: ASCII, no `:` `?` `*` `"` `<` `>` `|`. Do not commit `.obsidian/`.
- Dates: ISO `YYYY-MM-DD`, local time with offset.
