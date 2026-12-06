--!strict
-- Skins menu (per-animal skin collection, accessory slots, auras) and Premium shop (Robux products).
-- Only the Classic skin exists today; other skin, accessory and aura content shows as "in design".
-- Premium products read the registry: a gamepass with no id shows "not on sale" (ids are never invented);
-- with an id, the price comes from MarketplaceService and the buy button prompts the real purchase.
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local Animals = require(Shared:WaitForChild("Config"):WaitForChild("Animals"))
local C = Theme.Color

local function clear(frame: Instance, handles: { any })
	for _, h in handles do
		h:Destroy()
	end
	table.clear(handles)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

-- `look` is a rarity name (full rarity treatment: border, pips colour, glow, shine) or a plain accent colour.
local function itemCard(parent: Instance, title: string, sub: string, look: string | Color3, order: number): Frame
	local f = Kit.make("Frame", { BackgroundColor3 = C.Card, LayoutOrder = order }, parent)
	Kit.round(f, 16)
	if typeof(look) == "string" then
		Kit.rarity(f, look, 16)
	else
		Kit.stroke(f, look, 3)
		Kit.make("UIGradient", { Rotation = 90, Color = ColorSequence.new(look:Lerp(C.Card, 0.6), C.CardDark) }, f)
	end
	Kit.text(f, title, { Size = UDim2.new(1, -12, 0, 28), Position = UDim2.new(0, 6, 1, -78) })
	Kit.text(f, sub, {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		TextWrapped = true,
		Size = UDim2.new(1, -12, 0, 40),
		Position = UDim2.new(0, 6, 1, -46),
	})
	return f
end

return function(ctx: any)
	-- Skins ------------------------------------------------------------------------------------------------
	local skins = Kit.panel(ctx.gui, "Skins", Theme.Icon.Skins, C.Blue)
	local selected = "Hamster"
	local tab = "Skins"
	local skinHandles: { any } = {}
	local animalList = Kit.make("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0.24, 0, 1, 0),
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, skins.Body)
	Kit.make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, animalList)
	local right = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.74, 0, 1, 0), Position = UDim2.fromScale(0.26, 0) }, skins.Body)
	local content = Kit.grid(right, UDim2.fromOffset(170, 220), UDim2.new(1, 0, 1, -52), UDim2.fromOffset(0, 52))
	local refreshSkins: () -> ()
	local selectTab = Kit.tabs(right, { "Skins", "Accessories", "Auras" }, function(name)
		tab = name
		if refreshSkins then
			refreshSkins()
		end
	end, UDim2.new(1, 0, 0, 42))

	refreshSkins = function()
		clear(content, skinHandles)
		local def = Animals[selected]
		if tab == "Skins" then
			for i, skin in def.Skins do
				local equipped = ctx.player:GetAttribute("Animal") == def.Id
				local card = itemCard(content, skin, if equipped then "Owned · Equipped" else "Owned · free base look", "Common", i)
				local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 130), Position = UDim2.fromOffset(6, 6) }, card)
				local h = Preview.new(stage, def.Id, { Spin = true })
				if h then
					table.insert(skinHandles, h)
				else
					Kit.text(stage, "?", { TextColor3 = C.InkDim, Size = UDim2.fromScale(0.5, 0.8), Position = UDim2.fromScale(0.25, 0.1) })
				end
			end
			local earn = itemCard(content, "Coin skins", "In design. Bought with coins, looks only.", "Rare", 50)
			Kit.icon(earn, Theme.Icon.Money, UDim2.fromOffset(80, 80), UDim2.new(0.5, 0, 0, 24), Vector2.new(0.5, 0))
			local rare = itemCard(content, "Rebirth skins", "Exclusive. Chosen after each rebirth.", "RebirthExclusive", 51)
			Kit.icon(rare, Theme.RarityBadge.RebirthExclusive, UDim2.fromOffset(80, 80), UDim2.new(0.5, 0, 0, 24), Vector2.new(0.5, 0))
		elseif tab == "Accessories" then
			for i, slot in def.Slots do
				local card = itemCard(content, slot, "Fits the " .. def.DisplayName .. ". No items yet.", C.Blue, i)
				Kit.icon(card, Theme.Icon.Accessories, UDim2.fromOffset(80, 80), UDim2.new(0.5, 0, 0, 24), Vector2.new(0.5, 0))
			end
		else
			local card = itemCard(content, "No aura", "Auras are in design. Turn effects down in Settings.", C.Purple, 1)
			Kit.icon(card, Theme.Icon.Auras, UDim2.fromOffset(80, 80), UDim2.new(0.5, 0, 0, 24), Vector2.new(0.5, 0))
		end
	end

	local animalButtons: { [string]: any } = {}
	for i, def in ctx.roster() do
		local b = Kit.button(animalList, {
			Text = def.DisplayName,
			Color = C.Card,
			Dark = C.CardDark,
			Size = UDim2.new(1, -10, 0, 40),
			OnClick = function()
				selected = def.Id
				for id, other in animalButtons do
					other.Face.BackgroundColor3 = if id == selected then C.Blue else C.Card
				end
				refreshSkins()
			end,
		})
		b.Frame.LayoutOrder = i
		animalButtons[def.Id] = b
	end
	local sp = skins :: any
	function sp.Show()
		local id = ctx.player:GetAttribute("Animal")
		if typeof(id) == "string" and animalButtons[id] then
			selected = id
		end
		for id, other in animalButtons do
			other.Face.BackgroundColor3 = if id == selected then C.Blue else C.Card
		end
		selectTab(tab)
	end

	-- Premium shop -----------------------------------------------------------------------------------------
	local shop = Kit.panel(ctx.gui, "Shop", Theme.Icon.Shop, C.Green)
	local shopTab = "Animals"
	local shopHandles: { any } = {}
	local shopGrid = Kit.grid(shop.Body, UDim2.fromOffset(210, 290), UDim2.new(1, 0, 1, -86), UDim2.fromOffset(0, 52))
	-- currency legend: coins (earned, gold) and Robux (optional, green) never look alike
	local legend = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 1, -28) }, shop.Body)
	Kit.icon(legend, Theme.Icon.Money, UDim2.fromOffset(26, 26))
	Kit.text(legend, "Coins: earned by playing", { Font = Theme.BodyFont, TextColor3 = C.Gold, Size = UDim2.new(0.3, 0, 1, 0), Position = UDim2.fromOffset(30, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 15 })
	Kit.pill(legend, "R$", C.Robux, UDim2.fromOffset(34, 22), UDim2.new(0.33, 0, 0, 2))
	Kit.text(legend, "Robux: optional, looks only, never decides fights", { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0.33, 40, 0, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 15 })
	local refreshShop: () -> ()
	local selectShopTab = Kit.tabs(shop.Body, { "Animals", "Skins", "Cosmetics", "Passes", "Bundles" }, function(name)
		shopTab = name
		if refreshShop then
			refreshShop()
		end
	end, UDim2.new(1, 0, 0, 42))

	refreshShop = function()
		clear(shopGrid, shopHandles)
		if shopTab ~= "Animals" then
			local EMPTY = {
				Skins = { Theme.Icon.Skins, "Coin skins: in design", "Skins you buy with coins. Looks only. They appear here once the skin roster and prices are approved." },
				Cosmetics = { Theme.Icon.Accessories, "Accessories & auras: in design", "Fixed-content Robux cosmetics. No products or prices exist yet, so nothing is for sale." },
				Passes = { Theme.Icon.Shop, "Gamepasses: none on sale", "Gamepass products (such as the Dragon) show here with their real Roblox price once the owner creates them." },
				Bundles = { Theme.Icon.Crates, "Bundles: in design", "Only fixed-content bundles are planned. Paid random rewards are not enabled." },
			}
			local e = EMPTY[shopTab]
			Kit.empty(shopGrid, e[1], e[2], e[3], UDim2.fromOffset(210, 290))
			return
		end
		local order = 0
		for _, def in ctx.roster() do
			local u = def.Unlock
			if u.Type ~= "Gamepass" and u.Type ~= "Undecided" then
				continue
			end
			order += 1
			local card = itemCard(shopGrid, def.DisplayName, ctx.unlockText(def), def.Rarity, order)
			local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 140), Position = UDim2.fromOffset(6, 6) }, card)
			local h = Preview.new(stage, def.Id, { Spin = true })
			if h then
				table.insert(shopHandles, h)
			else
				Kit.text(stage, "?\nMODEL IN PRODUCTION", { TextColor3 = C.InkDim, Size = UDim2.fromScale(0.8, 0.7), Position = UDim2.fromScale(0.1, 0.15) })
			end
			local buy = Kit.button(card, {
				Text = "NOT ON SALE",
				Color = C.Robux,
				Dark = C.GreenDark,
				Size = UDim2.new(1, -16, 0, 40),
				Position = UDim2.new(0, 8, 0, 150),
			})
			buy:SetEnabled(false, if ctx.owns(def.Id) then "OWNED" else "NOT ON SALE")
			local passId = u.GamepassId
			if u.Type == "Gamepass" and passId and not ctx.owns(def.Id) then
				task.spawn(function()
					local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, passId, Enum.InfoType.GamePass)
					if ok and info and info.IsForSale and info.PriceInRobux and buy.Frame.Parent then
						buy:SetEnabled(true, "R$ " .. tostring(info.PriceInRobux))
						buy.Face.Activated:Connect(function()
							MarketplaceService:PromptGamePassPurchase(ctx.player, passId)
						end)
					end
				end)
			end
		end
	end
	local shp = shop :: any
	function shp.Show()
		selectShopTab(shopTab)
	end

	return { Skins = skins, Shop = shop }
end
