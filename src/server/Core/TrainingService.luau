--!strict
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = RS:WaitForChild("Shared")
local Config = require(Shared.Config.Training)
local Animals = require(Shared.Config.Animals)
local Remotes = require(Shared.Net.Remotes)

type Session = {
	character: Model, root: BasePart, hum: Humanoid, machine: Instance, kind: string,
	species: string, target: CFrame, exit: CFrame, speed: number, jump: number,
	autoRotate: boolean, anchored: boolean, elapsed: number, tier: number,
}
local sessions: {[Player]: Session} = {}
local occupants: {[Instance]: Player} = {}
local prompts: {[Instance]: ProximityPrompt} = {}
local cooldowns: {[Player]: number} = {}
local Service = {}
local initialized = false

local function statFolder(player: Player, species: string): Folder
	local container = player:FindFirstChild("TrainingStats")
	if not container then
		container = Instance.new("Folder")
		container.Name = "TrainingStats"
		container.Parent = player
	end
	local stats = container:FindFirstChild(species)
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = species
		for key, value in Animals[species].Stats do stats:SetAttribute(key, value) end
		stats.Parent = container
	end
	return stats :: Folder
end

local function inside(zone: BasePart, position: Vector3): boolean
	local p = zone.CFrame:PointToObjectSpace(position)
	local half = zone.Size / 2
	return math.abs(p.X) <= half.X and math.abs(p.Y) <= half.Y and math.abs(p.Z) <= half.Z
end

function Service.Stop(player: Player)
	local s = sessions[player]
	if not s then return end
	sessions[player] = nil
	if occupants[s.machine] == player then
		occupants[s.machine] = nil
		s.machine:SetAttribute("OccupantUserId", nil)
		local prompt = prompts[s.machine]
		if prompt then prompt.Enabled = true end
	end
	s.character:SetAttribute("TrainingKind", nil)
	s.character:SetAttribute("TrainingStarted", nil)
	s.character:SetAttribute("TrainingGrip", nil)
	player:SetAttribute("TrainingKind", nil)
	player:SetAttribute("TrainingStation", nil)
	player:SetAttribute("TrainingProgress", 0)
	if s.root.Parent and s.kind ~= "Companionship" then
		s.root.CFrame = s.exit
		s.root.Anchored = s.anchored
		s.root.AssemblyLinearVelocity = Vector3.zero
		s.hum.WalkSpeed = s.speed
		s.hum.JumpPower = s.jump
		s.hum.AutoRotate = s.autoRotate
		if not s.anchored then pcall(function() s.root:SetNetworkOwner(player) end) end
	end
end

function Service.Start(player: Player, machine: Instance): (boolean, string)
	local now = os.clock()
	if now - (cooldowns[player] or -math.huge) < Config.RequestCooldown then return false, "Cooldown" end
	cooldowns[player] = now
	if sessions[player] then return false, "Already training" end
	if not machine:IsDescendantOf(workspace) then return false, "Missing station" end
	local grove = CS:HasTag(machine, "CompanionZone") and machine:IsA("BasePart")
	if not grove and not prompts[machine] then return false, "Unknown station" end
	local kind = if grove then "Companionship" else machine:GetAttribute("MachineKind")
	if typeof(kind) ~= "string" or not Config.Kinds[kind] then return false, "Invalid kind" end
	if not grove and occupants[machine] then return false, "Station occupied" end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local species = character and character:GetAttribute("Animal")
	if not character or not root or not root:IsA("BasePart") or not hum or hum.Health <= 0
		or typeof(species) ~= "string" or not Animals[species] then return false, "Choose an animal first" end
	local pad = if grove then machine else machine:FindFirstChild("UsePad")
	if not pad or not pad:IsA("BasePart") then return false, "Missing pad" end
	if grove then
		if not inside(pad, root.Position) then return false, "Outside grove" end
	elseif (root.Position - pad.Position).Magnitude > Config.StartDistance then return false, "Too far away" end
	local target = root.CFrame
	if not grove then
		local surface = if kind == "Treadmill" then machine:FindFirstChild("Belt") else pad
		if not surface or not surface:IsA("BasePart") then return false, "Missing surface" end
		local pos = surface.Position + Vector3.new(0, surface.Size.Y / 2 + hum.HipHeight + root.Size.Y / 2 + 0.1, 0)
		if kind == "PullupBar" then
			local bar = machine:FindFirstChild("Bar")
			local shoulder = character:FindFirstChild("B_fore.L") or character:FindFirstChild("B_arm.L")
				or character:FindFirstChild("B_leg.L")
			if bar and bar:IsA("BasePart") and shoulder and shoulder:IsA("BasePart") then
				local offset = shoulder.Position.Y - root.Position.Y
				local scale = character:GetAttribute("BuildScale")
				local reach = (if species == "Gorilla" then 2.2 else 1.1) * (if typeof(scale) == "number" then scale else 1)
				pos = Vector3.new(bar.Position.X, bar.Position.Y - offset - reach, bar.Position.Z + reach * 0.3)
			end
		end
		local facing = if kind == "Treadmill" then Vector3.zAxis else -Vector3.zAxis
		target = CFrame.lookAt(pos, pos + facing)
	end
	local rawTier = machine:GetAttribute("Tier")
	local tier = if typeof(rawTier) == "number" then math.clamp(math.floor(rawTier), 1, #Config.TierMultipliers) else 1
	local s: Session = { character=character, root=root, hum=hum, machine=machine, kind=kind,
		species=species, target=target, exit=root.CFrame, speed=hum.WalkSpeed, jump=hum.JumpPower,
		autoRotate=hum.AutoRotate, anchored=root.Anchored, elapsed=0, tier=tier }
	sessions[player] = s
	if not grove then
		occupants[machine] = player
		machine:SetAttribute("OccupantUserId", player.UserId)
		prompts[machine].Enabled = false
		root.Anchored = true
		root.CFrame = target
		root.AssemblyLinearVelocity = Vector3.zero
		hum.WalkSpeed, hum.JumpPower, hum.AutoRotate = 0, 0, false
	end
	statFolder(player, species)
	character:SetAttribute("TrainingKind", kind)
	if kind == "PullupBar" then
		local bar = machine:FindFirstChild("Bar")
		if bar and bar:IsA("BasePart") then character:SetAttribute("TrainingGrip", bar.Position) end
	end
	character:SetAttribute("TrainingStarted", workspace:GetServerTimeNow())
	player:SetAttribute("TrainingKind", kind)
	player:SetAttribute("TrainingStation", machine:GetAttribute("DisplayName") or Config.Kinds[kind].Label)
	player:SetAttribute("TrainingProgress", 0)
	player:SetAttribute("TrainingMessage", "")
	return true, "Started"
end

local function add(machine: Instance)
	if prompts[machine] then return end
	local pad = machine:FindFirstChild("UsePad")
	local kind = machine:GetAttribute("MachineKind")
	if not pad or not pad:IsA("BasePart") or typeof(kind) ~= "string" or not Config.Kinds[kind] then return end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TrainPrompt"
	prompt.ActionText = "Train"
	prompt.ObjectText = tostring(machine:GetAttribute("DisplayName") or kind)
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.MaxActivationDistance = Config.StartDistance
	prompt.HoldDuration = 0.25
	prompt.RequiresLineOfSight = false
	prompt.Parent = pad
	prompts[machine] = prompt
	prompt.Triggered:Connect(function(player)
		local ok, reason = Service.Start(player, machine)
		if not ok then player:SetAttribute("TrainingMessage", reason) end
	end)
end

function Service.Init()
	if initialized then return end
	initialized = true
	Remotes.event("StopTraining").OnServerEvent:Connect(Service.Stop)
	for _, m in CS:GetTagged("TrainingMachine") do add(m) end
	CS:GetInstanceAddedSignal("TrainingMachine"):Connect(add)
	CS:GetInstanceRemovedSignal("TrainingMachine"):Connect(function(m)
		local player = occupants[m]
		if player then Service.Stop(player) end
		if prompts[m] then prompts[m]:Destroy(); prompts[m] = nil end
	end)
	local function watch(player: Player)
		player.CharacterRemoving:Connect(function() Service.Stop(player) end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in Players:GetPlayers() do watch(p) end
	Players.PlayerRemoving:Connect(function(p) Service.Stop(p); cooldowns[p] = nil end)
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then return end
		local step = math.min(elapsed, 0.5) -- never grant a catch-up windfall after server stalls
		elapsed = 0
		for player, s in sessions do
			local valid = player.Character == s.character and s.root.Parent and s.hum.Health > 0
				and s.machine:IsDescendantOf(workspace)
			if s.kind == "Companionship" then
				valid = valid and CS:HasTag(s.machine, "CompanionZone") and inside(s.machine :: BasePart, s.root.Position)
			else valid = valid and (s.root.Position - s.target.Position).Magnitude < Config.SessionDistance end
			if not valid then Service.Stop(player); continue end
			s.elapsed += step
			player:SetAttribute("TrainingProgress", math.min(s.elapsed / Config.TickSeconds, 1))
			if s.elapsed >= Config.TickSeconds then
				s.elapsed -= Config.TickSeconds
				local stats = statFolder(player, s.species)
				for key, gain in Config.Kinds[s.kind].Gains do
					local value = stats:GetAttribute(key)
					stats:SetAttribute(key, math.min(Config.MaxStat, (if typeof(value) == "number" then value else 0) + gain * Config.TierMultipliers[s.tier]))
				end
				player:SetAttribute("TrainingReps", (player:GetAttribute("TrainingReps") or 0) + 1)
			end
		end
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if not sessions[player] and root and root:IsA("BasePart") then
				for _, zone in CS:GetTagged("CompanionZone") do
					if zone:IsA("BasePart") and inside(zone, root.Position) then Service.Start(player, zone); break end
				end
			end
		end
	end)
end
return Service
