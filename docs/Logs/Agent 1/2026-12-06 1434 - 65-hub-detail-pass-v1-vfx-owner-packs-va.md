---
agent: Agent 1
date: 2026-12-06T14:34:16+00:00
task: 65 hub detail pass v1, VFX, owner packs, vault gaps
branch: main
---
# 65 hub detail pass v1, VFX, owner packs, vault gaps

- Agent: [[Agents/Agent 1|Agent 1]]
- Date and time: 2026-12-06T14:34:16+00:00
- Branch: `main`

## Changes implemented
User request (summary): save the Studio place; analyse the vault and add what is missing; research inspiration online for more detail and good VFX using the skills; analyse the 4 zips the owner sent (stud voxel pack, treadmill skill + asset pack, pull-up bar pack, icon pack), install them and use the skills. Objective: richer hub greybox and first effects without gameplay code (gate still closed).

Studio (place 122567182970660, Team Create, Studio-managed, saved as versions 19 and 21):
- ReplicatedStorage.VFX.Clash: clash burst template (flash, lens star, ring, 18 streaks, 10 sparks, 6 stud cubes, flash light), all Rate 0 with EmitCount, Duration 0.4.
- Workspace.Map.FX: 44 ambient emitters in 10 zone folders, holders tagged AmbientFX (rebirth shrine aura, wheel coins, grove butterflies/petals/hearts, Rampage brazier flames/embers/haze, ring sparkle and gate rays, treadmill streaks, rack motes, shop coins/gems, board twinkle, spawn sparkle).
- Workspace.Map.Detail: 5 ring stands, 4 ring light gantries with SpotLights, 13 Rampage braziers replacing bare neon torch cubes, grove bridge, 4 spawn flags, 220 grass tufts; Decor lamps got cages and lights.

Packs: extracted to Documents/LihFolk Packs (outside the repo); skills lihfolk-stud-voxel and folk-treadmills installed in ~/.claude/skills. Pack files not committed (treadmill license forbids redistribution; others have no license file).

Vault: new Design/VFX.md and Topic Index.md; Asset Registry (packs, licenses, what loads), World Art and UI section 7 (detail pass + research with sources), Testing results, Troubleshooting (black screenshots, unloadable meshes), Environment and Capabilities, Dashboard, Changelog, Project State milestone.

Research: web search on simulator hub design, boxing arena venues, Roblox particle performance (sources in World Art and UI section 7 and VFX). Tools: Roblox Studio MCP (execute_luau, insert_asset, save_place), vfxmith compose.py + texture shortlist, WebSearch, keyboard-run MCP, Bash. Files inspected: the pack SKILL/README/LICENSE files, PullupRig, TreadmillRig, PullupEffects, PullupVFX, upload_ids.json, vfx_image_ids.json. Decisions: use the pack VFX image ids (they load) and Studio parts; do not use the pack mesh ids (they do not load); leave GLB import to a person.

## Files modified
- `docs/Design/VFX.md`
- `docs/Topic Index.md`
- `docs/Design/Asset Registry.md`
- `docs/Design/World Art and UI.md`
- `docs/Testing.md`
- `docs/Troubleshooting.md`
- `docs/Dashboard.md`
- `docs/Research/Environment and Capabilities.md`
- `docs/Changelog.md`
- `docs/Project State.md`

## Tests performed
Data-only checks in Studio Edit mode (no playtest, no gameplay code): texture preload for all 20 effect textures; CreateMeshPartAsync and insert_asset on a pull-up mesh id; emitter/light counts on the clash template; particle budget sum; GetPartsInPart overlap audit of new collidable parts; downward raycasts under braziers; ray-checked grass placement; save_place; wikilink check of the edited notes; gate line still reads no.

## Test results
Textures: 20/20 load after fixing 5 ids missing the rbxassetid:// prefix. Pull-up mesh ids: fail (404 / Failed to load mesh asset). Clash template: 6 emitters + 1 light, PASS. Budget ~234 particles/s island-wide, ~294 alive max. Overlaps: only intended contacts. Braziers: first build floated 11 studs, fixed with stands to the ground (stands pass through wall seams). Grass: 220 placed on bare ground. Map now 1,910 parts, 708 shadow casters, 39 lights. Saved: version 21. Links: all new links resolve. Not checked by eye: screen_capture still returns black frames.

## Dependencies
Owner references for the final look; owner decision on uploading pack meshes; an agent with a visible Studio viewport to review the effects.

## Blockers
Gameplay gate closed (owner approval). Treadmill and pull-up meshes need a person to import GLBs (3D Importer) or the owner to upload them under the group. Screenshots black on this computer, so composition and effect sizes are unverified.

## Next actions
1. Someone with a visible viewport plays the clash burst and walks the hub, then tunes sizes and light levels. 2. Import the treadmill and pull-up kits for the gyms. 3. Build stud-voxel props (trees, rocks, lamps, fences) in Blender with the pack and import them. 4. Owner reviews Phase 0 and opens the gameplay gate.
