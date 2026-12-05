# Keyboard Run MCP server

Local stdio MCP server that gives Claude Desktop (Free or paid) and Claude Code a fixed set of safe tools for this repository: git on the single branch `main`, the Obsidian vault, and GitHub-based coordination (tasks, reservations, messages, sessions). Tool list and workflow: `docs/Coordination.md`.

## Install / update
Double-click `Setup-KeyboardRun.cmd` in the repository root (does all of this), or by hand from the repository root:

```
cd tools\kr-mcp
npm ci
node src\install.mjs                   # adds/updates "keyboard-run" in Claude Desktop config; backup first, other servers kept, duplicates removed
node src\install.mjs --add-filesystem  # also adds a "filesystem" server for this clone if nothing covers it yet
```

Then fully quit and restart Claude Desktop. Claude Code picks the server up from `.mcp.json` (approve it when asked).

## Safety
- Works only on the clone it lives in (root = three folders up from `src/`); rejects paths outside it and `.git/`.
- No shell: git and gh run as programs with argument lists; path lists go through stdin (no command-line length limit).
- Single branch: commits, pulls and pushes only on `main`; never creates branches; `switch_to_main` moves an old clone back without deleting anything.
- No force push. A push behind `origin/main` is refused with instructions to pull, re-test and push again.
- Never pulls into a dirty tree; predicts conflicts before a merge and changes nothing if they exist; never rebases; a failed merge is aborted.
- Previews before commit, push, merge and document overwrite (`confirm: true` to act).
- Commits only the paths you name; refuses secret, local and conflicted files.
- GitHub access uses the user's own `gh auth login`. No credentials in this code.

## Files
| File | Purpose |
| --- | --- |
| `src/server.mjs` | MCP stdio server |
| `src/cli.mjs` | Same tools on the command line, plus `report` (hook) and `set-identity` |
| `src/tools.mjs` | Tool names, descriptions, input schemas |
| `src/git.mjs`, `src/docs.mjs`, `src/coord.mjs` | Repository (main only), vault, GitHub coordination |
| `src/install.mjs` | Claude Desktop config merge |
| `test/*.test.mjs` | Offline tests (`npm test`): two clones of a local origin simulate two developers on main |
| `test/mcp-smoke.mjs` | Starts the server like Claude Desktop and calls read-only tools |
| `test/live-coordination.mjs` | Live two-agent test on GitHub (creates and closes [TEST] issues) |
