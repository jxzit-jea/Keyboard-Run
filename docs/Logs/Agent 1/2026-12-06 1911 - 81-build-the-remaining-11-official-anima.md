---
agent: Agent 1
date: 2026-12-06T19:11:51+00:00
task: #81 Build the remaining 11 official animals
branch: main
---
# #81 Build the remaining 11 official animals

- Agent: [[Agents/Agent 1|Agent 1]]
- Date and time: 2026-12-06T19:11:51+00:00
- Branch: `main`

## Changes implemented
User approved the Hamster/Lion/T-Rex standard and asked to build all 11. Built Penguin, Turtle, Monkey, Cheetah, Tiger, Crocodile, Bear, Bison, Elephant, Mammoth and Dragon as stud-voxel box rigs (original designs, 53-137 boxes, 8-16 bones, clips Idle/Walk/Attack/Hit/Win), copied Data/Clips to src/shared/Animals, registered Model, measured BuildHeight, NoStud and measured Shape in Animals.luau. Bipeds/primates use fore.* front limbs; TrainingProps and TrainingService now look for fore, then arm, then leg (fixes T-Rex gripping weights with its legs). Docs: Animal Registry (roster, measurements, pipeline), Asset Registry, Changelog, Testing. Tools: lihfolk-stud-voxel pipeline (Blender headless), Roblox Studio MCP, keyboard-run MCP, rojo.

## Files modified
- `Untitled 1.md`
- `assets/Animals/Bear/bear.py`
- `assets/Animals/Bear/out/Bear/Bear.blend`
- `assets/Animals/Bear/out/Bear/BearClips.luau`
- `assets/Animals/Bear/out/Bear/BearData.luau`
- `assets/Animals/Bear/out/Bear/bear.json`
- `assets/Animals/Bear/out/Bear/loop.gif`
- `assets/Animals/Bear/out/Bear/sheet.png`
- `assets/Animals/Bear/out/Bear/sheet_r1.png`
- `assets/Animals/Bear/out/Bear/sheet_r2.png`
- `assets/Animals/Bison/bison.py`
- `assets/Animals/Bison/out/Bison/Bison.blend`
- `assets/Animals/Bison/out/Bison/BisonClips.luau`
- `assets/Animals/Bison/out/Bison/BisonData.luau`
- `assets/Animals/Bison/out/Bison/bison.json`
- `assets/Animals/Bison/out/Bison/loop.gif`
- `assets/Animals/Bison/out/Bison/sheet.png`
- `assets/Animals/Bison/out/Bison/sheet_r1.png`
- `assets/Animals/Bison/out/Bison/sheet_r2.png`
- `assets/Animals/Cheetah/cheetah.py`
- `assets/Animals/Cheetah/out/Cheetah/Cheetah.blend`
- `assets/Animals/Cheetah/out/Cheetah/CheetahClips.luau`
- `assets/Animals/Cheetah/out/Cheetah/CheetahData.luau`
- `assets/Animals/Cheetah/out/Cheetah/cheetah.json`
- `assets/Animals/Cheetah/out/Cheetah/loop.gif`
- `assets/Animals/Cheetah/out/Cheetah/sheet.png`
- `assets/Animals/Crocodile/crocodile.py`
- `assets/Animals/Crocodile/out/Crocodile/Crocodile.blend`
- `assets/Animals/Crocodile/out/Crocodile/CrocodileClips.luau`
- `assets/Animals/Crocodile/out/Crocodile/CrocodileData.luau`
- `assets/Animals/Crocodile/out/Crocodile/crocodile.json`
- `assets/Animals/Crocodile/out/Crocodile/loop.gif`
- `assets/Animals/Crocodile/out/Crocodile/sheet.png`
- `assets/Animals/Crocodile/out/Crocodile/sheet_r1.png`
- `assets/Animals/Dragon/dragon.py`
- `assets/Animals/Dragon/out/Dragon/Dragon.blend`
- `assets/Animals/Dragon/out/Dragon/DragonClips.luau`
- `assets/Animals/Dragon/out/Dragon/DragonData.luau`
- `assets/Animals/Dragon/out/Dragon/dragon.json`
- `assets/Animals/Dragon/out/Dragon/loop.gif`
- `assets/Animals/Dragon/out/Dragon/sheet.png`
- `assets/Animals/Dragon/out/Dragon/sheet_r2.png`
- `assets/Animals/Elephant/elephant.py`
- `assets/Animals/Elephant/out/Elephant/Elephant.blend`
- `assets/Animals/Elephant/out/Elephant/ElephantClips.luau`
- `assets/Animals/Elephant/out/Elephant/ElephantData.luau`
- `assets/Animals/Elephant/out/Elephant/elephant.json`
- `assets/Animals/Elephant/out/Elephant/loop.gif`
- `assets/Animals/Elephant/out/Elephant/sheet.png`
- `assets/Animals/Elephant/out/Elephant/sheet_r1.png`
- `assets/Animals/Elephant/out/Elephant/sheet_r2.png`
- `assets/Animals/Mammoth/mammoth.py`
- `assets/Animals/Mammoth/out/Mammoth/Mammoth.blend`
- `assets/Animals/Mammoth/out/Mammoth/MammothClips.luau`
- `assets/Animals/Mammoth/out/Mammoth/MammothData.luau`
- `assets/Animals/Mammoth/out/Mammoth/loop.gif`
- `assets/Animals/Mammoth/out/Mammoth/mammoth.json`
- `assets/Animals/Mammoth/out/Mammoth/sheet.png`
- `assets/Animals/Mammoth/out/Mammoth/sheet_r1.png`
- `assets/Animals/Mammoth/out/Mammoth/sheet_r2.png`
- `assets/Animals/Monkey/monkey.py`
- `assets/Animals/Monkey/out/Monkey/Monkey.blend`
- `assets/Animals/Monkey/out/Monkey/MonkeyClips.luau`
- `assets/Animals/Monkey/out/Monkey/MonkeyData.luau`
- `assets/Animals/Monkey/out/Monkey/loop.gif`
- `assets/Animals/Monkey/out/Monkey/monkey.json`
- `assets/Animals/Monkey/out/Monkey/sheet.png`
- `assets/Animals/Monkey/out/Monkey/sheet_v2.png`
- `assets/Animals/Penguin/out/Penguin/Penguin.blend`
- `assets/Animals/Penguin/out/Penguin/PenguinClips.luau`
- `assets/Animals/Penguin/out/Penguin/PenguinData.luau`
- `assets/Animals/Penguin/out/Penguin/loop.gif`
- `assets/Animals/Penguin/out/Penguin/penguin.json`
- `assets/Animals/Penguin/out/Penguin/sheet.png`
- `assets/Animals/Penguin/penguin.py`
- `assets/Animals/Tiger/out/Tiger/Tiger.blend`
- `assets/Animals/Tiger/out/Tiger/TigerClips.luau`
- `assets/Animals/Tiger/out/Tiger/TigerData.luau`
- `assets/Animals/Tiger/out/Tiger/loop.gif`
- `assets/Animals/Tiger/out/Tiger/sheet.png`
- `assets/Animals/Tiger/out/Tiger/tiger.json`
- `assets/Animals/Tiger/tiger.py`
- `assets/Animals/Turtle/out/Turtle/Turtle.blend`
- `assets/Animals/Turtle/out/Turtle/TurtleClips.luau`
- `assets/Animals/Turtle/out/Turtle/TurtleData.luau`
- `assets/Animals/Turtle/out/Turtle/loop.gif`
- `assets/Animals/Turtle/out/Turtle/sheet.png`
- `assets/Animals/Turtle/out/Turtle/turtle.json`
- `assets/Animals/Turtle/turtle.py`
- `docs/Changelog.md`
- `docs/Design/Animal Registry.md`
- `docs/Design/Asset Registry.md`
- `docs/Testing.md`
- `src/server/Core/TrainingService.luau`
- `src/shared/Animals/BearClips.luau`
- `src/shared/Animals/BearData.luau`
- `src/shared/Animals/BisonClips.luau`
- `src/shared/Animals/BisonData.luau`
- `src/shared/Animals/CheetahClips.luau`
- `src/shared/Animals/CheetahData.luau`
- `src/shared/Animals/CrocodileClips.luau`
- `src/shared/Animals/CrocodileData.luau`
- `src/shared/Animals/DragonClips.luau`
- `src/shared/Animals/DragonData.luau`
- `src/shared/Animals/ElephantClips.luau`
- `src/shared/Animals/ElephantData.luau`
- `src/shared/Animals/MammothClips.luau`
- `src/shared/Animals/MammothData.luau`
- `src/shared/Animals/MonkeyClips.luau`
- `src/shared/Animals/MonkeyData.luau`
- `src/shared/Animals/PenguinClips.luau`
- `src/shared/Animals/PenguinData.luau`
- `src/shared/Animals/TigerClips.luau`
- `src/shared/Animals/TigerData.luau`
- `src/shared/Animals/TrainingProps.luau`
- `src/shared/Animals/TurtleClips.luau`
- `src/shared/Animals/TurtleData.luau`
- `src/shared/Config/Animals.luau`

## Tests performed
Per-animal sheet review; rojo build; Studio play-server build of all 14 animals at registry scale with bounding-box measurement; clip list check.

## Test results
rojo build PASS. All 14 heights equal their targets (2.0 to 12.3 studs); all have the 5 clips. First-pass sheets showed stiff Monkey limbs and too-dark Crocodile/Bear/Bison/Mammoth and blue Elephant; fixed and re-rendered.

## Dependencies
Rarities, prices, unlock rules and Dragon gamepass stay owner decisions (D-018).

## Blockers
Studio stayed in the owner's Play session, so the Edit-mode sync and equip tests were not done in this push.

## Next actions
Sync scripts to Studio (tools/studio/SyncFromRbxasset.luau with kr_sync_4) once the owner's Play session ends, then equip-test each animal, refresh the SizeComparison lineup with real models, save the place. Owner reviews the 11 designs.
