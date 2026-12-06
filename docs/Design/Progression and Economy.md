# Progression and Economy

Status: **proposed** (Agent 1, 2026-12-06). No prices, rates or reset rules are final; the owner balances them.

Related: [[Game Design]], [[Combat and Clash]], [[Animals and Training]], [[Technical Architecture]], [[Market Research#3. Monetization rules that constrain us (verify before building)]]. Vault: [[LihFolk Vault V2/24 Worked Builds/Rebirth and Prestige System End to End|Rebirth End to End]], [[LihFolk Vault V2/22 Anti-Exploit and Security/Economy Exploits - Dupes Races and Purchase Abuse|Economy Exploits]].

## 1. Currency
One earnable currency (working name **Coins**). No second currency until a real need appears.

| Faucets (sources) | Sinks |
|---|---|
| Ring wins (server-funded reward tier) | Earnable skins |
| First win with a new species (one-time) | Animal unlocks (if priced) |
| Daily wheel | Training machine tiers |
| Rampage participation (capped) | Future: emotes, ring entry for event rings |
| Training milestones (one-time) | |

Profile keeps `Coins` (spendable) and `LifetimeCoins` (only increases) separately; leaderboards use `LifetimeCoins`.

## 2. Fight rewards
- Server-funded prize for the winner. **Never a transfer from the loser, never player-funded, never Robux.**
- Ring config defines tiers, e.g. `{100, 250, 750, 2_000, 5_000}` (placeholders).
- **Allowed max = min(Ring.MaxTier, RankCap(A), RankCap(B))** — the lower-ranked player limits the pot, so an elite player cannot run a big fight against a fresh alt.
- Both players see the tier on the ring screen and must accept.
- Reward transaction keyed by `fightId` (GUID). The profile stores recent fight ids; a second grant for the same id is a no-op.
- Loser: no coin loss. Optional small participation reward (capped, legitimacy-gated) — owner to decide.

## 3. Rank
Provisional names: Rookie, Bronze, Silver, Gold, Platinum, Diamond, Master, Beast Legend.

**Proposal:** Rank Points (RP) from legitimate wins, Elo-like: beating a higher-RP opponent gives more, a much lower one gives almost nothing. Small RP loss on defeat (floor at the tier's minimum so nobody drops a tier from one loss). Rank decides reward caps and ring access. Not purchasable, not affected by cosmetics.

## 4. Anti-boosting and anti-farming
| Control | Proposal | Effect on honest friends |
|---|---|---|
| Legitimacy gate | Fight counts only if ≥ 10 s, both attacked ≥ 3 times, both moved | None |
| Repeated opponent | Same pair: 100% reward on win 1-3 per 24 h, then 25%, then 0% coins and 0 RP; fights still playable | Can still play; rewards taper |
| Rebirth credit | A pair counts for rebirth credit at most N times per cycle (e.g. 2) | Mild |
| Rank mismatch | Big RP gap: reward capped by the lower player (section 2), RP to the winner near 0 | None |
| Rate limits | Reward grants per player per hour soft-capped with diminishing value | Very heavy players only |
| Surrender patterns | Log pairs with lopsided results + short fights; flag, never auto-ban | None |
| Server caps | Hard ceiling on coins granted per fight and per hour | None |

Suspicious activity goes to an analytics log for human review. No irreversible punishment on this evidence ([[LihFolk Vault V2/22 Anti-Exploit and Security/False Positives Lag and Fair Enforcement|False Positives]]). No coin trading or gifting exists, so there is nothing to launder through.

## 5. Rebirth
### Eligibility
- Required roster is **versioned**: `RebirthRoster v1 = {Mouse, Rabbit, Fox, Wolf, Crocodile, Gorilla, Rhino, Elephant}` (proposal).
- A cycle records `RosterVersion` at its start. Adding animals later creates roster v2 for **new** cycles only; an active cycle keeps its version.
- A species is checked when the player wins a **qualifying** fight with it: legitimacy gate passed, opponent is a real player, pair credit limit not exceeded, not cancelled. Duplicate wins with a checked species do nothing for the checklist.
- No premium item or skin needed.

### Reward
Each rebirth: the player **chooses** one exclusive rebirth skin from those not yet owned, with a 3D preview. Themes proposed: Golden, Obsidian, Crystal, Celestial, Volcanic, Frozen, Spectral, Cosmic, Ancient, Mechanical. **If all are owned:** fallback reward (proposal: a rebirth badge tier + coins) — owner to approve before the pool can run out.

### Reset options (owner chooses)
| Option | Resets | Keeps | Feel |
|---|---|---|---|
| A. Soft | Coins, cycle checklist | Animals, all training stats | Easy; weak "fresh run" feeling |
| **B. Partial (recommended)** | Coins, checklist, training stats to `RetainFraction` (e.g. 25%), animal unlocks back to tier 1 | Skins, rebirth skins, premium, lifetime stats, rank, rebirth count | Real new cycle; permanent +X% training gain per rebirth makes it faster |
| C. Hard | Everything earnable incl. ownership of animals | Purchases, cosmetics, counters | Strongest prestige; highest churn risk |
Always kept: owned skins, rebirth skins, accessories, auras, premium entitlements, lifetime stats, rebirth count, achievements.

### Transaction
Server-only, one function, no yields between the check and the write: verify eligibility → mark `PendingRebirthChoice = cycleId` → reset per rules → increment `Rebirths` → save immediately. The skin choice is a second request that only succeeds while `PendingRebirthChoice` is set, then clears it. Reconnect mid-flow: the pending choice survives in the profile. Confirmation dialog lists exactly what resets and what stays.

## 6. Skins
Rarities (provisional): Common, Uncommon, Rare, Epic, Legendary, Rebirth-exclusive. Differences go beyond recolor: material, pattern texture, small geometry accents, controlled emissive. One rig per species; skins swap textures/materials and optional accessory meshes. Skins never change stats.

Shop and inventory: 3D preview, owned / equipped / locked state, eligibility, rarity label, filter by animal, collection progress, clear price.

## 7. Premium cosmetics
- Accessories (hats, crowns, glasses, chains, wings, horns, masks, back items) on per-species **attachments** (`HeadTop`, `Neck`, `Back`, ...) with per-species offset/scale config.
- Auras: particle presets with a low-detail mode, hidden or dimmed during the windup of attacks so they never hide a tell.
- **Direct purchase and fixed-content bundles by default.** Paid random crates are **not** planned. If ever proposed: odds shown summing to 100%, `PolicyService.ArePaidRandomItemsRestricted` gating, no empty outcomes, owner approval first.
- The owner's reference "Aura Crate" (coins) is fine as an **earnable** crate if odds are shown; a Robux "Premium Aura Crate" falls under the paid random items rules.
- Fulfillment: `MarketplaceService.ProcessReceipt`, idempotent by `PurchaseId`, granted once, survives rebirth. No prices set until approved.

## 8. Daily wheel
- One free spin per UTC day: `dayKey = os.time() // 86400`. Profile stores `LastSpinDay`. Session-locked profile prevents cross-server double spins.
- Server rolls the result first, then tells the client which slice to land on. Odds shown on the wheel.
- Rewards: coins, an earnable skin, temporary training boost. No paid spins (not approved). Missing a day costs nothing.

## 9. Rampage (every 15 minutes)
| Option | Summary | Simplicity | Social | Replay |
|---|---|---|---|---|
| **A. Giant beast invasion (recommended)** | A boss animal enters the event arena; players cooperate; telegraphed slams and charges | High: reuses the attack lifecycle and hit shapes | High: co-op, no losers | Medium; add boss variants |
| B. Rampage arena | Free-for-all objective arena | Medium | Medium | High, but griefing risk |
| C. Wild outbreak | Wild creatures spawn in zones | Medium | Low-medium | Medium |
| D. Beast king | Successive 1v1 elimination | Low | High | High, long wait times |

Technical proposal: **per-server schedule aligned to the UTC clock** (`eventId = os.time() // 900`). Every server runs the same slot without cross-server messaging; a restarted server knows the current slot; rewards are keyed by `eventId` in the profile so restarts cannot double-grant. Countdown on HUD, start/end announcements, optional participation, contribution-based capped reward, full cleanup of event instances.

## 10. Global leaderboards
Launch set (proposal, 3 boards like the owner's reference but our own stats): **Lifetime Coins**, **Legit Wins**, **Rebirths**. Later: Rank, Collection size.
- `OrderedDataStore` per board, written only from profile values, only on change, staggered every ~120 s; read top 50 every ~120 s per server ([[LihFolk Vault V2/24 Worked Builds/Global Leaderboards End to End|Global Leaderboards End to End]]).
- In-world boards + a UI tab; a "this server" board from live profiles.
- Data unavailable: show last cached list with "updating" note.
