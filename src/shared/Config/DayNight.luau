--!strict
-- Day/night cycle tunables (docs/Design/Day Night Cycle.md). The cycle is a pure function of server time, so every
-- client shows the same time, joiners get it instantly and fights never reset it. Values are proposals.
local DayNight = {}

DayNight.CycleSeconds = 20 * 60 -- one full day
DayNight.DayShare = 0.7 -- share of the cycle spent in daylight (sunrise 6:00 to sunset 18:30)
DayNight.DayStart = 6.0 -- ClockTime where the daylight share starts
DayNight.DayEnd = 18.5 -- ClockTime where it ends (night covers the rest, faster)
DayNight.Epoch = 0 -- shift (seconds) added to server time; workspace attribute DayNightOffset adds to it

-- Lighting keyframes by ClockTime (hours). Between keys the client interpolates smoothly.
-- Night stays readable: outdoor ambient and brightness never drop low enough to hide animals or attack tells.
export type Key = {
	At: number,
	Brightness: number,
	Ambient: Color3,
	Outdoor: Color3,
	Exposure: number,
	Tint: Color3,
	Saturation: number,
	Contrast: number,
	AtmoColor: Color3,
	AtmoDecay: Color3,
	AtmoDensity: number,
	AtmoHaze: number,
	AtmoGlare: number,
	Bloom: number,
	Rays: number,
	Night: number, -- 0 day .. 1 full night: drives lamps, signs and neon
}

local rgb = Color3.fromRGB
DayNight.Keys = {
	{ At = 0.0, Brightness = 1.3, Ambient = rgb(78, 88, 132), Outdoor = rgb(98, 112, 168), Exposure = 0.15, Tint = rgb(205, 215, 255), Saturation = 0.05, Contrast = 0.1, AtmoColor = rgb(60, 72, 120), AtmoDecay = rgb(36, 44, 90), AtmoDensity = 0.3, AtmoHaze = 1.0, AtmoGlare = 0, Bloom = 0.8, Rays = 0, Night = 1 },
	{ At = 4.8, Brightness = 1.3, Ambient = rgb(78, 88, 132), Outdoor = rgb(98, 112, 168), Exposure = 0.15, Tint = rgb(205, 215, 255), Saturation = 0.05, Contrast = 0.1, AtmoColor = rgb(60, 72, 120), AtmoDecay = rgb(36, 44, 90), AtmoDensity = 0.3, AtmoHaze = 1.0, AtmoGlare = 0, Bloom = 0.8, Rays = 0, Night = 1 },
	-- sunrise
	{ At = 6.0, Brightness = 1.9, Ambient = rgb(140, 112, 120), Outdoor = rgb(190, 150, 150), Exposure = 0.05, Tint = rgb(255, 222, 205), Saturation = 0.15, Contrast = 0.08, AtmoColor = rgb(255, 196, 170), AtmoDecay = rgb(200, 120, 130), AtmoDensity = 0.3, AtmoHaze = 1.8, AtmoGlare = 0.4, Bloom = 0.7, Rays = 0.08, Night = 0.4 },
	-- morning
	{ At = 8.0, Brightness = 2.4, Ambient = rgb(112, 112, 126), Outdoor = rgb(150, 150, 162), Exposure = 0, Tint = rgb(255, 246, 236), Saturation = 0.18, Contrast = 0.08, AtmoColor = rgb(214, 226, 255), AtmoDecay = rgb(120, 128, 150), AtmoDensity = 0.26, AtmoHaze = 0.8, AtmoGlare = 0.1, Bloom = 0.5, Rays = 0.05, Night = 0 },
	-- midday (the map's authored look)
	{ At = 12.5, Brightness = 2.5, Ambient = rgb(110, 110, 125), Outdoor = rgb(150, 150, 160), Exposure = 0, Tint = rgb(255, 255, 255), Saturation = 0.15, Contrast = 0.08, AtmoColor = rgb(200, 220, 255), AtmoDecay = rgb(106, 112, 125), AtmoDensity = 0.25, AtmoHaze = 0.5, AtmoGlare = 0, Bloom = 0.5, Rays = 0.04, Night = 0 },
	-- afternoon
	{ At = 16.0, Brightness = 2.4, Ambient = rgb(118, 110, 118), Outdoor = rgb(160, 150, 150), Exposure = 0, Tint = rgb(255, 244, 226), Saturation = 0.2, Contrast = 0.09, AtmoColor = rgb(232, 220, 230), AtmoDecay = rgb(140, 116, 118), AtmoDensity = 0.26, AtmoHaze = 0.9, AtmoGlare = 0.15, Bloom = 0.55, Rays = 0.06, Night = 0 },
	-- sunset
	{ At = 18.0, Brightness = 2.0, Ambient = rgb(150, 105, 105), Outdoor = rgb(205, 140, 125), Exposure = 0.05, Tint = rgb(255, 208, 172), Saturation = 0.28, Contrast = 0.12, AtmoColor = rgb(255, 160, 120), AtmoDecay = rgb(190, 80, 110), AtmoDensity = 0.32, AtmoHaze = 2.4, AtmoGlare = 0.6, Bloom = 0.75, Rays = 0.12, Night = 0.25 },
	-- dusk
	{ At = 19.2, Brightness = 1.5, Ambient = rgb(104, 92, 140), Outdoor = rgb(130, 115, 175), Exposure = 0.12, Tint = rgb(214, 200, 255), Saturation = 0.12, Contrast = 0.1, AtmoColor = rgb(120, 100, 170), AtmoDecay = rgb(70, 50, 110), AtmoDensity = 0.3, AtmoHaze = 1.4, AtmoGlare = 0.1, Bloom = 0.8, Rays = 0.02, Night = 0.8 },
	-- night
	{ At = 20.5, Brightness = 1.3, Ambient = rgb(78, 88, 132), Outdoor = rgb(98, 112, 168), Exposure = 0.15, Tint = rgb(205, 215, 255), Saturation = 0.05, Contrast = 0.1, AtmoColor = rgb(60, 72, 120), AtmoDecay = rgb(36, 44, 90), AtmoDensity = 0.3, AtmoHaze = 1.0, AtmoGlare = 0, Bloom = 0.8, Rays = 0, Night = 1 },
	{ At = 24.0, Brightness = 1.3, Ambient = rgb(78, 88, 132), Outdoor = rgb(98, 112, 168), Exposure = 0.15, Tint = rgb(205, 215, 255), Saturation = 0.05, Contrast = 0.1, AtmoColor = rgb(60, 72, 120), AtmoDecay = rgb(36, 44, 90), AtmoDensity = 0.3, AtmoHaze = 1.0, AtmoGlare = 0, Bloom = 0.8, Rays = 0, Night = 1 },
} :: { Key }

DayNight.Phases = { -- HUD clock labels by ClockTime start
	{ At = 0, Name = "Night" },
	{ At = 5.2, Name = "Sunrise" },
	{ At = 7.5, Name = "Morning" },
	{ At = 11, Name = "Midday" },
	{ At = 14.5, Name = "Afternoon" },
	{ At = 17.4, Name = "Sunset" },
	{ At = 18.9, Name = "Dusk" },
	{ At = 20.2, Name = "Night" },
}

-- Server time -> ClockTime. Daylight (DayStart..DayEnd) takes DayShare of the cycle; night takes the rest.
function DayNight.clockAt(serverTime: number, offset: number?): number
	local c = DayNight.CycleSeconds
	local u = ((serverTime + DayNight.Epoch + (offset or 0)) % c) / c
	local dayHours = DayNight.DayEnd - DayNight.DayStart
	local nightHours = 24 - dayHours
	local h
	if u < DayNight.DayShare then
		h = DayNight.DayStart + dayHours * (u / DayNight.DayShare)
	else
		h = DayNight.DayEnd + nightHours * ((u - DayNight.DayShare) / (1 - DayNight.DayShare))
	end
	return h % 24
end

function DayNight.phaseName(clock: number): string
	local name = "Night"
	for _, p in DayNight.Phases do
		if clock >= p.At then
			name = p.Name
		end
	end
	return name
end

return DayNight
