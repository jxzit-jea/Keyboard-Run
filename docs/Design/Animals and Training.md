# Animals and Training

Status: **proposed** (Agent 1, 2026-12-06). Roster, numbers and the avatar relationship need owner approval.

Related: [[Game Design]], [[Combat and Clash]], [[Progression and Economy]], [[Asset Registry]], [[World Art and UI]].

## 1. Player and animal relationship
| Option | Outside combat | In a ring | Pros | Cons |
|---|---|---|---|---|
| **A. Avatar + companion** (owner's preliminary) | Avatar walks, animal follows | Character swapped to the animal rig | Avatar identity kept; matches brief | Two models per player; follower replication; camera transition |
| B. Ride the animal | Avatar rides animal | Animal fights, rider cosmetic | Shows both; vehicle-like control | Mounting rigs per species; huge animals + rider camera |
| C. You are the animal | Always the animal | Same | Simplest; size progression always visible | Loses avatar identity |

**Recommendation for the prototype:** A, built so the in-ring swap is the same code path that C would use everywhere. If playtests show the follower adds little, switching to C is cheap.
- Follower: one server-created model per player, `AlignPosition` / `AlignOrientation`, network owner = that player, path smoothing on the client. Distance-based detail (far followers: no animation).
- In ring: `player.Character` replaced by a cloned animal rig with a Humanoid (owner keeps physics, so movement stays responsive). Camera zoom set from animal size. After the fight, restore the avatar at the ring exit.
- Training: Option A plays the animal's training animation at the machine while the avatar stands at the control panel.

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
Species definitions are frozen tables; player records are deep-copied from templates on creation so no two players share a table. Full schema: [[Technical Architecture#Data schema]].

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
Name, species, tier, rarity, 3D viewport preview (rotate, zoom), equipped skin, animated bars for the four stats with cap marker, training progress, legitimate wins, rebirth checkmark for this cycle, skins owned / locked with prices, accessory and aura slots, unlock requirements. Detail: [[World Art and UI#UI]].
