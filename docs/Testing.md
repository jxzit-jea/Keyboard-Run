# Testing

## Before every push
1. `powershell -ExecutionPolicy Bypass -File tools/Test-Environment.ps1` passes.
   Agent tooling changes: `npm test` in `tools/kr-mcp` (offline) and, when coordination code changed, `node tools/kr-mcp/test/live-coordination.mjs` (creates and closes [TEST] issues).
2. `rojo build default.project.json -o build/KeyboardRun.rbxlx` succeeds.
3. Your change runs in your own development place (Play Solo; for networking, *Test > Clients and Servers* with 2 players).
4. Record what you tested and the result in your dev log.

5. If `pull_latest_changes` brought in code before your push, run steps 2-3 again.

## Every change pushed to `main`
- Your development log lists the tests and results.
- No new errors in the Studio Output window.
- Interface changes are reflected in [[API Contracts]].

## Before publishing to Roblox (project owner)
- `main` synced into the integration place and playtested by at least two developers.
- [[Known Bugs]] has no open release blockers.
- [[Changelog]] updated.

## Automated tests
Luau unit tests go in `tests/` once gameplay starts. Framework to be chosen by the team and recorded in [[Decisions]].

Related: [[Architecture]].

## Test results

### 2026-12-05 Collaboration v2 (Agent 1, #6), on Agent 1's computer
| Check | How | Result |
| --- | --- | --- |
| MCP server startup over stdio, 34 tools listed | `test/mcp-smoke.mjs` (SDK client, like Claude Desktop) | PASS |
| Invalid path rejection (`../`, absolute, `.git/`) | offline tests + smoke | PASS |
| Git status, safe fetch, feature branch, selective commit with preview, push (no force) | offline tests vs local bare remote | PASS |
| Refusal on main/develop, secret files, divergence, dirty tree, predicted conflicts | offline tests | PASS |
| Staged/worktree deletions and renames committed by path | offline tests (regression for a bug found while committing) | PASS |
| Vault writes limited to docs/, other agents' logs refused, dev log creation | offline tests | PASS |
| GitHub connectivity, tasks (create, claim, refuse claim, join, complete, release) | `test/live-coordination.mjs`, two simulated agents | PASS |
| Reservations: overlap refused, different files same feature allowed, commit warning, simultaneous race detected, release | live test | PASS |
| Messages: send, receive, reply/close, sent box, archive to vault | live test | PASS |
| Sessions / active agents | live test | PASS |
| Installer keeps Filesystem, Roblox Studio and other settings, backup, invalid JSON untouched, idempotent | `test/install.test.mjs` on config copies | PASS |
| Setup-Developer.ps1 end to end (identity 2, npm ci, git settings, develop, Rojo, verification) | throwaway clone, scripted answers, Claude Desktop step declined | PASS |
| Claude Code SessionStart and Stop hooks | run through their configured commands | PASS |
| Vault links | script over 25 notes | PASS (0 broken) |

Measured: GitHub issue listings lag 2-10 s behind writes (D-012).

### 2026-12-05 Single-branch migration (Agent 1, D-014), on Agent 1's computer
| Check | How | Result |
| --- | --- | --- |
| Offline MCP tests: main-only commit/push, 1,500-file commit, "someone pushed first" merge then push, fast-forward, dirty-tree refusal, conflict prediction with no changes, old branch refuses commit/push, switch_to_main keeps old branch, renames/deletes, installer duplicate removal and `--add-filesystem` | `npm test` in tools/kr-mcp | PASS (17/17) |
| MCP server over stdio, 33 tools, real repo on main, GitHub reachable | `test/mcp-smoke.mjs` | PASS |
| Two-agent live test: tasks, reservations, overlap, race, messages, archive, sessions, complete closes task | `test/live-coordination.mjs` | PASS (after fixing the test's step order) |
| Environment check | `tools/Test-Environment.ps1 -Live` | PASS, WARN only: old remote branches (deleted after push), Claude Desktop registration and Obsidian vault on this computer not set up yet |
| pre-push hook: main fast-forward and tags allowed; other branches, deleting main, non-fast-forward refused | `sh tools/git-hooks/pre-push` with crafted input | PASS |
| PowerShell scripts parse on 5.1, ASCII only | parser over 6 scripts | PASS |
| Rojo build | `rojo build default.project.json` | PASS |

### Still to verify on Agent 2 and Agent 3 computers
- `Setup-KeyboardRun.cmd` (Setup-Developer.ps1) with their own GitHub login and the Claude Desktop config step accepted.
- Claude Desktop (Free) loads keyboard-run next to their Filesystem and Roblox Studio servers; verification prompt from [[Agent Start Prompt]].
- A real message and task hand-off between two different people.
- Claude Code loading `.mcp.json` on Agent 1's next session (needs one approval click).


### 2026-12-06 Hub detail pass and VFX (Agent 1, #65), Studio place 122567182970660
Data checks only: Studio screenshots were black, nothing was looked at by eye. No playtest (no gameplay code exists).

| Check | How | Result |
| --- | --- | --- |
| All 20 effect textures load | `ContentProvider:PreloadAsync` per texture | PASS (after fixing 5 ids missing the `rbxassetid://` prefix) |
| Pull-up pack mesh ids usable | `CreateMeshPartAsync`, `insert_asset` | FAIL: not loadable, import needed |
| Clash template complete | count emitters + light | PASS: 6 emitters + 1 light, all `Rate = 0` with `EmitCount` |
| Particle budget | sum of `Rate` and `Rate x Lifetime` | ~234/s island-wide, ~294 alive at most |
| New collidable parts blocking paths | `GetPartsInPart` vs the rest of the map | PASS: only intended contacts (bridge on pond rim, brazier stands in wall seams) |
| Braziers resting on something | downward raycast | first build FAIL (floating 11 studs), fixed with stands to the ground |
| Grass only on bare ground | 5 raycasts per tuft must hit `Ground` | PASS by construction (220 placed, 422 tries) |
| Place saved | `save_place` | PASS: Team Create version 21 |

### 2026-12-06 Playable animals and detail pass v2 (Agent 1, #69), Studio place 122567182970660
| Check | How | Result |
| --- | --- | --- |
| Rojo project builds | `rojo build default.project.json` | PASS |
| Picker GUI renders | playtest, screenshot | PASS: three cards with 3D previews, stat bars, buttons |
| Become an animal | click Become Wolf; fire `ChooseAnimal("Gorilla")` | PASS: character replaced, one character per player |
| Remote validation | duplicate within 1 s, number argument, unknown species | PASS: ignored |
| Clips play | read Motor6D.Transform over time | first FAIL (Humanoid Animator reset the poses), PASS after removing the Animator |
| Camera follows the animal | `CameraSubject == Humanoid` | first FAIL, PASS after the client sets the subject |
| Walk | hold W in the playtest | PASS: moves, Walk clip |
| Respawn keeps the animal | Health = 0, wait RespawnTime | PASS: Gorilla again, owner = player |
| Treadmill belts move | slat position over 0.3 s in play | PASS |
| Showcase streamed in | play, find `WolfDisplay` | PASS |
| Script errors | Studio output | PASS: none from our scripts |
| Studio scripts equal repo files | length + checksum of 14 scripts | PASS |
| Pull-up pack meshes | `ContentProvider:PreloadAsync` | FAIL: author-owned ids, upload needed |
| Place saved | `save_place` | PASS: Team Create version 30 |
Not tested: phone or gamepad input, two players at once, particle look in motion.

### 2026-12-06 UI system, roster registry, prototypes, rings (Agent 1, #78), Studio place 122567182970660
| Check | How | Result |
| --- | --- | --- |
| Rojo project builds | `rojo build default.project.json` | PASS |
| Studio scripts match repo | `tools/studio/SyncFromRbxasset.luau` (kr_sync_3) | PASS: synced, AnimalPicker removed |
| HUD renders | playtest, screenshot | first FAIL (equipped card and chips overlapped the nav), PASS after LayoutOrder fix and nav moved right |
| Animals menu | playtest: grid, filters, profile, 3D preview | PASS: 14 cards, previews for Hamster/Lion/T-Rex, "IN PRODUCTION" for the rest |
| Profile text | owner playtest | first FAIL (info text too small, owned Hamster showed "Studio test"), PASS after TextSize 16 and owned-before-dev check |
| Equip T-Rex | Equip in profile | PASS: `Animal` = TRex, collision box 3.9 x 6.3 x 10.2 |
| Registry key safety | `Animals["Sizes"]` | first FAIL (metatable resolved it), PASS after moving sizes to `AnimalSizes.luau` |
| T-Rex camera | play as T-Rex | first FAIL (camera inside the tail), PASS after length-based min zoom |
| Size lineup | world bounding boxes of the three models | PASS: 2.8 / 6.7 / 12.3 studs tall |
| Pack meshes uploaded | 3D Importer, `ContentProvider:PreloadAsync` on 17 MeshParts | PASS: 17 Success |
| Script errors | Studio output, my playtests and the owner's | PASS: none from our scripts |
| Place saved | `save_place` | PASS: Team Create version 43 |
Not tested: phone and gamepad input, two players at once, animals fighting inside the 72-stud rings, Skins/Shop/Ranks/Wheel/Settings/Rebirth panels by eye.

### 2026-12-06 Remaining 11 animals (Agent 1, #81)
| Check | How | Result |
| --- | --- | --- |
| Rojo project builds | `rojo build default.project.json` | PASS |
| Models export | stud-voxel `run.ps1 <animal>.py all`, sheet reviewed per animal | PASS: 11 sheets; Monkey limbs, Crocodile/Bear/Bison/Mammoth colours and Elephant grey reworked after first review |
| Build at registry scale | Studio play server: `AnimalBuild` for all 14 animals from the synced rbxm, world bounding box | PASS: every height equals RelativeSize x 2.8 x Shape.H (2.0 to 12.3 studs) |
| Clips present | read each `<Name>Clips` | PASS: Attack, Hit, Idle, Walk, Win for all 14 |
| Equip in a playtest | Studio playtest after sync `kr_sync_4`: fire `ChooseAnimal` for each of the 11, read the `Animal` attribute, character name, HumanoidRootPart size and camera subject | First rapid run (requests closer than the 1.0 s `CHOOSE_COOLDOWN`): Monkey, Tiger, Crocodile dropped and the attribute kept the previous animal, as designed. Re-run 1.5 s apart: PASS for all 11 (HRP from Penguin 1.54 x 1.78 x 1.16 to Dragon 6.71 x 5.39 x 9.00), camera on the character |
| Script errors | Studio output during the equip test | PASS: none from our scripts |
| Size lineup | `workspace.SizeComparison` rebuilt in Edit with `AnimalBuild` at registry scale, translucent target boxes removed, screenshot | PASS: 14 real models side by side, labels show measured height and length |
| Place saved | `save_place` | PASS: Team Create version 46 |
Not tested: clip look in game for the 11 (walk/attack by eye), rings with the new animals, phone and gamepad.

### 2026-12-08 Combat v1, HUD v3, day/night (Agent 1, #86), Studio integration place
| Check | How | Result |
| --- | --- | --- |
| `rojo build default.project.json` | after every change | PASS |
| Formulas, clash resolver, bot solver (~25 checks) | `tests/CombatLogic.spec.luau` run in the Studio server datamodel | PASS |
| Ring card at the Beginner ring, tiers 25/50/100, rank cap | playtest, screenshot | PASS |
| Join -> search countdown -> labelled bot after 6 s (BOT T-REX / MONKEY / PENGUIN, Beginner) | `ArenaRequest("Join")` from the client, attributes read back | PASS |
| Power match: player 109 vs bots 110, 114, 105 | fight attributes | PASS (all within 90-110 %; 114 is 104.6 %) |
| Camera: Scriptable during the fight, behind the animal at start (look dot facing = 1.00, distance 16.5 for a Lion), Custom + default mouse after | client reads | PASS after fix (first run started in front of the animal) |
| Attack: 3 landed hits of 11 damage on the bot through `AttackRequested` | driven client, `CombatEvent` log | PASS |
| Dash: 18.1 studs moved (configured 16.3), server broadcast `Dash`, `DashReadyAt` set | driven client | PASS (10 % overshoot noted in [[Known Bugs]]) |
| Dash refused while attacking (client and server rule) | driven client | PASS (as designed) |
| KO -> settle once -> result screen (DEFEAT, taken 113, time 0:35, bot note) -> returned outside the ring, camera restored | idle player vs bot | PASS |
| REMATCH re-queues the same ring and tier | `ArenaRequest("Rematch")` | PASS |
| Fight HUD cards, BOT badge, timer, reward, key hints; touch ATTACK/DASH layout with cooldown cover | screenshots (touch layout forced visible on desktop) | PASS |
| Night at 22:00 via `DayNightOffset`: Night 1.00, lit ring, HUD day pill | playtest, screenshot | PASS |
| Live clash between two inputs, PvP with two clients, phone and controller hardware, full 20-min cycle, all 14 animals in fights | - | NOT RUN |
