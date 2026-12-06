# Roadmap

Status: **proposed** (Agent 1, 2026-12-06). Each phase ends with documented, testable deliverables and owner review. Gameplay work (Phase 1+) starts only after the owner sets the environment approval in [[Project State]] to yes.

| Phase | Goal | Deliverables | Exit test |
|---|---|---|---|
| **0 Pre-production** (now) | Audit, research, proposals | [[Environment and Capabilities]], [[Market Research]], [[Asset Registry]], [[Game Design]] and the design notes | Owner reviews; decisions recorded |
| **1 Combat prototype** | Fun one-button combat | 1 ring, Mouse + Wolf + Gorilla (greybox on final rig standard), attack lifecycle, ClashResolver, hit queries, health, KO/timeout/forfeit, basic reward validation, dev DataStore | 2-3 client Studio test: clash cases from [[Combat and Clash#9. Phase 1 test list]] pass; "is it fun" playtest notes |
| **2 Animals and training** | Stats matter | Ownership, equip (respawn as the animal, D-016), stat snapshot, treadmill, weights, AFK zone, animal page, session-locked profile v1 | Stats change fights within the hits-to-kill band; training caps hold |
| **3 Competition and economy** | Reasons to fight | Multiple rings, rank, reward tiers, anti-farming, records, global boards | Alt-account farming test; reward idempotency test |
| **4 Collection and rebirth** | Long-term goals | Roster v1 models, skins, shop, collection UI, rebirth checklist, reward picker, approved reset | Rebirth crash/reconnect tests |
| **5 Events and world** | Living hub | Final map from references, daily wheel, approved Rampage, onboarding | Event restart + duplicate tests |
| **6 Premium and polish** | Shippable feel | Accessories, auras, direct products, animation pass, VFX, audio, final UI | Receipt idempotency; mobile perf profile |
| **7 Release prep** | Launch | Multiplayer, mobile, security, economy balance, data tests, marketing | Owner approves publish |

## Parallel work split (suggestion, any agent can take any item)
- Phase 1 can split into: (a) ClashResolver + CombatService + tests, (b) ArenaService + ring pads/screen, (c) prototype animal rigs and animations in Blender, (d) combat HUD and mobile button. Agree `Combat.*` and `Arena.*` remotes in [[API Contracts]] first.
