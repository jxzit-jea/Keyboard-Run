--!strict
-- ArenaService: fighting rings, matchmaking (humans first, power-matched bot fallback), the fight lifecycle,
-- server-authoritative combat (attack state machine, hit queries, clash resolver, dash validation, ring bounds,
-- movement checks), results and server-funded rewards. docs/Design/Combat and Clash.md, docs/API Contracts.md.
-- Clients send intents only (CombatAction, ArenaRequest); they never send damage, hits, positions or rewards.
-- shortcut: Money, wins and fight counters are session-only player attributes (no DataStore yet, Roadmap P3).
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Combat = require(Shared.Config:WaitForChild("Combat"))
local Formulas = require(Shared:WaitForChild("Combat"):WaitForChild("Formulas"))
local ClashResolver = require(Shared.Combat:WaitForChild("ClashResolver"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local FighterMod = require(script.Parent:WaitForChild("Fighter"))
local Bot = require(script.Parent:WaitForChild("Bot"))
type Fighter = FighterMod.Fighter

local actionEvent = Remotes.event("CombatAction")
local combatEvent = Remotes.event("CombatEvent")
local arenaEvent = Remotes.event("ArenaRequest")

local flat = FighterMod.flat
local F = Combat.Fight

type Ring = {
	Id: string,
	Model: Model,
	Center: Vector3, -- canvas top centre
	Half: number, -- half interior size (studs)
	Marks: { Vector3 },
	Exit: Vector3,
	PadCenter: Vector3,
	Fight: any?,
}
type Queued = { Player: Player, Ring: Ring, Tier: number, Since: number }
type Fight = {
	Id: string,
	Ring: Ring,
	A: Fighter,
	B: Fighter,
	Brain: Bot.Brain?,
	Phase: string, -- "Countdown" | "Live" | "Ended"
	PhaseEnd: number,
	StartedAt: number,
	Reward: number,
	Tier: number,
	Resolver: ClashResolver.Resolver,
	Rewarded: boolean,
	Done: boolean,
}

local rings: { [string]: Ring } = {}
local queue: { Queued } = {}
local fights: { [Fight]: boolean } = {}
local fightOf: { [Player]: Fight } = {}
local lastFight: { [Player]: { Ring: string, Tier: number, Bot: boolean } } = {}
local pairCount: { [string]: number } = {}
local botPaid: { [Player]: { number } } = {}
local buckets: { [Player]: { tokens: number, at: number } } = {}
local fightFolder = Instance.new("Folder")
fightFolder.Name = "Fights"
fightFolder.Parent = workspace

local function now(): number
	return workspace:GetServerTimeNow()
end

-- rings from the map (Studio-managed geometry; attribute RingId) -----------------------------------------------
local function loadRings()
	local map = workspace:FindFirstChild("Map")
	local folder = map and map:FindFirstChild("Rings")
	if not folder then
		warn("[Arena] workspace.Map.Rings missing: no fights possible")
		return
	end
	for _, m in folder:GetChildren() do
		local id = m:GetAttribute("RingId")
		local canvas = m:FindFirstChild("Canvas")
		local m1, m2 = m:FindFirstChild("FighterMark1"), m:FindFirstChild("FighterMark2")
		local p1, p2 = m:FindFirstChild("Pad1"), m:FindFirstChild("Pad2")
		if typeof(id) ~= "string" or not Combat.Rings[id] or not (canvas and canvas:IsA("BasePart")) then
			continue
		end
		if not (m1 and m1:IsA("BasePart") and m2 and m2:IsA("BasePart") and p1 and p1:IsA("BasePart") and p2 and p2:IsA("BasePart")) then
			continue
		end
		local top = canvas.Position + Vector3.new(0, canvas.Size.Y / 2, 0)
		local pads = (p1.Position + p2.Position) / 2
		local toRing = flat(top - pads).Unit
		rings[id] = {
			Id = id,
			Model = m :: Model,
			Center = top,
			Half = math.min(canvas.Size.X, canvas.Size.Z) / 2,
			Marks = { m1.Position, m2.Position },
			Exit = Vector3.new(pads.X, pads.Y, pads.Z) - toRing * F.ReturnOffset,
			PadCenter = pads,
		}
	end
end

local function rankCap(player: Player): number
	local r = player:GetAttribute("Rank")
	return Combat.RankCap[if typeof(r) == "string" then r else "Unranked"] or Combat.RankCap.Unranked
end

local function aliveBody(player: Player): (Model?, BasePart?, Humanoid?)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if c and root and root:IsA("BasePart") and hum and hum.Health > 0 and c:GetAttribute("Animal") then
		return c, root, hum
	end
	return nil, nil, nil
end

local function effectiveStats(player: Player, id: string): any
	local folder = player:FindFirstChild("TrainingStats")
	local s = folder and folder:FindFirstChild(id)
	if s then
		return s:GetAttributes()
	end
	return Animals[id].Stats
end

-- player attributes for the HUD (contract: docs/API Contracts.md "Fight HUD attributes") -------------------------
local FIGHT_ATTRS = {
	"FightId", "FightPhase", "FightPhaseEnd", "FightHealth", "FightMaxHealth", "FightOppHealth", "FightOppMaxHealth",
	"FightOpponentId", "FightOpponentAnimal", "FightOpponentName", "FightOpponentBot", "FightOpponentPower", "FightPower",
	"FightReward", "FightClashes", "FightResult", "FightRing", "AttackReadyAt", "DashReadyAt", "FightDashDistance",
	"FightAttackName", "FightDifficulty",
}

local function setQueueAttrs(player: Player, state: string?, ring: string?, tier: number?, searchEnd: number?)
	player:SetAttribute("ArenaState", state)
	player:SetAttribute("ArenaRing", ring)
	player:SetAttribute("ArenaTier", tier)
	player:SetAttribute("ArenaSearchEnd", searchEnd)
end

local function sideAttrs(fight: Fight, me: Fighter, opp: Fighter)
	local p = me.Player
	if not p then
		return
	end
	p:SetAttribute("FightId", fight.Id)
	p:SetAttribute("FightRing", fight.Ring.Id)
	p:SetAttribute("FightPhase", fight.Phase)
	p:SetAttribute("FightPhaseEnd", fight.PhaseEnd)
	p:SetAttribute("FightHealth", me.HP)
	p:SetAttribute("FightMaxHealth", me.MaxHP)
	p:SetAttribute("FightOppHealth", opp.HP)
	p:SetAttribute("FightOppMaxHealth", opp.MaxHP)
	p:SetAttribute("FightOpponentId", if opp.Player then opp.Player.UserId else nil)
	p:SetAttribute("FightOpponentAnimal", opp.Snap.Animal)
	p:SetAttribute("FightOpponentName", opp.Name)
	p:SetAttribute("FightOpponentBot", opp.IsBot)
	p:SetAttribute("FightOpponentPower", opp.Snap.Power)
	p:SetAttribute("FightPower", me.Snap.Power)
	p:SetAttribute("FightReward", fight.Reward)
	p:SetAttribute("FightClashes", me.Clashes)
	p:SetAttribute("FightResult", nil)
	p:SetAttribute("FightSummary", nil) -- the result screen fires on a fresh summary
	p:SetAttribute("AttackReadyAt", me.AttackReadyAt)
	p:SetAttribute("DashReadyAt", me.DashReadyAt)
	p:SetAttribute("FightDashDistance", me.Snap.DashDistance)
	p:SetAttribute("FightAttackName", me.Snap.Attack.Name)
	p:SetAttribute("FightDifficulty", if fight.Brain then Combat.BotProfileByRing[fight.Ring.Id] else nil)
end

local function eachPlayer(fight: Fight, fn: (Player, Fighter, Fighter) -> ())
	if fight.A.Player then
		fn(fight.A.Player, fight.A, fight.B)
	end
	if fight.B.Player then
		fn(fight.B.Player, fight.B, fight.A)
	end
end

local function opponentOf(fight: Fight, f: Fighter): Fighter
	return if fight.A == f then fight.B else fight.A
end

local function broadcast(kind: string, data: { [string]: any })
	combatEvent:FireAllClients(kind, data)
end

-- body placement ----------------------------------------------------------------------------------------------
local function groundOffset(f: Fighter): number
	return f.Hum.HipHeight + f.Root.Size.Y / 2
end

local function place(f: Fighter, pos: Vector3, lookAt: Vector3)
	local p = Vector3.new(pos.X, pos.Y + groundOffset(f) + 0.2, pos.Z)
	f.Root.AssemblyLinearVelocity = Vector3.zero
	f.Model:PivotTo(CFrame.lookAt(p, Vector3.new(lookAt.X, p.Y, lookAt.Z)))
	f.CheckPos = f.Root.Position
end

local function setMovement(f: Fighter, walk: number, jump: boolean)
	f.Hum.WalkSpeed = walk
	f.Hum.UseJumpPower = true
	f.Hum.JumpPower = if jump then (Animals[f.Snap.Animal].JumpPower or 50) else 0
end

-- velocity burst (bots on the server; players apply their own on their client, which owns their physics)
local function burst(f: Fighter, velocity: Vector3, seconds: number)
	-- lihfolk-ignore: findfirstchild-chain (type cast only; nil is handled on the next line)
	local att = f.Root:FindFirstChild("BurstAtt") :: Attachment?
	if not att then
		local a = Instance.new("Attachment")
		a.Name = "BurstAtt"
		a.Parent = f.Root
		att = a
	end
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	lv.MaxAxesForce = Vector3.new(1, 0, 1) * 1e6
	lv.VectorVelocity = velocity
	lv.Parent = f.Root
	task.delay(seconds, function()
		lv:Destroy()
	end)
end

-- fight lifecycle ---------------------------------------------------------------------------------------------
local function snapshotFor(player: Player): Formulas.Snapshot?
	local c = aliveBody(player)
	local id = player:GetAttribute("Animal")
	if not c or typeof(id) ~= "string" or not Animals[id] then
		return nil
	end
	return Formulas.snapshot(Animals[id], effectiveStats(player, id))
end

local function rewardFor(tier: number, ring: Ring): number
	return Combat.Rings[ring.Id].Tiers[tier] or 0
end

local function startFight(ring: Ring, pa: Player, pb: Player?, tier: number)
	local snapA = snapshotFor(pa)
	if not snapA then
		setQueueAttrs(pa, nil, nil, nil, nil)
		return
	end
	local ca = pa.Character :: Model
	local A = FighterMod.new(pa, ca, snapA, pa.DisplayName)
	local B: Fighter
	local brain: Bot.Brain? = nil
	if pb then
		local snapB = snapshotFor(pb)
		if not snapB then
			setQueueAttrs(pa, nil, nil, nil, nil)
			setQueueAttrs(pb, nil, nil, nil, nil)
			return
		end
		B = FighterMod.new(pb, pb.Character :: Model, snapB, pb.DisplayName)
	else
		local id, stats, _ = Bot.choose(snapA)
		local profile = Combat.BotProfileByRing[ring.Id] or "Standard"
		local label = string.format("BOT %s (%s)", string.upper(Animals[id].DisplayName), profile)
		local model = Bot.spawn(id, CFrame.new(ring.Marks[2]), label, fightFolder)
		B = FighterMod.new(nil, model, Formulas.snapshot(Animals[id], stats), label)
		brain = Bot.brain(profile)
	end
	local t = now()
	local fight: Fight = {
		Id = HttpService:GenerateGUID(false),
		Ring = ring,
		A = A,
		B = B,
		Brain = brain,
		Phase = "Countdown",
		PhaseEnd = t + F.Countdown,
		StartedAt = t,
		Reward = rewardFor(tier, ring),
		Tier = tier,
		Resolver = ClashResolver.new(Combat.ClashWindow),
		Rewarded = false,
		Done = false,
	}
	ring.Fight = fight
	fights[fight] = true
	for _, f in { A, B } do
		f.Model:SetAttribute("FightId", fight.Id)
		f.Model:SetAttribute("FightState", "Ready")
		setMovement(f, 0, false)
		if f.Player then
			fightOf[f.Player] = fight
			setQueueAttrs(f.Player, nil, nil, nil, nil)
			lastFight[f.Player] = { Ring = ring.Id, Tier = tier, Bot = pb == nil }
		end
	end
	place(A, ring.Marks[1], ring.Center)
	place(B, ring.Marks[2], ring.Center)
	eachPlayer(fight, function(_, me, opp)
		sideAttrs(fight, me, opp)
	end)
	broadcast("Start", { ring = ring.Id, a = A.Model, b = B.Model })
end

local function setPhase(fight: Fight, phase: string, endsAt: number)
	fight.Phase, fight.PhaseEnd = phase, endsAt
	eachPlayer(fight, function(p)
		p:SetAttribute("FightPhase", phase)
		p:SetAttribute("FightPhaseEnd", endsAt)
	end)
end

local function hourCount(list: { number }, t: number): number
	local n = 0
	for i = #list, 1, -1 do
		if t - list[i] > 3600 then
			table.remove(list, i)
		else
			n += 1
		end
	end
	return n
end

-- one idempotent reward transaction per fight (fight.Rewarded); the loser never pays anything
local function settle(fight: Fight, winner: Fighter?, reason: string)
	if fight.Rewarded then
		return
	end
	fight.Rewarded = true
	local t = now()
	local duration = t - fight.StartedAt - F.Countdown
	local isBot = fight.A.IsBot or fight.B.IsBot
	local legit = duration >= F.MinLegitSeconds and fight.A.Attacks >= F.MinLegitAttacks and fight.B.Attacks >= F.MinLegitAttacks
	local earned = 0
	local note = ""
	if winner and winner.Player then
		local wp = winner.Player
		if isBot then
			local list = botPaid[wp] or {}
			botPaid[wp] = list
			if hourCount(list, t) < Combat.Bot.RewardsPerHour then
				earned = math.floor(fight.Reward * Combat.Bot.RewardMult)
				table.insert(list, t)
				note = "Bot fight reward"
			else
				note = "Bot reward limit reached this hour"
			end
			wp:SetAttribute("BotWins", (wp:GetAttribute("BotWins") or 0) + 1)
		else
			local loser = opponentOf(fight, winner)
			local ids = { wp.UserId, if loser.Player then loser.Player.UserId else 0 }
			table.sort(ids)
			local key = ids[1] .. ":" .. ids[2]
			pairCount[key] = (pairCount[key] or 0) + 1
			local n = pairCount[key]
			local R = Combat.RepeatOpponent
			local mult = if n <= R.FullRewards then 1 elseif n < R.ZeroAfter then R.Taper else 0
			if reason == "Forfeit" and not legit then
				mult = 0
				note = "Opponent left too early: no reward"
			elseif mult < 1 then
				note = if mult == 0 then "Same opponent too often: no reward" else "Same opponent again: reduced reward"
			end
			earned = math.floor(fight.Reward * mult)
			wp:SetAttribute("PvPWins", (wp:GetAttribute("PvPWins") or 0) + 1)
			if legit and mult > 0 then
				-- qualifying PvP win for this species (rebirth checklist); bot wins never count
				local wins = wp:FindFirstChild("Wins")
				local id = winner.Snap.Animal
				if wins then
					wins:SetAttribute(id, (wins:GetAttribute(id) or 0) + 1)
				end
			end
		end
		if earned > 0 then
			local m = wp:GetAttribute("Money")
			wp:SetAttribute("Money", (if typeof(m) == "number" then m else 0) + earned)
		end
	end
	eachPlayer(fight, function(p, me, opp)
		local res = if winner == nil then "Draw" elseif winner == me then "Win" else "Loss"
		p:SetAttribute("Fights", (p:GetAttribute("Fights") or 0) + 1)
		p:SetAttribute("FightEarned", if winner == me then earned else 0)
		p:SetAttribute("FightNote", if winner == me then note else "")
		p:SetAttribute("FightReason", reason)
		p:SetAttribute("FightSummary", HttpService:JSONEncode({
			hits = me.Hits,
			dealt = math.floor(me.Dealt + 0.5),
			taken = math.floor(me.Taken + 0.5),
			attacks = me.Attacks,
			clashes = me.Clashes,
			dashes = me.Dashes,
			seconds = math.max(0, math.floor(duration)),
			opponent = opp.Name,
			oppAnimal = opp.Snap.Animal,
			bot = opp.IsBot,
		}))
		p:SetAttribute("FightResult", res)
	end)
	broadcast("End", { ring = fight.Ring.Id, winner = winner and winner.Model, reason = reason })
end

local function finish(fight: Fight, winner: Fighter?, reason: string)
	if fight.Phase == "Ended" then
		return
	end
	setPhase(fight, "Ended", now() + F.ResultHold)
	for _, f in { fight.A, fight.B } do
		f.State = "Ready"
		f.Hum:Move(Vector3.zero)
		if f.Model.Parent then
			setMovement(f, 0, false)
		end
	end
	settle(fight, winner, reason)
end

local function cleanup(fight: Fight)
	if fight.Done then
		return
	end
	fight.Done = true
	fights[fight] = nil
	fight.Resolver:clear()
	if fight.Ring.Fight == fight then
		fight.Ring.Fight = nil
	end
	for i, f in { fight.A, fight.B } do
		if f.IsBot then
			f.Model:Destroy()
			continue
		end
		local p = f.Player :: Player
		if fightOf[p] == fight then
			fightOf[p] = nil
		end
		if f.Model.Parent and p.Character == f.Model then
			f.Model:SetAttribute("FightId", nil)
			f.Model:SetAttribute("FightState", nil)
			local def = Animals[f.Snap.Animal]
			setMovement(f, def.WalkSpeed, true)
			local side = (fight.Ring.Exit - fight.Ring.PadCenter).Unit
			local lateral = Vector3.new(-side.Z, 0, side.X) * (if i == 1 then -8 else 8)
			place(f, fight.Ring.Exit + lateral, fight.Ring.Exit + side * 20)
		end
		for _, name in FIGHT_ATTRS do
			if name ~= "FightResult" then
				p:SetAttribute(name, nil)
			end
		end
	end
end

-- damage, clash and KO --------------------------------------------------------------------------------------------
local function midpoint(a: Fighter, b: Fighter): Vector3
	return (a.Root.Position + b.Root.Position) / 2
end

local function commitHit(fight: Fight, a: Fighter, t: Fighter, at: number)
	if fight.Phase ~= "Live" then
		return
	end
	local dmg = Formulas.hitDamage(a.Snap, t.Snap)
	t.HP = math.max(0, t.HP - dmg)
	a.Hits += 1
	a.Dealt += dmg
	t.Taken += dmg
	-- interrupt the target (its windup or active attack is cancelled); no stun-lock: HitStun < any attack cycle
	FighterMod.interrupt(t, at, "HitStun", Combat.HitStun)
	t.Model:SetAttribute("FightState", "HitStun")
	local dir = flat(t.Root.Position - a.Root.Position)
	dir = if dir.Magnitude > 1e-3 then dir.Unit else (a.AimDir or Vector3.zAxis)
	local kb = math.min(Combat.KnockbackMax, Combat.Knockback * (0.8 + 0.4 * Formulas.curve(a.Snap.Stats.Force, Combat.Stats.Damage.Scale)))
	t.DashBudget += kb * 0.25 + 2
	if t.IsBot then
		burst(t, dir * kb, 0.18)
	end
	eachPlayer(fight, function(p, me, opp)
		p:SetAttribute(if me == t then "FightHealth" else "FightOppHealth", t.HP)
		if me == t then
			p:SetAttribute("AttackReadyAt", t.AttackReadyAt)
		end
	end)
	broadcast("Hit", {
		a = a.Model,
		t = t.Model,
		dmg = math.floor(dmg + 0.5),
		pos = t.Root.Position:Lerp(a.Root.Position, 0.3),
		kb = dir * kb,
		strength = a.Snap.Attack.Strength,
		hp = t.HP,
		max = t.MaxHP,
	})
	if t.HP <= 0 then
		finish(fight, a, "KO")
	end
end

local function clash(fight: Fight, a: Fighter, b: Fighter, at: number)
	a.Clashes += 1
	b.Clashes += 1
	for _, f in { a, b } do
		FighterMod.interrupt(f, at, "Recoil", Combat.ClashRecoil)
		f.Model:SetAttribute("FightState", "Recoil")
		f.DashBudget += Combat.ClashPush * 0.3 + 2
		local away = flat(f.Root.Position - opponentOf(fight, f).Root.Position)
		if f.IsBot and away.Magnitude > 1e-3 then
			burst(f, away.Unit * Combat.ClashPush, 0.15)
		end
	end
	eachPlayer(fight, function(p, me)
		p:SetAttribute("FightClashes", me.Clashes)
		p:SetAttribute("AttackReadyAt", me.AttackReadyAt)
	end)
	broadcast("Clash", { a = a.Model, b = b.Model, pos = midpoint(a, b), push = Combat.ClashPush })
end

-- intents ---------------------------------------------------------------------------------------------------------
local function tryAttack(fight: Fight, f: Fighter): boolean
	if fight.Phase ~= "Live" then
		return false
	end
	local opp = opponentOf(fight, f)
	if not FighterMod.startAttack(f, opp, now()) then
		return false
	end
	f.Model:SetAttribute("FightState", "Windup")
	if f.IsBot and f.AimDir then
		local p = f.Root.Position
		f.Root.CFrame = CFrame.lookAt(p, p + (f.AimDir :: Vector3))
	end
	if f.Player then
		f.Player:SetAttribute("AttackReadyAt", f.AttackReadyAt)
	end
	local a = f.Snap.Attack
	broadcast("Attack", { m = f.Model, aim = f.AimDir, windup = a.Windup, total = a.Windup + a.Active + a.Recovery, id = f.AttackId })
	return true
end

local function tryDash(fight: Fight, f: Fighter, dir: Vector3): boolean
	if fight.Phase ~= "Live" or not FighterMod.startDash(f, now()) then
		return false
	end
	if f.Player then
		f.Player:SetAttribute("DashReadyAt", f.DashReadyAt)
	end
	if f.IsBot then
		burst(f, dir * (f.Snap.DashDistance / Combat.Dash.Duration), Combat.Dash.Duration)
	end
	broadcast("Dash", { m = f.Model, dir = dir })
	return true
end

-- token bucket per player for CombatAction
local function allow(player: Player): boolean
	local t = os.clock()
	local b = buckets[player]
	if not b then
		b = { tokens = Combat.InputRate, at = t }
		buckets[player] = b
	end
	b.tokens = math.min(Combat.InputRate, b.tokens + (t - b.at) * Combat.InputRate)
	b.at = t
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

actionEvent.OnServerEvent:Connect(function(player: Player, kind: unknown, x: unknown, z: unknown)
	if not allow(player) or typeof(kind) ~= "string" then
		return
	end
	local fight = fightOf[player]
	if not fight then
		return
	end
	local f = if fight.A.Player == player then fight.A else fight.B
	if kind == "Attack" then
		tryAttack(fight, f)
	elseif kind == "Dash" then
		if typeof(x) ~= "number" or typeof(z) ~= "number" or x ~= x or z ~= z then
			return
		end
		local v = Vector3.new(math.clamp(x :: number, -1, 1), 0, math.clamp(z :: number, -1, 1))
		if v.Magnitude < 0.5 then
			return
		end
		tryDash(fight, f, v.Unit)
	end
end)

-- matchmaking -----------------------------------------------------------------------------------------------------
local function dequeue(player: Player)
	for i = #queue, 1, -1 do
		if queue[i].Player == player then
			table.remove(queue, i)
		end
	end
	setQueueAttrs(player, nil, nil, nil, nil)
end

local function nearRing(player: Player, ring: Ring): boolean
	local _, root = aliveBody(player)
	return root ~= nil and flat((root :: BasePart).Position - ring.PadCenter).Magnitude <= 60
end

local function join(player: Player, ringId: unknown, tier: unknown)
	if typeof(ringId) ~= "string" or typeof(tier) ~= "number" then
		return
	end
	local ring = rings[ringId :: string]
	local t = tier :: number
	if not ring or t ~= math.floor(t) or t < 1 or t > #Combat.Rings[ring.Id].Tiers then
		return
	end
	if fightOf[player] or not nearRing(player, ring) or rewardFor(t, ring) > rankCap(player) then
		return
	end
	dequeue(player)
	-- humans first: an eligible human waiting at the same ring and tier starts a PvP fight
	for i, q in queue do
		if q.Ring == ring and q.Tier == t and q.Player ~= player and not ring.Fight then
			table.remove(queue, i)
			startFight(ring, q.Player, player, t)
			return
		end
	end
	local entry: Queued = { Player = player, Ring = ring, Tier = t, Since = now() }
	table.insert(queue, entry)
	setQueueAttrs(player, "Searching", ring.Id, t, entry.Since + F.SearchSeconds)
end

arenaEvent.OnServerEvent:Connect(function(player: Player, action: unknown, a: unknown, b: unknown)
	if not allow(player) or typeof(action) ~= "string" then
		return
	end
	if action == "Join" then
		join(player, a, b)
	elseif action == "Leave" then
		dequeue(player)
	elseif action == "Rematch" then
		local last = lastFight[player]
		if last then
			join(player, last.Ring, last.Tier)
		end
	end
end)

local function serviceQueue(t: number)
	for i = #queue, 1, -1 do
		local q = queue[i]
		if not q.Player.Parent or not aliveBody(q.Player) or not nearRing(q.Player, q.Ring) then
			table.remove(queue, i)
			if q.Player.Parent then
				setQueueAttrs(q.Player, nil, nil, nil, nil)
			end
		elseif t - q.Since >= F.SearchSeconds then
			if q.Ring.Fight then
				q.Player:SetAttribute("ArenaState", "RingBusy")
			else
				table.remove(queue, i)
				startFight(q.Ring, q.Player, nil, q.Tier)
			end
		end
	end
end

-- per-frame fight simulation --------------------------------------------------------------------------------------
local function forfeitIfGone(fight: Fight): boolean
	for _, f in { fight.A, fight.B } do
		local gone = f.Model.Parent == nil or f.Hum.Health <= 0
		if f.Player then
			gone = gone or f.Player.Parent == nil or f.Player.Character ~= f.Model
		end
		if gone then
			if fight.Phase ~= "Ended" then
				finish(fight, opponentOf(fight, f), "Forfeit")
			end
			return true
		end
	end
	return false
end

-- ring bounds + movement sanity (players own their physics; the server checks and corrects)
local function enforce(fight: Fight, f: Fighter, t: number)
	local ring = fight.Ring
	local p = f.Root.Position
	local margin = math.min(f.Root.Size.X, f.Root.Size.Z) / 2
	local rel = p - ring.Center
	local lim = ring.Half - margin
	if math.abs(rel.X) > lim + 2 or math.abs(rel.Z) > lim + 2 or rel.Y < -6 then
		local cx = ring.Center.X + math.clamp(rel.X, -lim + 1, lim - 1)
		local cz = ring.Center.Z + math.clamp(rel.Z, -lim + 1, lim - 1)
		place(f, Vector3.new(cx, ring.Center.Y, cz), ring.Center)
		return
	end
	if t - f.CheckAt >= 0.25 then
		local dt = t - f.CheckAt
		local moved = flat(p - f.CheckPos).Magnitude
		local allowed = f.Snap.WalkSpeed * 1.5 * dt + f.DashBudget + 3
		if f.CheckAt > 0 and moved > allowed and fight.Phase == "Live" then
			warn(string.format("[Arena] movement check: %s moved %.1f (allowed %.1f)", f.Name, moved, allowed))
			place(f, f.CheckPos - Vector3.new(0, groundOffset(f) + 0.2, 0), p + f.Root.CFrame.LookVector)
		end
		f.CheckPos, f.CheckAt, f.DashBudget = f.Root.Position, t, 0
	end
end

local function evictSpectators(fight: Fight)
	local ring = fight.Ring
	for _, p in Players:GetPlayers() do
		if fightOf[p] == fight then
			continue
		end
		local _, root = aliveBody(p)
		if root then
			local rel = (root :: BasePart).Position - ring.Center
			if math.abs(rel.X) < ring.Half + 2 and math.abs(rel.Z) < ring.Half + 2 and rel.Y > -4 and rel.Y < 40 then
				local c = p.Character :: Model
				c:PivotTo(CFrame.new(ring.Exit + Vector3.new(0, (root :: BasePart).Size.Y + 2, 0)))
			end
		end
	end
end

local function stepFight(fight: Fight, t: number, dt: number)
	if fight.Done or forfeitIfGone(fight) and fight.Phase ~= "Ended" then
		return
	end
	if fight.Phase == "Countdown" then
		if t >= fight.PhaseEnd then
			setPhase(fight, "Live", t + F.Duration)
			for _, f in { fight.A, fight.B } do
				setMovement(f, f.Snap.WalkSpeed, false)
				f.CheckAt = 0
			end
		end
		return
	elseif fight.Phase == "Ended" then
		if t >= fight.PhaseEnd then
			cleanup(fight)
		end
		return
	end
	-- Live
	for _, f in { fight.A, fight.B } do
		local ev = FighterMod.step(f, t)
		if ev == "Miss" then
			broadcast("Miss", { m = f.Model })
		end
		local state = f.State
		if f.Model:GetAttribute("FightState") ~= state then
			f.Model:SetAttribute("FightState", state)
		end
		enforce(fight, f, t)
	end
	-- hit queries during Active windows
	for _, f in { fight.A, fight.B } do
		if f.State == "Active" and not f.Landed then
			local opp = opponentOf(fight, f)
			if FighterMod.covers(f, opp) then
				f.Landed = true
				local other = fight.Resolver:hit(f, opp, t, f.AttackId)
				if other then
					clash(fight, f, opp, t)
				end
			end
		end
	end
	for _, pending in fight.Resolver:due(t) do
		local a, target = pending.attacker :: Fighter, pending.target :: Fighter
		commitHit(fight, a, target, t)
		if fight.Phase ~= "Live" then
			return
		end
	end
	-- bot brain
	local brain = fight.Brain
	if brain then
		local bot, opp = fight.B, fight.A
		local rel = flat(bot.Root.Position - fight.Ring.Center)
		local edge = fight.Ring.Half - math.max(bot.Root.Size.X, bot.Root.Size.Z) / 2 - 4
		local toCenter = if math.max(math.abs(rel.X), math.abs(rel.Z)) > edge then -rel.Unit * 1.5 else Vector3.zero
		local intent = Bot.think(brain, bot, opp, t, toCenter)
		if intent.Dash then
			tryDash(fight, bot, intent.Dash)
		elseif intent.Attack then
			tryAttack(fight, bot)
		end
		local busy = bot.State == "Windup" or bot.State == "Active" or bot.State == "HitStun" or bot.State == "Recoil"
		bot.Hum:Move(if busy then brain.Move * 0.25 else brain.Move)
	end
	if t >= fight.PhaseEnd then
		local fa, fb = fight.A.HP / fight.A.MaxHP, fight.B.HP / fight.B.MaxHP
		finish(fight, if math.abs(fa - fb) < 1e-3 then nil elseif fa > fb then fight.A else fight.B, "Time")
	end
	local _ = dt
end

local spectatorAt = 0
RunService.Heartbeat:Connect(function(dt)
	local t = now()
	serviceQueue(t)
	for fight in fights do
		stepFight(fight, t, dt)
	end
	if t - spectatorAt > 0.25 then
		spectatorAt = t
		for fight in fights do
			if fight.Phase ~= "Ended" then
				evictSpectators(fight)
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	dequeue(player)
	local fight = fightOf[player]
	if fight then
		local f = if fight.A.Player == player then fight.A else fight.B
		if fight.Phase ~= "Ended" then
			finish(fight, opponentOf(fight, f), "Forfeit")
		end
	end
	fightOf[player] = nil
	lastFight[player] = nil
	botPaid[player] = nil
	buckets[player] = nil
end)

game:BindToClose(function()
	for fight in fights do
		fight.Rewarded = true -- shutdown cancels open fights without rewards
		cleanup(fight)
	end
end)

loadRings()
workspace:SetAttribute("ArenaReady", true)
