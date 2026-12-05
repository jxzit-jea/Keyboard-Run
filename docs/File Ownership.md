# File Ownership

Rules for all agents:
- Edit only paths your agent owns.
- **Shared** paths: send a message to every affected owner and wait for agreement before editing. Record interface changes in [[API Contracts]].
- Need a change in another agent's path: message the owner ([[Messages/Agent 1/README|inboxes]]) or open an issue with their `agent-N` label. Do not edit it yourself.
- New folder not listed here: ask Agent 1 to add it before committing files there.

## Registry

| Path | Owner | Notes |
| --- | --- | --- |
| `CLAUDE.md`, `.claude/` | Agent 1 | shared agent rules; propose changes by message |
| `tools/` | Agent 1 | sync and setup scripts |
| `default.project.json`, `rokit.toml` | Agent 1 | Rojo and toolchain |
| `.github/` | Agent 1 | templates |
| `src/server/Core/` | Agent 1 | game loop, server gameplay |
| `src/server/Data/` | Agent 1 | data saving |
| `src/shared/Net/` | Agent 1 | remotes and networking |
| `src/server/World/` | Agent 2 | keyboard terrain, stage generation, environment effects |
| `src/server/Monsters/` | Agent 2 | monster behaviour |
| `src/shared/World/` | Agent 2 | world data read by client and server |
| `assets/models/`, `assets/terrain/` | Agent 2 | models and world art |
| `src/client/` | Agent 3 | controllers, effects, audio, training, animations |
| `src/gui/` | Agent 3 | all UI |
| `assets/ui/`, `assets/audio/`, `assets/animations/` | Agent 3 | UI art, sound, animations |
| `src/shared/Config/` | **Shared** | each agent owns its own module file inside |
| `src/shared/Types/` | **Shared** | coordinate first |
| `tests/` | each agent for its own area | |

## Vault (`docs/`)

| Note | Owner |
| --- | --- |
| [[Dashboard]], [[Project State]], [[Changelog]], [[Decisions]], [[Architecture]], [[Onboarding]], this note | Agent 1 |
| [[Game Design]] | project owner, recorded by Agent 1 |
| [[API Contracts]], [[Known Bugs]], [[Testing]], [[Active Tasks]] | shared: edit your own entries only |
| `Agents/Agent N.md`, `Logs/Agent N/` | Agent N |
| `Messages/Agent N/` | anyone may **add** a new file; only Agent N changes status |
