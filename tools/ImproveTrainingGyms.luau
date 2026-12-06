--!strict
-- Edit-time pass for the measured Beast Evolution map. Re-running replaces only this pass.
local map = workspace:FindFirstChild("Map")
assert(map, "Expected the Beast Evolution Map")
local old = map:FindFirstChild("TrainingPolish")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name = "TrainingPolish"
folder.Parent = map
local dark = Color3.fromRGB(32, 44, 57)
local light = Color3.fromRGB(210, 228, 233)
local function part(name: string, size: Vector3, pos: Vector3, color: Color3): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.Position, p.Color = name, size, pos, color
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end
local function textOn(p: BasePart, text: string, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 35
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	label.Text, label.TextColor3 = text, light
	label.Font, label.TextScaled = Enum.Font.GothamBold, true
	label.Parent = gui
end
for _, settings in {
	{ Name="SpeedGym", Z=50, Accent=Color3.fromRGB(60, 202, 195), Title="SPEED / TRAINING", Sub="01  •  RUN TO GROW", SignZ=79 },
	{ Name="StrengthGym", Z=-50, Accent=Color3.fromRGB(240, 137, 94), Title="STRENGTH / TRAINING", Sub="02  •  BUILD YOUR POWER", SignZ=-79 },
} do
	local zone = map:FindFirstChild(settings.Name)
	assert(zone)
	local floor = zone:FindFirstChild("Floor") :: BasePart
	floor.Color, floor.Material, floor.TopSurface = dark, Enum.Material.SmoothPlastic, Enum.SurfaceType.Smooth
	local anchor = zone:FindFirstChild("SignAnchor")
	if anchor then for _, ui in anchor:GetChildren() do if ui:IsA("BillboardGui") then ui.Enabled = false end end end
	for _, p in zone:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Curb" then p.Color = Color3.fromRGB(67, 83, 98) end
	end
	for _, x in { -224, -146 } do
		part("PerimeterStripe", Vector3.new(0.4, 0.04, 62), Vector3.new(x, 0.43, settings.Z), settings.Accent)
	end
	local sign = part("GymHeader", Vector3.new(62, 5, 0.8), Vector3.new(-185, 23, settings.SignZ), dark)
	textOn(sign, settings.Title, Enum.NormalId.Front)
	textOn(sign, settings.Title, Enum.NormalId.Back)
	part("HeaderAccent", Vector3.new(62, 0.22, 0.9), Vector3.new(-185, 20.4, settings.SignZ), settings.Accent)
	for _, x in { -216, -154 } do part("HeaderPost", Vector3.new(0.7, 22, 0.7), Vector3.new(x, 11.4, settings.SignZ), dark) end
	local thresholdZ = if settings.Name == "SpeedGym" then 28 else -68
	local threshold = part("EntryBanner", Vector3.new(62, 0.05, 5), Vector3.new(-185, 0.45, thresholdZ), Color3.fromRGB(47, 64, 79))
	textOn(threshold, settings.Sub, Enum.NormalId.Top)
	for i = 1, 5 do
		local x = -227 + i * 14
		local laneZ = if settings.Name == "SpeedGym" then 51 else -40
		part("StationLane", Vector3.new(12, 0.03, if settings.Name == "SpeedGym" then 42 else 43), Vector3.new(x, 0.42, laneZ), Color3.fromRGB(41, 55, 69))
		part("LaneDivider", Vector3.new(0.12, 0.04, 40), Vector3.new(x + 6, 0.45, laneZ), Color3.fromRGB(82, 102, 118))
		local number = part("LaneNumber", Vector3.new(4, 0.05, 3), Vector3.new(x, 0.47, if settings.Name == "SpeedGym" then 34 else -63), settings.Accent)
		textOn(number, string.format("%02d", i), Enum.NormalId.Top)
	end
end
for _, machine in game:GetService("CollectionService"):GetTagged("TrainingMachine") do
	local pad = machine:FindFirstChild("UsePad")
	if pad and pad:IsA("BasePart") then
		pad.Transparency, pad.Material, pad.CanCollide = 0.15, Enum.Material.SmoothPlastic, false
		pad.Color = if machine:GetAttribute("MachineKind") == "Treadmill" then Color3.fromRGB(60, 202, 195) else Color3.fromRGB(240, 137, 94)
		if not pad:FindFirstChild("PadLabel") then
			textOn(pad, "TRAIN", Enum.NormalId.Top)
			local gui = pad:FindFirstChildOfClass("SurfaceGui")
			if gui then gui.Name = "PadLabel" end
		end
	end
	local anchor = machine:FindFirstChild("LabelAnchor")
	if anchor and anchor:IsA("BasePart") then
		local kind = machine:GetAttribute("MachineKind")
		anchor.Position = Vector3.new(anchor.Position.X, if kind == "Treadmill" then 13.5 elseif kind == "PullupBar" then 18.5 else 8, anchor.Position.Z)
		for _, ui in anchor:GetChildren() do
			if ui:IsA("BillboardGui") then
				ui.Size, ui.MaxDistance, ui.AlwaysOnTop = UDim2.fromScale(10, 2.5), 100, false
			end
		end
	end
	for _, p in machine:GetDescendants() do
		if p:IsA("BasePart") and p.Material == Enum.Material.Neon then
			p.Material = Enum.Material.SmoothPlastic -- keep tier colors without the blown-out bloom
		end
	end
end
return "Gym floors, lanes, physical headers and interaction pads updated"
