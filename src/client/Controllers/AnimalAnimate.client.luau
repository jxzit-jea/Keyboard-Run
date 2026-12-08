--!strict
-- Animates every animal character on this client (cosmetic only: Motor6D.Transform is local and never replicates).
-- Walk while moving (playback speed follows ground speed), Idle otherwise. Animators are dropped when the
-- character leaves the workspace. Display models tagged "AnimalShowcase" (attribute Animal) play Idle.
-- Combat (#86): bot fighters (tag "AnimalBot") animate like players; CombatEvent Attack / Hit / Clash / Dash / End
-- play one-shot clips (Attack is time-scaled to the server attack length); the local attack is predicted on press
-- through the local character attribute LocalAttackAt (set by CombatController).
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
local Combat = require(Shared.Config:WaitForChild("Combat"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))

local MAX_DISTANCE = 250 -- studs; animals further from the camera keep their last pose
local clipsCache: { [string]: any } = {}
type Override = { clip: string, untilT: number, speed: number }
local active: { [Model]: { anim: any, hum: Humanoid?, root: BasePart, walk: number, over: Override? } } = {}

local function clipsFor(id: string): any
	local name = Animals[id].Model :: string
	if not clipsCache[name] then
		clipsCache[name] = require(AnimalFolder:WaitForChild(name .. "Clips") :: ModuleScript)
	end
	return clipsCache[name]
end

-- plays a non-looping clip for `seconds` (clip time-scaled to fit), then normal locomotion resumes
local function oneShot(model: Model, clip: string, seconds: number, speedOverride: number?)
	local st = active[model]
	if not st or not st.anim.Clips[clip] then
		return
	end
	local length = st.anim.Clips[clip].Length / st.anim.Fps
	st.anim.Name = "" -- force a restart when the same clip is already playing
	st.anim:Play(clip, false, 0.06)
	st.over = { clip = clip, untilT = os.clock() + seconds, speed = speedOverride or math.clamp(length / math.max(0.05, seconds), 0.5, 4) }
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
	character:GetAttributeChangedSignal("LocalAttackAt"):Connect(function()
		local def = Animals[id]
		local a = Combat.attack(id, def.SizeClass)
		oneShot(character, "Attack", a.Windup + a.Active + a.Recovery)
	end)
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
CollectionService:GetInstanceAddedSignal("AnimalBot"):Connect(function(m)
	if m:IsA("Model") then
		task.spawn(track, m)
	end
end)
for _, m in CollectionService:GetTagged("AnimalBot") do
	if m:IsA("Model") then
		task.spawn(track, m)
	end
end

local combatEvent = Remotes.event("CombatEvent")
combatEvent.OnClientEvent:Connect(function(kind: string, data: any)
	if typeof(data) ~= "table" then
		return
	end
	if kind == "Attack" and typeof(data.m) == "Instance" then
		local m = data.m :: Model
		local predicted = m:GetAttribute("LocalAttackAt")
		if m == Players.LocalPlayer.Character and typeof(predicted) == "number" and os.clock() - predicted < 0.6 then
			return -- already playing from the local press
		end
		oneShot(m, "Attack", tonumber(data.total) or 0.6)
	elseif kind == "Hit" and typeof(data.t) == "Instance" then
		oneShot(data.t, "Hit", 0.3)
	elseif kind == "Clash" then
		for _, m in { data.a, data.b } do
			if typeof(m) == "Instance" then
				oneShot(m, "Hit", 0.25)
			end
		end
	elseif kind == "Dash" and typeof(data.m) == "Instance" then
		oneShot(data.m, "Walk", Combat.Dash.Duration + 0.05, 2.6)
	elseif kind == "End" and typeof(data.winner) == "Instance" then
		oneShot(data.winner, "Win", 3.2, 1)
	end
end)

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
		local over = st.over
		if over and os.clock() < over.untilT and not (st.hum and st.hum.Health <= 0) then
			st.anim:Play(over.clip, false, 0.06)
			st.anim.Speed = over.speed
		elseif not st.hum then
			st.over = nil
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
