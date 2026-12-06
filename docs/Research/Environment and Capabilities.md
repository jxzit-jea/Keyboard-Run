# Environment and Capabilities

Audit of the tools available to the Beast Evolution project. Each agent's computer differs: this note records what was **verified** on a given computer and date. Other agents add their own column or section when they audit theirs.

Related: [[Project State]], [[Asset Registry]], [[Onboarding]], [[Troubleshooting]].

## Agent 1 computer (audited 2026-12-06)
Status legend: **working** = a real call succeeded; **installed** = present on disk, not exercised; **not connected** = tool exists, call failed; **not available** = no tool on this computer.

### Collaboration and source control
| Tool | Status | Evidence |
|---|---|---|
| keyboard-run MCP (`tools/kr-mcp`) | working | `get_project_context`, `create_task` (#65), `register_agent`, `reserve_files` (#66) succeeded |
| Git | working | git 2.56.0, on `main`, 0 ahead / 0 behind `origin/main` |
| GitHub CLI | working | gh 2.106.1, logged in as the repository owner account |
| GitHub Desktop | installed | `%LOCALAPPDATA%\GitHubDesktop\GitHubDesktop.exe` present |
| Rojo / Rokit | working | rojo 7.7.1 (pinned in `rokit.toml`), rokit 1.2.0 |
| Node.js | working | v24.22.0 (runs the MCP server) |
| Python | installed | 3.14.0 |
| Obsidian vault | working | `docs/` read and written as Markdown; Obsidian app itself not checked |
| Claude Code | working | this session |

### Roblox
| Tool | Status | Evidence |
|---|---|---|
| Roblox Studio | installed, running | 3 version folders under `%LOCALAPPDATA%\Roblox\Versions` |
| Roblox Studio MCP | working | `list_roblox_studios` found one Studio in Edit mode; read-only `execute_luau` inventory succeeded |
| Connected place | see below | "ROCK, PAPER,SCISSOR, GROW", placeId 122567182970660, universeId 10781420949, saved to cloud |
| Studio MCP generation tools (`generate_mesh`, `generate_texture`, `generate_material`, `generate_avatar`, `generate_animation`) | listed, not exercised | Not called: they may consume generation quota; use only for approved asset work |

**Connected place contents (read-only, 2026-12-06):** Workspace has a Baseplate, a "SportsCar" model (433 descendants, `DriveController` script, two "K3YB RUN" labels), a "GreenTree" model, and non-empty Terrain. ReplicatedStorage, ServerScriptService, ServerStorage, StarterGui, StarterPack, SoundService: empty. Lighting: Sky, SunRays, Atmosphere, Bloom, DepthOfField. Nothing was changed. The place name still says Rock Paper Scissors; renaming the experience is the owner's call.

### 3D, art and design
| Tool | Status | Evidence |
|---|---|---|
| Blender | installed | Blender 5.2 under `C:\Program Files\Blender Foundation` (not on PATH) |
| Blender MCP | not connected | `get_objects_summary`: "Cannot connect to Blender at localhost:9876". Start Blender with the MCP add-on to use it |
| Meshy | not available as MCP | Only Meshy skills are installed (`meshy-3d-agent:*`); no Meshy MCP tools. Meshy needs an account and credits: owner approval first |
| Figma MCP | listed | Tools present, not exercised. A second Figma plugin server needs `/mcp` authorization |
| Canva MCP | listed | Tools present (incl. image generation), not exercised |
| Image generation | listed | Figma `generate_image`, Canva `generate-image`, Studio `generate_texture`: not used (credits, licensing review) |
| LihFolk Vault V2 | working | 1,300+ notes in `docs/LihFolk Vault V2/`; used for combat, hitbox, data and leaderboard guidance |
| LihFolk skills (`lihfolk:*`, `roblox-dev:*`) | available | Systems, UI kit, VFX, audit and asset-pack skills; not run this session |
| LihFolk Asset Pack | not verified | Location not configured on this computer; check with `lihfolk:assets` |
| Owner packs (stud voxel, treadmills, pull-up bars, icons) | installed 2026-12-06 | Extracted to `Documents/LihFolk Packs/`; skills `lihfolk-stud-voxel` and `folk-treadmills` copied to `~/.claude/skills/` (listed from the next session). Licenses and what loads: [[Asset Registry#Packs 2026-12-06 (Agent 1)]] |
| vfxmith (`vfxmith:*`) | working | Texture shortlist and pro-effect references used for the clash burst ([[VFX]]) |
| Studio `insert_asset` / `CreateMeshPartAsync` | limited | Mesh ids owned by another creator fail (404 / "Failed to load mesh asset"); local GLB and `.rbxm` files cannot be loaded by MCP: a person uses the 3D Importer or drags the file in |

### Research
| Tool | Status | Evidence |
|---|---|---|
| Web search | working | Used for [[Market Research]] |
| Built-in browser, Claude in Chrome | listed | Not needed this session |

## What needs action
- **Owner:** decide whether to rename the Studio experience and place (currently "ROCK, PAPER,SCISSOR, GROW").
- **Owner:** decide whether Meshy or other paid generation is approved, and on which account.
- **Agent 1 computer:** start Blender with the MCP add-on before Blender work.
- **Agents 2 and 3:** audit their computers and add a section here (Claude Free: Filesystem MCP + keyboard-run; Studio MCP and Blender MCP may differ).
