--!strict
-- Playable animal roster (prototype). Every value here is a PROPOSAL pending owner balancing
-- (docs/Design/Animals and Training.md, Decisions D-016: players are the animals).
-- Scale: the exported <Name>Data is in studs at the Blender build size; Scale shrinks or grows it to the
-- roster height (Mouse 3.5 studs x relative size: Mouse 1.0, Wolf 2.6, Gorilla 3.4).
-- Stats are the base values shown on the picker; training and combat do not read them yet.

export type AnimalDef = {
	Id: string,
	DisplayName: string,
	Tier: number,
	Order: number,
	Scale: number,
	WalkSpeed: number,
	JumpPower: number,
	NoStud: { [string]: boolean },
	Blurb: string,
	Stats: { Speed: number, Force: number, Health: number, Companionship: number },
	Accent: Color3,
}

local Animals: { [string]: AnimalDef } = {
	Mouse = {
		Id = "Mouse",
		DisplayName = "Mouse",
		Tier = 1,
		Order = 1,
		Scale = 0.453,
		WalkSpeed = 20,
		JumpPower = 50,
		NoStud = { EY = true, IR = true, WH = true, TE = true, WK = true },
		Blurb = "Tiny, quick and hard to hit.",
		Stats = { Speed = 9, Force = 3, Health = 4, Companionship = 7 },
		Accent = Color3.fromRGB(255, 163, 187),
	},
	Wolf = {
		Id = "Wolf",
		DisplayName = "Wolf",
		Tier = 4,
		Order = 2,
		Scale = 0.991,
		WalkSpeed = 22,
		JumpPower = 50,
		NoStud = { EY = true, IR = true, WH = true, TE = true },
		Blurb = "Fast lunges, balanced all round.",
		Stats = { Speed = 8, Force = 6, Health = 6, Companionship = 6 },
		Accent = Color3.fromRGB(120, 190, 255),
	},
	Gorilla = {
		Id = "Gorilla",
		DisplayName = "Gorilla",
		Tier = 5,
		Order = 3,
		Scale = 1.388,
		WalkSpeed = 17,
		JumpPower = 45,
		NoStud = { EY = true, IR = true, WH = true },
		Blurb = "Huge slams, slow but tough.",
		Stats = { Speed = 4, Force = 9, Health = 9, Companionship = 5 },
		Accent = Color3.fromRGB(255, 196, 90),
	},
}

return Animals
