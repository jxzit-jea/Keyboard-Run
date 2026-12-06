# Animal Registry

Official roster, size system and model status. Source of truth in code: `src/shared/Config/Animals.luau` (+ `AnimalSizes.luau`). Every rarity, stat, unlock and price is a **proposal** until the owner balances it ([[Decisions]] D-018). Related: [[Animals and Training]], [[UI Design System]], [[Combat and Clash]], [[Asset Registry]].

## 1. Roster (owner brief 2026-12-06)

| # | Animal | Rarity | Tier | Size class | Rel. size | Shape H / L / W | Rig family | Unlock | Rebirth-required | Model |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Hamster | Common | 1 | Tiny | 1.0 | 1 / 1.15 / 0.84 (measured) | SmallQuadruped | Starter (free) | yes | **box rig v1** |
| 2 | Penguin | Common | 1 | Small | 1.2 | 1 / 0.77 / 0.77 (measured) | Biped | Coins (price unset) | yes | **box rig v1** |
| 3 | Turtle | Common | 1 | Small | 1.3 | 0.55 / 1.42 / 0.90 (measured) | Reptile | Coins | yes | **box rig v1** |
| 4 | Monkey | Uncommon | 2 | Small | 1.6 | 1 / 0.83 / 0.71 (measured) | Primate | Coins | yes | **box rig v1** |
| 5 | Cheetah | Rare | 3 | Medium | 2.1 | 0.8 / 1.51 / 0.29 (measured) | Quadruped | Coins | yes | **box rig v1** |
| 6 | Lion | Rare | 3 | Medium | 2.4 | 1 / 1.66 / 0.72 (measured) | Quadruped | Coins | yes | **box rig v1** |
| 7 | Tiger | Rare | 3 | Medium | 2.5 | 0.85 / 1.65 / 0.53 (measured) | Quadruped | Coins | yes | **box rig v1** |
| 8 | Crocodile | Epic | 4 | Medium | 2.6 | 0.35 / 2.25 / 0.71 (measured) | Reptile | Coins | yes | **box rig v1** |
| 9 | Bear | Epic | 4 | Large | 2.9 | 1 / 1.40 / 0.58 (measured) | LargeMammal | Coins | yes | **box rig v1** |
| 10 | Bison | Epic | 4 | Large | 3.1 | 1 / 1.40 / 0.81 (measured) | LargeMammal | Coins | yes | **box rig v1** |
| 11 | Elephant | Legendary | 5 | Giant | 3.7 | 1 / 1.25 / 1.00 (measured) | LargeMammal | Coins | yes | **box rig v1** |
| 12 | Mammoth | Legendary | 5 | Giant | 4.2 | 1 / 1.35 / 0.54 (measured) | LargeMammal | Coins | yes | **box rig v1** |
| 13 | T-Rex | Mythical | 6 | Colossal | 4.4 | 1 / 1.84 / 0.53 (measured) | Biped | **Undecided** (gamepass or coins) | **no** until decided | **box rig v1** |
| 14 | Dragon | Mythical | 6 | Giant | 4.2 | 0.9 / 1.70 / 0.96 (measured) | Winged | **Gamepass** (not created) | **no** (premium never required) | **box rig v1** |

Mouse, Wolf and Gorilla stay in the registry as `Legacy = true` (hub showcases, treadmill heads); they are hidden from menus and never rebirth-required.

## 2. Size convention
- Size unit = `RelativeSize x 2.8 studs` (Hamster = 1.0 = 2.8 studs tall). `Sizes.ReferenceHeight` in `AnimalSizes.luau`.
- `Shape` = height, length (nose to tail) and width as multiples of the unit, so the long, low Crocodile and the tall Elephant get different footprints. Size never feeds stats.
- Modelled animals: `BuildHeight` = measured height of the exported Data at scale 1; `Scale = unit x Shape.H / BuildHeight`.
- The owner's targets (Hamster 1.0 ... T-Rex 4.4) are used as given. Range 2.8 to 12.3 studs tall (4.4x). If giants block cameras or rings in multiplayer tests, lower `ReferenceHeight` or compress the top of the range.

## 3. Measured prototypes (in game, Studio 2026-12-06)

| Animal | Height | Length | Width | Collision box (HRP) | Boxes / tris / bones |
|---|---|---|---|---|---|
| Hamster | 2.8 | 3.2 | 2.4 | 0.6 W x 0.5 H x 0.45 L of the bounding box | 63 / 756 / 11 |
| Lion | 6.7 | 11.2 | 4.8 | same rule | 79 / 948 / 13 |
| T-Rex | 12.3 | 22.6 (about 15 without tail) | 6.5 | 3.9 x 6.3 x 10.2 (measured) | 92 / 1104 / 11 |
| Penguin | 3.4 | 2.6 | 2.6 | same rule | 61 / 732 / 8 |
| Turtle | 2.0 | 5.2 | 3.3 | same rule | 67 / 804 / 9 |
| Monkey | 4.5 | 3.7 | 3.2 | same rule | 59 / 708 / 12 |
| Cheetah | 4.7 | 8.9 | 1.7 | same rule | 91 / 1092 / 13 |
| Tiger | 6.0 | 11.5 | 3.7 | same rule | 94 / 1128 / 13 |
| Crocodile | 2.5 | 16.3 | 5.2 | same rule | 116 / 1392 / 11 |
| Bear | 8.1 | 11.4 | 4.7 | same rule | 60 / 720 / 11 |
| Bison | 8.7 | 12.2 | 7.1 | same rule | 53 / 636 / 9 |
| Elephant | 10.4 | 12.9 | 10.3 | same rule | 77 / 924 / 13 |
| Mammoth | 11.8 | 15.9 | 6.3 | same rule | 86 / 1032 / 13 |
| Dragon | 10.6 | 20.0 | 11.2 | same rule | 137 / 1644 / 16 |

The last 11 rows (2026-12-06, #81) were measured in Studio by building each model with `AnimalBuild` at its registry scale (world bounding box of the visible parts); every animal hit its target height. All 11 equip in a playtest (2026-12-06), and `workspace.SizeComparison` shows the real models.

Collision: one invisible box (`HumanoidRootPart`), visual parts have `CanCollide/CanQuery/CanTouch = false`. Tails, manes and jaws never collide. The 0.45 length factor keeps the T-Rex tail out of the collision box. Attack hitboxes are not built yet (combat is not live).

Camera: `CameraMinZoomDistance = max(1.3 x height, 0.9 x length)` so long animals do not put the camera inside their tail.

## 4. Fighting ring dimensions
Worst case: two T-Rex. Effective combat length = body without tail (about 12.5) + bite lunge (2.3) ≈ 15 studs; full length with tail 22.6.
- Rings rescaled 1.8x (2026-12-06): canvas **72 x 72 studs** (was 40), platform 79, trim 83, canvas top 7.9 above ground. Interior = 4.8x the T-Rex combat length, 3.2x its full length.
- New centres: x = -141, -47, 47, 141 at z = -152 (11-stud gaps). Each ring model has attribute `InteriorStuds = 72`.
- Gantries and sparkle FX scaled with their ring. Spectator stands moved out of the ring gaps: three across the ring avenue (z -78), two at the row ends (x ±196).
- 57 of my own decor objects (flowers, tufts, trees, rocks) that now sat inside rings were deleted. 8 loose root-level trees/bushes (owner unknown) were moved, not deleted, to z = -212.
- Not done yet: small-animal framing (a Hamster in a 72-stud ring) needs a fight camera or a configurable inner boundary once combat exists; measured multiplayer tests.

## 5. Unlocks and ownership (server)
`src/server/Core/Ownership.luau` writes what the UI reads: player attributes `Money`, `Rebirths`, `Rank`, `RebirthEligible`, `DevUnlock`, folders `Owned` and `Wins` (attribute per animal). Session-only: nothing is saved yet. Studio sessions set `DevUnlock` (every modelled animal can be equipped for testing); live servers allow only owned animals (Starter, or a gamepass once its id exists). No gamepass id or price is invented.

## 6. Pipeline (all 14 built, 2026-12-06)
All 14 official animals are built. To add or rework one: copy the closest box-rig source in `assets/Animals/<Name>/<name>.py` (Hamster for small, Lion for quadrupeds, T-Rex for bipeds/reptiles), run `run.ps1 <file> all`, review `out/<Name>/sheet.png`, copy `<Name>Data/Clips.luau` to `src/shared/Animals/`, set `Model` and the measured `BuildHeight` in the registry. Clips per animal: Idle, Walk, Attack, Hit, Win (Run, Turn, Clash, Defeat and training clips are still to do).

Front limbs are named `fore.*` on bipeds and primates (Penguin, Monkey) so training props grip them; training code looks for `fore`, then `arm`, then `leg`.
