--!strict
-- AnimalService: turns a player into their chosen animal (D-016: players ARE the animals).
-- Remote ChooseAnimal(species) is validated here (type, roster, rate). The server builds the character:
-- an invisible collision HumanoidRootPart + Humanoid, with the stud-voxel animal welded on (AnimalBuild).
-- Clients animate every animal character locally (AnimalAnimate.client), cosmetic only.
-- Equip rule lives in Ownership.canEquip (owned, or any modelled animal in Studio sessions).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local Ownership = require(script.Parent:WaitForChild("Ownership"))
local AnimalBody = require(script.Parent:WaitForChild("AnimalBody"))

local CHOOSE_COOLDOWN = 1.0 -- seconds between accepted ChooseAnimal requests per player
local CAMERA_ZOOM_PER_STUD = 1.3 -- minimum camera distance per stud of animal height
local CAMERA_ZOOM_PER_LENGTH = 0.9 -- minimum camera distance per stud of animal length (nose to tail)

local chooseEvent = Remotes.event("ChooseAnimal")
local lastChoose: { [Player]: number } = {}
local function spawnCFrame(player: Player): CFrame
	local old = player.Character
	local hrp = if old then old:FindFirstChild("HumanoidRootPart") else nil
	local oldHum = if old then old:FindFirstChildOfClass("Humanoid") else nil
	if hrp and hrp:IsA("BasePart") and oldHum and oldHum.Health > 0 then
		-- keep the spot where the player stood, facing the same way
		local look = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { old :: Model }
		local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -40, 0), params)
		local pos = if hit then hit.Position else hrp.Position - Vector3.new(0, 3, 0)
		return CFrame.lookAt(pos, pos + (if look.Magnitude > 0.01 then look else Vector3.zAxis * -1))
	end
	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawn then
		return CFrame.new(spawn.Position + Vector3.new(math.random(-6, 6), spawn.Size.Y / 2, math.random(-6, 6)))
	end
	return CFrame.new(0, 5, 0)
end

local function makeCharacter(player: Player, id: string): Model
	local model, height, ext = AnimalBody.build(id, spawnCFrame(player), player.Name, player.DisplayName)
	-- big animals fill the screen at the default zoom: keep the camera back by about the animal's height
	-- long animals (crocodile, T-Rex) also need room behind them, or the camera sits inside the tail
	player.CameraMinZoomDistance = math.max(0.5, height * CAMERA_ZOOM_PER_STUD, ext.Z * CAMERA_ZOOM_PER_LENGTH)
	player.CameraMaxZoomDistance = math.max(player.CameraMinZoomDistance + 20, 60)
	return model
end

local function becomeAnimal(player: Player, id: string)
	if not player.Parent then
		return
	end
	local old = player.Character
	local model = makeCharacter(player, id)
	player:SetAttribute("Animal", id)
	model.Parent = workspace
	player.Character = model
	local hrp = model.PrimaryPart
	if hrp then
		hrp:SetNetworkOwner(player)
	end
	if old and old ~= model then
		old:Destroy()
	end
end

chooseEvent.OnServerEvent:Connect(function(player: Player, species: unknown)
	if typeof(species) ~= "string" or not Ownership.canEquip(player, species :: string) then
		return
	end
	if player:GetAttribute("FightId") ~= nil then
		return -- no switching animals during a fight (the fight uses a stat snapshot taken at the start)
	end
	local now = os.clock()
	if now - (lastChoose[player] or -math.huge) < CHOOSE_COOLDOWN then
		return
	end
	lastChoose[player] = now
	becomeAnimal(player, species :: string)
end)

-- Respawns (death, reset) load the default avatar first; swap it for the chosen animal again.
local function onCharacterAdded(player: Player, character: Model)
	local id = player:GetAttribute("Animal")
	if typeof(id) == "string" and Animals[id] and character:GetAttribute("Animal") == nil then
		task.defer(becomeAnimal, player, id)
	end
end

local function onPlayerAdded(player: Player)
	Ownership.init(player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in Players:GetPlayers() do
	onPlayerAdded(p)
end
Players.PlayerRemoving:Connect(function(player)
	lastChoose[player] = nil
end)
