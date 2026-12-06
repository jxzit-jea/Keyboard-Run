# World, Art and UI

Status: **proposed** (Agent 1, 2026-12-06). The owner sends final map, art and UI references; nothing here is final.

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
- Doors and paths ≥ the largest animal's width in hub areas; giants use their follower only in the hub (Option A), so the avatar stays the navigation size.

## 4. UI
House style decision pending: either the LihFolk UI kit (`lihfolk:lihfolk-ui`) or a custom kit from the owner's UI references. No emojis as icons.

Screens: HUD (coins, rank, equipped animal button, Rampage countdown), Animal collection + animal page, Skin shop, Premium shop, Ring offer/accept panel, combat HUD (two health bars, attack button with cooldown ring, CLASH pop), result screen, Rebirth checklist + reward picker, Daily wheel, Leaderboards, Settings (reduced effects, sound, controls).

Mobile: attack button bottom right ≥ 120 px, thumbstick left, nothing important in the top-left Roblox menu area. Controller: every menu reachable with `GuiService.SelectedObject`.

## 5. First-time experience (proposal, skippable)
1. Spawn with a Mouse following you; arrow to the treadmill (≤ 10 s).
2. 15 s treadmill: Speed bar fills, "+Speed" pops.
3. Weights: Force pop.
4. Beginner ring vs a **clearly labelled training dummy** ("Practice Bot", never shown as a player): teaches move, attack, clash (the dummy attacks back slowly).
5. First real reward from the dummy fight (small, one-time), then pointer to the ring row and the animal hall.
Target: first attack within 60 s of joining.
