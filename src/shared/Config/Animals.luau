--!strict
-- Animal registry: the one place every animal is defined (UI, AnimalService, training read it).
-- Official roster (owner brief 2026-12-06): 14 species. Every rarity, stat, unlock and price here is a PROPOSAL
-- pending owner balancing (docs/Design/Animal Registry.md). Size and power are separate: RelativeSize only sets
-- the visual size; Stats never derive from it.
--
-- Size convention: size unit = RelativeSize * Sizes.ReferenceHeight studs (Hamster = 1.0 = 2.8 studs).
-- Shape = height, length (nose to tail) and width as multiples of that unit, so a long, low Crocodile and a tall
-- Elephant of similar size get different footprints. Modelled animals use measured values; others are targets.
-- Model = name of the <Model>Data / <Model>Clips modules in Shared.Animals; nil = model still in production
-- (shown in the UI, cannot be equipped). BuildHeight = measured height of that Data at scale 1 (studs), so
-- Scale = height / BuildHeight. Legacy = early prototypes kept for the hub decor, hidden from the roster.

export type Unlock = {
	Type: string, -- "Starter" | "Coins" | "Gamepass" | "Undecided" | "Legacy"
	Price: number?, -- coins; nil until the owner sets it
	GamepassId: number?, -- nil until the owner creates the pass (never invent ids)
	Note: string?,
}

export type AnimalDef = {
	Id: string,
	DisplayName: string,
	Species: string,
	Order: number,
	Rarity: string,
	Tier: number,
	SizeClass: string,
	RelativeSize: number,
	RigFamily: string,
	Model: string?,
	BuildHeight: number?,
	Scale: number,
	WalkSpeed: number,
	JumpPower: number,
	NoStud: { [string]: boolean },
	Blurb: string,
	Stats: { Speed: number, Force: number, Health: number, Companionship: number },
	Accent: Color3,
	Unlock: Unlock,
	RebirthRequired: boolean,
	Slots: { string },
	Skins: { string },
	Shape: { H: number, L: number, W: number },
	Legacy: boolean?,
}

local Sizes = require(script.Parent.AnimalSizes)

local EYES = { EY = true, IR = true, WH = true, TE = true }

local function def(t: { [string]: any }): AnimalDef
	t.Shape = t.Shape or { H = 1, L = 1.5, W = 0.6 }
	local height = t.RelativeSize * Sizes.ReferenceHeight * t.Shape.H
	t.Scale = t.Scale or (if t.BuildHeight then height / t.BuildHeight else 1)
	t.NoStud = t.NoStud or EYES
	t.Skins = t.Skins or { "Classic" }
	t.Slots = t.Slots or { "Head", "Neck", "Back" }
	if t.RebirthRequired == nil then
		t.RebirthRequired = t.Unlock.Type ~= "Gamepass" and t.Unlock.Type ~= "Undecided" and not t.Legacy
	end
	return t :: any
end

local list = {
	def({ Id = "Hamster", Shape = { H = 1, L = 1.15, W = 0.84 }, DisplayName = "Hamster", Species = "Golden hamster", Order = 1, Rarity = "Common", Tier = 1,
		SizeClass = "Tiny", RelativeSize = 1.0, RigFamily = "SmallQuadruped", Model = "Hamster", BuildHeight = 5.44,
		WalkSpeed = 20, JumpPower = 50, NoStud = { EY = true, IR = true, WH = true, TE = true, WK = true },
		Blurb = "Tiny, quick and hard to hit.", Stats = { Speed = 9, Force = 2, Health = 3, Companionship = 8 },
		Accent = Color3.fromRGB(240, 165, 90), Unlock = { Type = "Starter" }, Slots = { "Head", "Face", "Back" } }),
	def({ Id = "Penguin", Shape = { H = 1, L = 0.77, W = 0.77 }, DisplayName = "Penguin", Species = "Penguin", Order = 2, Rarity = "Common", Tier = 1,
		SizeClass = "Small", RelativeSize = 1.2, RigFamily = "Biped", Model = "Penguin", BuildHeight = 7.84,
		NoStud = { EY = true, IR = true, WH = true }, WalkSpeed = 16, JumpPower = 45,
		Blurb = "Waddles in, slides out.", Stats = { Speed = 5, Force = 3, Health = 5, Companionship = 8 },
		Accent = Color3.fromRGB(110, 170, 235), Unlock = { Type = "Coins" }, Slots = { "Head", "Face", "Neck" } }),
	def({ Id = "Turtle", Shape = { H = 0.55, L = 1.42, W = 0.90 }, DisplayName = "Turtle", Species = "Turtle", Order = 3, Rarity = "Common", Tier = 1,
		SizeClass = "Small", RelativeSize = 1.3, RigFamily = "Reptile", Model = "Turtle", BuildHeight = 3.80,
		NoStud = { EY = true, IR = true, WH = true, CL = true }, WalkSpeed = 12, JumpPower = 35,
		Blurb = "Slow, but that shell hurts.", Stats = { Speed = 2, Force = 4, Health = 9, Companionship = 6 },
		Accent = Color3.fromRGB(120, 200, 110), Unlock = { Type = "Coins" }, Slots = { "Head", "Back" } }),
	def({ Id = "Monkey", Shape = { H = 1, L = 0.83, W = 0.71 }, DisplayName = "Monkey", Species = "Monkey", Order = 4, Rarity = "Uncommon", Tier = 2,
		SizeClass = "Small", RelativeSize = 1.6, RigFamily = "Primate", Model = "Monkey", BuildHeight = 8.41,
		NoStud = { EY = true, IR = true, WH = true, TE = true }, WalkSpeed = 21, JumpPower = 55,
		Blurb = "Agile and cheeky.", Stats = { Speed = 8, Force = 4, Health = 4, Companionship = 7 },
		Accent = Color3.fromRGB(190, 130, 80), Unlock = { Type = "Coins" }, Slots = { "Head", "Face", "Back", "Tail" } }),
	def({ Id = "Cheetah", Shape = { H = 0.8, L = 1.51, W = 0.29 }, DisplayName = "Cheetah", Species = "Cheetah", Order = 5, Rarity = "Rare", Tier = 3,
		SizeClass = "Medium", RelativeSize = 2.1, RigFamily = "Quadruped", Model = "Cheetah", BuildHeight = 6.52,
		NoStud = { EY = true, IR = true, WH = true, TE = true }, WalkSpeed = 26, JumpPower = 50,
		Blurb = "The fastest strike in the ring.", Stats = { Speed = 10, Force = 5, Health = 4, Companionship = 5 },
		Accent = Color3.fromRGB(245, 200, 80), Unlock = { Type = "Coins" } }),
	def({ Id = "Lion", Shape = { H = 1, L = 1.66, W = 0.72 }, DisplayName = "Lion", Species = "Lion", Order = 6, Rarity = "Rare", Tier = 3,
		SizeClass = "Medium", RelativeSize = 2.4, RigFamily = "Quadruped", Model = "Lion", BuildHeight = 7.86,
		WalkSpeed = 20, JumpPower = 50, Blurb = "Proud mane, powerful paw strike.",
		Stats = { Speed = 6, Force = 7, Health = 7, Companionship = 6 }, Accent = Color3.fromRGB(230, 150, 60),
		Unlock = { Type = "Coins" }, Slots = { "Head", "Neck", "Back", "Tail" } }),
	def({ Id = "Tiger", Shape = { H = 0.85, L = 1.65, W = 0.53 }, DisplayName = "Tiger", Species = "Tiger", Order = 7, Rarity = "Rare", Tier = 3,
		SizeClass = "Medium", RelativeSize = 2.5, RigFamily = "Quadruped", Model = "Tiger", BuildHeight = 7.21,
		NoStud = { EY = true, IR = true, WH = true, TE = true }, WalkSpeed = 21, JumpPower = 50,
		Blurb = "Striped ambusher, quick pounce.", Stats = { Speed = 7, Force = 7, Health = 6, Companionship = 5 },
		Accent = Color3.fromRGB(255, 140, 50), Unlock = { Type = "Coins" } }),
	def({ Id = "Crocodile", Shape = { H = 0.35, L = 2.25, W = 0.71 }, DisplayName = "Crocodile", Species = "Crocodile", Order = 8, Rarity = "Epic", Tier = 4,
		SizeClass = "Medium", RelativeSize = 2.6, RigFamily = "Reptile", Model = "Crocodile", BuildHeight = 2.77,
		NoStud = { EY = true, IR = true, WH = true, TE = true, CL = true }, WalkSpeed = 15, JumpPower = 35,
		Blurb = "Long reach, crushing jaw snap.", Stats = { Speed = 4, Force = 8, Health = 8, Companionship = 3 },
		Accent = Color3.fromRGB(90, 150, 80), Unlock = { Type = "Coins" }, Slots = { "Head", "Back", "Tail" } }),
	def({ Id = "Bear", Shape = { H = 1, L = 1.40, W = 0.58 }, DisplayName = "Bear", Species = "Bear", Order = 9, Rarity = "Epic", Tier = 4,
		SizeClass = "Large", RelativeSize = 2.9, RigFamily = "LargeMammal", Model = "Bear", BuildHeight = 7.25,
		NoStud = { EY = true, IR = true, WH = true, TE = true, CL = true }, WalkSpeed = 17, JumpPower = 45,
		Blurb = "Heavy paws, heavy hits.", Stats = { Speed = 4, Force = 9, Health = 8, Companionship = 6 },
		Accent = Color3.fromRGB(150, 100, 70), Unlock = { Type = "Coins" } }),
	def({ Id = "Bison", Shape = { H = 1, L = 1.40, W = 0.81 }, DisplayName = "Bison", Species = "Bison", Order = 10, Rarity = "Epic", Tier = 4,
		SizeClass = "Large", RelativeSize = 3.1, RigFamily = "LargeMammal", Model = "Bison", BuildHeight = 6.88,
		NoStud = { EY = true, IR = true, WH = true, HO = true, HD = true }, WalkSpeed = 18, JumpPower = 40,
		Blurb = "Horns first, no brakes.", Stats = { Speed = 5, Force = 8, Health = 9, Companionship = 4 },
		Accent = Color3.fromRGB(130, 90, 60), Unlock = { Type = "Coins" }, Slots = { "Head", "Horns", "Back" } }),
	def({ Id = "Elephant", Shape = { H = 1, L = 1.25, W = 1.00 }, DisplayName = "Elephant", Species = "Elephant", Order = 11, Rarity = "Legendary", Tier = 5,
		SizeClass = "Giant", RelativeSize = 3.7, RigFamily = "LargeMammal", Model = "Elephant", BuildHeight = 8.02,
		NoStud = { EY = true, IR = true, WH = true, IV = true }, WalkSpeed = 15, JumpPower = 35,
		Blurb = "Trunk swipe, wall of health.", Stats = { Speed = 3, Force = 9, Health = 10, Companionship = 7 },
		Accent = Color3.fromRGB(170, 180, 200), Unlock = { Type = "Coins" }, Slots = { "Head", "Back" } }),
	def({ Id = "Mammoth", Shape = { H = 1, L = 1.35, W = 0.54 }, DisplayName = "Mammoth", Species = "Woolly mammoth", Order = 12, Rarity = "Legendary", Tier = 5,
		SizeClass = "Giant", RelativeSize = 4.2, RigFamily = "LargeMammal", Model = "Mammoth", BuildHeight = 8.95,
		NoStud = { EY = true, IR = true, WH = true, IV = true, ID = true }, WalkSpeed = 14, JumpPower = 35,
		Blurb = "Ice-age tusks, unstoppable charge.", Stats = { Speed = 3, Force = 10, Health = 10, Companionship = 5 },
		Accent = Color3.fromRGB(150, 110, 80), Unlock = { Type = "Coins" }, Slots = { "Head", "Back" } }),
	def({ Id = "TRex", Shape = { H = 1, L = 1.84, W = 0.53 }, DisplayName = "T-Rex", Species = "Tyrannosaurus", Order = 13, Rarity = "Mythical", Tier = 6,
		SizeClass = "Colossal", RelativeSize = 4.4, RigFamily = "Biped", Model = "TRex", BuildHeight = 9.28,
		WalkSpeed = 16, JumpPower = 40, NoStud = { EY = true, IR = true, WH = true, TE = true, CL = true },
		Blurb = "Massive bite, slow recovery.", Stats = { Speed = 4, Force = 10, Health = 9, Companionship = 3 },
		Accent = Color3.fromRGB(110, 190, 90),
		Unlock = { Type = "Undecided", Note = "Gamepass or coins: owner decision pending" }, Slots = { "Head", "Back", "Tail" } }),
	def({ Id = "Dragon", Shape = { H = 0.9, L = 1.70, W = 0.96 }, DisplayName = "Dragon", Species = "Dragon", Order = 14, Rarity = "Mythical", Tier = 6,
		SizeClass = "Giant", RelativeSize = 4.2, RigFamily = "Winged", Model = "Dragon", BuildHeight = 8.98,
		NoStud = { EY = true, IR = true, WH = true, TE = true }, WalkSpeed = 18, JumpPower = 50,
		Blurb = "Premium. Horns, wings and fire-bright scales.", Stats = { Speed = 6, Force = 9, Health = 8, Companionship = 5 },
		Accent = Color3.fromRGB(200, 70, 60), Unlock = { Type = "Gamepass", Note = "Gamepass not created yet" },
		Slots = { "Head", "Horns", "Back" } }),

	-- legacy prototypes (hub decor and treadmill heads); hidden from the roster, not rebirth-required
	def({ Id = "Mouse", DisplayName = "Mouse", Species = "Mouse", Order = 101, Rarity = "Common", Tier = 1,
		SizeClass = "Tiny", RelativeSize = 1.2, RigFamily = "SmallQuadruped", Model = "Mouse", Scale = 0.453,
		WalkSpeed = 20, JumpPower = 50, NoStud = { EY = true, IR = true, WH = true, TE = true, WK = true },
		Blurb = "Early prototype.", Stats = { Speed = 9, Force = 3, Health = 4, Companionship = 7 },
		Accent = Color3.fromRGB(255, 163, 187), Unlock = { Type = "Legacy" }, Legacy = true }),
	def({ Id = "Wolf", DisplayName = "Wolf", Species = "Wolf", Order = 102, Rarity = "Rare", Tier = 3,
		SizeClass = "Medium", RelativeSize = 3.1, RigFamily = "Quadruped", Model = "Wolf", Scale = 0.991,
		WalkSpeed = 22, JumpPower = 50, Blurb = "Early prototype.", Stats = { Speed = 8, Force = 6, Health = 6, Companionship = 6 },
		Accent = Color3.fromRGB(120, 190, 255), Unlock = { Type = "Legacy" }, Legacy = true }),
	def({ Id = "Gorilla", DisplayName = "Gorilla", Species = "Gorilla", Order = 103, Rarity = "Epic", Tier = 4,
		SizeClass = "Large", RelativeSize = 4.0, RigFamily = "Primate", Model = "Gorilla", Scale = 1.388,
		WalkSpeed = 17, JumpPower = 45, NoStud = { EY = true, IR = true, WH = true },
		Blurb = "Early prototype.", Stats = { Speed = 4, Force = 9, Health = 9, Companionship = 5 },
		Accent = Color3.fromRGB(255, 196, 90), Unlock = { Type = "Legacy" }, Legacy = true }),
}

local Animals: { [string]: AnimalDef } = {}
for _, a in list do
	assert(not Animals[a.Id], "duplicate animal " .. a.Id)
	assert(table.find(Sizes.Classes, a.SizeClass), "bad size class " .. a.Id)
	Animals[a.Id] = a
end

return Animals
