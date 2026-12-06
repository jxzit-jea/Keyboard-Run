# World, Art and UI

Status: **proposed** (Agent 1, 2026-12-06). The owner sends final map, art and UI references; nothing here is final.

## 8. Detail pass v2 (built 2026-12-06)
Owner request (2026-12-06): fix the map, more detail and VFX, better treadmills, bars and fighting rings. Studio-managed (task #69). Rules from the `folk-treadmills` skill and the pull-up pack: original designs, rarity = richer silhouette and effects, effects at the head (y >= 9), nothing on the floor, models streamed Atomic.

| Area | What changed |
|---|---|
| Speed gym | The five treadmills were rebuilt from parts as a tier ladder, each with an animal head arch from our roster: Mouse Run I (Common), Bunny Hop II (Uncommon), Fox Dash III (Rare), Wolf Sprint IV (Epic), Gorilla Charge V (Legendary). Each has a plinth with a glow line, a stepped rail with trim light, rollers with tier caps, handrails with grips, a sloped console with a "+SPEED" screen, a tier plate and a name/rarity label. Belt slats scroll toward the runner (`MachineAnimate.client`). VFX by rarity: twinkles (I), motes (II), back glow + light (III), flares (IV), flame aura + coins (V) |
| Strength gym | New row of five pull-up bars (`PullupBar1-5`, tag `TrainingMachine`, `MachineKind` "PullupBar"): Log, Bamboo, Iron, Crystal, Golden, each with its own topper, rubber mat, glow lines, grips, use pad, label and rarity VFX. Weight racks got rubber mats, a frame bar, tier plates, glow strips and a dumbbell stand. The gym sign moved behind the gym so it no longer covers the labels |
| Fighting rings | Each ring has a `DetailV2` model: tier-coloured canvas emblem with claw marks, glowing boundary inside the ropes, apron light band and stripe, blue/red/neutral corner pads with trim, steps up on the join side, an apron name plate, ember fountains on the post caps and a dormant `StartBurst` emitter (`EmitCount` 24) for fight starts |
| Lawns | 70 flower patches, 18 benches along the avenues and 14 butterfly emitters, placed only on bare `Ground` with clear space (ray + box checks) |
| Animal Hall | Mouse, Wolf and Gorilla showcase models on Pedestals 1, 7 and 9 (idle animation), name/tier labels, and a sparkling "?" on the 9 empty pedestals |
| Fixes | One floating tree lowered onto its rock; the lost `ServerStorage.Animals` templates replaced by runtime builds |

Checked by eye with Studio screenshots (they work again in this session): treadmills, rings, pull-up bars and the Animal Hall. Particle effects were not watched moving in Edit mode.

Pack meshes: the Folk Pull-up Pack `.rbxm` was inserted and its kit, modules and the cosmetic animator/VFX scripts are installed (`ServerStorage.PullupKit`, `ReplicatedStorage.Pullup*`, `StarterPlayerScripts.PullupAnimator/PullupVFX`), but its meshes **do not load** (`PreloadAsync` Failure: the ids belong to the pack author). The client-side rep script `PullupPlayer` is parked in `ServerStorage.PackExtras_NotRunning` because training must be server-authoritative. Using the pack and treadmill meshes needs a 3D Importer upload of the GLBs by the owner.
Related: [[Game Design]], [[Branding and Discovery]], [[Asset Registry]], [[Animals and Training]], [[Combat and Clash]].

## 1. Owner references received (2026-12-06)
Five screenshots from an existing Roblox game, shared as **style and layout language**, not as assets to copy.

| Ref | Shows | What we take | What we do not copy |
|---|---|---|---|
| 1 Weight racks | Row of dumbbell racks on a stud floor, each with price and "Strength Needed", first one "EQUIPPED" | Tiered machines with price + stat requirement on a floating label; clear owned/equipped state | Their rack models, fonts, exact layout |
| 2 Spin wheel | Big glossy wheel on a pedestal, "SPIN WHEEL / READY" label, floating "+1" stat icons | Physical wheel landmark with ready state; satisfying stat-gain pop | Wheel art, flexed-arm icon |
| 3 Leaderboards | Three framed boards (Cash, Strength, Kills) side by side | Physical leaderboard plaza with 3 boards | Wooden frame design, their stat set |
| 4 Aura crates | Coin crate with per-aura odds shown on it; "Premium" crate next to it | Odds visible on the crate itself | Crate models; a Robux random crate needs compliance review |
| 5 Fight rings | Three boxing rings in a row, screens above say "STEP ON A PAD!" | Pad-to-join queue, screen per ring with state, rings in a row | Ring model, screen layout |

Common visual language: bright green stud grass, grey stud paths, saturated primary colors, thick outlined cartoon fonts, big readable world labels, chunky blocky props. We build our own versions.

## 2. Art direction (preliminary)
- **Stud style via textures**, not one part per stud: a tiling stud normal/color map (one shared atlas) on terrain-like parts and animal bodies.
- **Animals:** blocky but designed anatomy (bevelled boxes, wedges, a few rounded forms), big expressive eyes and brows on a face decal or mesh, strong silhouette per species (ears, tails, horns, trunk). Target budgets (proposal): ≤ 3K tris small, ≤ 6K large, one 512 or 1024 texture per species, shared rig families (quadruped small, quadruped large, biped-ish for Gorilla).
- **Skins:** material/texture swaps + small accent meshes on attachments.
- **Effects:** readable first; reduced-effects toggle.
- **No generic placeholder cubes as final assets.** Prototype animals may be greybox but must use the final rig standard.

Pipeline (per [[LihFolk Vault V2/00 Start Here|LihFolk]] Blender notes): concept → silhouette sheet → base mesh in Blender → stud texture → rig (shared family) → animations (idle, walk, run, windup, attack, recovery, hit, clash, win, lose, train, rest) → collision box → export FBX → Studio import → in-game scale check next to the other sizes. Standard: +Z forward in Blender exported as Roblox -Z, pivot at feet center, attachment names fixed, scale in studs. Tracked in [[Asset Registry]].

## 3. Map (preliminary, compact hub)
```
                [Rampage arena]
                       |
 [AFK grove] -- [Leaderboard plaza] -- [Rebirth shrine]
       |               |                    |
 [Treadmills] ----- [SPAWN + wheel] ----- [Skin shop / Premium shop]
       |               |                    |
 [Weights gym] -- [Ring row: Beginner, Standard, Advanced, Open] -- [Animal hall]
```
- Spawn faces the rings (the main action is visible in the first second).
- Every system is a landmark ≤ ~15 s walk from spawn.
- Ring row grows sideways as rings are added; districts can extend outward.
- Onboarding path painted on the ground from spawn → treadmill → weights → beginner ring.

### Size and camera
- Animal scale 1x-5x. Ring floor sized for the largest animal in that ring's bracket.
- Camera distance = base + k × animal height; FOV unchanged.
- Small animals get a subtle outline / name tag so they stay visible next to giants.
- Doors and paths ≥ the largest animal's width in hub areas: players walk the hub as their animal (D-016), so giants (~12 studs tall, ~10 wide at scale 3.4) must fit everywhere they are allowed.

## 4. UI
House style decision pending: either the LihFolk UI kit (`lihfolk:lihfolk-ui`) or a custom kit from the owner's UI references. No emojis as icons.

Screens: HUD (coins, rank, equipped animal button, Rampage countdown), Animal collection + animal page, Skin shop, Premium shop, Ring offer/accept panel, combat HUD (two health bars, attack button with cooldown ring, CLASH pop), result screen, Rebirth checklist + reward picker, Daily wheel, Leaderboards, Settings (reduced effects, sound, controls).

Mobile: attack button bottom right ≥ 120 px, thumbstick left, nothing important in the top-left Roblox menu area. Controller: every menu reachable with `GuiService.SelectedObject`.

## 5. First-time experience (proposal, skippable)
1. Spawn as a Mouse (the player is the animal, D-016); arrow to the treadmill (≤ 10 s).
2. 15 s treadmill: Speed bar fills, "+Speed" pops.
3. Weights: Force pop.
4. Beginner ring vs a **clearly labelled training dummy** ("Practice Bot", never shown as a player): teaches move, attack, clash (the dummy attacks back slowly).
5. First real reward from the dummy fight (small, one-time), then pointer to the ring row and the animal hall.
Target: first attack within 60 s of joining.

## 6. Hub greybox v0 (built 2026-12-06)
Built by Agent 1 on the owner's request in the Studio place "ROCK, PAPER,SCISSOR, GROW" (placeId 122567182970660) under `Workspace.Map`. Studio-managed (not in Rojo). Layout and placeholders only: final art waits for the owner's references. Not saved to Roblox by the agent unless the owner asks.

Built from Roblox parts with `SurfaceType.Studs` tops (no texture asset ids). Island 480 x 520 studs, ground top at y = 0, spawn plaza at the origin facing -Z (toward the rings).

| Zone (folder) | Centre (x, z) | Contents |
|---|---|---|
| `01_Layout` | 0, 40 | Ground, shore, sea (non-colliding), avenues, spawn plaza, 4 `SpawnLocation`s |
| `Rings` | x -96/-32/32/96, z -140 | 4 boxing-style rings (Beginner, Standard, Advanced, Open), join pads, screens, fighter marks, invisible `Barrier`; hero `ArenaGate` arch at z -78 |
| `SpeedGym` | -185, 50 | 5 treadmills (tiers I-V), use pads on the avenue side |
| `StrengthGym` | -185, -50 | 5 weight racks (tiers I-V) |
| `CompanionGrove` | -160, 205 | AFK zone volume, pond, benches, pet beds, trees, flowers |
| `DailyWheel` | 46, -18 | 8-slice wheel facing spawn, pointer, pedestal |
| `Leaderboards` | 0, 165 | Boards: Most Coins, Most Wins, Rebirths (panels face spawn) |
| `RebirthShrine` | 160, 205 | Stepped platform, neon crystal altar, 6 pillars |
| `Shops` | 185, +/-50 | Skin Shop and Premium stalls, 3 display pedestals each |
| `AnimalHall` | 70, 70 | Collection hall, 12 tiered display pedestals |
| `RampageArena` | 0, 248 | Round walled arena, gate facing spawn, boss mark, countdown board |
| `Decor` | island rim | 70 seeded trees, rock and bush clumps, 20 lamps |

Lighting: LihFolk "bright cartoon" preset (ClockTime 13.5, Brightness 2.5, Atmosphere 0.25/0.1/0.5, ColorCorrection contrast 0.08 saturation 0.15, Bloom 0.5, DepthOfField disabled).

Hooks for scripts (CollectionService tags and attributes): see [[API Contracts#World tags v0]].

Measured 2026-12-06 (read-only Luau audit): 1,206 instances, 932 parts, 451 shadow casters, 1 light; 0 floating support parts; 4 spawns clear; straight walk lines from spawn to rings, Speed Gym, east lane, leaderboards and the Rampage gate unobstructed. **Not verified visually:** Studio screenshots returned a black frame (viewport hidden), so no composition or phone-aspect check yet.

Old Keyboard Run objects (Baseplate, SportsCar, GreenTree) were moved, not deleted, to `ServerStorage.Archive_KeyboardRun`.


## 7. Detail pass v1 and ambience (built 2026-12-06)
Agent 1, on the owner's request ("more details everywhere and good VFX"). Studio-managed, same place, saved as version 21.

Research used (2026-12-06):
- Simulator hubs: landmarks and coloured districts for wayfinding, no empty dead space, more greenery (trees, grass, flowers), a pond with a bridge to fill space; keep colours from clashing ([DevForum: map building for simulators](https://devforum.roblox.com/t/a-beginners-guide-to-simulators-chapter-2-map-building/630444/4), [DevForum: what to add to fill space](https://devforum.roblox.com/t/what-should-i-add-to-fill-space-simulator-map/592273), [map-design guide](https://skills.sh/taozhuo/game-dev-skills/map-design)).
- Fight venues: even light with extra light over the ring (overhead spotlights), stands so the arena does not look empty, screens near the ring corners ([DevForum: boxing arena feedback](https://devforum.roblox.com/t/i-need-some-feedback-on-my-low-poly-boxing-arena/602622)).
- VFX limits: [[VFX#1. Rules]].

| Added | Where | Notes |
|---|---|---|
| Ring stands | `Map.Detail.RingStands` | 3 double-sided stands in the gaps between rings, 1 at each end; rows rise away from the ring; seats in the 4 zone colours |
| Ring light gantries | `Map.Detail.RingLights` | 2 poles behind each ring screen, beam and arm to a lamp housing over the canvas, one downward SpotLight per ring (no shadows) |
| Rampage braziers | `Map.Detail.RampageBraziers` | the 13 bare neon torch cubes are now bowls with rim, glowing coals, flame particles, a stand to the ground and an orange light (the old cubes stay as invisible anchors). The stands pass through the wall seams |
| Lamp cages | `Map.Decor.Lamp` | 20 lamps: bulb inside 4 bars + plate, warm PointLight |
| Grove bridge | `Map.Detail.GroveBridge` | arched plank bridge with rails across the pond |
| Spawn flags | `Map.Detail.SpawnFlags` | 4 flagpoles in the zone colours at the plaza corners |
| Grass tufts | `Map.Detail.GrassTufts` | 220 three-blade tufts on bare ground only (ray-checked), non-colliding, no shadows |
| Ambient effects | `Map.FX` | see [[VFX#3. Ambient zone effects (built 2026-12-06)]] |

Measured after the pass (Luau audit): `Workspace.Map` 1,910 parts, 708 shadow casters, 39 lights (17 new). No new collidable part blocks a path; overlaps found are intended contacts (bridge on the pond rim, brazier stands in wall seams). **Not checked by eye** (black screenshots): composition, light levels and effect sizes need a look in Studio.

Next art steps (proposal): replace greybox props with stud-voxel pipeline models (trees, rocks, lamps, fences, gym machines) once someone can import GLBs; import the treadmill and pull-up kits for the gyms; the owner's references decide the final look.
