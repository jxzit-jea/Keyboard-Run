--!strict
-- Combat presentation (client only, never decides anything): hit sparks, clash burst (ReplicatedStorage.VFX.Clash),
-- windup glint on the attacker (information: same on every quality level), floating damage numbers, hit flash,
-- dash dust, KO burst, camera kick/shake for the local fighter, and sounds from Shared.Config.Sfx.
-- Effects are pooled; decoration is dropped under Reduced effects, information (glint, numbers, clash) stays.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local Sfx = require(Shared:WaitForChild("Config"):WaitForChild("Sfx"))
local FightCamera = require(script.Parent.Parent:WaitForChild("Controllers"):WaitForChild("FightCamera"))

local player = Players.LocalPlayer
local combatEvent = Remotes.event("CombatEvent")
local vfxFolder = ReplicatedStorage:WaitForChild("VFX", 10)
local template = if vfxFolder then vfxFolder:FindFirstChild("Clash") else nil

local function effectsOn(): boolean
	return player:GetAttribute("ReducedEffects") ~= true
end

-- one anchored carrier part with a cloned Clash attachment per pooled slot ------------------------------------
local holder = Instance.new("Folder")
holder.Name = "CombatFX"
holder.Parent = workspace
type Slot = { Part: BasePart, Emitters: { [string]: ParticleEmitter }, Light: PointLight? }
local slots: { Slot } = {}
local nextSlot = 1
local function scaled(seq: NumberSequence, k: number): NumberSequence
	local keys = {}
	for _, kp in seq.Keypoints do
		table.insert(keys, NumberSequenceKeypoint.new(kp.Time, kp.Value * k, kp.Envelope * k))
	end
	return NumberSequence.new(keys)
end
local function makeSlot(sizeScale: number?): Slot
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Transparency = 1
	p.Size = Vector3.one * 0.2
	p.Parent = holder
	local emitters = {}
	local light: PointLight? = nil
	if template then
		local att = template:Clone()
		att.Parent = p
		for _, e in att:GetChildren() do
			if e:IsA("ParticleEmitter") then
				e.Enabled = false
				if sizeScale then
					e.Size = scaled(e.Size, sizeScale)
				end
				emitters[e.Name] = e
			elseif e:IsA("PointLight") then
				light = e
				e.Enabled = false
			end
		end
	end
	return { Part = p, Emitters = emitters, Light = light }
end
for _ = 1, 6 do
	table.insert(slots, makeSlot())
end
-- small carriers for the windup glint (a tell on the attacker, must not hide the animal)
local glints: { Slot } = {}
local nextGlint = 1
for _ = 1, 3 do
	table.insert(glints, makeSlot(0.3))
end
local function slotAt(pos: Vector3): Slot
	local s = slots[nextSlot]
	nextSlot = nextSlot % #slots + 1
	s.Part.CFrame = CFrame.new(pos)
	return s
end

local function emit(s: Slot, name: string, count: number, color: Color3?)
	local e = s.Emitters[name]
	if e and count > 0 then
		if color then
			e.Color = ColorSequence.new(color)
		end
		e:Emit(count)
	end
end

-- sounds: pooled Sound per name, skipped while the id is empty ------------------------------------------------
local sounds: { [string]: Sound } = {}
local rng = Random.new()
local function play(name: string, at: Vector3?)
	local def = Sfx[name]
	if not def or def.Id == "" then
		return
	end
	local s = sounds[name]
	if not s then
		local ns = Instance.new("Sound")
		ns.SoundId = def.Id
		ns.Volume = def.Volume
		ns.Parent = SoundService
		sounds[name] = ns
		s = ns
	end
	local snd = s :: Sound
	snd.PlaybackSpeed = rng:NextNumber(def.Pitch[1], def.Pitch[2])
	if at then
		local c = workspace.CurrentCamera
		local d = if c then (c.CFrame.Position - at).Magnitude else 0
		snd.Volume = def.Volume * math.clamp(1 - d / 220, 0.15, 1)
	end
	snd.TimePosition = 0
	snd:Play()
end

-- floating damage numbers (pooled BillboardGuis, at most 8 alive) ---------------------------------------------
local numbers: { BillboardGui } = {}
local labels: { TextLabel } = {}
local nextNumber = 1
for i = 1, 8 do
	local b = Instance.new("BillboardGui")
	b.Name = "Damage" .. i
	b.Size = UDim2.fromOffset(120, 50)
	b.AlwaysOnTop = true
	b.LightInfluence = 0
	b.MaxDistance = 160
	b.Enabled = false
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.new(1, 1, 1)
	l.Parent = b
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Color = Color3.fromRGB(20, 14, 40)
	st.Parent = l
	b.Parent = holder
	table.insert(numbers, b)
	table.insert(labels, l)
end
local function number(text: string, at: Vector3, color: Color3, big: boolean)
	local b = numbers[nextNumber]
	local l = labels[nextNumber]
	nextNumber = nextNumber % #numbers + 1
	local anchor = Instance.new("Attachment")
	anchor.WorldPosition = at
	anchor.Parent = workspace.Terrain
	Debris:AddItem(anchor, 1.2)
	b.Adornee = anchor
	b.StudsOffset = Vector3.new(rng:NextNumber(-1, 1), 1.5, 0)
	b.Size = if big then UDim2.fromOffset(150, 62) else UDim2.fromOffset(110, 46)
	l.Text = text
	l.TextColor3 = color
	l.TextTransparency = 0
	b.Enabled = true
	TweenService:Create(b, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = b.StudsOffset + Vector3.new(0, 4, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.55), { TextTransparency = 1 }):Play()
	task.delay(0.95, function()
		if b.Adornee == anchor then
			b.Enabled = false
		end
	end)
end

-- short white flash on a body (Highlight, at most 2 alive) ----------------------------------------------------
local liveFlashes = 0
local function flash(model: Model, color: Color3)
	if liveFlashes >= 2 then
		return
	end
	liveFlashes += 1
	local h = Instance.new("Highlight")
	h.FillColor = color
	h.FillTransparency = 0.35
	h.OutlineTransparency = 1
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Adornee = model
	h.Parent = holder
	TweenService:Create(h, TweenInfo.new(0.18), { FillTransparency = 1 }):Play()
	task.delay(0.2, function()
		h:Destroy()
		liveFlashes -= 1
	end)
end

local function involved(m: any): boolean
	return m ~= nil and m == player.Character
end

local function rootPos(m: any): Vector3?
	if typeof(m) == "Instance" and m:IsA("Model") and m.PrimaryPart then
		return m.PrimaryPart.Position
	end
	return nil
end

combatEvent.OnClientEvent:Connect(function(kind: string, data: any)
	if typeof(data) ~= "table" then
		return
	end
	local fx = effectsOn()
	if kind == "Attack" then
		-- windup glint: the tell every player relies on, so it is not decoration
		local m = data.m
		if typeof(m) == "Instance" and m:IsA("Model") then
			local head = m:FindFirstChild("Head")
			local pos = if head and head:IsA("BasePart") then head.Position else rootPos(m)
			if pos then
				local s = glints[nextGlint]
				nextGlint = nextGlint % #glints + 1
				s.Part.CFrame = CFrame.new(pos + Vector3.new(0, 1, 0))
				emit(s, "2_LensStar", 1, Color3.fromRGB(255, 255, 255))
			end
			play("Swing", pos)
		end
	elseif kind == "Hit" then
		local pos = data.pos
		if typeof(pos) ~= "Vector3" then
			return
		end
		local s = slotAt(pos)
		emit(s, "1_Flash", 1, Color3.fromRGB(255, 170, 90))
		emit(s, "4_Streaks", if fx then 8 else 4, Color3.fromRGB(255, 120, 70))
		if fx then
			emit(s, "5_Sparks", 5, Color3.fromRGB(255, 200, 120))
		end
		local mine = involved(data.a)
		local taken = involved(data.t)
		number("-" .. tostring(data.dmg), pos, if taken then Color3.fromRGB(255, 90, 90) elseif mine then Color3.fromRGB(255, 214, 80) else Color3.new(1, 1, 1), mine or taken)
		if typeof(data.t) == "Instance" and data.t:IsA("Model") then
			flash(data.t, Color3.new(1, 1, 1))
		end
		local strength = tonumber(data.strength) or 0.6
		if taken then
			FightCamera.addTrauma(0.22 + 0.1 * strength)
			play("HitTaken")
		elseif mine then
			local cam = workspace.CurrentCamera
			local kb = data.kb
			if cam and typeof(kb) == "Vector3" and kb.Magnitude > 0 then
				local right = cam.CFrame.RightVector:Dot(kb.Unit)
				FightCamera.kick(Vector2.new(-right, -0.4), 0.6 + 0.6 * strength)
			end
			play("Hit")
		else
			play("Hit", pos)
		end
	elseif kind == "Clash" then
		local pos = data.pos
		if typeof(pos) ~= "Vector3" then
			return
		end
		local s = slotAt(pos + Vector3.new(0, 1, 0))
		emit(s, "1_Flash", 1, nil)
		emit(s, "2_LensStar", 2, nil)
		emit(s, "3_Ring", 1, nil)
		emit(s, "4_Streaks", if fx then 18 else 8, Color3.fromRGB(255, 230, 140))
		if fx then
			emit(s, "5_Sparks", 10, Color3.fromRGB(255, 210, 90))
			emit(s, "6_StudCubes", 6, nil)
			if s.Light then
				local l = s.Light :: PointLight
				l.Enabled = true
				l.Brightness = 6
				TweenService:Create(l, TweenInfo.new(0.2), { Brightness = 0 }):Play()
			end
		end
		if involved(data.a) or involved(data.b) then
			FightCamera.addTrauma(0.35)
			FightCamera.kick(Vector2.new(0, -1), 0.8)
		end
		play("Clash", pos)
	elseif kind == "Dash" then
		local pos = rootPos(data.m)
		if pos and fx then
			local s = slotAt(pos - Vector3.new(0, 1.5, 0))
			emit(s, "5_Sparks", 4, Color3.fromRGB(220, 205, 180))
			emit(s, "3_Ring", 1, Color3.fromRGB(230, 220, 200))
		end
		play("Dash", pos)
	elseif kind == "End" then
		local pos = rootPos(data.winner)
		if pos then
			local s = slotAt(pos + Vector3.new(0, 3, 0))
			emit(s, "2_LensStar", 2, Color3.fromRGB(255, 220, 90))
			if fx then
				emit(s, "6_StudCubes", 10, nil)
				emit(s, "5_Sparks", 12, Color3.fromRGB(255, 215, 80))
			end
		end
		if data.reason == "KO" then
			play("KO", pos)
		end
	end
end)
