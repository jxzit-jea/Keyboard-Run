--!strict
-- Bot opponents: power-matched selection and the AI brain. Bots are always labelled BOT in the UI, use the same
-- Fighter rules as players (cooldowns, timings, clash, dash, ring bounds) and never get extra damage or health.
-- The brain sees the opponent only through a delayed observation buffer (reaction time), never future input.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Combat = require(Shared.Config:WaitForChild("Combat"))
local Formulas = require(Shared:WaitForChild("Combat"):WaitForChild("Formulas"))
local AnimalBody = require(script.Parent.Parent:WaitForChild("Core"):WaitForChild("AnimalBody"))
local FighterMod = require(script.Parent:WaitForChild("Fighter"))
type Fighter = FighterMod.Fighter

local Bot = {}

local rng = Random.new()

-- Picks a species and stats whose power is a random value in [PowerMin, PowerMax] x the player's power.
-- Prefers a different species than the player's, but any modelled non-legacy animal is allowed.
function Bot.choose(playerSnap: Formulas.Snapshot): (string, Formulas.Stats, number)
	local target = playerSnap.Power * rng:NextNumber(Combat.Bot.PowerMin + 0.03, Combat.Bot.PowerMax - 0.03)
	local options = {}
	for id, def in Animals do
		if def.Legacy or not def.Model or id == playerSnap.Animal then
			continue
		end
		local stats = Formulas.solveBotStats(def, target)
		if stats then
			table.insert(options, { id = id, stats = stats })
		end
	end
	if #options == 0 then
		local def = Animals[playerSnap.Animal]
		local stats = Formulas.solveBotStats(def, target) or def.Stats
		return playerSnap.Animal, stats, target
	end
	local pick = options[rng:NextInteger(1, #options)]
	return pick.id, pick.stats, target
end

function Bot.spawn(id: string, ground: CFrame, label: string, parent: Instance): Model
	local model = AnimalBody.build(id, ground, "Bot_" .. id, label)
	model:SetAttribute("IsBot", true)
	model.Parent = parent
	local root = model.PrimaryPart :: BasePart
	root:SetNetworkOwner(nil)
	CollectionService:AddTag(model, "AnimalBot")
	return model
end

export type Brain = {
	Profile: { [string]: number },
	Seen: { { t: number, pos: Vector3, state: string, attackId: number } },
	NextThink: number,
	Move: Vector3,
	Mode: string,
	ModeUntil: number,
	Orbit: number, -- +1 / -1 circling direction
	LastThreat: number,
	PunishedId: number,
}

function Bot.brain(profileName: string): Brain
	return {
		Profile = Combat.BotProfiles[profileName] or Combat.BotProfiles.Standard,
		Seen = {},
		NextThink = 0,
		Move = Vector3.zero,
		Mode = "Approach",
		ModeUntil = 0,
		Orbit = if rng:NextNumber() < 0.5 then 1 else -1,
		LastThreat = 0,
		PunishedId = 0,
	}
end

export type Intent = { Attack: boolean, Dash: Vector3? }

-- One decision step. `inside(pos)` returns a correction direction when pos is near the ring edge.
function Bot.think(b: Brain, me: Fighter, opp: Fighter, now: number, toCenter: Vector3): Intent
	local P = b.Profile
	-- observe (what any player could see: position, and whether a windup / recovery animation is playing)
	table.insert(b.Seen, { t = now, pos = opp.Root.Position, state = opp.State, attackId = opp.AttackId })
	while #b.Seen > 2 and b.Seen[2].t <= now - P.Reaction do
		table.remove(b.Seen, 1)
	end
	local seen = b.Seen[1]
	local intent: Intent = { Attack = false, Dash = nil }
	if now < b.NextThink then
		return intent
	end
	b.NextThink = now + 1 / P.ThinkRate * rng:NextNumber(0.8, 1.25)

	local offset = FighterMod.flat(seen.pos - me.Root.Position)
	local dist = offset.Magnitude
	local dir = if dist > 1e-3 then offset.Unit else Vector3.zAxis
	local side = Vector3.new(-dir.Z, 0, dir.X) * b.Orbit
	local gap = dist - FighterMod.front(opp) -- distance to the opponent's near side
	local reach = FighterMod.reach(me)
	local oppReach = FighterMod.reach(opp)
	local ready = FighterMod.canAttack(me, now)

	-- react to a visible attack once per attack
	local threat = (seen.state == "Windup" or seen.state == "Active") and gap <= oppReach + 2
	if threat and seen.attackId ~= b.LastThreat then
		b.LastThreat = seen.attackId
		local r = rng:NextNumber()
		if r < P.DodgeChance and me.State == "Ready" and now >= me.DashReadyAt then
			local away = (-dir + side * rng:NextNumber(0.6, 1.4)).Unit
			intent.Dash = away
			b.Mode, b.ModeUntil = "Retreat", now + 0.5
			return intent
		elseif r < P.DodgeChance + P.CounterChance * 0.5 and ready and gap <= reach then
			intent.Attack = true -- trade: may clash if both connect within the window
			return intent
		else
			b.Mode, b.ModeUntil = "Retreat", now + rng:NextNumber(0.3, 0.6)
		end
	end
	-- punish a visible recovery (missed attack)
	if seen.state == "Recovery" and seen.attackId ~= b.PunishedId and ready then
		b.PunishedId = seen.attackId
		if rng:NextNumber() < P.CounterChance then
			b.Mode, b.ModeUntil = "Punish", now + 0.7
		end
	end

	if now >= b.ModeUntil then
		if me.State == "Recovery" then
			b.Mode, b.ModeUntil = "Retreat", now + rng:NextNumber(0.25, 0.5)
		elseif gap > reach * 1.4 then
			b.Mode, b.ModeUntil = "Approach", now + rng:NextNumber(0.3, 0.8)
		elseif rng:NextNumber() < 0.35 then
			b.Mode, b.ModeUntil = "Circle", now + rng:NextNumber(0.4, 1.0)
			if rng:NextNumber() < 0.3 then
				b.Orbit = -b.Orbit
			end
		else
			b.Mode, b.ModeUntil = "Pressure", now + rng:NextNumber(0.3, 0.7)
		end
	end

	local move: Vector3
	if b.Mode == "Retreat" then
		move = -dir + side * 0.6
	elseif b.Mode == "Circle" then
		move = side + dir * (if gap > reach * 0.9 then 0.4 else -0.2)
	elseif b.Mode == "Observe" then
		move = Vector3.zero
	else -- Approach, Pressure, Punish
		move = dir + side * (if b.Mode == "Approach" then 0.35 else 0.1)
		if ready and gap <= reach * 0.95 then
			local want = if b.Mode == "Punish" then 0.9 else P.Aggression * 0.6
			if rng:NextNumber() < want then
				intent.Attack = true
				b.Mode, b.ModeUntil = "Circle", now + rng:NextNumber(0.2, 0.5)
			end
		end
	end
	-- imperfect play: occasional whiff from too far, or a hesitation
	if ready and not intent.Attack and rng:NextNumber() < P.Mistake * 0.25 and gap <= reach * 1.8 then
		intent.Attack = true
	elseif rng:NextNumber() < P.Mistake * 0.3 then
		move = Vector3.zero
	end
	move += toCenter
	b.Move = if move.Magnitude > 1e-3 then FighterMod.flat(move).Unit else Vector3.zero
	return intent
end

return Bot
