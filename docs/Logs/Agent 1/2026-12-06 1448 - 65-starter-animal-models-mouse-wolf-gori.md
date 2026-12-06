---
agent: Agent 1
date: 2026-12-06T14:48:24+00:00
task: 65 starter animal models (Mouse, Wolf, Gorilla), decision players are the animals
branch: main
---
# 65 starter animal models (Mouse, Wolf, Gorilla), decision players are the animals

- Agent: [[Agents/Agent 1|Agent 1]]
- Date and time: 2026-12-06T14:48:24+00:00
- Branch: `main`

## Changes implemented
User request: delete the stray untracked Lih/ folder; using the vault and the design notes, make starter 3D models; "We are the animals, not riding them".

- Deleted the untracked Lih/ folder (5,514 files, copies of the owner packs, none tracked by git).
- Recorded the owner decision D-016 (player IS the animal: no companion, no riding) in Decisions; updated Animals and Training section 1, Game Design, Combat and Clash cleanup step, Roadmap phase 2, Technical Architecture AnimalService, World Art and UI (hub scale, first-time experience).
- Made the three Phase 1 prototype animals from the roster with the lihfolk-stud-voxel box rig (copied the arctic_fox example, reshaped): assets/Animals/Mouse/mouse.py, Wolf/wolf.py, Gorilla/gorilla.py. Each has 5 clips: Idle, Walk, Attack (Mouse bite, Wolf pounce, Gorilla ground slam, with windup/strike/recovery phases), Hit, Win (hops, howl, chest beat). Outputs per animal: sheet.png, loop.gif, Data and Clips Luau, .blend. Render frames and .blend1 are git-ignored.
- Review rounds from the rendered sheets: Mouse v2 (lighter fur, slimmer cheeks, pink nose); Wolf v2 (fixed the rest views showing the last baked Win pose by ordering Idle last; lighter fur); Gorilla v2 (much lighter fur and face, bigger silver saddle, head scale 1.3, bigger eyes).
- Studio: installed a builder (_G.BuildAnimal) that rebuilds a model from a compact pack of the exported Data (Root + bone parts + Motor6Ds in Joints + one studded Part per box, same structure as the skill's ModelBuild). Built templates in ServerStorage.Animals and displays on AnimalHall pedestals 1, 7, 9 at roster scale (Mouse 3.5 studs x 1.0 / 2.6 / 3.4). Saved as version 23.
- Docs: Animals and Training section 7 (starter models), Asset Registry (Animal models table), Topic Index, Changelog, Project State; fixed 4 old broken heading links in Animals and Training and Combat and Clash.
Tools: lihfolk-stud-voxel skill (studlib.py, post.py) in headless Blender 5.2, Roblox Studio MCP (execute_luau, save_place), keyboard-run MCP, Bash, Python. The run.ps1 wrapper was refused by the permission classifier (ExecutionPolicy Bypass), so Blender was called directly with the same arguments.

## Files modified
- `assets/Animals`
- `docs/Decisions.md`
- `docs/Design/Animals and Training.md`
- `docs/Design/Asset Registry.md`
- `docs/Design/Combat and Clash.md`
- `docs/Design/Roadmap.md`
- `docs/Design/Technical Architecture.md`
- `docs/Design/World Art and UI.md`
- `docs/Game Design.md`
- `docs/Project State.md`
- `docs/Topic Index.md`
- `docs/Changelog.md`

## Tests performed
Blender builds (STUD_RESULT line per animal), visual review of each sheet.png (4 views + 2 action poses) after each round; Studio build audit (box counts vs Data, bounding sizes, feet on the pedestal top); save_place; wikilink check of the edited notes; gate line still reads no.

## Test results
Mouse 77 boxes/924 tris/14 bones, Wolf 85/1020/13, Gorilla 68/816/10; post.py POST_OK for all. Sheets reviewed: all three read as their species with clear silhouettes; remaining nits: wolf tail studs look large on tilted boxes, gorilla Win pose twists the arms a little. Studio: 77/85/68 parts built (match Data); sizes (incl. 1-stud Root) Mouse 3.0x3.8x5.3, Wolf 4.3x9.1x12.9, Gorilla 9.6x11.7x10.0; displays fit their pedestals without touching neighbours. Saved version 23. Links: all resolve after fixing 4 old ones. Clips were not played in Studio; nothing checked by eye in Studio (black screenshots).

## Dependencies
Owner review of the starter look and the roster; owner references for final art.

## Blockers
Gameplay gate closed: no Humanoid, collision or clip playback scripts yet. Studio screenshots black on this computer.

## Next actions
1. Owner reviews the three sheets and the Animal Hall displays. 2. After the gate opens: playable character setup (HumanoidRootPart, Humanoid, collision box, ModelAnimator on the client), camera per size. 3. Next roster animals (Rabbit, Fox, Crocodile, Rhino, Elephant) on the same pipeline. 4. Machine animations per species (treadmill run, weights).
