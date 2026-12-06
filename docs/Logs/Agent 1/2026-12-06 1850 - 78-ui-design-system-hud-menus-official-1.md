---
agent: Agent 1
date: 2026-12-06T18:50:13+00:00
task: #78 UI design system + HUD/menus, official 14-animal registry, Hamster/Lion/T-Rex prototypes, giant-ready rings, size lineup, pack mesh upload
branch: main
---
# #78 UI design system + HUD/menus, official 14-animal registry, Hamster/Lion/T-Rex prototypes, giant-ready rings, size lineup, pack mesh upload

- Agent: [[Agents/Agent 1|Agent 1]]
- Date and time: 2026-12-06T18:50:13+00:00
- Branch: `main`

## Changes implemented
User request: owner brief "UI development, animal production and world scaling" plus "yes upload them" (pack meshes). Built: Theme/Kit/AnimalPreview UI modules; HUD with Animals, Skins, Shop, Rebirth, Ranks, Wheel, Settings menus (unavailable features marked SOON / IN DESIGN / NOT ON SALE, no fake systems, no invented ids or prices); 14-animal registry (Legacy Mouse/Wolf/Gorilla hidden) with size convention and unlock rules (D-018); server Ownership snapshot validating ChooseAnimal; Hamster, Lion, T-Rex box-rig prototypes with 5 clips each; camera min zoom by length; AnimalPicker removed. Studio: rings rescaled 1.8x to 72-stud canvases, stands moved, 57 own decor objects deleted, 8 loose trees moved; SizeComparison lineup at z 420; 34 UI icons uploaded; Lion and Gorilla treadmill + Bamboo pull-up meshes uploaded via 3D Importer into ServerStorage.PackMeshes. Docs: Animal Registry, UI Design System, API Contracts (ChooseAnimal v2, progression snapshot, UI modules), Decisions D-018, Asset Registry, Testing, Changelog, Project State milestone (gate untouched). Tools: keyboard-run MCP, Roblox Studio MCP, computer-use (3D Importer), lihfolk-stud-voxel pipeline, rojo.

## Files modified
- `Untitled 1.md`
- `assets/Animals/Hamster/hamster.py`
- `assets/Animals/Hamster/out/Hamster/Hamster.blend`
- `assets/Animals/Hamster/out/Hamster/HamsterClips.luau`
- `assets/Animals/Hamster/out/Hamster/HamsterData.luau`
- `assets/Animals/Hamster/out/Hamster/hamster.json`
- `assets/Animals/Hamster/out/Hamster/loop.gif`
- `assets/Animals/Hamster/out/Hamster/sheet.png`
- `assets/Animals/Lion/lion.py`
- `assets/Animals/Lion/out/Lion/Lion.blend`
- `assets/Animals/Lion/out/Lion/LionClips.luau`
- `assets/Animals/Lion/out/Lion/LionData.luau`
- `assets/Animals/Lion/out/Lion/lion.json`
- `assets/Animals/Lion/out/Lion/loop.gif`
- `assets/Animals/Lion/out/Lion/sheet.png`
- `assets/Animals/TRex/out/TRex/TRex.blend`
- `assets/Animals/TRex/out/TRex/TRexClips.luau`
- `assets/Animals/TRex/out/TRex/TRexData.luau`
- `assets/Animals/TRex/out/TRex/loop.gif`
- `assets/Animals/TRex/out/TRex/sheet.png`
- `assets/Animals/TRex/out/TRex/trex.json`
- `assets/Animals/TRex/trex.py`
- `docs/API Contracts.md`
- `docs/Changelog.md`
- `docs/Decisions.md`
- `docs/Design/Animal Registry.md`
- `docs/Design/Asset Registry.md`
- `docs/Design/UI Design System.md`
- `docs/Project State.md`
- `docs/Testing.md`
- `src/client/Controllers/AnimalAnimate.client.luau`
- `src/client/Controllers/AnimalPicker.client.luau`
- `src/client/UI/HUD.client.luau`
- `src/client/UI/Panels/Animals.luau`
- `src/client/UI/Panels/Extras.luau`
- `src/client/UI/Panels/Rebirth.luau`
- `src/client/UI/Panels/Store.luau`
- `src/server/Core/AnimalService.server.luau`
- `src/server/Core/Ownership.luau`
- `src/shared/Animals/HamsterClips.luau`
- `src/shared/Animals/HamsterData.luau`
- `src/shared/Animals/LionClips.luau`
- `src/shared/Animals/LionData.luau`
- `src/shared/Animals/TRexClips.luau`
- `src/shared/Animals/TRexData.luau`
- `src/shared/Config/AnimalSizes.luau`
- `src/shared/Config/Animals.luau`
- `src/shared/UI/AnimalPreview.luau`
- `src/shared/UI/Kit.luau`
- `src/shared/UI/Theme.luau`
- `tools/studio/SyncFromRbxasset.luau`
- `tools/studio/sync.project.json`

## Tests performed
rojo build default.project.json; Studio playtests (HUD, Animals menu, profile, equip T-Rex, camera); owner's own playtest; registry key safety check; world bounding boxes of lineup; ContentProvider:PreloadAsync on 17 uploaded MeshParts; Studio output for errors; save_place.

## Test results
rojo build PASS. HUD and profile first FAIL then PASS after fixes (overlap; text size; owned-before-dev). Equip T-Rex PASS (HRP 3.9 x 6.3 x 10.2). Animals["Sizes"] FAIL then PASS (metatable removed). Mesh preload 17/17 Success. No script errors. Place saved, Team Create version 43. Not tested: phone/gamepad, two players, fights in the new rings, Skins/Shop/Ranks/Wheel/Settings/Rebirth panels by eye.

## Dependencies
Ownership attributes are session-only until the DataStore layer (Roadmap P3). Uploaded meshes are on the owner's account only.

## Blockers
Gameplay gate still closed (owner's switch). Owner decisions: rarities/prices, T-Rex unlock type, Dragon gamepass id, rebirth reset rules, wheel table. TrainingProps grips use fore/leg bones, so T-Rex would hold weights with legs (noted, not fixed).

## Next actions
Owner reviews the three prototypes, sizes and ring scale; then the remaining 11 animals from the same pipeline. Place uploaded pack meshes on map machines if wanted. Fight UI once combat is approved. Data layer to persist Owned/Wins/Money.
