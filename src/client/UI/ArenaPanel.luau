--!strict
-- Ring entry card (#86): appears when the player stands by a ring's pads and is not fighting. Pick a reward tier
-- (tiers above the rank cap are locked with the reason), press FIGHT, then a search card counts down until a
-- human opponent joins the same ring and tier, or a labelled bot steps in. The server re-checks everything
-- (ring, tier, distance, rank cap, not already fighting); this card only sends ArenaRequest("Join"/"Leave").
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Combat = require(Shared:WaitForChild("Config"):WaitForChild("Combat"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local C = Theme.Color

local SHOW_RANGE = 26 -- studs from the pads' midpoint (server accepts joins up to 60)
local RING_COLOR = { Beginner = C.Green, Standard = C.Blue, Advanced = C.Purple, Open = C.Red } :: { [string]: Color3 }

type RingInfo = { Id: string, Pads: Vector3 }

return function(ctx: any)
	local player: Player = ctx.player
	local arena = Remotes.event("ArenaRequest")

	local holder = Kit.make("Frame", {
		Name = "Arena",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(470, 196),
		Visible = false,
	}, ctx.gui)
	ctx.scaled(holder)
	local card = Kit.make("Frame", { BackgroundColor3 = C.Panel, Size = UDim2.fromScale(1, 1) }, holder)
	Kit.round(card, 18)
	local stroke = Kit.stroke(card, C.Gold, 3.5)
	Kit.sheen(card, 0.2)
	Kit.texture(card, Theme.Texture.Studs, 48, 0.94, Color3.new(1, 1, 1), 18)
	Kit.icon(card, Theme.Icon.Fight, UDim2.fromOffset(64, 64), UDim2.fromOffset(-10, -22))
	local title = Kit.text(card, "", { Size = UDim2.new(1, -80, 0, 30), Position = UDim2.fromOffset(60, 6), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 28 })
	local sub = Kit.text(card, "", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		Size = UDim2.new(1, -80, 0, 18),
		Position = UDim2.fromOffset(60, 36),
		TextXAlignment = Enum.TextXAlignment.Left,
		MaxText = 15,
	})

	-- choose view: three tier buttons + FIGHT -------------------------------------------------------------------
	local choose = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -24, 1, -66), Position = UDim2.fromOffset(12, 60) }, card)
	local tierRow = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58) }, choose)
	Kit.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center }, tierRow)
	local selected = 1
	local tierButtons: { any } = {}
	local fightButton = Kit.button(choose, {
		Text = "FIGHT!",
		Icon = Theme.Icon.Attack,
		Color = C.Orange,
		Dark = C.OrangeDark,
		Size = UDim2.new(1, 0, 0, 56),
		Position = UDim2.new(0, 0, 1, -4),
		Anchor = Vector2.new(0, 1),
	})

	-- search view ---------------------------------------------------------------------------------------------------
	local search = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -24, 1, -66), Position = UDim2.fromOffset(12, 60), Visible = false }, card)
	local searchText = Kit.text(search, "", { Size = UDim2.new(1, 0, 0, 34), MaxText = 28 })
	local searchNote = Kit.text(search, "", {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, 38),
		MaxText = 15,
	})
	local searchBar = Kit.bar(search, C.Gold, UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 62))
	Kit.button(search, {
		Text = "LEAVE",
		Icon = Theme.Icon.Cancel,
		Color = C.Red,
		Dark = C.RedDark,
		Size = UDim2.fromOffset(180, 46),
		Position = UDim2.new(0.5, 0, 1, -4),
		Anchor = Vector2.new(0.5, 1),
		OnClick = function()
			arena:FireServer("Leave")
		end,
	})

	-- rings in the map (same geometry rule as Arena.server loadRings) -------------------------------------------
	local rings: { RingInfo } = {}
	local function scan()
		table.clear(rings)
		local map = workspace:FindFirstChild("Map")
		local folder = map and map:FindFirstChild("Rings")
		if not folder then
			return
		end
		for _, m in folder:GetChildren() do
			local id = m:GetAttribute("RingId")
			local p1, p2 = m:FindFirstChild("Pad1"), m:FindFirstChild("Pad2")
			if typeof(id) == "string" and Combat.Rings[id] and p1 and p1:IsA("BasePart") and p2 and p2:IsA("BasePart") then
				table.insert(rings, { Id = id, Pads = (p1.Position + p2.Position) / 2 })
			end
		end
	end

	local function cap(): number
		local r = player:GetAttribute("Rank")
		return Combat.RankCap[if typeof(r) == "string" then r else "Unranked"] or Combat.RankCap.Unranked
	end

	local current: RingInfo? = nil
	local function select(i: number)
		selected = i
		for j, b in tierButtons do
			local st = b.Frame:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = if j == i then C.Gold else C.Outline
				st.Thickness = if j == i then 4 else 2
			end
		end
	end

	local function build(ring: RingInfo)
		for _, b in tierButtons do
			b.Frame:Destroy()
		end
		table.clear(tierButtons)
		local tiers = Combat.Rings[ring.Id].Tiers
		local limit = cap()
		local best = 1
		for i, amount in tiers do
			local ok = amount <= limit
			local b = Kit.button(tierRow, {
				Text = Kit.abbrev(amount),
				Icon = Theme.Icon.Money,
				Color = if ok then C.Card else C.Grey,
				Dark = if ok then C.CardDark else C.GreyDark,
				Size = UDim2.fromOffset(136, 54),
				OnClick = function()
					select(i)
				end,
			})
			b.Frame.LayoutOrder = i
			if not ok then
				b:SetEnabled(false)
				Kit.tag(b.Frame, "RANK UP", C.GreyDark)
			else
				best = i
			end
			table.insert(tierButtons, b)
		end
		select(math.min(selected, best))
		local color = RING_COLOR[ring.Id] or C.Gold
		stroke.Color = color
		title.Text = string.upper(ring.Id) .. " RING"
		sub.Text = "Winner earns the reward · a bot steps in if no player joins"
	end

	fightButton.Face.Activated:Connect(function()
		if current then
			arena:FireServer("Join", current.Id, selected)
		end
	end)

	local function nearest(): RingInfo?
		local c = player.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if not (root and root:IsA("BasePart")) then
			return nil
		end
		local best, bestD = nil, SHOW_RANGE
		for _, r in rings do
			local d = Vector3.new(r.Pads.X - root.Position.X, 0, r.Pads.Z - root.Position.Z).Magnitude
			if d < bestD then
				best, bestD = r, d
			end
		end
		return best
	end

	local function refresh()
		local state = player:GetAttribute("ArenaState")
		local fighting = typeof(player:GetAttribute("FightId")) == "string"
		local ring = if fighting then nil else nearest()
		local searching = state == "Searching" or state == "RingBusy"
		local result = ctx.gui:FindFirstChild("FightResult")
		local busy = result ~= nil and (result :: GuiObject).Visible -- result screen first, ring card after
		holder.Visible = not fighting and not busy and (ring ~= nil or searching)
		if not holder.Visible then
			current = nil
			return
		end
		if ring and ring ~= current then
			current = ring
			build(ring)
		end
		choose.Visible = not searching
		search.Visible = searching
		if searching then
			local tier = player:GetAttribute("ArenaTier")
			local id = player:GetAttribute("ArenaRing")
			local amount = if typeof(id) == "string" and Combat.Rings[id] and typeof(tier) == "number" then Combat.Rings[id].Tiers[tier] else nil
			local left = ctx.secondsUntil(player:GetAttribute("ArenaSearchEnd")) or 0
			if state == "RingBusy" then
				searchText.Text = "RING BUSY"
				searchNote.Text = "Another fight is on. You fight as soon as it ends."
				searchBar:Set(1)
			else
				searchText.Text = string.format("FINDING A RIVAL  %ds", math.max(0, math.ceil(left)))
				searchNote.Text = if amount then "Reward " .. Kit.abbrev(amount) .. " · players first, then a bot" else "Players first, then a bot"
				searchBar:Set(1 - math.clamp(left / Combat.Fight.SearchSeconds, 0, 1))
			end
		end
	end

	player.AttributeChanged:Connect(function(name)
		if name == "Rank" and current then
			build(current)
		elseif name == "ArenaState" or name == "FightId" then
			refresh()
		end
	end)
	scan()
	task.spawn(function()
		while holder.Parent do
			if #rings == 0 then
				scan()
			end
			refresh()
			task.wait(0.25)
		end
	end)

	return { Root = holder }
end
