---
agent: Agent 1
date: 2026-12-06T15:17:22+00:00
task: #69 Playable animals (picker GUI, become-an-animal) and gym/ring/map detail pass v2
branch: main
---
# #69 Playable animals (picker GUI, become-an-animal) and gym/ring/map detail pass v2

- Agent: [[Agents/Agent 1|Agent 1]]
- Date and time: 2026-12-06T15:17:22+00:00
- Branch: `main`

## Changes implemented
Owner request: "Add the GUI now so we can be an animal. Then fix the map. Add more details and VFX ... treadmills and bars ... fighting zones ... use the skills in the zips ... list the resources."
Code (Rojo-managed, src/): Config/Animals (roster proposals), Net/Remotes (ChooseAnimal), Animals/AnimalBuild + AnimalAnimator + generated Data/Clips copies, server Core/AnimalService (validated morph, respawn as animal, camera zoom), client Controllers/AnimalPicker (HUD button + card panel with 3D previews and stat bars), Controllers/AnimalAnimate (Idle/Walk/Hit, camera subject, AnimalShowcase displays), Effects/MachineAnimate (treadmill belt slats).
Studio (Studio-managed, place 122567182970660, saved v30): treadmills I-V rebuilt with animal head arches (Mouse, Bunny, Fox, Wolf, Gorilla) and rarity VFX; five pull-up bars I-V; weight rack dressing; ring DetailV2 (emblem, edge glow, corner pads, steps, apron plate, ember fountains, dormant StartBurst); 70 flower patches, 18 benches, 14 butterfly emitters; Animal Hall showcase rebuilt (templates from the previous session were never saved) with "?" pedestals; floating tree fixed; strength gym sign moved. Folk Pull-up Pack rbxm inserted: kit/modules/cosmetic scripts installed but meshes do not load (author-owned ids); PullupPlayer parked unused.
Docs: API Contracts (ChooseAnimal v1, AnimalBuild/Animator v1, world tags update), Decisions D-017 (owner request recorded, gate left to the owner), Project State milestones, Animals and Training s8, World Art and UI s8, Asset Registry, VFX s4, Testing, Changelog.
anderdingus vault read (custom R15 rig, shift-lock camera, lessons learned): applied "Massless body parts", "build Motor6Ds yourself", "check by eye" lessons. The map-generation zip is 0 bytes (incomplete download), nothing to use.

## Files modified
- `src/shared/Config/Animals.luau`
- `src/shared/Net/Remotes.luau`
- `src/shared/Animals/`
- `src/server/Core/AnimalService.server.luau`
- `src/client/Controllers/AnimalPicker.client.luau`
- `src/client/Controllers/AnimalAnimate.client.luau`
- `src/client/Effects/MachineAnimate.client.luau`
- `docs/API Contracts.md`
- `docs/Decisions.md`
- `docs/Project State.md`
- `docs/Design/Animals and Training.md`
- `docs/Design/World Art and UI.md`
- `docs/Design/Asset Registry.md`
- `docs/Design/VFX.md`
- `docs/Testing.md`
- `docs/Changelog.md`

## Tests performed
rojo build; Studio playtests: picker render, Become Wolf/Gorilla, remote validation (duplicate, wrong type, unknown species), Motor6D transforms over time, camera subject, walk with W, death/respawn, belt slats moving, showcase head moving, console output; checksum compare of 14 Studio scripts vs repo; PreloadAsync on pull-up pack meshes; screenshots of treadmills, rings, bars, hall.

## Test results
All PASS except pack meshes (FAIL: need upload). Two bugs found and fixed during tests: Humanoid Animator reset clip poses (removed Animator); camera stayed on the old body (client sets CameraSubject). Not tested: phone/gamepad, two players, particles in motion.

## Dependencies
Owner: gate flip, roster/stat balancing, unlock rules, mesh uploads. Agents 2/3: review ChooseAnimal v1 contract.

## Blockers
Gameplay gate in Project State is still "no": the owner must flip it (agents may not). Pack meshes (pull-up, treadmill) need a 3D Importer upload by the owner.

## Next actions
Owner flips the gate; then combat prototype in one ring (attack button, Attack/Hit clips, server clash resolver), server-authoritative treadmill/pull-up training using the TrainingMachine tags, mobile/gamepad test of the picker.
