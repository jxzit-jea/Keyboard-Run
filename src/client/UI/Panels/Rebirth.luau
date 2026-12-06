--!strict
-- Rebirth menu (prestige layout): rebirth count, completion of the required roster (one qualifying win per
-- required animal), per-animal cards with completion seals, what resets / stays (shown inline), the reward, and
-- the rebirth button. The button only enables when the server sets RebirthEligible. No reset runs from here: reset
-- rules and the rebirth transaction wait for owner approval (docs/Design/Progression and Economy.md).
--
-- Reward screen: after a rebirth the server offers rebirth-exclusive skins in the player attribute
-- RebirthSkinChoices ("Animal:Skin,Animal:Skin"); the player CHOOSES one (never random) and the choice goes to the
-- server through ChooseRebirthSkin. Without that attribute the screen is a labelled preview with confirm disabled.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local C = Theme.Color

local RESETS = "Waiting for owner approval. Proposal: coins, coin-unlocked animals and trained stats."
local KEEPS = "Premium purchases, gamepass animals, every skin you own, rebirth-exclusive skins, your rebirth count."

local function clearHandles(handles: { any })
	for _, h in handles do
		h:Destroy()
	end
	table.clear(handles)
end

local function infoBox(parent: Instance, title: string, body: string, color: Color3, size: UDim2, pos: UDim2)
	local f = Kit.make("Frame", { BackgroundColor3 = C.PanelDark, Size = size, Position = pos }, parent)
	Kit.round(f, 14)
	Kit.stroke(f, color, 2.5)
	Kit.text(f, title, { TextColor3 = color, Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(10, 6), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 18 })
	Kit.text(f, body, {
		Font = Theme.BodyFont,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, -20, 1, -34),
		Position = UDim2.fromOffset(10, 30),
		MaxText = 15,
	})
	return f
end

return function(ctx: any)
	local panel = Kit.panel(ctx.gui, "Rebirth", Theme.Icon.Rebirth, C.Purple)
	local body = panel.Body
	local handles: { any } = {}

	-- hero strip ----------------------------------------------------------------------------------------------
	local hero = Kit.make("Frame", { BackgroundColor3 = C.PurpleDark, Size = UDim2.new(1, 0, 0, 104) }, body)
	Kit.round(hero, 16)
	Kit.stroke(hero, C.Purple, 3)
	Kit.make("UIGradient", { Rotation = 0, Color = ColorSequence.new(Color3.fromRGB(70, 30, 130), Color3.fromRGB(30, 20, 70)) }, hero)
	Kit.texture(hero, Theme.Texture.Studs, 40, 0.9, nil, 16)
	local rays = Kit.make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = Theme.Texture.Rays,
		ImageColor3 = C.Purple,
		ImageTransparency = 0.55,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 70, 0.5, 0),
		Size = UDim2.fromOffset(200, 200),
		ZIndex = 1,
	}, hero)
	Kit.icon(hero, Theme.Icon.Rebirth, UDim2.fromOffset(84, 84), UDim2.new(0, 70, 0.5, 0), Vector2.new(0.5, 0.5)).ZIndex = 2
	local countLabel = Kit.text(hero, "", { Size = UDim2.new(0.4, 0, 0, 44), Position = UDim2.fromOffset(130, 12), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 40, ZIndex = 2 })
	local status = Kit.text(hero, "", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		TextWrapped = true,
		Size = UDim2.new(0.42, 0, 0, 36),
		Position = UDim2.fromOffset(130, 58),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		MaxText = 15,
		ZIndex = 2,
	})
	local progress = Kit.bar(hero, C.Purple, UDim2.new(0.38, 0, 0, 34), UDim2.new(0.6, 0, 0, 16))
	progress.Frame.ZIndex = 2
	local eligiblePill = Kit.pill(hero, "", C.GreyDark, UDim2.new(0.38, 0, 0, 30), UDim2.new(0.6, 0, 0, 60))
	eligiblePill.ZIndex = 2

	-- required animals ------------------------------------------------------------------------------------------
	local grid = Kit.grid(body, UDim2.fromOffset(118, 156), UDim2.new(1, 0, 1, -244), UDim2.fromOffset(0, 112))

	-- bottom: resets / keeps / reward / button
	local bottom = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 124), Position = UDim2.new(0, 0, 1, -124) }, body)
	infoBox(bottom, "RESETS", RESETS, C.Red, UDim2.new(0.33, -8, 1, 0), UDim2.fromScale(0, 0))
	infoBox(bottom, "ALWAYS KEPT", KEEPS, C.Green, UDim2.new(0.33, -8, 1, 0), UDim2.fromScale(0.33, 0))
	Kit.button(bottom, {
		Text = "Skin reward",
		Icon = Theme.Icon.RareReward,
		Color = C.Cyan,
		Dark = C.CyanDark,
		Size = UDim2.new(0.34, 0, 0, 54),
		Position = UDim2.fromScale(0.66, 0),
		OnClick = function()
			ctx.open("RebirthReward")
		end,
	})
	local rebirthButton = Kit.button(bottom, {
		Text = "REBIRTH",
		Icon = Theme.Icon.Rebirth,
		Color = C.Purple,
		Dark = C.PurpleDark,
		Size = UDim2.new(0.34, 0, 0, 62),
		Position = UDim2.new(0.66, 0, 1, -62),
		OnClick = function()
			Kit.confirm(ctx.gui, "Rebirth not live yet", "You qualify, but the rebirth transaction waits for the owner's reset rules. Nothing was changed.")
		end,
	})

	local rayTween: Tween? = nil
	local function refresh()
		clearHandles(handles)
		for _, c in grid:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local required, done = 0, 0
		for i, def in ctx.roster() do
			if not def.RebirthRequired then
				continue
			end
			required += 1
			local won = ctx.wins(def.Id) > 0
			if won then
				done += 1
			end
			local rarity = Theme.Rarity[def.Rarity] or C.Grey
			local cell = Kit.make("Frame", { BackgroundColor3 = if won then Color3.fromRGB(40, 70, 60) else C.CardDark, LayoutOrder = i }, grid)
			Kit.round(cell, 14)
			Kit.stroke(cell, if won then C.Gold else C.GreyDark, if won then 3.5 else 2)
			if won then
				Kit.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 220, 120), Color3.fromRGB(150, 110, 40)) }, cell)
			end
			local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 96), Position = UDim2.fromOffset(4, 4) }, cell)
			local h = Preview.new(stage, def.Id)
			if h then
				table.insert(handles, h)
				if not won then
					h.Frame.ImageColor3 = Color3.fromRGB(110, 115, 140) -- missing animals are dimmed, not hidden
				end
			else
				Kit.text(stage, "?", { TextColor3 = C.InkDim, Size = UDim2.fromScale(0.5, 0.8), Position = UDim2.fromScale(0.25, 0.1) })
			end
			Kit.text(cell, def.DisplayName, { Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 100), TextColor3 = if won then C.Ink else rarity, MaxText = 18 })
			Kit.pill(cell, if won then "COMPLETE" else "NEEDS 1 WIN", if won then C.GreenDark else C.GreyDark, UDim2.new(1, -16, 0, 22), UDim2.new(0, 8, 1, -28))
			if won then
				Kit.icon(cell, Theme.Icon.Victory, UDim2.fromOffset(34, 34), UDim2.new(1, 4, 0, -6), Vector2.new(1, 0)).ZIndex = 5
			end
		end
		local rb = ctx.attr("Rebirths")
		local n = if typeof(rb) == "number" then rb else 0
		countLabel.Text = string.format("REBIRTH %d  ›  %d", n, n + 1)
		local pct = if required > 0 then done / required else 0
		progress:Set(pct, string.format("%d / %d animals", done, required))
		local eligible = ctx.attr("RebirthEligible") == true
		status.Text = if eligible
			then "Every required animal has a win. Rebirth and choose an exclusive skin!"
			else "Win one fight with every required animal. Premium animals are never required."
		eligiblePill.Text = if eligible then "READY TO REBIRTH" else "FIGHTS NOT LIVE YET"
		eligiblePill.BackgroundColor3 = if eligible then C.GreenDark else C.GreyDark
		rebirthButton:SetEnabled(eligible, if eligible then "REBIRTH" else "NOT ELIGIBLE")
		if not rayTween and Kit.effectsOn() then
			rayTween = TweenService:Create(rays, TweenInfo.new(14, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
			;(rayTween :: Tween):Play()
		end
	end

	ctx.player.AttributeChanged:Connect(function(name)
		if (name == "Rebirths" or name == "RebirthEligible") and panel:IsOpen() then
			refresh()
		end
	end)
	local p = panel :: any
	function p.Show()
		refresh()
	end

	-- rare skin choice -------------------------------------------------------------------------------------------
	local reward = Kit.panel(ctx.gui, "Choose your reward", Theme.Icon.RareReward, C.Cyan)
	local rbody = reward.Body
	local rewardHandles: { any } = {}
	local selected: string? = nil
	local intro = Kit.text(rbody, "", {
		Font = Theme.BodyFont,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 40),
		MaxText = 18,
	})
	local row = Kit.make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, -122),
		Position = UDim2.fromOffset(0, 46),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = C.Cyan,
		ScrollingDirection = Enum.ScrollingDirection.X,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
	}, rbody)
	Kit.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 18),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	Kit.make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, row)
	local confirm = Kit.button(rbody, {
		Text = "CONFIRM CHOICE",
		Icon = Theme.Icon.Equipped,
		Color = C.Cyan,
		Dark = C.CyanDark,
		Size = UDim2.new(0.44, 0, 0, 60),
		Position = UDim2.new(0.28, 0, 1, -64),
	})
	local cards: { [string]: { Stroke: UIStroke, Pill: TextLabel, Scale: UIScale } } = {}

	local function choices(): ({ string }, boolean)
		local raw = ctx.attr("RebirthSkinChoices")
		if typeof(raw) == "string" and raw ~= "" then
			return string.split(raw, ","), true
		end
		-- preview: one card per rebirth-required animal that has a model; skins themselves are still in design
		local list = {}
		for _, def in ctx.roster() do
			if def.RebirthRequired and def.Model and #list < 4 then
				table.insert(list, def.Id .. ":Rebirth skin")
			end
		end
		return list, false
	end

	local live = false -- true only when the server offered real choices
	local function select(key: string)
		selected = key
		if live then
			confirm:SetEnabled(true, "CONFIRM CHOICE")
		end
		for k, c in cards do
			local on = k == key
			c.Stroke.Thickness = if on then 6 else 3
			c.Pill.Visible = on
			TweenService:Create(c.Scale, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = if on then 1.05 else 0.96 }):Play()
		end
	end

	local function refreshReward()
		clearHandles(rewardHandles)
		table.clear(cards)
		selected = nil
		for _, c in row:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local list
		list, live = choices()
		intro.Text = if live
			then "Pick ONE rebirth-exclusive skin. You keep it forever, even after future rebirths."
			else "PREVIEW · After each rebirth you choose one exclusive skin (never random). The skin roster is in design."
		for i, key in list do
			local parts = string.split(key, ":")
			local def = Animals[parts[1]]
			if not def then
				continue
			end
			local card = Kit.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = C.Card, Size = UDim2.fromOffset(220, 300), LayoutOrder = i }, row)
			Kit.round(card, 18)
			local stroke = Kit.rarity(card, "RebirthExclusive", 18)
			local scale = Kit.make("UIScale", { Scale = 0.96 }, card)
			if Kit.effectsOn() then
				local r = Kit.make("ImageLabel", {
					BackgroundTransparency = 1,
					Image = Theme.Texture.Rays,
					ImageColor3 = C.Cyan,
					ImageTransparency = 0.6,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.36),
					Size = UDim2.fromOffset(260, 260),
					ZIndex = 0,
				}, card)
				local tw = TweenService:Create(r, TweenInfo.new(10, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
				tw:Play()
				r.Destroying:Connect(function()
					tw:Cancel()
				end)
			end
			local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 190), Position = UDim2.fromOffset(6, 8) }, card)
			local h = Preview.new(stage, def.Id, { Spin = true })
			if h then
				table.insert(rewardHandles, h)
			end
			Kit.pill(card, "REBIRTH EXCLUSIVE", C.CyanDark, UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 196))
			Kit.text(card, def.DisplayName, { Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 222), MaxText = 26 })
			Kit.text(card, parts[2] or "", { Font = Theme.BodyFont, TextColor3 = C.Cyan, Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 254), MaxText = 16 })
			local pill = Kit.pill(card, "SELECTED", C.Green, UDim2.fromOffset(110, 26), UDim2.new(0.5, 0, 0, -10), Vector2.new(0.5, 0))
			pill.Visible = false
			cards[key] = { Stroke = stroke, Pill = pill, Scale = scale }
			card.Activated:Connect(function()
				select(key)
			end)
		end
		confirm:SetEnabled(false, if live then "PICK A SKIN" else "REBIRTH NOT LIVE")
	end

	local rp = reward :: any
	function rp.Show()
		refreshReward()
	end
	confirm.Face.Activated:Connect(function()
		local key = selected
		if not (live and key) then
			return
		end
		local parts = string.split(key, ":")
		local def = Animals[parts[1]]
		Kit.confirm(ctx.gui, "Claim this skin?", string.format("%s · %s\nThis is your rebirth reward. You keep it forever.", if def then def.DisplayName else parts[1], parts[2] or ""), "CLAIM", function()
			Remotes.event("ChooseRebirthSkin"):FireServer(key)
			confirm:SetEnabled(false, "CLAIMING...")
		end)
	end)
	ctx.player:GetAttributeChangedSignal("RebirthSkinChoices"):Connect(function()
		local raw = ctx.attr("RebirthSkinChoices")
		if typeof(raw) == "string" and raw ~= "" then
			ctx.open("RebirthReward") -- the server offered choices: show them right away
		elseif reward:IsOpen() then
			reward:Close()
		end
	end)

	return { Rebirth = panel, Reward = reward }
end
