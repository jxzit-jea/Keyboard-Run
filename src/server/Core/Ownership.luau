--!strict
-- Ownership and progression snapshot that the UI reads (server writes, clients only read):
--   player attributes Money, Rebirths, Rank, RebirthEligible, DevUnlock
--   player.Owned  (Folder) attribute <AnimalId> = true for each owned animal
--   player.Wins   (Folder) attribute <AnimalId> = qualifying wins this rebirth cycle
-- shortcut: session-only, nothing is saved and nothing earns money or wins yet; replace the defaults with the
-- DataStore profile when the data layer lands (Roadmap P3). Studio sessions get DevUnlock (every modelled animal).
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Animals"))

local Ownership = {}

local function folder(player: Player, name: string): Folder
	local f = player:FindFirstChild(name)
	if f and f:IsA("Folder") then
		return f
	end
	local nf = Instance.new("Folder")
	nf.Name = name
	nf.Parent = player
	return nf
end

function Ownership.init(player: Player)
	if player:FindFirstChild("Owned") then
		return
	end
	player:SetAttribute("Money", 0)
	player:SetAttribute("Rebirths", 0)
	player:SetAttribute("Rank", "Unranked")
	player:SetAttribute("RebirthEligible", false)
	player:SetAttribute("DevUnlock", RunService:IsStudio())
	local wins = folder(player, "Wins")
	local owned = folder(player, "Owned")
	for id, def in Animals do
		if def.Legacy then
			continue
		end
		wins:SetAttribute(id, 0)
		if def.Unlock.Type == "Starter" then
			owned:SetAttribute(id, true)
		elseif def.Unlock.Type == "Gamepass" and def.Unlock.GamepassId then
			local passId = def.Unlock.GamepassId :: number
			task.spawn(function()
				local ok, has = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, passId)
				if ok and has and player.Parent then
					owned:SetAttribute(id, true)
				end
			end)
		end
	end
end

-- Server-side equip rule. The client mirrors it only to grey out buttons.
function Ownership.canEquip(player: Player, id: string): (boolean, string)
	local def = Animals[id]
	if not def or not def.Model then
		return false, "Model in production"
	end
	local owned = player:FindFirstChild("Owned")
	if owned and owned:GetAttribute(id) == true then
		return true, "Owned"
	end
	if player:GetAttribute("DevUnlock") == true then
		return true, "Dev unlock"
	end
	return false, "Locked"
end

return Ownership
