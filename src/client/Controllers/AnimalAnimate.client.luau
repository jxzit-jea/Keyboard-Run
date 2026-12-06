--!strict
-- Animates every animal character on this client (cosmetic only: Motor6D.Transform is local and never replicates).
-- Walk while moving (playback speed follows ground speed), Idle otherwise. Animators are dropped when the
-- character leaves the workspace. Display models tagged "AnimalShowcase" (attribute Animal) play Idle.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimalFolder = Shared:WaitForChild("Animals")
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local AnimalAnimator = require(AnimalFolder:WaitForChild("AnimalAnimator"))
local TrainingAnimations = require(AnimalFolder:WaitForChild("TrainingAnimations"))
local TrainingProps = require(AnimalFolder:WaitForChild("TrainingProps"))

local MAX_DISTANCE = 250 -- studs; animals further from the camera keep their last pose
local clipsCache: { [string]: any } = {}
local active: { [Model]: { anim: any, hum: Humanoid?, root: BasePart, walk: number } } = {}

local function clipsFor(id: string): any
	local name = Animals[id].Model :: string
	if not clipsCache[name] then
		clipsCache[name] = require(AnimalFolder:WaitForChild(name .. "Clips") :: ModuleScript)
	end
	return clipsCache[name]
end

local function track(character: Model)
	if active[character] then
		return
	end
	local id = character:GetAttribute("Animal")
	if typeof(id) ~= "string" or not Animals[id] or not Animals[id].Model then
		return
	end
	local hum = character:WaitForChild("Humanoid", 10) :: Humanoid?
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not hum or not root or not character.Parent then
		return
	end
	if character == Players.LocalPlayer.Character and workspace.CurrentCamera then
		-- player.Character is assigned by the server, which does not move the camera to the new body
		workspace.CurrentCamera.CameraSubject = hum
	end
	local k = character:GetAttribute("BuildScale")
	local anim = AnimalAnimator.new(character, clipsFor(id), if typeof(k) == "number" then k else Animals[id].Scale)
	TrainingAnimations.install(anim, if typeof(k) == "number" then k else Animals[id].Scale)
	TrainingProps.update(character)
	character:GetAttributeChangedSignal("TrainingKind"):Connect(function() TrainingProps.update(character) end)
	anim:Play("Idle", true, 0)
	active[character] = { anim = anim, hum = hum, root = root, walk = Animals[id].WalkSpeed }
	character.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			active[character] = nil
		end
	end)
end

local function watch(player: Player)
	player.CharacterAdded:Connect(function(c)
		task.spawn(track, c)
	end)
	if player.Character then
		task.spawn(track, player.Character)
	end
end

local function trackDisplay(model: Instance)
	local id = model:GetAttribute("Animal")
	if not model:IsA("Model") or active[model] or typeof(id) ~= "string" or not Animals[id] or not Animals[id].Model or not model.PrimaryPart then
		return
	end
	local k = model:GetAttribute("BuildScale")
	local anim = AnimalAnimator.new(model, clipsFor(id), if typeof(k) == "number" then k else Animals[id].Scale)
	anim:Play("Idle", true, 0)
	active[model] = { anim = anim, hum = nil, root = model.PrimaryPart, walk = 1 }
end
CollectionService:GetInstanceAddedSignal("AnimalShowcase"):Connect(trackDisplay)
CollectionService:GetInstanceRemovedSignal("AnimalShowcase"):Connect(function(m)
	if m:IsA("Model") then
		active[m] = nil
	end
end)
for _, m in CollectionService:GetTagged("AnimalShowcase") do
	task.spawn(trackDisplay, m)
end

Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do
	watch(p)
end

RunService.PreSimulation:Connect(function(dt)
	local cam = workspace.CurrentCamera
	local camPos = if cam then cam.CFrame.Position else Vector3.zero
	for character, st in active do
		if (st.root.Position - camPos).Magnitude > MAX_DISTANCE then
			continue
		end
		local v = st.root.AssemblyLinearVelocity
		local ground = Vector3.new(v.X, 0, v.Z).Magnitude
		if not st.hum then
			st.anim:Play("Idle", true, 0)
		elseif st.hum.Health <= 0 then
			st.anim:Play("Hit", false, 0.1)
			st.anim.Speed = 1
		elseif character:GetAttribute("TrainingKind") == "Treadmill" then
			st.anim:Play("Walk", true, 0.2)
			st.anim.Speed = 1.35
		elseif character:GetAttribute("TrainingKind") and (character:GetAttribute("TrainingKind") ~= "Companionship" or ground < 1) then
			st.anim:Play("Train" .. tostring(character:GetAttribute("TrainingKind")), true, 0.2)
			st.anim.Speed = 1
		elseif ground > 1 then
			st.anim:Play("Walk", true, 0.15)
			st.anim.Speed = math.clamp(ground / st.walk, 0.6, 1.8)
		else
			st.anim:Play("Idle", true, 0.25)
			st.anim.Speed = 1
		end
		st.anim:Step(dt)
		TrainingAnimations.alignGrip(st.anim, character)
	end
end)
