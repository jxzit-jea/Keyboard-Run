# Keyboard Run

Roblox game developed by three developers, each working with a Claude agent.

| Agent | Area |
| --- | --- |
| 1 (lead) | Core architecture, server gameplay, data saving, networking, integration, releases |
| 2 | World design, keyboard terrain, stage generation, monsters, models, environment effects |
| 3 | UI, training systems, client effects, audio, animations, player experience |

## Start here
- New developer: [`docs/Onboarding.md`](docs/Onboarding.md)
- Project hub (Obsidian vault in `docs/`): [`docs/Dashboard.md`](docs/Dashboard.md)
- How we work: [`CONTRIBUTING.md`](CONTRIBUTING.md)
- Agent rules: [`CLAUDE.md`](CLAUDE.md)

## Layout

```
src/server   ServerScriptService.Server
src/client   StarterPlayer.StarterPlayerScripts.Client
src/shared   ReplicatedStorage.Shared
src/gui      StarterGui
assets/      source art and audio (not synced)
tests/       tests
tools/       PowerShell setup, sync, log and message scripts
docs/        Obsidian vault: design, architecture, tasks, logs, inboxes
```

## Quick commands (PowerShell, repo root)

```
powershell -ExecutionPolicy Bypass -File tools\Setup-Developer.ps1    # one-time machine setup
powershell -ExecutionPolicy Bypass -File tools\Start-DevSession.ps1   # status, inbox, start Claude
powershell -ExecutionPolicy Bypass -File tools\Test-Environment.ps1   # verify everything
rokit install                                                         # pinned Rojo
rojo serve                                                            # sync to your own Studio place
```
