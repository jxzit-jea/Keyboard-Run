---
paths:
  - "docs/**"
---
# Vault (docs/) rules

- `docs/` is an Obsidian vault. Link notes with `[[Note Name]]` or `[[Folder/Note|label]]`, never with relative Markdown paths.
- Edit only notes you own (`docs/File Ownership.md`). In shared notes, edit only your own rows or entries.
- Never edit another agent's logs. Never change the status of a message in another agent's inbox.
- New logs and messages: always new files via `tools/New-DevLog.ps1` and `tools/Send-AgentMessage.ps1`, so two agents never edit the same file.
- File names: ASCII, no `:` `?` `*` `"` `<` `>` `|`.
- Do not create or commit `.obsidian/` files.
- Dates: ISO `YYYY-MM-DD`, times local with offset.
