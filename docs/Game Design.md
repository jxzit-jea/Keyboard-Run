# Game Design

Owner: project owner; any agent records agreed changes. Changes go through [[Decisions]].

**Game: Beast Evolution! (provisional name).** Preliminary design, written by Agent 1 on 2026-12-06 from the owner's brief. Items marked *approved* come from the owner's brief; everything else is a *proposal* until the owner confirms it. Previous concepts (Keyboard Run, Rock Paper Scissors) are archived in [[Archive/Keyboard Run Gameplay]].

## Pitch
Train a tiny animal, fight other players in the ring with one button, and grow into a giant beast. Two hits at the same moment **clash** and cancel: timing beats size.

## Pillars
1. **Understood in seconds:** move + one attack button; every system is a landmark in the hub.
2. **Skill in the ring:** readable windups, the clash rule, hits-to-kill band so stats never decide everything.
3. **Visible growth:** animals get bigger, skins get rarer, rebirths leave permanent marks.
4. **Fair economy:** server-funded rewards, no wagering, no pay-to-win.

## Core loop (approved)
Obtain animal → train (treadmill, weights, companionship) → fight in a ring → earn coins and rank → unlock bigger animals → buy skins → win with every required animal → rebirth → choose an exclusive rebirth skin → repeat.
- Short term (minutes): a training session, one fight, a daily spin, a Rampage.
- Medium (sessions): next animal, a skin, a rank tier.
- Long (weeks): rebirth checklist, rebirth skin collection, leaderboards.

## Systems
| System | Status | Design note |
|---|---|---|
| Real-time combat, one button, clash rule | approved concept, proposed details | [[Combat and Clash]] |
| Rings, fight lifecycle, reward tiers | approved concept, proposed details | [[Combat and Clash#7. Fight lifecycle (ArenaService)]], [[Progression and Economy#2. Fight rewards]] |
| Animals, 4 stats, animal page | approved concept | [[Animals and Training]] |
| Roster and unlock order | proposal | [[Animals and Training#3. Roster (preliminary, not approved)]] |
| Player-avatar relationship | **decided: the player is the animal** ([[Decisions]] D-016) | [[Animals and Training#1. Player and animal relationship]] |
| Treadmill, weights, AFK companionship | approved concept | [[Animals and Training#5. Training]] |
| Coins, rank, anti-farming | approved concept, proposed rules | [[Progression and Economy]] |
| Rebirth (per-species wins, chosen skin) | approved concept; reset rules open | [[Progression and Economy#5. Rebirth]] |
| Skins, premium accessories and auras | approved concept; prices open | [[Progression and Economy#6. Skins]] |
| Daily wheel | approved concept | [[Progression and Economy#8. Daily wheel]] |
| Rampage every 15 min | approved timing; format open (A proposed) | [[Progression and Economy#9. Rampage (every 15 minutes)]] |
| Global leaderboards | approved concept | [[Progression and Economy#10. Global leaderboards]] |
| World, art, UI, onboarding | proposal, waiting for references | [[World Art and UI]] |
| Name, icon, thumbnails | proposal | [[Branding and Discovery]] |
| Architecture, remotes, data schema | proposal | [[Technical Architecture]] |
| Phases | proposal | [[Roadmap]] |

## Server authority
The server decides: animal ownership, training gains, companionship, combat eligibility, attack states, hits, clashes, health, damage, fight results, coins, rank, rebirth eligibility, reward tiers, purchases, daily spins, Rampage rewards, leaderboard values, saved data. The client sends input and shows results.

## Out of scope (for now)
Rock Paper Scissors; player-funded wagering or Robux betting; coin trading; paid random crates (unless a compliance review and owner approval happen); paid extra spins; offline progression; separate pets (later extension, must not duplicate the combat animal).

## Open decisions (owner)
Final name · roster and unlock conditions · attack timings and balance · companionship benefits · training curves · rank requirements · reward limits · rebirth reset option (A/B/C) · rebirth skin roster and fallback reward · Rampage format · wheel reward table · premium prices · final map, art and UI style · optional pets.

Research: [[Market Research]]. Tools: [[Environment and Capabilities]]. Assets: [[Asset Registry]].

Related: [[Architecture]], [[API Contracts]].
