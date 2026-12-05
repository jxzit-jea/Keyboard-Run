# Keyboard Run MCP server

Local stdio MCP server that gives Claude Desktop (and Claude Code) a fixed set of safe tools for this repository: git, the Obsidian vault, and GitHub-based coordination (tasks, reservations, messages, sessions). Tool list and workflow: `docs/Coordination.md`.

## Install
Run `tools\Setup-Developer.ps1` (does all of this), or by hand from the repository root:

```
cd tools\kr-mcp
npm ci
node src\install.mjs        # adds "keyboard-run" to Claude Desktop config; backup first, other servers kept
```

Then fully quit and restart Claude Desktop. Claude Code picks the server up from `.mcp.json` (approve it when asked).

## Safety
- Works only on the clone it lives in (root = three folders up from `src/`); rejects paths outside it and `.git/`.
- No shell: git and gh run as programs with argument lists.
- No force push; no commit or push on `main`/`develop`; pull requests only into `develop`.
- Previews before commit, push, pull request, merge of develop and document overwrite (`confirm: true` to act).
- Commits only the paths you name; refuses secret and local files.
- Never merges into a dirty tree; predicted conflicts stop the merge; a failed merge is aborted.
- GitHub access uses the user's own `gh auth login`. No credentials in this code.

## Files
| File | Purpose |
| --- | --- |
| `src/server.mjs` | MCP stdio server |
| `src/cli.mjs` | Same tools on the command line, plus `report` (hook) and `set-identity` |
| `src/tools.mjs` | Tool names, descriptions, input schemas |
| `src/git.mjs`, `src/docs.mjs`, `src/coord.mjs` | Repository, vault, GitHub coordination |
| `src/install.mjs` | Claude Desktop config merge |
| `test/*.test.mjs` | Offline tests (`npm test`) |
| `test/mcp-smoke.mjs` | Starts the server like Claude Desktop and calls read-only tools |
| `test/live-coordination.mjs` | Live two-agent test on GitHub (creates and closes [TEST] issues) |
