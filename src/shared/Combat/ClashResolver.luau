--!strict
-- Clash resolver (the signature rule, docs/Design/Combat and Clash.md section 4). Pure: no instances, the caller
-- passes server times. A valid hit becomes PENDING; if the opposite hit (target on attacker) registers within
-- `window`, both cancel (clash, no damage). A pending hit older than `window` with no counter-hit is COMMITTED.
-- Only server-observed times are compared, never client timestamps.
export type Pending = { attacker: any, target: any, t: number, data: any }
export type Resolver = {
	window: number,
	pending: { Pending },
	hit: (self: Resolver, attacker: any, target: any, now: number, data: any) -> Pending?,
	due: (self: Resolver, now: number) -> { Pending },
	clear: (self: Resolver) -> (),
}

local Resolver = {}

-- Registers attacker's valid hit on target. Returns the opposite pending hit when this is a clash (both removed).
local function hit(self: Resolver, attacker: any, target: any, now: number, data: any): Pending?
	for i, p in self.pending do
		if p.attacker == target and p.target == attacker and now - p.t <= self.window then
			table.remove(self.pending, i)
			return p
		end
	end
	for _, p in self.pending do
		if p.attacker == attacker and p.target == target then
			return nil -- one pending hit per attacker/target pair (attack id dedupe is the caller's job)
		end
	end
	table.insert(self.pending, { attacker = attacker, target = target, t = now, data = data })
	return nil
end

-- Pending hits whose window has passed, oldest first; they are removed and must be applied by the caller.
local function due(self: Resolver, now: number): { Pending }
	local out = {}
	local i = 1
	while i <= #self.pending do
		local p = self.pending[i]
		if now - p.t > self.window then
			table.insert(out, table.remove(self.pending, i) :: Pending)
		else
			i += 1
		end
	end
	table.sort(out, function(a, b)
		return a.t < b.t
	end)
	return out
end

local function clear(self: Resolver)
	table.clear(self.pending)
end

function Resolver.new(window: number): Resolver
	return { window = window, pending = {}, hit = hit, due = due, clear = clear }
end

return Resolver
