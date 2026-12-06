# Combat and Clash

Status: **proposed** (Agent 1, 2026-12-06). Nothing here is approved or implemented. Numbers are starting points for the Phase 1 prototype, all in config.

Related: [[Game Design]], [[Animals and Training]], [[Progression and Economy]], [[Technical Architecture]]. Vault: [[LihFolk Vault V2/09 Gameplay Systems/Hitboxes and Hit Detection|Hitboxes and Hit Detection]], [[LihFolk Vault V2/03 Architecture and Networking/Client Prediction and Reconciliation for Combat|Client Prediction for Combat]], [[LihFolk Vault V2/22 Anti-Exploit and Security/Detecting Combat Exploits - Reach Rate and Aim|Detecting Combat Exploits]].

## 1. Pillars
1. **One button.** Move + Attack. Nothing else in Phase 1.
2. **Readable.** Every attack has a visible windup; the hit shape matches the animation.
3. **Fair clash.** Two valid hits at about the same moment cancel. Size and Force never win a clash.
4. **Server decides.** The client sends only "I pressed attack (seq N)" and its movement. Never a hit, target, timestamp, damage or result.

## 2. Controls
| Platform | Move | Attack | Notes |
|---|---|---|---|
| PC | WASD | Left click or configurable key | Shift-lock optional |
| Mobile | Thumbstick | One large button, cooldown ring on it | Soft aim (below) |
| Controller | Left stick | R2 / RT (configurable) | Same soft aim as mobile |

**Soft aim (all platforms, proposal):** when Attack is pressed with no strong move input, the animal turns toward the nearest opponent within `SoftAimRange` and `SoftAimAngle` (e.g. 8 studs, 60 degrees). Same rule for every platform, so no platform advantage. Never auto-attacks.

## 3. Attack lifecycle (server state machine per fighter)
```
Ready --press--> Windup (t_windup) --> Active (t_active) --> Recovery (t_recovery) --> Ready
                    |                       |
                    +-- interrupted by a committed hit (-> HitStun t_stun) --+
```
- Client plays its own windup animation and sound on press (prediction); server starts the windup when the press arrives if the fighter is Ready, else ignores it (and the client rolls back the cosmetic).
- Hit queries run on the server during Active, at fixed sample points (e.g. start, middle, end of the window), against **server** positions.
- One target can be hit at most once per attack (attack id dedupe).

Per-species attack data (proposal, `AnimalDefs.Attack`):
| Field | Example (Mouse) | Example (Gorilla) |
|---|---|---|
| `Shape` | Cone, reach 3.5, half-angle 40 | Box 6x4x5 in front |
| `Windup` | 0.18 s | 0.40 s |
| `Active` | 0.10 s | 0.15 s |
| `Recovery` | 0.25 s | 0.45 s |
| `BaseDamage` | 8 | 14 |
| `Knockback` | 0 | small, capped |

Small animals attack faster with less reach; large animals slower with more reach. That is the main identity lever, not raw damage.

## 4. Clash resolver (the signature rule)
**Goal:** if A's valid hit on B and B's valid hit on A happen within a small window, neither takes damage.

### Algorithm (server, per ring)
1. When a server hit query finds that attacker X's active attack covers target Y, create a **pending hit** `{attackId, attacker X, target Y, t = os.clock()}`. Do **not** apply damage yet.
2. Look for a pending or new hit in the opposite direction (Y on X) whose time is within `ClashWindow` of this one (default **0.12 s**, config).
   - Found: **Clash.** Remove both pending hits. No damage. Both fighters go to a short `ClashRecoil` (e.g. 0.25 s, no stun-lock), small symmetric push-apart (capped), fire `Combat.Clash` to both players and spectators (spark, shockwave, sound).
3. Not found: the pending hit waits until `t + ClashWindow`. During the wait, if Y's own attack becomes Active and covers X, that is step 2. If the wait ends with no counter-hit, **commit**: apply damage to Y, interrupt Y's Windup (Y's attack is cancelled) and put Y in `HitStun`.
4. If Y was already committed-hit by X's earlier attack, Y's later attack cannot clash it (it was interrupted).

### Cases from the brief
| Case | Result |
|---|---|
| A hits, B not attacking | A's hit commits after `ClashWindow`; B takes damage |
| A and B both land within `ClashWindow` | Clash, no damage |
| A attacks and misses | No pending hit, no damage |
| Both attack, neither covers the other | No damage |
| A hits; B's hit would land later than `ClashWindow` | A commits first; B is interrupted, B's attack never lands |

### Why this design
- Only **server-observed** times are compared, never client timestamps or packet arrival pairs.
- The commit delay is the price: damage appears `ClashWindow` (about 0.12 s) after the hit. The attacker's own hit spark is predicted instantly, so the delay is hidden in the feel. Tune in playtests; log every clash with both attack ids for review.
- Latency: each client owns its character's movement, so server positions lag each client by its ping. Phase 1 uses **no rewind**, plus a reach tolerance of `reach + 1.5 studs` for validation logging. If mobile players report "my hits miss", add capped victim rewind (≤ 0.1 s of position history) later. Decision recorded in [[Decisions]] when tested.

### Clash feedback (presentation)
Spark burst and ring shockwave at the midpoint, a sharp "clang", a 2-frame camera kick for both players (respect reduced-effects setting), a "CLASH!" pop label, both animals bounce back a little. Short and identical every time so it becomes the game's signature.

## 5. Hit detection
- **Shape from data, queried on the server** (cone or box via `GetPartBoundsInBox` / maths). No `Touched`.
- Filters: same ring only, both in `Fighting` state, line of sight ray (ignore both animals), vertical limit.
- Validation logs: reach beyond tolerance, attack rate above `1 / (windup+active+recovery)`, movement speed above species cap + tolerance (see [[LihFolk Vault V2/22 Anti-Exploit and Security/Detecting Movement Exploits - Speed Fly Noclip Teleport|movement exploits]]).
- Rate limit the Attack remote (token bucket, e.g. 6/s) and drop excess silently.

## 6. Damage and fairness
Stats come from the **snapshot** taken at fight start ([[Animals and Training#2. Statistics]]).

Proposal:
```
MaxHP   = SpeciesBaseHP * (1 + HealthStatBonus(Health))
Damage  = SpeciesBaseDamage * (1 + ForceBonus(Force))
Bonus(x)= Cap * (1 - exp(-x / Scale))     -- diminishing, capped
```
**Hits-to-kill band (key fairness rule):** after computing damage, clamp so every fight needs between `MinHitsToKill` and `MaxHitsToKill` landed hits (e.g. 4 to 12, per ring). A stronger animal kills faster, but a weaker one never needs an impossible number of hits. Within a bracket, skill wins.

- Knockback: capped distance, no chain stuns. `HitStun` shorter than the fastest attacker's full attack cycle, so no lock.
- No blood. Hit flash, squash, star particles.

## 7. Fight lifecycle (ArenaService)
| Step | Server state | Notes |
|---|---|---|
| 1 | `Idle` | Ring shows "Step on a pad" and reward tiers |
| 2 | `Offer` | First player steps on pad A, picks a reward tier within eligibility |
| 3 | `Accept` | Second player steps on pad B, sees the tier, accepts (timeout 15 s) |
| 4 | `Check` | Both eligible (not in another fight, data loaded, rank caps, anti-farming) |
| 5 | `Prepare` | Swap to animal, snapshot stats, teleport to spawn marks, lock ring entry |
| 6 | `Countdown` | 3 s, attacks disabled |
| 7 | `Fighting` | Lifecycle + clash resolver; round timer (e.g. 90 s) |
| 8 | `Result` | KO, timeout (higher remaining HP %; equal = draw), forfeit (leave ring / disconnect) |
| 9 | `Reward` | One idempotent transaction keyed by `fightId` ([[Progression and Economy#2. Fight rewards]]) |
| 10 | `Cleanup` | Return both animals to the ring exit at full health, clear state, ring back to `Idle` (players are the animals, D-016) |

Edge cases:
- **Disconnect / leave ring / reset character:** forfeit. Winner gets the reward only if the fight passed minimum legitimacy (e.g. ≥ 10 s and both attacked); otherwise cancelled, no reward, no rebirth credit.
- **Simultaneous KO** (both commits on the same step): draw, no reward. Should be rare: commits are processed in order.
- **Spectators:** ring has an invisible barrier during `Fighting`; non-fighters cannot be hit and cannot hit.
- **One fight per player:** a player in any ring state ≥ `Offer` cannot join another.
- **Server shutdown:** `BindToClose` cancels open fights without reward; profiles save normally.
- **Respawn during fight:** treated as forfeit.

## 8. Balancing structures (to test, not final)
| Option | Effect |
|---|---|
| Power brackets per ring | Ring admits animals in a power range; beginners face beginners |
| Normalized ring | Stats clamped to the ring's cap; pure skill ring |
| Open ring | No clamp, smaller reward cap, rank ≥ Silver |
| Beginner protection | Players under Rank X only matched in Beginner rings |
**Recommendation:** Phase 1 builds one Normalized ring and one Open ring to compare in playtests.

## 9. Phase 1 test list
Valid hit, miss, cooldown, clash within window, hit just outside window (commits), interrupted windup, small vs large animal, KO, timeout, forfeit, disconnect mid-fight, double attack spam, fake remote args, out-of-ring hit attempts, 200 ms emulated latency on one client. See [[Testing]].
