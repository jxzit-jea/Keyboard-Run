--!strict
-- Pure combat maths (no instances, no services): stats -> fight snapshot, combat power, hits-to-kill band,
-- bot stat solving. Used by the server (authoritative) and by the client UI (power display, hints).
-- Formulas and their reasons: docs/Design/Combat Formulas.md. Tunables: Shared.Config.Combat.
local Combat = require(script.Parent.Parent.Config.Combat)

export type Stats = { Speed: number, Force: number, Health: number, Companionship: number }
export type Snapshot = {
	Animal: string,
	Stats: Stats,
	MaxHP: number,
	Damage: number, -- before the per-matchup hits-to-kill clamp
	WalkSpeed: number,
	DashDistance: number,
	Attack: Combat.AttackDef & { Name: string },
	Power: number,
}

local Formulas = {}

local POWER_NORMALIZE = 0.72 -- raw power x this: an untrained Hamster reads about 100

function Formulas.curve(x: number, scale: number): number
	return 1 - math.exp(-math.max(0, x) / scale)
end

local function stat(s: any, key: string): number
	local v = s and s[key]
	return if typeof(v) == "number" and v == v and v < math.huge then math.max(0, v) else 0
end

-- def = Shared.Config.Animals entry; stats = effective stats (species base + training)
function Formulas.snapshot(def: any, stats: any): Snapshot
	local S = Combat.Stats
	local st: Stats = {
		Speed = stat(stats, "Speed"),
		Force = stat(stats, "Force"),
		Health = stat(stats, "Health"),
		Companionship = stat(stats, "Companionship"),
	}
	local attack = Combat.attack(def.Id, def.SizeClass)
	local maxHP = S.HP.Base + S.HP.Gain * Formulas.curve(st.Health, S.HP.Scale)
	local damage = (S.Damage.Base + S.Damage.Gain * Formulas.curve(st.Force, S.Damage.Scale)) * attack.DamageMult
	local speedBonus = Formulas.curve(st.Speed, S.Move.Scale)
	local walk = math.min(S.Move.Cap, def.WalkSpeed * (1 + S.Move.Gain * speedBonus))
	local D = Combat.Dash
	local dash = (D.BaseDistance + D.ReachDistance * attack.Reach) * (1 + D.SpeedBonus * speedBonus)
	local snap: Snapshot = {
		Animal = def.Id,
		Stats = st,
		MaxHP = math.floor(maxHP + 0.5),
		Damage = damage,
		WalkSpeed = walk,
		DashDistance = dash,
		Attack = attack,
		Power = 0,
	}
	snap.Power = Formulas.power(snap)
	return snap
end

-- Effective combat power: geometric mean of survivability and damage per second, scaled by mobility and reach.
-- Normalised so different scales (HP ~100, damage ~10, speed ~20) do not simply add up.
function Formulas.power(s: Snapshot): number
	local a = s.Attack
	local cycle = a.Windup + a.Active + a.Recovery
	local dps = s.Damage / cycle
	local mobility = 0.8 + 0.2 * (s.WalkSpeed / 16)
	local reach = 1 + 0.03 * a.Reach
	return math.floor(math.sqrt(s.MaxHP * dps * 10) * mobility * reach * POWER_NORMALIZE + 0.5)
end

-- Per-matchup damage: the attacker's damage, clamped so the target needs between Min and Max landed hits.
function Formulas.hitDamage(attacker: Snapshot, target: Snapshot): number
	local band = Combat.Stats.HitsToKill
	local lo, hi = target.MaxHP / band.Max, target.MaxHP / band.Min
	return math.clamp(attacker.Damage, lo, hi)
end

-- Bot stats: same species base + one training level t on Speed, Force and Health, solved so the bot's power
-- lands on `target`. Returns nil when this species cannot reach the target (too strong untrained, or too weak).
function Formulas.solveBotStats(def: any, target: number): Stats?
	local base = def.Stats
	local function at(t: number): (number, Stats)
		local s: Stats = {
			Speed = base.Speed + t,
			Force = base.Force + t,
			Health = base.Health + t,
			Companionship = base.Companionship,
		}
		return Formulas.snapshot(def, s).Power, s
	end
	local p0, s0 = at(0)
	if p0 > target * 1.02 then
		return nil
	end
	if p0 >= target then
		return s0
	end
	local hiT = 1000
	if (at(hiT)) < target then
		return nil
	end
	local lo = 0
	for _ = 1, 30 do
		local mid = (lo + hiT) / 2
		if (at(mid)) < target then
			lo = mid
		else
			hiT = mid
		end
	end
	local _, s = at(hiT)
	return s
end

return Formulas
