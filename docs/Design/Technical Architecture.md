# Technical Architecture

Status: **proposed** (Agent 1, 2026-12-06). Builds on the existing layout in [[Architecture]] (Rojo mapping, runtime rules). Interfaces become binding only when agreed in [[API Contracts]].

Related: [[Combat and Clash]], [[Animals and Training]], [[Progression and Economy]].

## 1. Principles
- Fit the existing `src/` layout; no framework dependency in Phase 1 (plain ModuleScripts, one server bootstrap, one client bootstrap).
- `--!strict` everywhere. Tunables only in `src/shared/Config/`.
- Server owns every value listed in [[Game Design#Server authority]]. Client: input, presentation, prediction of its own cosmetics.
- Build only the services a phase needs. The list below is the target, not a Phase 1 checklist.

## 2. Modules (target layout)
```
src/shared/
  Config/   Animals, Skins, Combat, Arenas, Training, Economy, Ranks, Rebirth, DailyWheel, Rampage, Leaderboards
  Net/      Remotes (single declaration file), RemoteSchemas (arg validators)
  Types/    Profile, AnimalRecord, FightState, ...
  Util/     Signal, RateLimit, Maths (Bonus curve, cone test)
src/server/
  Core/     Bootstrap, PlayerLifecycle
  Data/     ProfileStore (session lock, schema, migrations), Purchases (ProcessReceipt)
  Animals/  AnimalService (ownership, equip, animal character spawn: the player is the animal, D-016)
  Combat/   CombatService (attack state machine), HitQuery, ClashResolver
  Arena/    ArenaService (ring state machine), RewardService, AntiFarm
  Training/ TrainingService (machines + companionship zone)
  Progress/ RankService, RebirthService, EconomyService, SkinService, CosmeticService
  Events/   DailyWheelService, RampageService, LeaderboardService
src/client/
  Controllers/ Input, Camera, Animal, Combat, Arena, Training
  Effects/     Clash, Hit, Train, Rebirth
  Audio/
src/gui/       ScreenGuis
```
`src/server/Monsters/` and `src/shared/World/` come from Keyboard Run and are empty; they can be removed or reused when code work starts.

## 3. Remotes (proposal, not agreed)
| Remote | Dir | Args | Server checks |
|---|---|---|---|
| `Combat.Attack` | C→S | `seq: number` | Rate limit, in `Fighting`, state `Ready` |
| `Combat.Event` | S→C | `{kind="Hit"|"Clash"|"Miss"|"KO", ...}` | — |
| `Arena.Join` | C→S | `ringId: string, padId: string` | Near pad, not in a fight, ring state |
| `Arena.Offer` | C→S | `ringId, tierIndex: number` | Tier ≤ allowed max |
| `Arena.Accept` / `Arena.Leave` | C→S | `ringId` | State, membership |
| `Arena.State` | S→C | ring snapshot | — |
| `Training.Use` / `Training.Stop` | C→S | `machineId` | Near machine, unlocked, animal equipped |
| `Animal.Equip` | C→S | `speciesId` | Owned, not in fight |
| `Shop.BuySkin` / `Shop.EquipSkin` | C→S | `skinId` | Owned/affordable, idempotent |
| `Rebirth.Request` / `Rebirth.ChooseSkin` | C→S | — / `skinId` | Eligible / pending choice |
| `Wheel.Spin` | C→S | — | `LastSpinDay < today` |
| `Data.Snapshot` | S→C | client-safe profile view | — |
Every C→S remote: type checks on every argument (strings length-capped, numbers finite and integral where expected), per-player rate limit, state check. Unknown or invalid calls are dropped and counted.

## 4. Data schema (v1 proposal)
```lua
type AnimalRecord = {
  Speed: number, Force: number, Health: number, Companionship: number,
  TrainingXP: number, Wins: number, EquippedSkin: string?,
  Accessories: { [string]: string }, Aura: string?,
}
type Profile = {
  SchemaVersion: number,            -- 1
  Coins: number, LifetimeCoins: number,
  RankPoints: number,
  Rebirths: number,
  Animals: { [string]: AnimalRecord },   -- key = speciesId
  EquippedAnimal: string,
  Cycle: { Id: string, RosterVersion: number, WinsBySpecies: { [string]: boolean }, PairCredits: { [string]: number } },
  PendingRebirthChoice: string?,
  OwnedSkins: { [string]: true }, OwnedAccessories: { [string]: true }, OwnedAuras: { [string]: true },
  Entitlements: { [string]: true },      -- premium, never reset
  Stats: { Wins: number, Losses: number, Fights: number, Clashes: number },
  Daily: { LastSpinDay: number },
  Rampage: { LastEventId: number, Participations: number },
  RecentFightIds: { string },            -- bounded ring buffer, reward idempotency
  ProcessedPurchases: { string },        -- bounded, receipt idempotency
  Settings: { ReducedEffects: boolean, Music: number, Sfx: number },
}
```
- **Session lock** with lease + token inside the same `UpdateAsync` ([[LihFolk Vault V2/04 Data and Persistence/Session Locking and Profile Libraries|Session Locking]]). Load failure: kick with a message, **never** play on defaults and save them.
- **Migrations:** `Migrate(data)` steps `vN -> vN+1`, run on load, tests per step. Unknown fields kept.
- **Environments:** store name includes an environment suffix: `PlayerData_dev` in Studio and private test places, `PlayerData_prod` only in the published place (decided by `game.PlaceId` against a config list). Studio never touches prod.
- Schema changes need the `system:datastore-schema` reservation and a [[Decisions]] entry (existing rule).

## 5. Testing approach
- Pure logic (ClashResolver, damage band, anti-farm tapering, reward cap, rebirth eligibility, migrations) as plain modules with a test runner script in `tests/`, runnable in Studio via `execute_luau` or a TestService script.
- Multiplayer: Studio local server with 2-3 clients; Studio network emulation for latency.
- Record only observed results in [[Testing]].
