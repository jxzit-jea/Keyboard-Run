# Architecture

Owner: Agent 1. Interfaces between areas live in [[API Contracts]]; file owners in [[File Ownership]].

## Toolchain
- Rojo 7.7.1, pinned in `rokit.toml`. Install with `rokit install` from the repo root.
- Project file: `default.project.json`.
- Language: Luau. Use `--!strict` in new modules.

## Rojo mapping

| Repo folder | Studio location | Owner |
| --- | --- | --- |
| `src/shared/` | `ReplicatedStorage.Shared` | shared, see [[File Ownership]] |
| `src/server/` | `ServerScriptService.Server` | Agent 1, Agent 2 subfolders |
| `src/client/` | `StarterPlayer.StarterPlayerScripts.Client` | Agent 3 |
| `src/gui/` | `StarterGui` (unknown Studio instances kept) | Agent 3 |
| `assets/` | not synced: source art and audio | per subfolder |

Rojo ignores `.gitkeep` and `.md` files.

## Runtime rules
- Server-authoritative. The client never decides rewards, damage, progress or currency.
- All RemoteEvents and RemoteFunctions are declared in `src/shared/Net/` (Agent 1) and listed in [[API Contracts]]. Validate every client argument on the server.
- Player data saving lives only in `src/server/Data/` (Agent 1).
- Tunable numbers go in `src/shared/Config/` modules, not inline.
- Cross-area calls go through the module interfaces in [[API Contracts]], never through another area's internals.

## Places
- One shared **integration place**, synced from `develop` by Agent 1 only.
- One private **development place** per developer, synced from their own feature branch.
- Never connect two Rojo sessions to the same Team Create place. Never publish to production without a release on `main`.
Details: [[Onboarding#Roblox Studio and Rojo]].

Related: [[Decisions]], [[Testing]].
