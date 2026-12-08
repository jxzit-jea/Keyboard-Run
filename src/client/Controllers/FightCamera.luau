--!strict
-- Third-person fight camera: behind and slightly above the player's own animal, freely rotated by the player
-- (mouse with locked cursor, touch swipe outside buttons and thumbstick, right stick), zoom within a size-based
-- range, smooth follow, collision with the world (never with animals), local fade when the camera is inside the
-- own body. It never frames the whole ring, never points itself at the opponent and never goes overhead.
-- Shake: one small trauma value and a directional kick, both off under Reduced effects.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Combat = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Combat"))
local CAM = Combat.Camera

local player = Players.LocalPlayer
local FightCamera = {}

local active = false
local yaw, pitch = 0, math.rad(CAM.DefaultPitch)
local zoom = 1
local trauma = 0
local kick = Vector2.zero
local camPos: Vector3? = nil
local cursorFree = false
local touchCam: { [InputObject]: Vector3 } = {}
local pinchStart: number? = nil
local zoomAtPinch = 1
local stick = Vector2.zero
local conns: { RBXScriptConnection } = {}
local faded: { [BasePart]: boolean } = {}

local function effectsOn(): boolean
	return player:GetAttribute("ReducedEffects") ~= true
end

local function body(): (Model?, BasePart?, Humanoid?)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if c and root and root:IsA("BasePart") and hum then
		return c, root, hum
	end
	return nil, nil, nil
end

local function sizes(c: Model): (number, number)
	local h = c:GetAttribute("BodyHeight")
	local l = c:GetAttribute("BodyLength")
	return if typeof(h) == "number" then h else 5, if typeof(l) == "number" then l else 4
end

-- distance used for an animal: close for small animals, further for giants, never an overview
function FightCamera.distanceFor(height: number, length: number): number
	return math.clamp(height * CAM.DistancePerHeight + length * CAM.DistancePerLength, CAM.MinDistance, CAM.MaxDistance)
end

local function rayFilter(): RaycastParams
	local list: { Instance } = {}
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	local fights = workspace:FindFirstChild("Fights")
	if fights then
		table.insert(list, fights)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = list
	params.IgnoreWater = true
	return params
end

-- first solid hit between focus and the desired camera position (thin ropes, glass and decals are ignored)
local function clip(focus: Vector3, want: Vector3): Vector3
	local params = rayFilter()
	local dir = want - focus
	local origin = focus
	for _ = 1, 5 do
		local hit = workspace:Spherecast(origin, 0.7, dir, params)
		if not hit then
			return want
		end
		local part = hit.Instance
		if part:IsA("BasePart") and (not part.CanCollide or part.Transparency > 0.5 or math.min(part.Size.X, part.Size.Y, part.Size.Z) < 1.2) then
			params:AddToFilter(part)
		else
			local d = math.max(1.5, (hit.Position - focus).Magnitude - 0.8)
			return focus + dir.Unit * d
		end
	end
	return want
end

local function setCursor()
	if not active then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
		return
	end
	local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local lock = not cursorFree and not touchOnly
	UserInputService.MouseBehavior = if lock then Enum.MouseBehavior.LockCenter else Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = not lock
end

function FightCamera.cursorFree(): boolean
	return cursorFree
end

function FightCamera.setCursorFree(on: boolean)
	cursorFree = on
	setCursor()
end

function FightCamera.addTrauma(x: number)
	if effectsOn() then
		trauma = math.min(0.6, trauma + x)
	end
end

function FightCamera.kick(dir: Vector2, degrees: number)
	if effectsOn() then
		kick = dir * math.rad(degrees)
	end
end

local function fade(c: Model, amount: number)
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			d.LocalTransparencyModifier = amount
			faded[d] = if amount > 0 then true else nil
		end
	end
end

local noiseT = 0
local snapUntil = 0 -- start of a fight: stay behind the animal while the server places it on its mark
local function step(dt: number)
	local c, root, hum = body()
	local cam = workspace.CurrentCamera
	if not (c and root and hum and cam) then
		return
	end
	cam.CameraType = Enum.CameraType.Scriptable
	if os.clock() < snapUntil then
		local look = root.CFrame.LookVector
		yaw = math.atan2(-look.X, -look.Z)
		pitch = math.rad(CAM.DefaultPitch)
		camPos = nil
	end
	-- right stick
	if stick.Magnitude > 0.2 then
		yaw -= math.rad(stick.X * CAM.StickSpeed * dt)
		pitch += math.rad(stick.Y * CAM.StickSpeed * 0.6 * dt)
	end
	pitch = math.clamp(pitch, math.rad(CAM.PitchMin), math.rad(CAM.PitchMax))
	local height, length = sizes(c)
	local ground = root.Position.Y - (hum.HipHeight + root.Size.Y / 2)
	local focus = Vector3.new(root.Position.X, ground + height * CAM.HeightFactor, root.Position.Z)
	local dist = FightCamera.distanceFor(height, length) * zoom
	local rot = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
	local want = focus + rot:VectorToWorldSpace(Vector3.new(0, 0, dist))
	local target = clip(focus, want)
	-- follow: smooth position, but never lag so far that the animal leaves the frame
	local k = 1 - math.exp(-CAM.Smoothing * dt)
	local cur = camPos or target
	cur = cur:Lerp(target, k)
	if (cur - target).Magnitude > dist * 0.5 then
		cur = target
	end
	camPos = cur
	local cf = CFrame.lookAt(cur, focus)
	-- shake (trauma squared, small) and kick (one-off, returns fast); FOV-independent enough at 70
	noiseT += dt
	trauma = math.max(0, trauma - dt * 1.6)
	local s = trauma * trauma
	if s > 0 then
		local hz = 14
		cf *= CFrame.Angles(math.rad(2.2) * s * math.noise(noiseT * hz, 1), math.rad(2.2) * s * math.noise(noiseT * hz, 2), math.rad(1.2) * s * math.noise(noiseT * hz, 3))
	end
	if kick.Magnitude > 1e-4 then
		cf *= CFrame.Angles(kick.Y, kick.X, 0)
		kick *= math.exp(-14 * dt)
	end
	cam.CFrame = cf
	cam.Focus = CFrame.new(focus)
	-- inside our own body (big animals, walls behind): fade it locally so the view stays readable
	local inside = (cur - focus).Magnitude < math.max(height, length) * 0.55
	local want2 = if inside then 0.7 else 0
	local first = next(faded)
	if (want2 > 0) ~= (first ~= nil) then
		fade(c, want2)
	end
end

function FightCamera.start()
	if active then
		return
	end
	active = true
	local cam = workspace.CurrentCamera
	if cam then
		local look = cam.CFrame.LookVector
		yaw = math.atan2(-look.X, -look.Z)
		pitch = math.clamp(math.asin(look.Y), math.rad(CAM.PitchMin), math.rad(-8))
		camPos = cam.CFrame.Position
	end
	zoom = 1
	snapUntil = os.clock() + 0.6
	trauma, kick = 0, Vector2.zero
	cursorFree = false
	setCursor()
	RunService:BindToRenderStep("BeastFightCamera", Enum.RenderPriority.Camera.Value + 1, step)
	table.insert(conns, UserInputService.InputChanged:Connect(function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			yaw -= math.rad(input.Delta.X * CAM.MouseSensitivity)
			pitch -= math.rad(input.Delta.Y * CAM.MouseSensitivity)
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not processed then
			zoom = math.clamp(zoom - input.Position.Z * 0.08, CAM.ZoomRange[1], CAM.ZoomRange[2])
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			stick = if p.Magnitude > 0.2 then p else Vector2.zero
		end
	end))
	-- touch: swipe on empty screen (not on buttons or the thumbstick, which mark the touch as processed)
	table.insert(conns, UserInputService.TouchStarted:Connect(function(touch, processed)
		if not processed then
			touchCam[touch] = touch.Position
		end
	end))
	table.insert(conns, UserInputService.TouchMoved:Connect(function(touch)
		local last = touchCam[touch]
		if not last then
			return
		end
		local count = 0
		for _ in touchCam do
			count += 1
		end
		if count >= 2 then
			-- pinch zoom between the first two camera touches
			local a, b = nil, nil
			for t in touchCam do
				if not a then
					a = t
				elseif not b then
					b = t
				end
			end
			if a and b then
				local d = ((a :: InputObject).Position - (b :: InputObject).Position).Magnitude
				if not pinchStart then
					pinchStart, zoomAtPinch = d, zoom
				elseif d > 1 then
					zoom = math.clamp(zoomAtPinch * (pinchStart :: number) / d, CAM.ZoomRange[1], CAM.ZoomRange[2])
				end
			end
		else
			local delta = touch.Position - last
			yaw -= math.rad(delta.X * CAM.TouchSensitivity)
			pitch -= math.rad(delta.Y * CAM.TouchSensitivity)
		end
		touchCam[touch] = touch.Position
	end))
	table.insert(conns, UserInputService.TouchEnded:Connect(function(touch)
		touchCam[touch] = nil
		pinchStart = nil
	end))
end

function FightCamera.stop()
	if not active then
		return
	end
	active = false
	RunService:UnbindFromRenderStep("BeastFightCamera")
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	table.clear(touchCam)
	stick = Vector2.zero
	setCursor()
	local c = player.Character
	if c then
		fade(c, 0)
	end
	table.clear(faded)
	local cam = workspace.CurrentCamera
	local _, _, hum = body()
	if cam then
		cam.CameraType = Enum.CameraType.Custom
		if hum then
			cam.CameraSubject = hum
		end
	end
end

function FightCamera.isActive(): boolean
	return active
end

-- camera-plane basis for dash directions when the player is not moving
function FightCamera.flatLook(): Vector3
	local cam = workspace.CurrentCamera
	local l = if cam then cam.CFrame.LookVector else Vector3.new(0, 0, -1)
	local f = Vector3.new(l.X, 0, l.Z)
	return if f.Magnitude > 1e-3 then f.Unit else Vector3.new(0, 0, -1)
end

return FightCamera
