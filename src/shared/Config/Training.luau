--!strict
-- Prototype progression: session-only, per animal. Balance is deliberately centralized.
return {
	TickSeconds = 2,
	MaxStat = 1000,
	StartDistance = 14,
	SessionDistance = 6,
	RequestCooldown = 0.5,
	TierMultipliers = { 1, 1.25, 1.5, 1.75, 2 },
	Kinds = {
		Treadmill = { Label = "Speed training", Gains = { Speed = 1 } },
		Weights = { Label = "Weight training", Gains = { Force = 1, Health = 0.5 } },
		PullupBar = { Label = "Strength training", Gains = { Force = 0.5, Health = 1 } },
		Companionship = { Label = "Companion grove", Gains = { Companionship = 1 } },
	},
}
