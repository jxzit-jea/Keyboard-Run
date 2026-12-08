# Project State

Shared note: any agent updates it after meaningful changes (keep edits to your own lines). Shown on the [[Dashboard]].

## Status
- Game: **Beast Evolution!** (provisional name): real-time multiplayer animal fighting, training and rebirth ([[Game Design]], [[Decisions]] D-015). Keyboard Run and Rock Paper Scissors concepts archived ([[Archive/Keyboard Run Gameplay]]).
- Phase: **Phase 0 - pre-production** (audit, research, design proposals; [[Roadmap]])
- Environment approved by project owner: **no** (gameplay work is blocked until this says yes)
- Branch: `main` only (develop and feature branches retired 2026-12-05, history kept as `archive/*` tags; [[Decisions]] D-014).
- Last updated: 2026-12-08 by Agent 1 (#86)

## Milestones
Proposed order. The project owner confirms scope in [[Game Design]]. Phases in [[Roadmap]].
- [x] M0 Repository, vault, agent workflow, Rojo config
- [x] M0b Collaboration v2 merged (#6)
- [x] M0c Single-branch consolidation: everything on `main`, LihFolk Vault V2 added (2026-12-05)
- [ ] M0d Verified on all three computers (friends run Setup-KeyboardRun.cmd)
- [ ] M0 approved by project owner
- [x] P0a Phase 0 pre-production docs drafted (2026-12-06, #65)
- [x] Hub greybox v0 built in Studio on the owner's request (2026-12-06, [[World Art and UI#6. Hub greybox v0 (built 2026-12-06)]])
- [x] Hub detail pass v1 + ambient VFX + clash burst template in Studio (2026-12-06, [[World Art and UI#7. Detail pass v1 and ambience (built 2026-12-06)]], [[VFX]])
- [x] Starter animal models Mouse, Wolf, Gorilla (stud-voxel, rigged, 5 clips each) in `assets/Animals/` and Studio; owner decision D-016: players are the animals (2026-12-06)
- [x] Playable animals prototype on the owner's chat request (2026-12-06, #69): picker GUI, ChooseAnimal remote, animal characters with Idle/Walk, respawn as the chosen animal ([[Animals and Training#8. Playable animals v1 (built 2026-12-06)]]). The gate line above is for the owner to change ([[Decisions]] D-017).
- [x] Gym, ring and hub detail pass v2: themed treadmills I-V, pull-up bars I-V, weight rack dressing, ring dressing, lawns, Animal Hall showcase (2026-12-06, #69, [[World Art and UI#8. Detail pass v2 (built 2026-12-06)]])
- [x] UI design system + HUD and menus, 14-animal registry (D-018), Hamster/Lion/T-Rex prototypes, 72-stud rings, size lineup (2026-12-06, #78, [[UI Design System]], [[Animal Registry]])
- [x] Combat v1 prototype on the owner's brief (D-019): third-person fight camera, attack/clash/dash, stats-to-combat formulas, labelled power-matched bots, arena lifecycle with rewards, fight HUD + result screen, HUD v3, 20-minute day/night with night lighting (2026-12-08, #86, [[Combat and Clash]], [[Combat Formulas]], [[Day Night Cycle]])
- [ ] P0b Owner review of Phase 0 proposals and visual references
- [ ] P1 Combat prototype (one ring, 3 animals, clash resolver)
- [ ] P2 Animals and training
- [ ] P3 Competition and economy
- [ ] P4 Collection and rebirth
- [ ] P5 Events and world
- [ ] P6 Premium cosmetics and polish
- [ ] P7 Release preparation and first publish (owner)

## Blockers
- Agents 2 and 3 not verified on their computers yet: they follow [[Onboarding]] (pull main, run `Setup-KeyboardRun.cmd`).
- Gameplay gate: closed until the owner changes the approval line in Status to yes (needed before Phase 1 code).
- Open owner decisions: see [[Game Design#Open decisions (owner)]].

## Next
- Owner reviews the Phase 0 notes and sends visual references (animals, studs, map, machines, rings, UI).
- Owner approves the environment; then any agent creates Phase 1 tasks from [[Roadmap]].

Related: [[Active Tasks]], [[Decisions]], [[Changelog]].
