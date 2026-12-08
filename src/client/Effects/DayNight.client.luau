--!strict
-- Day/night presentation (client). ClockTime comes from Shared.Config.DayNight.clockAt(server time), so all
-- clients agree without any network traffic and a fight never resets the sky. Updates 10 times a second (the sky
-- moves slowly), interpolating Lighting, Atmosphere, ColorCorrection, Bloom and SunRays between keyframes.
-- Lamps: Light instances tagged "NightLight" fade in at night (their authored Brightness is the night maximum);
-- parts tagged "NightGlow" switch to Neon at night. Information never depends on the time of day.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DayNight = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("DayNight"))
local Keys = DayNight.Keys

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")

local lights: { [Light]: number } = {}
local glows: { [BasePart]: Enum.Material } = {}

local function addLight(o: Instance)
	if o:IsA("Light") and not lights[o] then
		local base = o:GetAttribute("NightBrightness")
		lights[o] = if typeof(base) == "number" then base else o.Brightness
	end
end
local function addGlow(o: Instance)
	if o:IsA("BasePart") and not glows[o] then
		glows[o] = o.Material
	end
end
CollectionService:GetInstanceAddedSignal("NightLight"):Connect(addLight)
CollectionService:GetInstanceRemovedSignal("NightLight"):Connect(function(o)
	lights[o :: any] = nil
end)
CollectionService:GetInstanceAddedSignal("NightGlow"):Connect(addGlow)
CollectionService:GetInstanceRemovedSignal("NightGlow"):Connect(function(o)
	glows[o :: any] = nil
end)
for _, o in CollectionService:GetTagged("NightLight") do
	addLight(o)
end
for _, o in CollectionService:GetTagged("NightGlow") do
	addGlow(o)
end

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

local function sample(clock: number): (DayNight.Key, DayNight.Key, number)
	for i = 1, #Keys - 1 do
		local a, b = Keys[i], Keys[i + 1]
		if clock >= a.At and clock <= b.At then
			return a, b, smooth((clock - a.At) / math.max(1e-3, b.At - a.At))
		end
	end
	return Keys[1], Keys[1], 0
end

local lastNightOn: boolean? = nil
local function apply()
	local offset = workspace:GetAttribute("DayNightOffset")
	local clock = DayNight.clockAt(workspace:GetServerTimeNow(), if typeof(offset) == "number" then offset else 0)
	local a, b, t = sample(clock)
	local function n(x: number, y: number): number
		return x + (y - x) * t
	end
	Lighting.ClockTime = clock
	Lighting.Brightness = n(a.Brightness, b.Brightness)
	Lighting.Ambient = a.Ambient:Lerp(b.Ambient, t)
	Lighting.OutdoorAmbient = a.Outdoor:Lerp(b.Outdoor, t)
	Lighting.ExposureCompensation = n(a.Exposure, b.Exposure)
	if atmosphere then
		atmosphere.Color = a.AtmoColor:Lerp(b.AtmoColor, t)
		atmosphere.Decay = a.AtmoDecay:Lerp(b.AtmoDecay, t)
		atmosphere.Density = n(a.AtmoDensity, b.AtmoDensity)
		atmosphere.Haze = n(a.AtmoHaze, b.AtmoHaze)
		atmosphere.Glare = n(a.AtmoGlare, b.AtmoGlare)
	end
	if cc then
		cc.TintColor = a.Tint:Lerp(b.Tint, t)
		cc.Saturation = n(a.Saturation, b.Saturation)
		cc.Contrast = n(a.Contrast, b.Contrast)
	end
	if bloom then
		bloom.Intensity = n(a.Bloom, b.Bloom)
	end
	if rays then
		rays.Intensity = n(a.Rays, b.Rays)
	end
	local night = n(a.Night, b.Night)
	Lighting:SetAttribute("Night", night) -- HUD reads this for the sun/moon dial
	Lighting:SetAttribute("Clock", clock)
	for light, base in lights do
		light.Enabled = night > 0.05
		light.Brightness = base * math.clamp(night * 1.25, 0, 1)
	end
	local on = night > 0.5
	if on ~= lastNightOn then
		lastNightOn = on
		for part, mat in glows do
			part.Material = if on then Enum.Material.Neon else mat
		end
	elseif on then
		for part in glows do
			if part.Material ~= Enum.Material.Neon then
				part.Material = Enum.Material.Neon -- streamed in after the switch
			end
		end
	end
end

apply()
while true do
	task.wait(0.1)
	apply()
end
