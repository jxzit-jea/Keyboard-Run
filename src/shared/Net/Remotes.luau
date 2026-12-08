--!strict
-- Every RemoteEvent / RemoteFunction of the game, created by the server in ReplicatedStorage.Remotes.
-- Contracts (arguments, validation, rate limits) are in docs/API Contracts.md. Add new remotes here only.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EVENTS = {
	"StopTraining", -- client -> server: no payload; can only end the sender's session.
	"ChooseAnimal", -- client -> server: (species: string). Server validates and turns the player into that animal.
	-- PROPOSED (#84), no server handler yet: the client only fires it when the server offered RebirthSkinChoices.
	"ChooseRebirthSkin", -- client -> server: (choice: "Animal:Skin"). Must be one of the offered choices; once per rebirth.
	-- #86 combat (docs/API Contracts.md "Combat v1"):
	"CombatAction", -- client -> server: ("Attack") | ("Dash", dirX: number, dirZ: number). Intent only; rate-limited.
	"CombatEvent", -- server -> clients: (kind: string, data: table) Hit / Clash / Attack / Dash / KO presentation.
	"ArenaRequest", -- client -> server: ("Join", ringId, tierIndex) | ("Leave") | ("Rematch"). Server validates all.
}

local Remotes = {}

local function folder(): Folder
	if RunService:IsServer() then
		-- lihfolk-ignore: findfirstchild-chain (type cast only; nil is checked below)
		local f = ReplicatedStorage:FindFirstChild("Remotes") :: Folder?
		if not f then
			local nf = Instance.new("Folder")
			nf.Name = "Remotes"
			nf.Parent = ReplicatedStorage
			f = nf
		end
		return f :: Folder
	end
	return ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

function Remotes.event(name: string): RemoteEvent
	assert(table.find(EVENTS, name), "unknown remote " .. name)
	local f = folder()
	if RunService:IsServer() then
		-- lihfolk-ignore: findfirstchild-chain (type cast only; nil is checked below)
		local e = f:FindFirstChild(name) :: RemoteEvent?
		if not e then
			local ne = Instance.new("RemoteEvent")
			ne.Name = name
			ne.Parent = f
			e = ne
		end
		return e :: RemoteEvent
	end
	return f:WaitForChild(name) :: RemoteEvent
end

return Remotes
