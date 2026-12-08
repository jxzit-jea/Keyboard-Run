--!strict
-- Sound registry for combat and UI (lihfolk-sfx rules): ids are filled ONLY with Roblox-licensed Creator Store
-- audio or sounds the team uploaded with a licence on file (docs/Design/Asset Registry.md, audio manifest).
-- Empty id = not sourced yet: the client plays nothing and the matching visual still carries the information.
-- Community uploads found on 2026-12-08 had no verifiable rights chain (several were rips from other games),
-- so none were used. Built-in engine sounds (rbxasset://sounds/...) ship with Roblox and are safe to use.
export type Sfx = { Id: string, Volume: number, Pitch: { number }, Source: string }

local Sfx: { [string]: Sfx } = {
	Swing = { Id = "", Volume = 0.5, Pitch = { 0.95, 1.08 }, Source = "" },
	Hit = { Id = "", Volume = 0.7, Pitch = { 0.92, 1.05 }, Source = "" },
	HitTaken = { Id = "", Volume = 0.8, Pitch = { 0.95, 1.0 }, Source = "" },
	Clash = { Id = "", Volume = 0.9, Pitch = { 0.98, 1.02 }, Source = "" },
	Dash = { Id = "rbxasset://sounds/action_jump.mp3", Volume = 0.35, Pitch = { 1.25, 1.4 }, Source = "Roblox engine content (ships with the client)" },
	Land = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 0.4, Pitch = { 0.9, 1.0 }, Source = "Roblox engine content" },
	KO = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Volume = 0.35, Pitch = { 1.3, 1.4 }, Source = "Roblox engine content" },
	Countdown = { Id = "", Volume = 0.6, Pitch = { 1, 1 }, Source = "" },
	Victory = { Id = "", Volume = 0.7, Pitch = { 1, 1 }, Source = "" },
	Defeat = { Id = "", Volume = 0.6, Pitch = { 1, 1 }, Source = "" },
	UIClick = { Id = "", Volume = 0.4, Pitch = { 1, 1.06 }, Source = "" },
}

return Sfx
