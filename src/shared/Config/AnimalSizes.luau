--!strict
-- Shared size convention for animals (docs/Design/Animal Registry.md). Kept apart from the Animals map so a
-- remote string can never resolve to a non-animal entry there.
return {
	ReferenceHeight = 2.8, -- studs: Hamster standing height (relative size 1.0)
	Classes = { "Tiny", "Small", "Medium", "Large", "Giant", "Colossal" },
	RosterVersion = 1, -- bump when the required rebirth roster changes (old cycles keep their version)
}
