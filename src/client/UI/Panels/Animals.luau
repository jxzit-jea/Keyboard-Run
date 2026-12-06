--!strict
-- Animals menu: collection grid (filters, sorting, rarity cards with 3D previews) and the animal profile
-- (rotatable preview, stats, wins, rebirth status, skins, slots, unlock requirement, equip).
-- Equip sends ChooseAnimal; the server checks ownership (Ownership.canEquip) and builds the character.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local StatsView = require(UI:WaitForChild("AnimalStatsView"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Sizes = require(Shared:WaitForChild("Config"):WaitForChild("AnimalSizes"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local C = Theme.Color

local chooseEvent = Remotes.event("ChooseAnimal")
local FILTERS = { "All", "Owned", "Locked", "Playable" }
local SORTS = { "Order", "Rarity", "Size", "Speed", "Force", "Health", "Companionship" }

return function(ctx: any)
	local panel = Kit.panel(ctx.gui, "Animals", Theme.Icon.Animals, C.Gold)
	local body = panel.Body
	local filter, sortIndex = "All", 1
	local handles: { any } = {}
	local function clearHandles()
		for _, h in handles do
			h:Destroy()
		end
		table.clear(handles)
	end

	-- collection view ----------------------------------------------------------------------------------------
	local listView = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, body)
	local grid: ScrollingFrame
	local rebuild: () -> ()
	local selectFilter = Kit.tabs(listView, FILTERS, function(name)
		filter = name
		if rebuild then
			rebuild()
		end
	end, UDim2.new(0.7, 0, 0, 42))
	local sortButton = Kit.button(listView, {
		Text = "Sort: Order",
		Icon = Theme.Icon.Filter,
		Color = C.Blue,
		Dark = C.BlueDark,
		Size = UDim2.new(0.28, 0, 0, 42),
		Position = UDim2.new(0.72, 0, 0, 0),
	})
	grid = Kit.grid(listView, UDim2.fromOffset(160, 214), UDim2.new(1, 0, 1, -54), UDim2.fromOffset(0, 52))

	local profileView = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, body)
	local showProfile: (string) -> ()

	local function statusOf(def: any): string
		if ctx.player:GetAttribute("Animal") == def.Id then
			return "Equipped"
		end
		local ok = ctx.canEquip(def.Id)
		return if ok then "Owned" else "Locked"
	end

	local function sortKey(def: any): number
		local s = SORTS[sortIndex]
		if s == "Rarity" then
			return -(table.find(Theme.RarityOrder, def.Rarity) or 0)
		elseif s == "Size" then
			return -def.RelativeSize
		elseif s == "Order" then
			return def.Order
		end
		return -(def.Stats[s] or 0)
	end

	local function card(def: any, order: number)
		local rarity = Theme.Rarity[def.Rarity] or C.Grey
		local b = Kit.make("TextButton", {
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = C.Card,
			LayoutOrder = order,
		}, grid)
		Kit.round(b, 16)
		Kit.rarity(b, def.Rarity, 16)
		local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 124), Position = UDim2.fromOffset(6, 6) }, b)
		local h = Preview.new(stage, def.Id, { Spin = false })
		if h then
			table.insert(handles, h)
		else
			Kit.text(stage, "?", { TextColor3 = rarity, Size = UDim2.fromScale(0.6, 0.7), Position = UDim2.fromScale(0.2, 0.05) })
			Kit.text(stage, "IN PRODUCTION", { TextColor3 = C.InkDim, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -20) })
		end
		Kit.text(b, def.DisplayName, { Size = UDim2.new(1, -12, 0, 30), Position = UDim2.fromOffset(6, 128), MaxText = 26 })
		Kit.text(b, string.upper(def.Rarity), { TextColor3 = rarity, Size = UDim2.new(0.6, 0, 0, 18), Position = UDim2.fromOffset(8, 160), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16 })
		Kit.text(b, def.SizeClass, { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(0.42, 0, 0, 16), Position = UDim2.new(0.56, 0, 0, 161), TextXAlignment = Enum.TextXAlignment.Right, MaxText = 14 })
		Kit.pips(b, def.Rarity, 11).Position = UDim2.fromOffset(8, 182)
		Kit.icon(b, Theme.RarityBadge[def.Rarity] or "", UDim2.fromOffset(30, 30), UDim2.new(1, -4, 0, 4), Vector2.new(1, 0))
		local status = statusOf(def)
		if status == "Equipped" then
			Kit.pill(b, "EQUIPPED", C.GreenDark, UDim2.fromOffset(90, 22), UDim2.fromOffset(6, 6))
		elseif status == "Locked" then
			Kit.icon(b, Theme.Icon.Locked, UDim2.fromOffset(34, 34), UDim2.fromOffset(2, 2))
			if h then
				h.Frame.ImageColor3 = Color3.fromRGB(90, 95, 120) -- dim locked animals, still inspectable
			end
		else
			Kit.icon(b, Theme.Icon.Unlocked, UDim2.fromOffset(30, 30), UDim2.fromOffset(4, 4))
		end
		if def.Unlock.Type == "Gamepass" then
			Kit.pill(b, "PREMIUM", C.Robux, UDim2.fromOffset(76, 20), UDim2.new(1, -6, 1, -6), Vector2.new(1, 1))
		elseif def.RebirthRequired and ctx.wins(def.Id) > 0 then
			Kit.icon(b, Theme.Icon.Victory, UDim2.fromOffset(28, 28), UDim2.new(1, -6, 1, -4), Vector2.new(1, 1))
		end
		b.Activated:Connect(function()
			showProfile(def.Id)
		end)
	end

	rebuild = function()
		clearHandles()
		for _, c in grid:GetChildren() do
			if c:IsA("GuiButton") then
				c:Destroy()
			end
		end
		local list = {}
		for _, def in ctx.roster() do
			local st = statusOf(def)
			local keep = filter == "All"
				or (filter == "Owned" and st ~= "Locked")
				or (filter == "Locked" and st == "Locked")
				or (filter == "Playable" and def.Model ~= nil)
			if keep then
				table.insert(list, def)
			end
		end
		table.sort(list, function(a, b)
			local ka, kb = sortKey(a), sortKey(b)
			if ka == kb then
				return a.Order < b.Order
			end
			return ka < kb
		end)
		for i, def in list do
			card(def, i)
		end
	end
	sortButton.Face.Activated:Connect(function()
		sortIndex = sortIndex % #SORTS + 1
		sortButton:SetText("Sort: " .. SORTS[sortIndex])
		rebuild()
	end)

	-- profile view -------------------------------------------------------------------------------------------
	local profileHandle: any = nil
	local unbindStats: (() -> ())? = nil
	local profileId: string? = nil
	local left = Kit.make("Frame", { BackgroundColor3 = C.PanelDark, Size = UDim2.new(0.44, 0, 1, 0) }, profileView)
	Kit.round(left, 18)
	Kit.texture(left, Theme.Texture.Studs, 48, 0.93, nil, 18)
	local leftStroke = Kit.stroke(left, C.Gold, 3)
	local profileGlow = Kit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Theme.Texture.Glow,
		ImageTransparency = 0.45,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromScale(1.1, 0.85),
		ZIndex = 0,
	}, left)
	Kit.make("ImageLabel", { -- contact shadow under the model
		BackgroundTransparency = 1,
		Image = Theme.Texture.Disc,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.6,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.8),
		Size = UDim2.fromScale(0.7, 0.09),
		ZIndex = 0,
	}, left)
	local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -40) }, left)
	local placeholder = Kit.text(stage, "?\nIN PRODUCTION", { TextColor3 = C.InkDim, Size = UDim2.fromScale(0.7, 0.5), Position = UDim2.fromScale(0.15, 0.25) })
	Kit.text(left, "Drag to rotate", { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -30) })
	local badge = Kit.icon(left, "", UDim2.fromOffset(56, 56), UDim2.fromOffset(10, 10))

	local right = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.54, 0, 1, 0), Position = UDim2.fromScale(0.46, 0) }, profileView)
	local back = Kit.button(right, {
		Icon = Theme.Icon.Back,
		Text = "Back",
		Color = C.Card,
		Dark = C.CardDark,
		Size = UDim2.fromOffset(120, 40),
	})
	local nameLabel = Kit.text(right, "", { Size = UDim2.new(1, -130, 0, 44), Position = UDim2.fromOffset(130, 0), TextXAlignment = Enum.TextXAlignment.Left })
	local subLabel = Kit.text(right, "", { Font = Theme.BodyFont, Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 50), TextXAlignment = Enum.TextXAlignment.Left })
	local sizeLabel = Kit.text(right, "", { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 76), TextXAlignment = Enum.TextXAlignment.Left })
	local statsTitle = Kit.text(right, "", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 104), TextXAlignment = Enum.TextXAlignment.Left })
	local bars: { [string]: any } = {}
	for i, stat in Theme.Stat.Order do
		local y = 130 + (i - 1) * 38
		Kit.icon(right, Theme.Icon[stat], UDim2.fromOffset(34, 34), UDim2.fromOffset(0, y))
		Kit.text(right, stat, { Size = UDim2.new(0.34, -40, 0, 26), Position = UDim2.fromOffset(40, y + 4), TextXAlignment = Enum.TextXAlignment.Left })
		bars[stat] = Kit.bar(right, Theme.Stat.Color[stat], UDim2.new(0.62, 0, 0, 28), UDim2.new(0.38, 0, 0, y + 3))
	end
	local info = Kit.text(right, "", {
		Font = Theme.BodyFont,
		TextScaled = false,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 1, -350),
		Position = UDim2.fromOffset(0, 284),
	})
	local equipButton = Kit.button(right, {
		Text = "EQUIP",
		Icon = Theme.Icon.Equipped,
		Color = C.Green,
		Dark = C.GreenDark,
		Size = UDim2.new(1, 0, 0, 56),
		Position = UDim2.new(0, 0, 1, -58),
	})

	local function setStats(values: { [string]: number }, trained: boolean)
		statsTitle.Text = if trained then "YOUR STATS (this session)" else "BASE STATS"
		for _, stat in Theme.Stat.Order do
			local v = values[stat] or 0
			bars[stat]:Set(v / math.max(Theme.Stat.Max, v), string.format("%g", math.floor(v * 10 + 0.5) / 10))
		end
	end

	local function refreshProfile()
		local id = profileId
		local def = id and Animals[id]
		if not def then
			return
		end
		local rarity = Theme.Rarity[def.Rarity] or C.Grey
		leftStroke.Color = rarity
		profileGlow.ImageColor3 = rarity
		profileGlow.Visible = Kit.effectsOn()
		badge.Image = Theme.RarityBadge[def.Rarity] or ""
		nameLabel.Text = string.upper(def.DisplayName)
		nameLabel.TextColor3 = rarity
		subLabel.Text = string.format("%s · %s · Tier %d", def.Species, def.Rarity, def.Tier)
		local unit = def.RelativeSize * Sizes.ReferenceHeight
		sizeLabel.Text = string.format("%s · about %.1f studs tall, %.1f long", def.SizeClass, unit * def.Shape.H, unit * def.Shape.L)
		local wins = ctx.wins(def.Id)
		local rebirthLine = if not def.RebirthRequired
			then "Not required for rebirth"
			elseif wins > 0 then "Rebirth: done for this cycle"
			else "Rebirth: needs one fight win this cycle"
		local equippedId = ctx.player:GetAttribute("Animal")
		info.Text = table.concat({
			def.Blurb,
			"Unlock: " .. ctx.unlockText(def),
			string.format("Victories this cycle: %d  ·  %s", wins, rebirthLine),
			"Skins: " .. table.concat(def.Skins, ", ") .. (if equippedId == def.Id then " (equipped)" else "") .. "  ·  Aura: none",
			"Accessory slots: " .. table.concat(def.Slots, ", "),
		}, "\n")
		local ok, why = ctx.canEquip(def.Id)
		if equippedId == def.Id then
			equipButton:SetEnabled(false, "EQUIPPED")
		elseif ok then
			equipButton:SetEnabled(true, if why == "Owned" then "EQUIP" else "EQUIP (Studio test)")
		else
			equipButton:SetEnabled(false, string.upper(why))
		end
	end

	showProfile = function(id: string)
		profileId = id
		listView.Visible, profileView.Visible = false, true
		if profileHandle then
			profileHandle:Destroy()
		end
		if unbindStats then
			unbindStats()
			unbindStats = nil
		end
		profileHandle = Preview.new(stage, id, { Spin = true, Drag = true })
		placeholder.Visible = profileHandle == nil
		local container = ctx.player:FindFirstChild("TrainingStats")
		if container and container:FindFirstChild(id) then
			unbindStats = StatsView.bind(ctx.player, id, function(values)
				setStats(values, true)
			end)
		else
			setStats(Animals[id].Stats, false)
		end
		refreshProfile()
	end

	local function showList()
		listView.Visible, profileView.Visible = true, false
		if profileHandle then
			profileHandle:Destroy()
			profileHandle = nil
		end
		if unbindStats then
			unbindStats()
			unbindStats = nil
		end
		rebuild()
	end
	back.Face.Activated:Connect(showList)
	equipButton.Face.Activated:Connect(function()
		if profileId and ctx.canEquip(profileId) and ctx.player:GetAttribute("Animal") ~= profileId then
			chooseEvent:FireServer(profileId)
			equipButton:SetEnabled(false, "EQUIPPING...")
		end
	end)
	ctx.player:GetAttributeChangedSignal("Animal"):Connect(function()
		if profileView.Visible then
			refreshProfile()
		end
	end)

	local p = panel :: any
	function p.Show(id: string?)
		if id and Animals[id] then
			showProfile(id)
		else
			showList()
		end
	end
	selectFilter("All")
	return panel
end
