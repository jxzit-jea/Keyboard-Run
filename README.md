# Keyboard Run

Roblox game developed by three developers, each working with a Claude agent (Claude Code or Claude Desktop Free). All three agents are equal and general-purpose: anyone can work on any system, coordinating through GitHub tasks, reservations and messages. **Everyone works on the single branch `main`.**

## Get everything / update (GitHub Desktop)
1. Open GitHub Desktop, select **Keyboard-Run**, current branch **main**.
2. **Fetch origin**, then **Pull origin**.
3. Double-click **`Setup-KeyboardRun.cmd`** in the repository folder whenever tools changed (first time: always). It installs or updates everything on this computer and tests it.
4. Open Claude Desktop and paste the start prompt from [`docs/Agent Start Prompt.md`](docs/Agent%20Start%20Prompt.md).

## Start here
- New developer: [`docs/Onboarding.md`](docs/Onboarding.md)
- How agents coordinate: [`docs/Coordination.md`](docs/Coordination.md)
- Project hub (Obsidian vault in `docs/`): [`docs/Dashboard.md`](docs/Dashboard.md)
- Roblox knowledge base: [`docs/LihFolk Vault V2/00 Start Here.md`](docs/LihFolk%20Vault%20V2/00%20Start%20Here.md)
- Rules: [`CLAUDE.md`](CLAUDE.md), [`CONTRIBUTING.md`](CONTRIBUTING.md)
- Problems: [`docs/Troubleshooting.md`](docs/Troubleshooting.md)

## Layout

```
src/server     ServerScriptService.Server
src/client     StarterPlayer.StarterPlayerScripts.Client
src/shared     ReplicatedStorage.Shared
src/gui        StarterGui
assets/        source art and audio (not synced)
tests/         tests
tools/         setup, update and verification scripts, hooks
tools/kr-mcp/  Keyboard Run MCP server (git on main, docs, tasks, reservations, messages)
docs/          Obsidian vault: design, architecture, logs, decisions, LihFolk Vault V2
```

## Quick commands (PowerShell, repo root)

```
.\Setup-KeyboardRun.cmd                                                # install or update this computer
powershell -ExecutionPolicy Bypass -File tools\Test-Environment.ps1   # verify everything (add -Live for the GitHub coordination test)
powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1   # status report, start Claude Code
node tools\kr-mcp\src\cli.mjs report                                  # tasks, inbox, reservations, sync
rojo serve                                                            # sync to your own Studio place
```

LihFolk Vault V2 (`docs/LihFolk Vault V2/`) is CC BY 4.0, credit "LihFolk Vault V2"; see its `LICENSE.md`.
