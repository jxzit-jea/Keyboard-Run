# Changelog

Whoever pushes a notable change to `main` adds a line. Newest first.

## Unreleased
- 2026-12-06 All 14 official animals modelled: Penguin, Turtle, Monkey, Cheetah, Tiger, Crocodile, Bear, Bison, Elephant, Mammoth and Dragon added as stud-voxel box rigs with Idle/Walk/Attack/Hit/Win clips, registered with measured BuildHeight and Shape. Training grips now prefer front arms (fixes T-Rex holding weights with its legs). (Agent 1, #81)
- 2026-12-06 UI design system (Theme, Kit, AnimalPreview) and HUD with Animals, Skins, Shop, Rebirth, Ranks, Wheel and Settings menus; unavailable features visibly marked. Official 14-animal registry (D-018) with size convention and unlock rules; server ownership snapshot (`Ownership.luau`) validates `ChooseAnimal`. Hamster, Lion and T-Rex box-rig prototypes. Rings rescaled to 72-stud canvases; size comparison lineup in Studio. Old picker GUI removed. (Agent 1, #78)
- 2026-12-06 Playable animals prototype on the owner's request: animal picker GUI, `ChooseAnimal` remote, players become Mouse, Wolf or Gorilla with Idle/Walk clips and respawn as their animal (`src/`). Studio detail pass v2: themed treadmills I-V, pull-up bars I-V, weight racks, ring dressing, lawns, Animal Hall showcase, machine and ring VFX. Gameplay gate left for the owner (D-017). (Agent 1, #69)
- 2026-12-06 Owner decision D-016: players are the animals (no companion, no riding); design notes updated. Starter stud-voxel models Mouse, Wolf, Gorilla with Idle/Walk/Attack/Hit/Win clips in `assets/Animals/`, built in Studio (`ServerStorage.Animals`, Animal Hall displays). (Agent 1, #65)
- 2026-12-06 Hub detail pass v1 and VFX in Studio (ring stands and lights, braziers, lamp cages, bridge, flags, grass, 44 ambient emitters, clash burst template); new [[VFX]] note; owner packs inventoried in [[Asset Registry]]. Studio-managed, no gameplay code. (Agent 1, #65)
- 2026-12-06 Beast Evolution Phase 0: concept switch (D-015), Game Design, design notes (combat and clash, animals and training, progression and economy, world/art/UI, branding, technical architecture, roadmap), market research, environment audit, asset registry; old gameplay archived. Docs only. (Agent 1, #65)
- 2026-12-05 Single-branch architecture: develop, a1/* and test branches consolidated into `main` and archived as `archive/*` tags; MCP tools work on main only (`push_to_main`, `switch_to_main`, merge-based `pull_latest_changes`, commits of any size); pre-push hook and push-guard enforce main-only; `Setup-KeyboardRun.cmd` installs or updates any computer; LihFolk Vault V2 added to the vault. (Agent 1, D-014)
- 2026-12-05 Integration safety on the free plan: pre-push hook (voluntary), push-guard workflow (enforced detection), Setup installs Git for Windows, Test-Environment flags a stale develop. (Agent 1, #50)
- 2026-12-05 Collaboration v2: general-purpose agents, Keyboard Run MCP server, GitHub-based tasks, reservations, messages and sessions, Claude Desktop installer. (Agent 1, #6)
- 2026-12-05 Collaboration infrastructure: repo layout, Rojo config, Obsidian vault, agent rules, hooks, sync scripts, onboarding. (Agent 1)

## Releases
- v0.0.1 (2026-12-05): collaboration infrastructure.

Related: [[Project State]], [[Decisions]].
