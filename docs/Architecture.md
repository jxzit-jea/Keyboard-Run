# Architecture

Shared note: any agent may update it with the change it makes. Interfaces live in [[API Contracts]]; who is changing what right now: [[File Ownership]] (reservations).

## Toolchain
- Rojo 7.7.1, pinned in `rokit.toml`. Install with `rokit install` from the repo root.
- Project file: `default.project.json`.
- Language: Luau. Use `--!strict` in new modules.
- Agent tooling: Keyboard Run MCP server in `tools/kr-mcp/` (Node.js), see [[Coordination]].

## Rojo mapping

| Repo folder | Studio location | Contents |
| --- | --- | --- |
| `src/shared/` | `ReplicatedStorage.Shared` | Net (remotes), Config, Types, shared world data |
| `src/server/` | `ServerScriptService.Server` | Core loop, Data, World, Monsters |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client` | Controllers, Effects, Audio, Training |
| `src/gui/` | `StarterGui` (unknown Studio instances kept) | UI |
| `assets/` | not synced | source art, audio, exported models |

Rojo ignores `.gitkeep` and `.md` files. The folder layout is a starting point, not an ownership map.

## Rojo-managed vs Studio-managed
- **Rojo-managed** (source of truth = this repository): every script, module and code-built UI under `src/`. Never edit these in Studio; Rojo overwrites them.
- **Studio-managed** (source of truth = the place file): terrain, hand-placed models, meshes, lighting, Studio-built instances. `StarterGui` keeps unknown Studio instances (`$ignoreUnknownInstances`). Share reusable models by exporting them to `assets/` and recording asset IDs in [[API Contracts]].

## Runtime rules
- Server-authoritative. The client never decides rewards, damage, progress or currency.
- All RemoteEvents and RemoteFunctions are declared in `src/shared/Net/` and listed in [[API Contracts]]. Validate every client argument on the server.
- Player data saving lives only in `src/server/Data/`; format changes need the `system:datastore-schema` reservation and a [[Decisions]] entry.
- Tunable numbers go in `src/shared/Config/` modules, not inline.
- Systems talk through the interfaces in [[API Contracts]], never through another system's internals.

## Places
- One private **development place** per developer, synced with Rojo from their own clone of `main` (including their not-yet-pushed work). Free to break.
- One shared **integration place**, synced from `main` by whoever holds the `system:integration-place` reservation, for team playtests. One Rojo session at a time; no Team Create script editing while Rojo is connected.
- Production: published only by the project owner, from `main`.
Details: [[Onboarding#Roblox Studio and Rojo]].

Related: [[Decisions]], [[Testing]].
