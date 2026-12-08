--!strict
-- Fighter: one side of a fight (a player's animal or a bot), with the server attack state machine
-- (Ready -> Windup -> Active -> Recovery -> Ready, interrupted by HitStun or ClashRecoil), dash state and the
-- server hit query. The same rules apply to players and bots (docs/Design/Combat and Clash.md section 3).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Combat = require(Shared:WaitForChild("Config"):WaitForChild("Combat"))
local Formulas = require(Shared:WaitForChild("Combat"):WaitForChild("Formulas"))

export type State = "Ready" | "Windup" | "Active" | "Recovery" | "HitStun" | "Recoil"
export type Fighter = {
	Player: Player?, -- nil for bots
	Model: Model,
	Root: BasePart,
	Hum: Humanoid,
	Snap: Formulas.Snapshot,
	Name: string,
	IsBot: boolean,
	HP: number,
	MaxHP: number,
	State: State,
	StateEnd: number,
	AttackId: number,
	AimDir: Vector3?,
	Landed: boolean, -- this attack already produced a hit (one hit per attack)
	AttackReadyAt: number,
	DashReadyAt: number,
	DashUntil: number,
	DashBudget: number, -- extra studs allowed by the movement check (dash + knockback)
	Attacks: number,
	Hits: number,
	Dealt: number,
	Taken: number,
	Clashes: number,
	Dashes: number,
	CheckPos: Vector3,
	CheckAt: number,
}

local Fighter = {}

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
Fighter.flat = flat

local function unit(v: Vector3): Vector3?
	local f = flat(v)
	return if f.Magnitude > 1e-3 then f.Unit else nil
end

function Fighter.new(player: Player?, model: Model, snap: Formulas.Snapshot, name: string): Fighter
	local root = model.PrimaryPart :: BasePart
	-- lihfolk-ignore: findfirstchild-chain (bodies come from AnimalBody, which always adds the Humanoid)
	local hum = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	return {
		Player = player,
		Model = model,
		Root = root,
		Hum = hum,
		Snap = snap,
		Name = name,
		IsBot = player == nil,
		HP = snap.MaxHP,
		MaxHP = snap.MaxHP,
		State = "Ready",
		StateEnd = 0,
		AttackId = 0,
		AimDir = nil,
		Landed = false,
		AttackReadyAt = 0,
		DashReadyAt = 0,
		DashUntil = 0,
		DashBudget = 0,
		Attacks = 0,
		Hits = 0,
		Dealt = 0,
		Taken = 0,
		Clashes = 0,
		Dashes = 0,
		CheckPos = root.Position,
		CheckAt = 0,
	}
end

function Fighter.front(f: Fighter): number
	return f.Root.Size.Z / 2
end

function Fighter.reach(f: Fighter): number
	return Fighter.front(f) + f.Snap.Attack.Reach
end

function Fighter.canAttack(f: Fighter, now: number): boolean
	return f.State == "Ready" and now >= f.AttackReadyAt - Combat.AttackGrace and now >= f.DashUntil
end

-- Starts an attack. Soft aim: if the opponent is inside SoftAimAngle and range, the attack is aimed at it
-- (the same rule for every platform and for bots; never an automatic attack).
function Fighter.startAttack(f: Fighter, opp: Fighter, now: number): boolean
	if not Fighter.canAttack(f, now) then
		return false
	end
	local a = f.Snap.Attack
	f.AttackId += 1
	f.Attacks += 1
	f.Landed = false
	f.State = "Windup"
	f.StateEnd = now + a.Windup
	f.AttackReadyAt = now + a.Windup + a.Active + a.Recovery
	local look = unit(f.Root.CFrame.LookVector) or Vector3.zAxis
	local to = flat(opp.Root.Position - f.Root.Position)
	local toU = unit(to)
	if toU then
		local angle = math.deg(math.acos(math.clamp(look:Dot(toU), -1, 1)))
		local range = Fighter.reach(f) * Combat.SoftAimRangeMult + Fighter.front(opp)
		if angle <= Combat.SoftAimAngle and to.Magnitude <= range then
			look = toU
		end
	end
	f.AimDir = look
	return true
end

-- Server hit query: does f's strike cone reach t's collision box? Uses server positions only.
function Fighter.covers(f: Fighter, t: Fighter): boolean
	local atk = f.Snap.Attack
	local aim = f.AimDir or unit(f.Root.CFrame.LookVector) or Vector3.zAxis
	local origin = f.Root.Position
	local tcf = t.Root.CFrame
	local hs = t.Root.Size / 2
	local lp = tcf:PointToObjectSpace(origin)
	local cp = tcf:PointToWorldSpace(Vector3.new(math.clamp(lp.X, -hs.X, hs.X), math.clamp(lp.Y, -hs.Y, hs.Y), math.clamp(lp.Z, -hs.Z, hs.Z)))
	local d = flat(cp - origin)
	local dist = d.Magnitude
	if dist > Fighter.front(f) + atk.Reach + Combat.ReachTolerance then
		return false
	end
	if math.abs(cp.Y - origin.Y) > f.Root.Size.Y + t.Root.Size.Y then
		return false
	end
	local du = unit(d)
	if not du or dist < Fighter.front(f) * 0.5 then
		return true -- bodies overlap in front of the attacker's centre
	end
	return math.deg(math.acos(math.clamp(aim:Dot(du), -1, 1))) <= atk.Arc
end

-- Interrupt the current action (hit stun or clash recoil). Never longer than the fastest attack cycle.
function Fighter.interrupt(f: Fighter, now: number, state: State, seconds: number)
	f.State = state
	f.StateEnd = now + seconds
	f.AttackReadyAt = now + seconds
	f.AimDir = nil
end

-- Advances timed states. Returns "Active" when the hit window opens, "Miss" when an attack ended without a hit.
function Fighter.step(f: Fighter, now: number): string?
	if f.State == "Ready" or now < f.StateEnd then
		return nil
	end
	local a = f.Snap.Attack
	if f.State == "Windup" then
		f.State = "Active"
		f.StateEnd = now + a.Active
		return "Active"
	elseif f.State == "Active" then
		f.State = "Recovery"
		f.StateEnd = now + a.Recovery
		return if f.Landed then nil else "Miss"
	end
	f.State = "Ready"
	f.AimDir = nil
	return nil
end

-- Dash: only from Ready (not during an attack or its recovery, so a miss stays punishable), with cooldown.
function Fighter.startDash(f: Fighter, now: number): boolean
	if f.State ~= "Ready" or now < f.DashUntil or now < f.DashReadyAt - Combat.AttackGrace then
		return false
	end
	local D = Combat.Dash
	f.DashUntil = now + D.Duration
	f.DashReadyAt = now + D.Duration + D.Cooldown
	f.DashBudget += f.Snap.DashDistance * 1.25
	f.Dashes += 1
	return true
end

return Fighter
