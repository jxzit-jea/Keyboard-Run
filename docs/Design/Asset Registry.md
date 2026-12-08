# Asset Registry

Every asset the project uses or may use: source, license, state. Any agent adds rows. Status: `usable`, `needs work`, `reference only`, `unsuitable`, `unknown license`.

Related: [[World Art and UI]], [[Environment and Capabilities]].

## Inventory 2026-12-06 (Agent 1)
Historical pre-production snapshot. The empty-source findings below predate the later Animal models and Studio detail passes recorded further down this page; they are not the current inventory.
Scope searched: the repository (`assets/`, `src/`), the Studio place connected on Agent 1's computer (read-only). Personal folders outside the project were not scanned.

| Asset | Location | Format | Origin / license | Purpose | Quality | Rig / anim | Status |
|---|---|---|---|---|---|---|---|
| (none) | `assets/` | — | — | — | — | — | Folder holds only README |
| (none) | `src/` | — | — | — | — | — | Only `.gitkeep` placeholders, no code |
| SportsCar | Studio place "ROCK, PAPER,SCISSOR, GROW", Workspace.Model | Roblox Model (206 parts, `DriveController` script, "K3YB RUN" labels) | Unknown; likely a Toolbox model from Keyboard Run testing | None for Beast Evolution | — | VehicleSeat, hinge wheels | unsuitable, unknown license |
| GreenTree | same place, Workspace.Model | Roblox Model | Unknown | Possible hub decoration | Not inspected | — | unknown license |
| Baseplate, Terrain, Lighting (Sky, Atmosphere, Bloom, SunRays, DoF) | same place | Studio defaults | Roblox defaults | Test environment | — | — | usable for tests |
| LihFolk Vault V2 `_assets` | `docs/LihFolk Vault V2/_assets` | Images for notes | CC BY 4.0 (vault license) | Documentation only | — | — | reference only |
| Hub greybox v0 (`Workspace.Map`) | Studio place 122567182970660 | Roblox parts, studded surfaces | Built by Agent 1 (original) | Whole hub layout | 932 parts, no textures | none | needs work (placeholder art) |
| Archive_KeyboardRun (Baseplate, SportsCar, GreenTree) | same place, `ServerStorage.Archive_KeyboardRun` | Roblox Models | unknown | none | — | — | unsuitable, kept for history |
| Owner reference screenshots (5) | Shared in chat 2026-12-06, not stored | PNG | Screenshots of a third-party Roblox game | Style reference | — | — | reference only, do not copy |

**Result:** no existing animal models, skins, rigs, animations, textures, audio or UI assets. Everything for Beast Evolution must be created.

## Not yet checked
## Packs 2026-12-06 (Agent 1)
Four packs the owner gave Agent 1 on 2026-12-06 and stated are trusted. Extracted on Agent 1's computer only, in `Documents/LihFolk Packs/` (outside the repository). **The pack files are not committed**: the treadmill license forbids redistribution, and the others carry no license. The two skills are installed in Agent 1's `~/.claude/skills/`. Other agents get them from the owner, not from git.

| Pack | Contents | License | What works in our place | Status |
|---|---|---|---|---|
| LihFolk Stud Voxel Pack (`lihfolk-stud-voxel` skill) | Headless Blender pipeline for stud/voxel critters, bosses, buildings, props and terrain; 25 examples (duck, fox, red panda, rhino, mammoth, croc, dragon...), prop builder (Oak, Pine, Bush, Rocks, Well, Lamp, Fence, Gym...), Roblox Luau builder/animator references | no license file | Outputs are GLB files: they need Studio's 3D Importer or an upload. Studio MCP cannot import local files | usable as a pipeline; prototype animals start from its critter rig |
| folk-treadmills (skill + asset pack) | 512 treadmill kit GLBs (rigged, animated parts), `treadmill_set.blend`, Luau rig/animator/VFX modules, VFX textures, belt images | proprietary: use in our own games allowed, output is ours, **no redistribution** of the skill files | Meshes not uploaded: needs a 3D Importer pass by a person | usable after import |
| Folk Pull-up Bar Pack | 50 bars (Common to Secret) as `FolkPullupPack.rbxm`, kit GLBs, Luau modules (rig, animator, VFX, player pose), 43 VFX textures | no license file | The 43 VFX image ids **load** in our place and are used in [[VFX]]. The 50 mesh ids **do not** (fetch fails / 404), so the `.rbxm` meshes will likely not show either: re-import the GLBs | VFX textures in use; meshes need import |
| FOLK Icon Pack | 256 px PNG icons: Currency and Items (691), Eggs (150), Emojis (224), Keyboard Keys (1825), Menu and Controls (514), Ranks (727) | Ranks and Keyboard Keys: CC0 (RhosGFX). Other folders: **no license**, check before release | Not uploaded yet; for the UI pass | Ranks and keys usable; others unknown license |

Items built in Studio from them:
| Asset | Location | Source | Status |
|---|---|---|---|
| Clash burst template | `ReplicatedStorage.VFX.Clash` | Agent 1, vfxmith texture shortlist + pack `cube` image | needs work (not checked by eye) |
| Ambient zone effects (44 emitters) | `Workspace.Map.FX` | Agent 1, pull-up pack VFX images | needs work (not checked by eye) |
| Detail pass v1 (stands, ring light gantries, braziers, lamp cages, bridge, flags, 220 grass tufts) | `Workspace.Map.Detail` | Agent 1, original parts | needs work (placeholder art) |
| Treadmills I-V (animal head arches), pull-up bars I-V, weight rack dressing, ring `DetailV2`, flowers, benches, butterflies, Animal Hall showcase | `Map.SpeedGym`, `Map.StrengthGym`, `Map.Rings.*.DetailV2`, `Map.Detail.{Flowers,Benches,Butterflies}`, `Map.AnimalHall.Displays` | Agent 1, original parts; VFX textures from the pull-up pack ids | prototype (checked by eye, owner review) |
| Pull-up pack kit and scripts | `ServerStorage.PullupKit`, `ReplicatedStorage.Pullup*`, `StarterPlayerScripts.PullupAnimator/PullupVFX`, `ServerStorage.PackExtras_NotRunning` | Folk Pull-up Pack `.rbxm` | meshes do not load (author-owned ids); inert until re-uploaded |

## Animal models
| Name | Location | Format | Origin / license | Animal | Size | Rig / clips | Status |
|---|---|---|---|---|---|---|---|
| Mouse starter | `assets/Animals/Mouse/` (source, sheet, gif, Data/Clips Luau, .blend); runtime copy `src/shared/Animals/MouseData|Clips.luau`; AnimalHall Pedestal1 | stud-voxel box rig: one studded Part per box | Original, Agent 1, made with the `lihfolk-stud-voxel` skill (output is ours) | Mouse, tier 1 | 77 boxes, ~3.3 studs | 14 bones, Motor6Ds; Idle, Walk, Attack, Hit, Win | needs work (starter, owner review) |
| Wolf starter | `assets/Animals/Wolf/`; `src/shared/Animals/Wolf*.luau`; Pedestal7 | same | same | Wolf, tier 4 | 85 boxes, ~8.6 studs | 13 bones; same clips | needs work (starter, owner review) |
| Gorilla starter | `assets/Animals/Gorilla/`; `src/shared/Animals/Gorilla*.luau`; Pedestal9 | same | same | Gorilla, tier 5 | 68 boxes, ~11.2 studs | 10 bones; same clips | needs work (starter, owner review) |
| Hamster prototype | `assets/Animals/Hamster/` (hamster.py, out/); `src/shared/Animals/HamsterData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Hamster, Tiny | 63 boxes / 756 tris, 2.8 studs tall | 11 bones; Idle, Walk, Attack, Hit, Win | prototype (owner review) |
| Lion prototype | `assets/Animals/Lion/`; `src/shared/Animals/Lion*.luau` | same | same | Lion, Medium | 79 / 948, 6.7 studs | 13 bones; same clips | prototype (owner review) |
| T-Rex prototype | `assets/Animals/TRex/`; `src/shared/Animals/TRex*.luau` | same | same | T-Rex, Colossal | 92 / 1104, 12.3 studs | 11 bones; same clips | prototype (owner review) |

| Penguin v1 | `assets/Animals/Penguin/` (penguin.py, out/); `src/shared/Animals/PenguinData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Penguin, Small | 61 / 732, 3.4 studs tall | 8 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Turtle v1 | `assets/Animals/Turtle/` (turtle.py, out/); `src/shared/Animals/TurtleData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Turtle, Small | 67 / 804, 2.0 studs tall | 9 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Monkey v1 | `assets/Animals/Monkey/` (monkey.py, out/); `src/shared/Animals/MonkeyData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Monkey, Small | 59 / 708, 4.5 studs tall | 12 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Cheetah v1 | `assets/Animals/Cheetah/` (cheetah.py, out/); `src/shared/Animals/CheetahData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Cheetah, Medium | 91 / 1092, 4.7 studs tall | 13 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Tiger v1 | `assets/Animals/Tiger/` (tiger.py, out/); `src/shared/Animals/TigerData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Tiger, Medium | 94 / 1128, 6.0 studs tall | 13 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Crocodile v1 | `assets/Animals/Crocodile/` (crocodile.py, out/); `src/shared/Animals/CrocodileData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Crocodile, Medium | 116 / 1392, 2.5 studs tall | 11 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Bear v1 | `assets/Animals/Bear/` (bear.py, out/); `src/shared/Animals/BearData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Bear, Large | 60 / 720, 8.1 studs tall | 11 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Bison v1 | `assets/Animals/Bison/` (bison.py, out/); `src/shared/Animals/BisonData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Bison, Large | 53 / 636, 8.7 studs tall | 9 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Elephant v1 | `assets/Animals/Elephant/` (elephant.py, out/); `src/shared/Animals/ElephantData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Elephant, Giant | 77 / 924, 10.4 studs tall | 13 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Mammoth v1 | `assets/Animals/Mammoth/` (mammoth.py, out/); `src/shared/Animals/MammothData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Mammoth, Giant | 86 / 1032, 11.8 studs tall | 13 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |
| Dragon v1 | `assets/Animals/Dragon/` (dragon.py, out/); `src/shared/Animals/DragonData|Clips.luau` | stud-voxel box rig | Original, Agent 1 (`lihfolk-stud-voxel`) | Dragon, Giant | 137 / 1644, 10.6 studs tall | 16 bones; Idle, Walk, Attack, Hit, Win | v1 (owner review) |

UI icons (Codex pack, `assets/ui-icons`, `assets/rarity`) uploaded 2026-12-06 by Agent 1 through Studio; the ids live in `src/shared/UI/Theme.luau` (34 images).

Details: [[Animals and Training#7. Starter models (built 2026-12-06)]], [[Animal Registry]].

## Not yet checked
- Agents 2 and 3 computers and any Studio places they have.
- The LihFolk Asset Pack (if installed: `lihfolk:assets`); check its license per item before use.
- The owner's Roblox inventory / group assets.
- Whether the owner can upload the pull-up and treadmill meshes under the group, so all three agents see them.

## Pack meshes uploaded 2026-12-06 (Agent 1, owner's account, #78)
Uploaded with Studio's 3D Importer on the owner's go-ahead; creator = the owner's account (no group was offered). Stored in Studio `ServerStorage.PackMeshes` (not placed on the map yet). The kits' GLBs all share the scene name `TreadmillSet`, so copies with the file name as scene name were imported (geometry unchanged). License: the LihFolk pack license allows use inside our own game; do not share or redistribute the kit files or meshes outside it. `ContentProvider:PreloadAsync` on the 17 MeshParts: all Success.

| Set | Mesh asset ids |
|---|---|
| Lion treadmill | Lion 114702655841953, LionBelt 121951343468897, LionHead 75913176605940, LionHeadLids 129194507013099, LionRoller 124489346308229, LionTail 94089227491861, glow 85383076734965 |
| Gorilla treadmill | Gorilla 96676347187158, GorillaArmL 107523884736910, GorillaArmR 99068741664830, GorillaBelt 107329235076599, GorillaHead 115763755957016, GorillaHeadLids 72428206672574, GorillaRoller 91061982589892, glow 85383076734965 |
| Bamboo pull-up bar | Bamboo 101322757349217, BambooBar 72678845239146, BambooChime 78893421130447, glow 122537528614635 |

The older `ServerStorage.PullupKit` (187 models) still points at the pack author's ids, which do not load here.

## Template for new rows
`| Name | path or asset id | format | creator + license | animal / system | tris, texture size | rig family, clips | status |`

## Original graphics pack — Codex, 2026-12-06

| Collection | Source/export paths | Provenance | Status |
|---|---|---|---|
| 63 UI symbols, 158 variants | `assets/ui-icons/*.svg`, `*.png` | Original vector paths, Codex | Foundation; not uploaded or tested in live UI |
| 4 icons, 6 paired thumbnails | `assets/game-icons/`, `assets/thumbnails/` | Native renders of project Mouse/Wolf/Gorilla; original layout | Owner review; staged concepts |
| 3 logos, 18 banner exports | `assets/branding/`, `assets/banners/` | Original editable vector compositions | Provisional branding/templates |
| 7 rarity families, 49 layers | `assets/rarity/` | Original silhouettes, numerals and cards | Static treatments; animation not integrated |
| Editable scene and generators | `assets/source-files/`, `assets/renders/` | Existing authorized animal sources + exported Studio primitives | Textures packed in `.blend`; no source animal changed |

The authoritative per-export inventory is `assets/branding/manifest.json` (244 entries). Roblox IDs remain null. See [[Graphical Asset Inventory]] and [[Graphical Style Guide]].

## Discovery artwork — 6 December 2026

Three square PNG icons and three wide JPEG thumbnails for the Roblox Home feed and game detail page. Built-in ImageGen used the project's animal and gym renders as references. The 512 px icons and 1920 × 1080 thumbnails have been reviewed at feed size. Original raster masters, prompts, export sizes, and alt text accompany the artwork. Owner selection and Roblox upload are pending. [Gallery](../../assets/branding/discovery/index.html) · [Manifest](../../assets/branding/discovery/manifest.json)
| Dash icon | `assets/ui-icons/dash__normal.svg`, `dash__mono.svg`, `.png` (128 px) | Original vector paths, Agent 1, 2026-12-08 (#86), same style as the Codex set | Uploaded `rbxassetid://105808061346591` (256 px), `Theme.Icon.Dash` |
