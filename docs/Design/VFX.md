# VFX

Status: **proposed** (Agent 1, 2026-12-06). Presentation only: effects never decide gameplay. The server decides hits and clashes ([[Combat and Clash]]); clients only play the matching effect.

Related: [[World Art and UI]], [[Asset Registry]], [[Combat and Clash]], [[Technical Architecture]].

## 1. Rules
- **Readable first:** one strong shape per moment (flash, ring, sparks), short (≤ 0.5 s for combat), colour tells the meaning (white-gold = clash, red = hit taken, purple = rebirth).
- **Burst effects** have `Rate = 0` and an `EmitCount` attribute; a client script calls `:Emit(EmitCount)`. Continuous emitters only for ambience.
- **Mobile budget:** Roblox caps one emitter at 400 particles/s (100/s on mobile) and large on-screen particles cost GPU fill, so keep sprites modest and rates low ([Roblox docs](https://create.roblox.com/docs/effects/particle-emitters)).
- **Reduced effects:** every ambient holder is tagged `AmbientFX`; a future settings toggle disables those emitters on the client.
- **Nothing on the floor** under treadmills and machines (pack rule): emitters sit at y ≥ 9 above them.
- **No bare glowing cubes:** lights sit inside a holder (lantern cage, brazier bowl, lamp housing).
- Textures: only ids that load (checked with `ContentProvider:PreloadAsync`), never invented ids.

## 2. Clash burst (template, built 2026-12-06)
`ReplicatedStorage.VFX.Clash` (Attachment). Attributes `Duration = 0.4` and `Usage`. Studio-managed; the Phase 1 combat client clones it at the clash point.

| Layer | Texture | Look | Emit |
|---|---|---|---|
| 1_Flash | soft dot `16879789169` | white to gold flash, grows to 11 studs, 0.2 s | 1 |
| 2_LensStar | thin cross star `14590086212` | sharp star, 10 studs, 0.24 s | 2 |
| 3_Ring | clean thin ring `18682826321` | ring expanding to 16 studs, 0.3 s | 1 |
| 4_Streaks | spark streak `8030734851` | 18 velocity-parallel streaks, 45-75 studs/s, drag 9 | 18 |
| 5_Sparks | spark dot `16878181512` | 10 gold sparks falling | 10 |
| 6_StudCubes | pack `cube` | 6 gold stud cubes thrown out (brand touch) | 6 |
| FlashLight | PointLight | peak brightness 6 for 0.15 s (attributes) | - |

Library texture ids come from the vfxmith texture shortlist; the stud cube from the pull-up pack image ids ([[Asset Registry#Packs 2026-12-06 (Agent 1)]]). Layering follows the vfxmith pro-effect references (flash + star + ring + streaks + debris).

**Not verified by eye:** Studio `screen_capture` returns a black frame on Agent 1's computer, so the burst was checked by data only (all 7 parts present, all textures load). Someone with a visible viewport should play it (`:Emit` each emitter) and tune sizes.

## 3. Ambient zone effects (built 2026-12-06)
Under `Workspace.Map.FX`, one folder per zone, invisible anchored non-colliding holder parts tagged `AmbientFX`. 44 emitters, 20 textures (all load), total ~234 particles/s across the whole island, ~294 alive at most; any one area stays well under that.

| Zone | Effect | Textures |
|---|---|---|
| RebirthShrine | rising purple-gold glow and stars from the crystal, slow pulse + flare, purple light | glow, star, flare |
| DailyWheel | floating coins and twinkles on the wheel face | coin, star |
| CompanionGrove | butterflies (flipbook), drifting petals, hearts over the pond | butterfly, petal, heart |
| RampageArena | flames in 13 braziers, embers and dark haze over the boss mark | pflame, spark dot, smoke |
| Rings | sparkle over each ring, sun rays and stars on the arena gate crown | sprinkle, sunray, star |
| SpeedGym | speed streaks above each treadmill belt (more for higher tiers) | streak |
| StrengthGym | rising warm motes above each rack (more for higher tiers) | dot |
| Shops | coins above the skin shop, gems above the premium shop | coin, gem |
| Leaderboards | twinkle line along the board tops | star |
| Spawn | soft sparkle drift over the plaza | sprinkle |

## 4. Machine, ring and lawn effects (built 2026-12-06, #69)
| Where | Effect | Textures |
|---|---|---|
| Treadmills I-V (`FXPoint.Aura` at the head) | I twinkle; II + rising motes; III + back glow + PointLight; IV + flares; V + flame aura (flipbook) + coin spill | star, dot, glow, flare, pflame, coin |
| Pull-up bars I-V (`FXPoint.Aura` above the topper) | I twinkle; II + motes; III + light; IV + glow; V + coins | star, dot, glow, coin |
| Weight racks | twinkle above the frame, light from tier III | star |
| Ring posts (`PostFX.Pyro`) | ambient embers (blue, red or tier colour); `StartBurst` spark fountain at `Rate` 0 with `EmitCount` 24 for fight start | dot, spark |
| Lawns (`Map.Detail.Butterflies`, tag `AmbientFX`) | slow butterflies (4x4 flipbook, loop) | butterfly |
| Animal Hall | sparkle over empty pedestals | star |
| Treadmill belts | slats scroll toward the runner (client, `MachineAnimate`) | none (parts) |

## 5. Planned (Phase 1+, after the gameplay gate)
Hit (red-orange, smaller than clash), miss whoosh, windup glint on the attacker, KO burst, win confetti, training gain pop (`+Speed` floater), rebirth celebration, wheel win burst, Rampage boss telegraphs. Each gets a row here when built.
