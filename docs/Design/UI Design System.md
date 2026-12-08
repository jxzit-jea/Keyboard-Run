# UI Design System

Built 2026-12-06 by Agent 1 (#78). Related: [[Animal Registry]], [[World Art and UI]], [[Graphical Style Guide]], [[API Contracts]].

## 1. Files
| File | Role |
|---|---|
| `src/shared/UI/Theme.luau` | Only place for UI colours, fonts, rarity colours, stat colours and icon asset ids |
| `src/shared/UI/Kit.luau` | Components: `button` (face on a darker lip, hover grow, press squash, disabled state with reason), `panel` (modal with header icon, title, close, pop in/out), `bar` (animated fill + value), `chip` (HUD pill), `tag` (SOON / IN DESIGN), `tabs`, `grid`, `toast` (stacked notifications), `confirm` (dialog), `text`, `icon`, `sheen` (gradient) |
| `src/shared/UI/AnimalPreview.luau` | ViewportFrame preview: one rest-pose template per animal, camera fitted to the bounding sphere (small and giant animals both fill the frame), same lights everywhere, optional spin, drag (mouse/touch) and right-stick rotate. `:Destroy()` disconnects everything |
| `src/client/UI/HUD.client.luau` | HUD + router (`ctx.open(name, arg)`, one menu at a time) |
| `src/client/UI/Panels/Animals.luau` | Collection grid + animal profile |
| `src/client/UI/Panels/Rebirth.luau` | Rebirth progress |
| `src/client/UI/Panels/Store.luau` | Skins (skins, accessory slots, auras) and premium Shop |
| `src/client/UI/Panels/Extras.luau` | Ranks, Daily wheel, Settings |

Replaced: `src/client/Controllers/AnimalPicker.client.luau` (deleted; the Animals menu covers it).

## 2. Look
FredokaOne titles, Gotham Bold body text, 2 px dark text outlines, chunky rounded buttons with a darker lip and a top-light gradient, rarity-coloured card borders and gradients, Codex icons (`assets/ui-icons`, `assets/rarity` badges) instead of emoji. Rarity colours: Common grey, Uncommon green, Rare blue, Epic purple, Legendary gold, Mythical pink-red, Rebirth-exclusive cyan.

## 3. What works and what is marked unavailable
| Area | Live now | Marked unavailable |
|---|---|---|
| HUD | Coins, rank, rebirths (server attributes, all session-only), equipped animal portrait + rarity, nav (7 buttons, right side) | Rampage chip "IN DESIGN" (no fake countdown), Wheel "SOON" |
| Animals | 14-animal grid, filters All/Owned/Locked/Playable, sort by order/rarity/size/4 stats, rarity badges, lock/owned/equipped icons, profile with rotatable 3D preview, base or trained stats (live via `AnimalStatsView`), size in studs, wins, rebirth status, skins, slots, unlock text, Equip (server-validated) | Animals without a model show "IN PRODUCTION" and cannot be equipped |
| Rebirth | Count, completion bar from server `Wins`, required-animal grid (premium excluded), resets/keeps dialog, reward explanation | Button stays "NOT ELIGIBLE" unless the server sets `RebirthEligible`; no reset code exists (rules pending) |
| Skins | Per-animal Classic skin with 3D preview, accessory slots per species, aura tab | Coin skins, rebirth skins, accessories, auras: "in design" |
| Shop | Premium animals from the registry, price from MarketplaceService when a gamepass id exists, real purchase prompt | No ids exist, so every item shows "NOT ON SALE"; cosmetics and bundles "coming later" |
| Ranks | This-server ranking from attributes | Global boards need saved data |
| Wheel | Animated wheel art | Spin disabled (reward table pending) |
| Settings | Reduced effects (turns off particles, beams, trails; local attribute `ReducedEffects`) | - |

Fight UI is built (2026-12-08, #86): see section 6. Not built yet: skin purchase confirmation (no skins for sale).

## 4. Devices
HUD offsets are designed at 1280x720 and scaled by `UIScale` (0.62 to 1.15) from the viewport. Nav sits on the right so the phone thumbstick (left) stays clear. Menus are relative-sized with a max size. Gamepad: opening a menu selects its close button; ButtonY opens Animals; right stick rotates the profile preview. Not yet checked on a real phone or controller.

## 5. Studio sync without a Rojo server
`tools/studio/SyncFromRbxasset.luau` + `tools/studio/sync.project.json`: build an rbxm, copy it into Studio's `content` folder under a new name, load it with `game:GetObjects("rbxasset://...")` and copy Source into the existing scripts. Used for every sync in #78.

## 6. HUD v3 and combat UI (2026-12-08, #86)
- **Player plate** (top left): 3D portrait, name, rarity, size, rarity pips, `PWR` (same formula the arena matches with, [[Combat Formulas]]) and a stat row Speed / Force / Health / Companionship with their icons and stat colours; values count up live from `TrainingStats.<Animal>`.
- **Day pill** under the Rampage chip: phase + clock, sun-yellow by day, moon-blue at night ([[Day Night Cycle]]).
- **Rebirth** nav button gets a green `READY!` tag when the server sets `RebirthEligible`.
- **Ring card** (`ArenaPanel.luau`, bottom centre): appears within 26 studs of a ring's pads; ring name in the ring colour, three reward tiers (locked with `RANK UP` above the rank cap), FIGHT button; then a search card (countdown bar, reward, LEAVE) or RING BUSY.
- **Fight HUD** (`FightHUD.luau`): upper-left you (portrait, name, animal, PWR, HP bar with lag fill), upper-centre timer disc (GET READY / FIGHT, last 10 s red) + reward, upper-right opponent with a `BOT · DIFFICULTY` badge for bots; centre left clear for banners (countdown, FIGHT!, CLASH!, VICTORY / DEFEAT / DRAW); lower right on touch: round ATTACK (132 px) and DASH (88 px) buttons with draining cooldown covers; keyboard and gamepad get a key-hint bar instead (F / click, Q, CTRL cursor; RT / X, RB / B on gamepad).
- **Result screen**: VICTORY / DEFEAT / DRAW, opponent, money count-up from the server's `FightEarned`, reason note (bot reduced reward, repeat taper, legit gate), six stats (hits, damage, taken, clashes, dashes, time), REMATCH and CONTINUE. Shown only after the server writes `FightSummary`.
- **Icons**: new original `Dash` icon (`assets/ui-icons/dash__normal.svg`, uploaded as `rbxassetid://105808061346591`). Every other fight icon reuses the existing set (Attack, Clash, Victory, Defeat, Health, Money, Fight, Cancel). No emoji anywhere.
- **Screenshots** (Studio, 1560x790 viewport): ring card, search card, live fight (desktop hints and forced touch layout), result screen, night HUD. Not yet captured on a phone-size viewport.
