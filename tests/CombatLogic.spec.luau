--!strict
-- Studio test for the pure combat logic. Run in Studio (execute_luau or the command bar):
--   require(<this module>)(game.ReplicatedStorage.Shared)
-- Returns a list of passed checks; throws on the first failure.
return function(Shared: Instance): { string }
	local Resolver = require(Shared:WaitForChild("Combat"):WaitForChild("ClashResolver") :: ModuleScript) :: any
	local F = require(Shared.Combat:WaitForChild("Formulas") :: ModuleScript) :: any
	local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals") :: ModuleScript) :: any
	local Combat = require(Shared.Config:WaitForChild("Combat") :: ModuleScript) :: any
	local ok: { string } = {}
	local function check(cond: boolean, name: string)
		assert(cond, "FAILED: " .. name)
		table.insert(ok, name)
	end

	-- clash resolver
	local r = Resolver.new(0.14)
	check(r:hit("A", "B", 10.00, 1) == nil, "single hit is pending")
	check(#r:due(10.10) == 0, "pending not committed inside window")
	check(#r:due(10.15) == 1, "hit commits after window")
	r:hit("A", "B", 20.00, 1)
	check(r:hit("B", "A", 20.10, 1) ~= nil, "opposite hit inside window clashes")
	check(#r.pending == 0, "clash removes both hits")
	r:hit("A", "B", 30.00, 1)
	check(r:hit("B", "A", 30.20, 1) == nil, "opposite hit after window does not clash")
	local d = r:due(30.35)
	check(#d == 2 and d[1].attacker == "A", "both commit, oldest first")
	r:hit("A", "B", 40, 1)
	check(r:hit("A", "B", 40.05, 1) == nil and #r.pending == 1, "one pending per pair")
	r:clear()
	check(r:hit("C", "B", 50, 1) == nil and r:hit("B", "A", 50.01, 1) == nil, "hit on a third fighter is not a clash")

	-- formulas
	local hamster = F.snapshot(Animals.Hamster, Animals.Hamster.Stats)
	local trex = F.snapshot(Animals.TRex, Animals.TRex.Stats)
	check(hamster.Power >= 80 and hamster.Power <= 125, "untrained Hamster power about 100 (" .. hamster.Power .. ")")
	local trained = F.snapshot(Animals.Hamster, { Speed = 9, Force = 60, Health = 3, Companionship = 8 })
	check(trained.Damage > hamster.Damage, "Force raises damage")
	local tanky = F.snapshot(Animals.Hamster, { Speed = 9, Force = 2, Health = 60, Companionship = 8 })
	check(tanky.MaxHP > hamster.MaxHP, "Health raises max HP")
	local fast = F.snapshot(Animals.Hamster, { Speed = 60, Force = 2, Health = 3, Companionship = 8 })
	check(fast.WalkSpeed > hamster.WalkSpeed and fast.WalkSpeed <= Combat.Stats.Move.Cap, "Speed raises walk speed, capped")
	check(fast.DashDistance > hamster.DashDistance, "Speed raises dash distance")
	local huge = F.snapshot(Animals.Hamster, { Speed = 1e6, Force = 1e6, Health = 1e6, Companionship = 0 })
	check(huge.WalkSpeed <= Combat.Stats.Move.Cap and huge.MaxHP <= Combat.Stats.HP.Base + Combat.Stats.HP.Gain, "extreme stats stay capped")
	local comp = F.snapshot(Animals.Hamster, { Speed = 9, Force = 2, Health = 3, Companionship = 999 })
	check(comp.Power == hamster.Power, "Companionship has no combat effect")
	local band = Combat.Stats.HitsToKill
	local dmgOnT = F.hitDamage(huge, trex)
	check(trex.MaxHP / dmgOnT >= band.Min - 1e-6, "hits-to-kill floor holds for a maxed attacker")
	local dmgWeak = F.hitDamage(hamster, huge)
	check(huge.MaxHP / dmgWeak <= band.Max + 1e-6, "hits-to-kill ceiling holds for a weak attacker")
	check(F.snapshot(Animals.Hamster, { Speed = 0 / 0, Force = math.huge, Health = -5 }).MaxHP == Combat.Stats.HP.Base, "bad stat values are sanitised")

	-- bot power matching
	local matched = 0
	for _, target in { 100, 140, 220 } do
		for id, def in Animals do
			if def.Legacy or not def.Model then
				continue
			end
			local s = F.solveBotStats(def, target)
			if s then
				local p = F.snapshot(def, s).Power
				check(p >= target * 0.97 and p <= target * 1.03, "bot " .. id .. " power " .. p .. " near " .. target)
				matched += 1
			end
		end
	end
	check(matched >= 10, "many species can be power-matched (" .. matched .. ")")
	return ok
end
