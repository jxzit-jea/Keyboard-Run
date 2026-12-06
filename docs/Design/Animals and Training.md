# Animals and Training

Status: **proposed** (Agent 1, 2026-12-06). Roster and numbers need owner approval. Player = animal is decided (D-016).

## 8. Playable animals v1 (built 2026-12-06)
Owner request (chat, 2026-12-06): "Add the GUI now so we can be an animal". Task #69, [[Decisions]] D-016 and D-017. Code is Rojo-managed in `src/`; contracts in [[API Contracts#ChooseAnimal v1]].

| Piece | File | What it does |
|---|---|---|
| Roster config | `src/shared/Config/Animals.luau` | Mouse (tier 1), Wolf (4), Gorilla (5): build scale, WalkSpeed, JumpPower, non-studded keys, picker blurb, base stats 1-10, accent colour. All values are proposals |
| Builder | `src/shared/Animals/AnimalBuild.luau` | `<Name>Data` to a studded Part model with bone parts and Motor6Ds, scaled by `k` |
| Animator | `src/shared/Animals/AnimalAnimator.luau` | plays `<Name>Clips` by writing Motor6D.Transform (root translation scaled by `k`), with cross-fade |
| Server | `src/server/Core/AnimalService.server.luau` | validates `ChooseAnimal`, builds the character (invisible collision HumanoidRootPart sized from the model, Humanoid without Animator, invisible Head on the head bone), keeps the spot and facing, respawns as the chosen animal, sets camera minimum zoom from the animal height |
| Client animation | `src/client/Controllers/AnimalAnimate.client.luau` | animates every animal character in range: Walk (rate follows ground speed), Idle, Hit on death; sets the camera subject to the new body; also animates `AnimalShowcase` display models |
| Picker GUI | `src/client/Controllers/AnimalPicker.client.luau` | "ANIMALS" HUD button + "CHOOSE YOUR BEAST" panel: one card per animal with a spinning 3D preview, tier, blurb, four stat bars and a BECOME button. Opens on join until an animal is chosen; gamepad selection; scales down on narrow screens |

Verified in a Studio playtest (place 122567182970660, 2026-12-06): picker shows three cards with previews; Become Wolf and Become Gorilla turn the player into that animal; camera follows; W walks with the Walk clip; invalid, unknown and too-fast requests are ignored; death respawns as the same animal; no script errors.

Known limits: the Humanoid has no Animator (it would reset the clip poses), so default R15 animations and emotes do not apply; Motor6D poses are local, so every client animates every animal itself; collision is one box (tails and ears pass through walls); all animals are selectable (no ownership yet); Attack/Hit/Win clips wait for the combat prototype. Not tested on a phone or with a gamepad.
Related: [[Game Design]], [[Combat and Clash]], [[Progression and Economy]], [[Asset Registry]], [[World Art and UI]].

## 1. Player and animal relationship
## 1. Player and animal relationship
**Decided 2026-12-06 by the owner: the player IS the animal ([[Decisions]] D-016).** No avatar, no companion follower, no riding.

| Option | Outside combat | In a ring | Status |
|---|---|---|---|
| A. Avatar + companion | Avatar walks, animal follows | Character swapped to the animal rig | rejected |
| B. Ride the animal | Avatar rides animal | Animal fights, rider cosmetic | rejected |
| **C. You are the animal** | Always the animal | Same | **chosen** |

Implementation notes (proposal, Phase 1+):
- `player.Character` is the equipped animal's rig from the moment the player spawns. Switching animals respawns the character as the new species (server-side, only outside fights).
- The player owns the character's physics, so movement stays responsive; the server checks speed against the species stat cap (anti-exploit baseline).
- Camera distance = base + k x animal height; small animals get a subtle outline so they stay visible next to giants.
- Training: the animal itself uses the machine (runs on the belt, lifts or pushes at the weights). Animations per species and machine kind.
- Identity: name tag above the animal; avatar items do not apply. Personalisation comes from skins, accessories and auras on the animal.
- Hub scale: doors, paths, machine pads and ring entries sized for the largest animal in that area ([[World Art and UI#Size and camera]]).

## 2. Statistics
| Stat | Raises | Combat effect (via snapshot) | Cap |
|---|---|---|---|
| Speed | Treadmill | WalkSpeed bonus, small turn rate bonus | Hard cap per species (exploit check baseline) |
| Force | Weights | Damage bonus (diminishing) | Soft cap + hits-to-kill band |
| Health | Weights | Max HP bonus (diminishing) | Soft cap + hits-to-kill band |
| Companionship | AFK zone, interactions | **None in combat** (proposal) | Level cap per animal |

**Companionship benefits (proposal, owner to choose):** training efficiency bonus (+X% gains, capped), cosmetic unlocks (bond badge, idle emotes, a bond trail), small money bonus on wins. No damage or HP. Keeps combat fair.

Max HP vs current HP: Health stat drives MaxHP in the snapshot; current HP exists only inside a fight.

## 3. Roster (preliminary, not approved)
Chosen for silhouette contrast, recognizability and one clear attack identity each. Sizes are visual scale relative to the Mouse; gameplay hitboxes are per species.

| Tier | Species | Scale | Attack idea | In rebirth roster v1 |
|---|---|---|---|---|
| 1 Tiny | Mouse | 1.0 | Quick forward bite | yes |
| 1 Tiny | Hamster | 1.1 | Roll bump | no |
| 2 Small | Rabbit | 1.4 | Hop kick | yes |
| 2 Small | Hedgehog | 1.3 | Spiky curl-ram | no |
| 3 Medium | Fox | 2.0 | Swipe | yes |
| 3 Medium | Raccoon | 1.9 | Double paw slap | no |
| 4 Strong | Wolf | 2.6 | Short pounce | yes |
| 4 Strong | Crocodile | 2.8 | Jaw snap (long, narrow) | yes |
| 5 Large | Gorilla | 3.4 | Ground slam (short arc) | yes |
| 5 Large | Bear | 3.5 | Swipe + shove | no |
| 6 Giant | Rhino | 4.0 | Short charge | yes |
| 6 Giant | Elephant | 4.5 | Trunk strike | yes |
| 7 Legend | Mammoth / original mythic | 5.0 | TBD | later |

- Visual scale range ~1x to ~5x keeps rings playable. Bigger ratios break cameras and ring sizes ([[World Art and UI#Size and camera]]).
- **Phase 1 prototype animals:** Mouse, Wolf, Gorilla (three sizes, three attack shapes).
- Unlock condition (proposal): reach tier N by owning the previous tier + a money price + a Rank minimum. Owner decides.

## 4. Data model (separation)
| Layer | Where | Mutable by | Example |
|---|---|---|---|
| Species definition | `src/shared/Config/Animals` | code only | `Wolf = {Tier=4, BaseHP=..., Attack={...}, Skins={...}}` |
| Skin definition | `src/shared/Config/Skins` | code only | `Wolf_Frost = {Animal="Wolf", Rarity="Rare", Price=...}` |
| Player-owned animal record | profile `Animals[speciesId]` | server only | `{Speed, Force, Health, Companionship, TrainingXP, Wins, EquippedSkin}` |
| Permanent unlocks | profile `OwnedSkins`, `Entitlements` | server only | set of ids |
| Rebirth cycle record | profile `Cycle` | server only | `{RosterVersion, WinsBySpecies}` |
Species definitions are frozen tables; player records are deep-copied from templates on creation so no two players share a table. Full schema: [[Technical Architecture#4. Data schema (v1 proposal)]].

## 5. Training
All gains are server ticks. The client sends only "start/stop using machine M"; the server checks position, machine ownership, equipped animal, then grants on its own timer.

### Treadmill (Speed)
- Player stands on the treadmill's pad; animal runs on the belt (running animation, belt texture scroll).
- Server tick every `TickSeconds` (e.g. 1 s): `gain = BaseGain * MachineMult * SpeciesMult * CompanionMult * Diminish(currentStat)`.
- Machine tiers gated like the owner's reference (price + "Speed needed"), shown on a sign over each machine.
- **Not click-only:** standing on the machine trains; an optional "pace" mini-game (tap in rhythm) gives a capped bonus for active players.

### Weights (Force, Health)
- Same `TrainingService` machine type with `Stats = {Force=0.7, Health=0.3}` style splits per machine.
- Species-specific animations: Gorilla lifts, Bear pushes a block, Wolf pulls a rope, Rhino pushes a sled, Elephant drags a log. One shared machine logic, animation picked by `AnimalDefs.TrainingAnim[machineKind]`.

### Companionship (AFK zone)
- Zone volume checked on the server every tick: player inside, equipped animal set, not in a fight, character alive.
- Gain per interval with a **per-session and daily cap** (proposal). Elapsed time is server time only.
- Active alternatives: pet, feed, play-fetch interactions with short cooldowns give the same stat, so AFK is not the only path.
- No anti-idle tricks: Roblox kicks idle players after ~20 min; we do not prevent it and do not reward macros. Offline progression: not planned until approved.

### Balancing config (all in `src/shared/Config/Training`)
Base gain, tick length, machine multipliers, species multipliers, stat caps, diminishing scale, costs, unlock conditions, companionship rate, session and daily caps.

## 6. Animal page (UI)
Name, species, tier, rarity, 3D viewport preview (rotate, zoom), equipped skin, animated bars for the four stats with cap marker, training progress, legitimate wins, rebirth checkmark for this cycle, skins owned / locked with prices, accessory and aura slots, unlock requirements. Detail: [[World Art and UI#4. UI]].


## 7. Starter models (built 2026-12-06)
Agent 1, on the owner's request. The three Phase 1 prototype animals, made with the `lihfolk-stud-voxel` box rig in headless Blender (stud texture on every box, chunky stepped boxes, big expressive eyes), then built in Studio from the exported data. **Status: starter art for review, not final** (the owner's references decide the final look).

| Animal | Source | Bones | Boxes | Clips (30 fps) | Height in Studio | Display |
|---|---|---|---|---|---|---|
| Mouse (tier 1) | `assets/Animals/Mouse/mouse.py` | 14 (body, head, jaw, 2 ears, 4 legs, 4 tail) | 77 | Idle 90, Walk 14, Attack 30 (bite), Hit 20, Win 60 (hops) | ~3.3 studs (scale 1.0) | `AnimalHall` Pedestal1 |
| Wolf (tier 4) | `assets/Animals/Wolf/wolf.py` | 13 (body, head, jaw, 2 ears, 4 legs, 3 tail) | 85 | Idle 90, Walk 18 (trot), Attack 32 (pounce + snap), Hit 20, Win 60 (howl) | ~8.6 studs (scale 2.6) | Pedestal7 |
| Gorilla (tier 5) | `assets/Animals/Gorilla/gorilla.py` | 10 (body, head, jaw, 2 x arm + forearm, 2 legs) | 68 | Idle 100, Walk 24 (knuckle walk), Attack 34 (two-fist ground slam), Hit 20, Win 60 (chest beat) | ~11.2 studs (scale 3.4) | Pedestal9 |

- **Files per animal** (`assets/Animals/<Name>/out/<Name>/`): `sheet.png` (4 views + 2 action poses), `loop.gif` (walk), `<Name>Data.luau` (bones + boxes, in studs at scale 1), `<Name>Clips.luau` (keyframes per clip), `<Name>.blend`. Rebuild: `blender -b --factory-startup --python <skill>/scripts/studlib.py -- <name>.py all <out dir>`, then `py <skill>/scripts/post.py <out dir>` (render frames are git-ignored).
- **In Studio:** (superseded by section 8: the Studio templates were never saved and are gone; animals are now built at runtime from the Data modules) one Part per box with studs, invisible bone parts chained by Motor6Ds in a `Joints` folder (same structure the skill's `ModelBuild`/`ModelAnimator` use, so the clips can play on them). Scale: Mouse 3.5 studs x roster scale, set at build time (attribute `BuildScale`).
- **Attack clips follow** [[Combat and Clash#3. Attack lifecycle (server state machine per fighter)]]: windup, strike, recovery are separate phases inside each clip, so the server timings can be matched later.
- **Not done yet:** skins, the rest of the roster, Attack/Hit/Win playback driven by combat. Playable characters and Idle/Walk playback: section 8.
