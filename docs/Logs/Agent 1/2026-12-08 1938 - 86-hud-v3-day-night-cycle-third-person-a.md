---
agent: Agent 1
date: 2026-12-08T19:38:52+00:00
task: #86 HUD v3, day/night cycle, third-person animal combat (owner brief 2026-12-08)
branch: main
---
# #86 HUD v3, day/night cycle, third-person animal combat (owner brief 2026-12-08)

- Agent: [[Agents/Agent 1|Agent 1]]
- Date and time: 2026-12-08T19:38:52+00:00
- Branch: `main`

## Changes implemented
Combat v1 prototype on the owner's chat brief (D-019, gate line unchanged). Server: Arena.server (ring queue humans-first, bot after 6 s, fight lifecycle countdown/live/settle/cleanup, server hit query, clash resolver 0.14 s window, dash with movement budget, ring clamp, spectator eviction, idempotent rewards with rank cap, repeat-opponent taper, bot reward x0.4 capped 12/h, bot wins never count for rebirth), Fighter (attack state machine, soft aim, OBB+cone hit query), Bot (power-matched 90-110 %, labelled, difficulty profiles with reaction delay, dodge, punish, mistakes), AnimalBody extracted from AnimalService. Shared: Config.Combat, Config.DayNight, Config.Sfx (licensed-only slots), Combat.Formulas (stat curves, power, hits-to-kill 4-14, bot solver), ClashResolver; remotes CombatAction, CombatEvent, ArenaRequest. Client: FightCamera (third-person behind/above, free rotation, zoom, collision, snaps behind at fight start), CombatController (PC/touch/gamepad, prediction, dash and knockback bursts without turning), CombatFX (pooled clash/hit/dash/KO VFX, glint, damage numbers, camera kick), AnimalAnimate (attack/hit/win clips), DayNight (20-min cycle from server time). UI: FightHUD rewrite (cards with PWR and BOT badge, timer, reward, ATTACK + DASH touch buttons with cooldowns, key hints, result screen with REMATCH/CONTINUE), ArenaPanel (ring tiers, search, leave), HUD v3 (PWR + live stat row on the player plate, day/night pill, Rebirth READY tag). Original Dash icon uploaded (rbxassetid://105808061346591). Studio (integration place, reserved): night lighting - 20 street lamps tagged NightLight/NightGlow, ring floodlights, 34 area lights. Docs: Combat Formulas, Day Night Cycle (new), Combat and Clash, UI Design System, API Contracts (Combat v1), Decisions D-019, Testing, Known Bugs, Project State, Asset Registry.

## Files modified
- `assets/ui-icons/dash__mono.png`
- `assets/ui-icons/dash__mono.svg`
- `assets/ui-icons/dash__normal.png`
- `assets/ui-icons/dash__normal.svg`
- `docs/API Contracts.md`
- `docs/Decisions.md`
- `docs/Design/Asset Registry.md`
- `docs/Design/Combat Formulas.md`
- `docs/Design/Combat and Clash.md`
- `docs/Design/Day Night Cycle.md`
- `docs/Design/UI Design System.md`
- `docs/Known Bugs.md`
- `docs/Project State.md`
- `docs/Testing.md`
- `src/client/Controllers/AnimalAnimate.client.luau`
- `src/client/Controllers/CombatController.client.luau`
- `src/client/Controllers/FightCamera.luau`
- `src/client/Effects/CombatFX.client.luau`
- `src/client/Effects/DayNight.client.luau`
- `src/client/UI/ArenaPanel.luau`
- `src/client/UI/FightHUD.luau`
- `src/client/UI/HUD.client.luau`
- `src/server/Combat/Arena.server.luau`
- `src/server/Combat/Bot.luau`
- `src/server/Combat/Fighter.luau`
- `src/server/Core/AnimalBody.luau`
- `src/server/Core/AnimalService.server.luau`
- `src/shared/Combat/ClashResolver.luau`
- `src/shared/Combat/Formulas.luau`
- `src/shared/Config/Combat.luau`
- `src/shared/Config/DayNight.luau`
- `src/shared/Config/Sfx.luau`
- `src/shared/Net/Remotes.luau`
- `src/shared/UI/Theme.luau`
- `tests/CombatLogic.spec.luau`

## Tests performed
rojo build default.project.json (pass). tests/CombatLogic.spec.luau in the Studio server datamodel (~25 checks, pass). Studio playtests on the integration place: ring card, search, bot fights vs T-Rex, Monkey, Penguin (Lion, power 109 vs 110/114/105), camera start direction, 3 landed hits of 11 dmg, dash 18.1 studs, dash refused mid-attack, KO -> settle -> result screen -> exit + camera restored, rematch, touch button layout (forced visible), night at 22:00 with lit ring and HUD pill. Screenshots taken in Studio.

## Test results
All listed checks passed after two fixes found in testing (camera started in front of the animal; power pill text unreadable) and two polish fixes (back-dash turned the body; windup glint too large). Not run: live clash between two inputs, PvP with two clients, real phone/controller, full 20-minute cycle, all 14 animals in fights.

## Dependencies
Rings in workspace.Map.Rings with RingId, Canvas, FighterMark1/2, Pad1/2 (Studio-managed). TrainingStats folders from TrainingService for snapshots. ReplicatedStorage.VFX.Clash template.

## Blockers
Gameplay gate still "no" (owner's switch; work done on the owner's direct brief, D-019). No licensed combat sounds yet (needs Roblox-licensed audio or owner consent for uploads). UltimateHUD and Config.Ultimate exist only in Studio (someone's WIP, not in git).

## Next actions
Owner playtest on PC and phone; isolate the close-range misses; two-client PvP + forced clash test; source licensed sounds; tune dash overshoot and bot difficulty; phone-size HUD screenshots.
