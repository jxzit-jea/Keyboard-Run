# Combat Formulas

Status: **implemented as a proposal** (Agent 1, 2026-12-08, #86). Every number lives in `src/shared/Config/Combat.luau`; the maths is in `src/shared/Combat/Formulas.luau` (pure, no instances, shared by server and HUD). The owner balances the values.

Related: [[Combat and Clash]], [[Animals and Training]], [[Progression and Economy]], [[Day Night Cycle]].

## 1. Why a curve
Stats are species base (1-10) plus training, with no upper limit. Raw stats must not add up linearly, or a long-trained Hamster would one-shot anything. Every stat goes through one saturating curve:

`curve(x, scale) = 1 - exp(-x / scale)`  (0 at 0, 0.63 at x = scale, approaches 1)

`scale = 30` for all three combat stats, so the first 30 points matter most and later training still helps, more slowly.

## 2. Stats to combat
| Stat | Effect | Formula | Untrained Hamster / T-Rex (observed in Studio) |
|---|---|---|---|
| Health | Max HP | `80 + 140 * curve(Health)` | 93 / 116 |
| Force | Damage per landed hit | `(8 + 16 * curve(Force)) * DamageMult` | 8.6 / 13.8 |
| Force | Knockback | `Knockback 16` scaled by the Force curve, capped at `KnockbackMax 26` | presentation + spacing only |
| Speed | Walk speed | `species WalkSpeed * (1 + 0.35 * curve(Speed))`, hard cap 34 | 21.8 / 16.7 |
| Speed | Dash distance | `(13 + 0.6 * reach) * (1 + 0.25 * curve(Speed))` | 15.5 / 18.1 |
| Companionship | **none in combat** | `CompanionshipInCombat = false` | approved benefit pending ([[Animals and Training]] section 2) |

**Hits-to-kill band:** per matchup the damage is clamped so the target always needs **4 to 14** landed hits (`Formulas.hitDamage`). Big gaps in stats shorten or lengthen the fight but never remove skill (no one-shots, no endless fights).

Size changes the attack, not the stats: each size class has its own windup, active window, recovery, reach and arc (`Combat.AttackBySize`), with per-species flavour rows (`Combat.AttackOverrides`: names from the brief, small reach or arc changes). Larger animals hit harder and further but telegraph longer and recover slower.

## 3. Combat power (matchmaking and display)
`power = sqrt(MaxHP * DPS * 10) * mobility * reach * 0.72`
- `DPS = Damage / (Windup + Active + Recovery)`
- `mobility = 0.8 + 0.2 * WalkSpeed / 16`
- `reach = 1 + 0.03 * attack Reach`
- The geometric mean keeps HP (~100) and DPS (~15) on one scale; `0.72` makes an untrained Hamster read about 100.

Observed base powers of the 14 animals (untrained): 97 to 117. The HUD shows it as `PWR` on the player plate and on both fight cards.

## 4. Bots
- Power target = player power x random(0.90, 1.10) (`Combat.Bot.PowerMin/PowerMax`).
- Species: power-matched, prefers a different species from the player's.
- Stats: same species base + one training level `t` on Speed, Force and Health, solved by binary search (`Formulas.solveBotStats`) so the bot lands on the target. Companionship stays at base. No hidden multipliers: the bot runs the same `Fighter` code, attack timings, hit query and clash rule as a player.
- Stats are snapshotted at fight start (both sides), so training during a fight changes nothing.
- Checked in Studio: 27 matches at targets 100 / 140 / 220, all within the band.

## 5. Rewards (server only)
- PvP winner: the agreed ring tier (Beginner 25/50/100, Standard 50/100/250, Advanced 100/250/500, Open 250/500/1000), capped by the player's rank (`Combat.RankCap`).
- Repeat opponent: after 3 paid wins against the same opponent in 6 h, rewards drop to 25 %.
- Bot fights: reward x 0.4, at most 12 paid bot wins per hour, never counted for rebirth wins or PvP leaderboards (`BotWins` is a separate counter).
- Legit gate: a fight pays only if it lasted at least 10 s and the winner attacked at least 3 times. Settling is idempotent (one payout per fight id).
