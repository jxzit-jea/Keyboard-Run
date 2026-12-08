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
All remotes are declared in `src/shared/Net/Remotes.luau` and created by the server in `ReplicatedStorage.Remotes` ([[Architecture#Runtime rules]]); any agent may add one after agreement.

### ChooseAnimal v2 (2026-12-06, #78)
- Provider: Agent 1 (`src/server/Core/AnimalService.server.luau`)   Consumers: Animals menu (`src/client/UI/Panels/Animals.luau`). v1's picker GUI is deleted.
- Status: proposed
- Location: `Remotes.event("ChooseAnimal")`, RemoteEvent, client to server
- Payload: `(id: string)`, a key of `src/shared/Config/Animals.luau` (the registry is a plain map with no metatable, so no other string resolves).
- Validation and limits: string, registry key, and `Ownership.canEquip(player, id)` must return true (model exists, and the player owns the animal or the server set `DevUnlock` in Studio); else ignored. One accepted request per player per 1.0 s (`CHOOSE_COOLDOWN`). No reply: the result is the player attribute `Animal` and a new character.
- Server effect: builds the animal character from `def.Model` (`<Model>Data` via `AnimalBuild`), sets `player.Character`, network owner = player, `CameraMinZoomDistance = max(0.5, height x 1.3, length x 0.9)`. Character attributes: `Animal`, `BuildScale`.

### Player progression snapshot v0 (2026-12-06, #78)
- Provider: Agent 1 (`src/server/Core/Ownership.luau`)   Consumers: HUD and menus (`src/client/UI/`)
- Server-written player attributes: `Money` (number), `Rebirths` (number), `Rank` (string), `RebirthEligible` (bool), `DevUnlock` (bool, `RunService:IsStudio()`).
- Folders under the player: `Owned` (attribute `<AnimalId> = true`), `Wins` (attribute `<AnimalId>` = qualifying wins this cycle).
- Clients only read these. Session-only: nothing is saved yet and nothing awards money or wins. The future data layer must keep the same names or bump this contract.

### Combat v1 (2026-12-08, #86)
- Provider: Agent 1 (`src/server/Combat/Arena.server.luau`)   Consumers: `CombatController`, `CombatFX`, `AnimalAnimate`, `FightHUD`, `ArenaPanel`
- Status: proposed
- `ArenaRequest` (client to server): `("Join", ringId: string, tierIndex: integer 1..3)` | `("Leave")` | `("Rematch")`. Server checks: ring exists, integer tier in range, player alive within 60 studs of the ring's pads, not fighting, tier reward <= rank cap (`Combat.RankCap`). Rematch re-joins the last ring and tier.
- `CombatAction` (client to server): `("Attack")` | `("Dash", dirX: number, dirZ: number)`. Token bucket 12/s per player; direction must be finite and non-zero (normalised on the server). Intent only: the server decides timing, hits, damage, clashes.
- `CombatEvent` (server to all clients, presentation only): `Start {ring, a, b}`, `Attack {m, aim, windup, total, id}`, `Hit {a, t, dmg, pos, kb, strength, hp, max}`, `Clash {a, b, pos, push}`, `Dash {m, dir}`, `Miss {m}`, `End {ring, winner, reason}` (`a`, `b`, `m`, `t`, `winner` are character models).
- Player attributes during a fight: `FightId, FightPhase ("Countdown" | "Live" | "Ended"), FightPhaseEnd (server time), FightHealth, FightMaxHealth, FightOppHealth, FightOppMaxHealth, FightOpponentId, FightOpponentAnimal, FightOpponentName, FightOpponentBot, FightOpponentPower, FightPower, FightReward, FightClashes, FightResult ("Win" | "Loss" | "Draw"), FightRing, AttackReadyAt, DashReadyAt (server time), FightDashDistance, FightAttackName, FightDifficulty`.
- After settling: `FightEarned`, `FightNote`, `FightReason ("KO" | "Time" | "Forfeit")`, `FightSummary` (JSON `{hits, dealt, taken, attacks, clashes, dashes, seconds, opponent, oppAnimal, bot}`), counters `Fights`, `PvPWins`, `BotWins`. Qualifying PvP wins also add to the `Wins` folder (rebirth); bot wins never do.
- Queue attributes: `ArenaState ("Searching" | "RingBusy")`, `ArenaRing`, `ArenaTier`, `ArenaSearchEnd`.
- Character attributes: `FightId`, `FightState`, `BodyHeight`, `BodyLength`, `IsBot` (bots, tag `AnimalBot`). Local-only (client prediction): `LocalAttackAt`, `LocalDashAt`.
- GUI BindableEvents in `PlayerGui.BeastUI`: `AttackRequested`, `DashRequested` (touch buttons -> `CombatController`).
- Workspace: `ArenaReady` (bool), `DayNightOffset` (seconds, [[Day Night Cycle]]). Lighting (local): `Clock`, `Night`.
- Map contract: `workspace.Map.Rings/<Model>` with attribute `RingId` (`Beginner|Standard|Advanced|Open`) and parts `Canvas`, `FighterMark1/2`, `Pad1/2`.

## UI modules v1 (2026-12-06, #78)
- `Shared.UI.Theme`: colours, fonts, rarity colours, stat colours, icon asset ids. Only place for them.
- `Shared.UI.Kit`: `make, round, stroke, sheen, text, icon, button, bar, chip, tag, toast, panel, tabs, grid, confirm`. `panel(gui, title, icon, colour)` returns `{Root, Body, Open, Close, IsOpen, OnClose}`; a panel may define `Show()`.
- `Shared.UI.AnimalPreview.new(parent, id, {Spin?, Drag?, Size?, Position?}) -> handle?` (nil when the animal has no model); `handle:Destroy()`.
- HUD router: `ctx.open(name, arg?)` with name "Animals" | "Skins" | "Shop" | "Rebirth" | "Ranks" | "Wheel" | "Settings". Details: [[UI Design System]].

## Module interfaces

### AnimalBuild / AnimalAnimator v1
- Provider: Agent 1   Consumers: AnimalService (server), AnimalPicker previews, AnimalAnimate (client)
- Status: proposed (2026-12-06)
- Location: `src/shared/Animals/`
- `AnimalBuild(data, place: CFrame, name: string, k: number, noStud: {[string]: boolean}) -> Model`: one studded Part per box welded to `B_<bone>` parts chained by Motor6Ds in `Joints`; `Root` (anchored, PrimaryPart) on the ground at `place`; attribute `BuildScale = k`.
- `AnimalAnimator.new(model, clips, k, fps?)`, `:Play(name, loop, fade?) -> seconds`, `:Step(dt)`, `:Finished()`: writes Motor6D.Transform; client only, cosmetic. Clips: Idle, Walk, Attack, Hit, Win.
- Data: `<Name>Data` and `<Name>Clips` are generated copies of `assets/Animals/<Name>/out/<Name>/`; rebuild them with the stud-voxel pipeline, never edit by hand.

### World tags v0
- Provider: Agent 1   Consumers: any agent building world systems
- Status: proposed (2026-12-06)
- Location: Studio place `Workspace.Map` ([[World Art and UI#6. Hub greybox v0 (built 2026-12-06)]])
- Tags and attributes:
  - `RingPad` (8): attributes `RingId` ("Beginner" | "Standard" | "Advanced" | "Open"), `PadId` (1 | 2). Ring models carry `RingId`; `Canvas` has `FightFloor`; `FighterMark1/2` have `FighterSlot`; `Barrier` has `RingBarrier`; screen panel has `RingScreen`.
  - `TrainingMachine` (15): models with `MachineKind` ("Treadmill" | "Weights" | "PullupBar"), `Tier` (1-5), `Rarity`, `DisplayName`; child `UsePad` (attribute `UsePad`). Treadmills also have a `Slats` folder (attributes `BeltCFrame`, `Length`, `Speed`) moved by `MachineAnimate.client` and a `Belt` part (attribute `Belt`). Streaming mode Atomic.
  - `AnimalShowcase` (3): Animal Hall display models with attribute `Animal`, animated (Idle) by `AnimalAnimate.client`.
  - `CompanionZone` (1): invisible volume `AFKZone`.
  - `DailyWheel` (1), `LeaderboardBoard` (3, attribute `Board` = "MostCoins" | "MostWins" | "Rebirths", child `Panel` with `BoardPanel`), `RebirthAltar` (1), `ShopPrompt` (2, attribute `Shop`), `AnimalDisplay` (12, attribute `AnimalDisplaySlot`), `RampageZone` (1; `BossSpawn`, `RampageCountdown` attributes on children).
- Notes: servers find world objects by tag, never by path. Prices and requirements are not on the map; scripts fill labels from config.

### Training prototype v1 (2026-12-06)
- Implemented on the owner's gym request; behavior and validation: [[Training Gym Prototype]].
- Server module `Server.Core.TrainingService`: `Init()`, `Start(player, machine) -> (boolean, reason)`, `Stop(player)`.
- Start uses server-created `UsePad.TrainPrompt.Triggered`; validates registered station, alive animal, distance, occupancy and cooldown. Grove entry/exit uses server volume checks.
- `StopTraining`: client to server RemoteEvent, no payload; only stops the sender's session. No client progression values accepted.
- Player attributes: `TrainingKind`, `TrainingStation`, `TrainingProgress`, `TrainingReps`, `TrainingMessage`. Character: `TrainingKind`, `TrainingStarted`, `TrainingGrip`. Machine: `OccupantUserId`.
- Stats: `Player.TrainingStats.<Species>` attributes Speed, Force, Health, Companionship. Session-only; persistence and movement/combat integration remain pending.
- Cosmetics use `Shared.Animals.TrainingAnimations.install(animator, scale)`, `alignGrip(animator, character)` and `TrainingProps.update(character)` through the existing animal animator.

## Asset IDs
_None yet._

Related: [[Architecture]], [[Decisions]].
