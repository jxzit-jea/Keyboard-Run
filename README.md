# Keyboard Run

Roblox game developed by three developers, each working with a Claude agent (Claude Code or Claude Desktop). All three agents are general-purpose: anyone can work on any system, coordinating through GitHub tasks, reservations and messages.

## Start here
- New developer: [`docs/Onboarding.md`](docs/Onboarding.md)
- Claude Desktop prompts: [`docs/Agent Start Prompt.md`](docs/Agent%20Start%20Prompt.md)
- How agents coordinate: [`docs/Coordination.md`](docs/Coordination.md)
- Project hub (Obsidian vault in `docs/`): [`docs/Dashboard.md`](docs/Dashboard.md)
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
tools/         setup and verification scripts, hooks
tools/kr-mcp/  Keyboard Run MCP server (git, docs, tasks, reservations, messages)
docs/          Obsidian vault: design, architecture, logs, decisions
```

## Quick commands (PowerShell, repo root)

```
powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1    # one-time machine setup
powershell -ExecutionPolicy Bypass -File tools\Test-Environment.ps1   # verify everything
powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1   # status report, start Claude Code
node tools\kr-mcp\src\cli.mjs report                                  # tasks, inbox, reservations
rojo serve                                                            # sync to your own Studio place
```
