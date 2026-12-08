--!strict
-- Combat tunables (docs/Design/Combat and Clash.md, docs/Design/Combat Formulas.md). Every number is a PROPOSAL for
-- playtesting; the owner balances them. Server code reads these values; clients read them only for prediction
-- (cooldown mirrors, camera, hints). Nothing a client reads here lets it decide a hit, damage or result.

export type AttackDef = {
	Windup: number, -- s, telegraph before the hit window
	Active: number, -- s, hit window (sampled every server frame)
	Recovery: number, -- s, vulnerable after the strike
	Reach: number, -- studs beyond the front of the collision box
	Arc: number, -- degrees, half-angle of the hit cone
	DamageMult: number, -- species flavour on top of the Force formula (kept near 1)
	Strength: number, -- hit-feel strength 0.3..1.3 (shake/hit-stop ladder, presentation only)
}

local Combat = {}

-- attack defaults per size class; species rows below override single fields
local BySize: { [string]: AttackDef } = {
	Tiny = { Windup = 0.16, Active = 0.10, Recovery = 0.30, Reach = 2.6, Arc = 50, DamageMult = 0.95, Strength = 0.45 },
	Small = { Windup = 0.20, Active = 0.11, Recovery = 0.34, Reach = 3.2, Arc = 50, DamageMult = 1.0, Strength = 0.5 },
	Medium = { Windup = 0.26, Active = 0.12, Recovery = 0.40, Reach = 4.4, Arc = 48, DamageMult = 1.0, Strength = 0.7 },
	Large = { Windup = 0.32, Active = 0.13, Recovery = 0.46, Reach = 5.4, Arc = 46, DamageMult = 1.05, Strength = 0.85 },
	Giant = { Windup = 0.38, Active = 0.14, Recovery = 0.52, Reach = 6.6, Arc = 46, DamageMult = 1.08, Strength = 1.0 },
	Colossal = { Windup = 0.42, Active = 0.15, Recovery = 0.56, Reach = 7.6, Arc = 44, DamageMult = 1.1, Strength = 1.1 },
}
Combat.AttackBySize = BySize

-- species flavour (proposal): presentation names follow the owner brief
Combat.AttackOverrides = {
	Hamster = { Name = "Quick bite" },
	Penguin = { Name = "Flipper slap" },
	Turtle = { Name = "Shell bash", Windup = 0.24 },
	Monkey = { Name = "Double swipe", Windup = 0.18 },
	Cheetah = { Name = "Lightning claw", Windup = 0.20, Recovery = 0.34 },
	Lion = { Name = "Paw strike" },
	Tiger = { Name = "Forward claw", Reach = 4.8 },
	Crocodile = { Name = "Jaw snap", Reach = 5.6, Arc = 30 },
	Bear = { Name = "Heavy paw", DamageMult = 1.1 },
	Bison = { Name = "Horn charge" },
	Elephant = { Name = "Trunk strike", Reach = 7.4, Arc = 40 },
	Mammoth = { Name = "Tusk sweep", Arc = 54 },
	TRex = { Name = "Power bite" },
	Dragon = { Name = "Claw rake" },
	Mouse = { Name = "Quick bite" },
	Wolf = { Name = "Pounce bite" },
	Gorilla = { Name = "Ground slam" },
} :: { [string]: { [string]: any } }

-- clash and hit rules -------------------------------------------------------------------------------------------
Combat.ClashWindow = 0.14 -- s: two valid hits within this window cancel (server clock only)
Combat.ClashRecoil = 0.25 -- s: both fighters briefly locked after a clash (no stun-lock)
Combat.ClashPush = 7 -- studs/s push-apart velocity after a clash
Combat.HitStun = 0.22 -- s: shorter than the fastest attack cycle, so nobody can be stun-locked
Combat.Knockback = 16 -- studs/s, scaled by attacker Force bonus, capped below
Combat.KnockbackMax = 26
Combat.SoftAimAngle = 70 -- degrees: on press, the attacker turns toward the opponent if inside this cone and range
Combat.SoftAimRangeMult = 1.6 -- x reach
Combat.ReachTolerance = 1.0 -- studs added on the server for latency (positions lag each client by its ping)
Combat.AttackGrace = 0.08 -- s: server accepts a press this early before Ready (client mirror drift)
Combat.InputRate = 12 -- max CombatAction remotes per second per player (token bucket)

-- dash ----------------------------------------------------------------------------------------------------------
Combat.Dash = {
	Duration = 0.22, -- s
	BaseDistance = 13, -- studs at Speed stat 0
	ReachDistance = 0.6, -- + this x attack reach (bigger animals dash further in absolute terms)
	SpeedBonus = 0.25, -- up to +25% distance from the Speed stat (diminishing)
	Cooldown = 1.3, -- s
	IdleDirection = "Back", -- when stationary: "Back" (away from the camera's facing) or "Facing"
}

-- statistics -> combat (docs/Design/Combat Formulas.md) ----------------------------------------------------------
-- curve(x, scale) = 1 - exp(-x / scale): 0 at 0, 0.63 at x = scale, saturates. Stats are base 1-10 + training.
Combat.Stats = {
	HP = { Base = 80, Gain = 140, Scale = 30 }, -- MaxHP = Base + Gain * curve(Health)
	Damage = { Base = 8, Gain = 16, Scale = 30 }, -- Damage = (Base + Gain * curve(Force)) * DamageMult
	Move = { Gain = 0.35, Scale = 30, Cap = 34 }, -- WalkSpeed = species * (1 + Gain * curve(Speed)), hard cap
	HitsToKill = { Min = 4, Max = 14 }, -- every fight needs between 4 and 14 landed hits (skill stays relevant)
	CompanionshipInCombat = false, -- no combat effect until the owner approves one (Animals and Training s.2)
}

-- fights --------------------------------------------------------------------------------------------------------
Combat.Fight = {
	Countdown = 3,
	Duration = 90,
	ResultHold = 4, -- s on the result screen before players are returned
	MinLegitSeconds = 10, -- PvP win counts for rebirth/leaderboards only above this and with both attacking
	MinLegitAttacks = 3,
	SearchSeconds = 6, -- wait for a human opponent before offering a bot
	ReturnOffset = 14, -- studs in front of the ring pads where fighters are returned
}

-- rewards: server-funded, winner only; never a transfer from the loser ------------------------------------------
Combat.Rings = {
	Beginner = { Tiers = { 25, 50, 100 } },
	Standard = { Tiers = { 50, 100, 250 } },
	Advanced = { Tiers = { 100, 250, 500 } },
	Open = { Tiers = { 250, 500, 1000 } },
}
Combat.RankCap = { Unranked = 250, Rookie = 250, Bronze = 500, Silver = 1000 } :: { [string]: number }
Combat.RepeatOpponent = { FullRewards = 3, Taper = 0.25, ZeroAfter = 6 } -- same pair per server session
Combat.Bot = {
	RewardMult = 0.4, -- bot wins pay 40% of the tier
	RewardsPerHour = 12, -- paid bot wins per player per hour, then 0 (fights still playable)
	PowerMin = 0.9, -- bot power = 90%..110% of the player's snapshot power
	PowerMax = 1.1,
	CountsForRebirth = false, -- bot wins never count for rebirth or PvP boards (Game Design: real player)
}

-- bot difficulty profiles: reaction and decision quality only. Bots never get extra damage or health.
Combat.BotProfiles = {
	Beginner = { Reaction = 0.42, DodgeChance = 0.15, CounterChance = 0.2, Aggression = 0.45, Mistake = 0.25, ThinkRate = 6 },
	Standard = { Reaction = 0.28, DodgeChance = 0.35, CounterChance = 0.45, Aggression = 0.6, Mistake = 0.12, ThinkRate = 8 },
	Advanced = { Reaction = 0.19, DodgeChance = 0.55, CounterChance = 0.7, Aggression = 0.7, Mistake = 0.05, ThinkRate = 10 },
} :: { [string]: { [string]: number } }
Combat.BotProfileByRing = { Beginner = "Beginner", Standard = "Standard", Advanced = "Advanced", Open = "Advanced" } :: { [string]: string }

-- camera (client presentation) ---------------------------------------------------------------------------------
Combat.Camera = {
	DistancePerHeight = 1.9, -- default distance = height x this (+ length term), clamped below
	DistancePerLength = 0.55,
	MinDistance = 9,
	MaxDistance = 44, -- giant animals stay a close third-person view, never an overhead arena view
	HeightFactor = 0.75, -- focus point at this fraction of the animal height
	PitchMin = -55, -- degrees (looking down)
	PitchMax = 25,
	DefaultPitch = -16,
	MouseSensitivity = 0.25, -- degrees per pixel
	TouchSensitivity = 0.35,
	StickSpeed = 220, -- degrees per second at full right stick
	Smoothing = 18, -- follow smoothing (1/s)
	ZoomRange = { 0.6, 1.5 }, -- x default distance (scroll / pinch)
}

function Combat.attack(id: string, sizeClass: string): AttackDef & { Name: string }
	local base = BySize[sizeClass] or BySize.Medium
	local o = Combat.AttackOverrides[id] or {}
	local a: any = table.clone(base)
	for k, v in o do
		a[k] = v
	end
	a.Name = a.Name or "Strike"
	return a
end

return Combat
