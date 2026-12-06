# API Contracts

Interfaces one system provides and others use. A contract must be **agreed** by every agent building on it before either side builds against it. Any agent may propose one.

## How to change a contract
1. Provider adds or edits an entry with status `proposed`.
2. Provider messages every consumer (`send_agent_message`, kind `architecture` or `dependency`).
3. Consumers reply. When all agree, status becomes `agreed`, with date.
4. Breaking change to an `agreed` contract: new entry version, both sides migrate, old one marked `deprecated`.

## Entry template

```
### <Name> v1
- Provider: Agent N   Consumers: Agent M
- Status: proposed | agreed (YYYY-MM-DD) | deprecated
- Location: src/shared/...
- Signature / payload:
- Validation and limits:
- Notes:
```

## Remotes
_None yet._ All remotes are declared in `src/shared/Net/` ([[Architecture#Runtime rules]]); any agent may add one after agreement.

## Module interfaces
_None yet._

### World tags v0
- Provider: Agent 1   Consumers: any agent building world systems
- Status: proposed (2026-12-06)
- Location: Studio place `Workspace.Map` ([[World Art and UI#6. Hub greybox v0 (built 2026-12-06)]])
- Tags and attributes:
  - `RingPad` (8): attributes `RingId` ("Beginner" | "Standard" | "Advanced" | "Open"), `PadId` (1 | 2). Ring models carry `RingId`; `Canvas` has `FightFloor`; `FighterMark1/2` have `FighterSlot`; `Barrier` has `RingBarrier`; screen panel has `RingScreen`.
  - `TrainingMachine` (10): models with `MachineKind` ("Treadmill" | "Weights") and `Tier` (1-5); child `UsePad` (attribute `UsePad`).
  - `CompanionZone` (1): invisible volume `AFKZone`.
  - `DailyWheel` (1), `LeaderboardBoard` (3, attribute `Board` = "MostCoins" | "MostWins" | "Rebirths", child `Panel` with `BoardPanel`), `RebirthAltar` (1), `ShopPrompt` (2, attribute `Shop`), `AnimalDisplay` (12, attribute `AnimalDisplaySlot`), `RampageZone` (1; `BossSpawn`, `RampageCountdown` attributes on children).
- Notes: servers find world objects by tag, never by path. Prices and requirements are not on the map; scripts fill labels from config.

## Asset IDs
_None yet._

Related: [[Architecture]], [[Decisions]].
