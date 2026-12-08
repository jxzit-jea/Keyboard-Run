--!strict
-- Beast Evolution UI theme: the only place for UI colours, fonts, rarity colours and icon ids.
-- Icons are the Codex sets in assets/ui-icons and assets/rarity, uploaded 2026-12-06 (docs/Design/Asset Registry.md).
local Theme = {}

Theme.Font = Enum.Font.FredokaOne
Theme.BodyFont = Enum.Font.GothamBold

Theme.Color = {
	Panel = Color3.fromRGB(28, 34, 58),
	PanelDark = Color3.fromRGB(18, 22, 40),
	Card = Color3.fromRGB(44, 52, 84),
	CardDark = Color3.fromRGB(32, 38, 64),
	Ink = Color3.fromRGB(255, 255, 255),
	InkDim = Color3.fromRGB(176, 186, 214),
	Outline = Color3.fromRGB(10, 12, 24),
	Gold = Color3.fromRGB(255, 200, 70),
	GoldDark = Color3.fromRGB(176, 110, 20),
	Green = Color3.fromRGB(90, 220, 110),
	GreenDark = Color3.fromRGB(30, 130, 60),
	Blue = Color3.fromRGB(80, 170, 255),
	BlueDark = Color3.fromRGB(30, 90, 170),
	Red = Color3.fromRGB(255, 96, 96),
	RedDark = Color3.fromRGB(150, 40, 50),
	Grey = Color3.fromRGB(120, 128, 150),
	GreyDark = Color3.fromRGB(70, 76, 96),
	Purple = Color3.fromRGB(170, 110, 255),
	PurpleDark = Color3.fromRGB(90, 50, 160),
	Cyan = Color3.fromRGB(80, 240, 230),
	CyanDark = Color3.fromRGB(20, 130, 140),
	Orange = Color3.fromRGB(255, 140, 50),
	OrangeDark = Color3.fromRGB(170, 70, 20),
	Shade = Color3.fromRGB(6, 8, 18), -- menu backdrop
	Robux = Color3.fromRGB(0, 176, 111), -- Robux prices: always green, never gold, so they never look like coins
}

-- Design tokens (docs/Design/UI Design System.md). Offsets are in 1280x720 design pixels; HUD UIScale adapts them.
Theme.Space = { XS = 4, S = 8, M = 12, L = 16, XL = 24 }
Theme.Radius = { S = 8, M = 12, L = 16, XL = 22 }
Theme.TextSize = { Caption = 14, Body = 16, Label = 20, Title = 30, Display = 64 } -- max sizes for TextScaled text
Theme.Stroke = { Text = 2, Thin = 2, Card = 3, Panel = 4 }
Theme.Motion = { Fast = 0.12, Pop = 0.22, Fill = 0.5, Count = 0.6, Banner = 1.3, Shine = 2.6 }
Theme.MinTouch = 44 -- smallest tap target (px at UIScale 1)

-- Rarity is never colour alone: each tier also has a pip count (diamond studs on the card), a badge numeral
-- (Theme.RarityBadge), and from Epic up an animated shine; Legendary+ add a glow behind the model.
Theme.RarityStyle = {
	Common = { Pips = 1, Shine = false, Glow = false },
	Uncommon = { Pips = 2, Shine = false, Glow = false },
	Rare = { Pips = 3, Shine = false, Glow = false },
	Epic = { Pips = 4, Shine = true, Glow = false },
	Legendary = { Pips = 5, Shine = true, Glow = true },
	Mythical = { Pips = 6, Shine = true, Glow = true },
	RebirthExclusive = { Pips = 0, Shine = true, Glow = true, Label = "REBIRTH EXCLUSIVE" },
}

Theme.Rarity = {
	Common = Color3.fromRGB(176, 186, 200),
	Uncommon = Color3.fromRGB(90, 220, 110),
	Rare = Color3.fromRGB(80, 170, 255),
	Epic = Color3.fromRGB(180, 100, 255),
	Legendary = Color3.fromRGB(255, 190, 50),
	Mythical = Color3.fromRGB(255, 80, 120),
	RebirthExclusive = Color3.fromRGB(80, 240, 230),
}
Theme.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical" }

Theme.Stat = {
	Order = { "Speed", "Force", "Health", "Companionship" },
	Color = {
		Speed = Color3.fromRGB(90, 200, 255),
		Force = Color3.fromRGB(255, 120, 90),
		Health = Color3.fromRGB(110, 230, 120),
		Companionship = Color3.fromRGB(255, 150, 220),
	},
	Max = 10, -- base stats are on a 1-10 scale; trained values above it fill the bar
}

local function id(n: number): string
	return "rbxassetid://" .. tostring(n)
end

Theme.Icon = {
	Animals = id(138824678124200),
	Skins = id(118518718210721),
	Shop = id(104114954999600),
	Rebirth = id(125900835269927),
	Leaderboard = id(95841021717323),
	DailyWheel = id(102312618736598),
	Settings = id(123148934225913),
	Money = id(82730426119172),
	Rank = id(103445621309119),
	Speed = id(128464176295369),
	Force = id(105754147122039),
	Health = id(70751807285928),
	Companionship = id(81265022376692),
	Close = id(116289621217771),
	Back = id(112452958123429),
	Locked = id(105975954848824),
	Unlocked = id(82566214368877),
	Equipped = id(74318873015570),
	Rampage = id(124829961885903),
	Countdown = id(113132041015988),
	Accessories = id(116321693642613),
	Auras = id(96939431812453),
	Filter = id(113284959330600),
	GlobalRanking = id(107749901470550),
	Info = id(109908238376373),
	ReducedEffects = id(105315869811599),
	Victory = id(124661243624132),
	RareReward = id(126584263616073),
	Fight = id(123419885864493),
	Inventory = id(121436621052656),
	-- uploaded 2026-12-06 for UI v2 (#84)
	Clash = id(109719054169757),
	Cancel = id(94422739189651),
	Defeat = id(101966394673432),
	Damage = id(122897270563389),
	Attack = id(113451971694758),
	AttackCooldown = id(84025395340575),
	-- uploaded 2026-12-08 (#86): original, assets/ui-icons/dash__normal.svg
	Dash = id(105808061346591),
	Treadmill = id(88435270423875),
	Weights = id(105754147122039),
	AfkZone = id(132416860181520),
	WinStreak = id(104256374838935),
	EventRewards = id(107930588111904),
	DailyReward = id(104821308975376),
	Crates = id(138653221744856),
	Arena = id(140551996435478),
	Collection = id(110356593885333),
	TrainingBonus = id(72281818873657),
}

-- Original textures drawn by assets/source-files/ui_textures.py (white/grey on transparent: tint with ImageColor3).
Theme.Texture = {
	Studs = id(101061472975553), -- 2x2 square studs, 128 px tile
	Rays = id(78006069211364),
	Glow = id(104340808916898),
	Burst = id(76588873606681),
	Ring = id(77175162563039),
	Disc = id(86601742902436),
	Stripes = id(111008641162763),
	Wheel = id(78968823163632), -- 8 segments, segment 1 at the top, clockwise
	Pointer = id(130350350681388),
}

Theme.RarityBadge = {
	Common = id(122789297286048),
	Uncommon = id(129286303061337),
	Rare = id(88204037011742),
	Epic = id(116034575448445),
	Legendary = id(95793924540455),
	Mythical = id(98128134608384),
	RebirthExclusive = id(75052578675267),
}

return Theme
