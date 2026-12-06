--!strict
-- Rebirth menu: rebirth count, completion of the required roster (one qualifying win per required animal),
-- per-animal status grid, what resets / stays, the exclusive skin reward, and the rebirth button.
-- The button only enables when the server sets RebirthEligible. No reset runs from here: reset rules and the
-- rebirth transaction are pending owner approval (docs/Design/Rebirth.md), so nothing destructive exists yet.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UI = Shared:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Kit = require(UI:WaitForChild("Kit"))
local Preview = require(UI:WaitForChild("AnimalPreview"))
local C = Theme.Color

local RESETS = "Pending owner approval. Proposal: coins, unlocked coin animals and trained stats reset."
local KEEPS = "Always kept: premium purchases, gamepass animals, every skin you own, rebirth-exclusive skins, your rebirth count."

return function(ctx: any)
	local panel = Kit.panel(ctx.gui, "Rebirth", Theme.Icon.Rebirth, C.Purple)
	local body = panel.Body
	local handles: { any } = {}

	local countLabel = Kit.text(body, "", { Size = UDim2.new(0.3, 0, 0, 40), TextXAlignment = Enum.TextXAlignment.Left })
	local progress = Kit.bar(body, C.Purple, UDim2.new(0.68, 0, 0, 34), UDim2.new(0.32, 0, 0, 4))
	local status = Kit.text(body, "", { Font = Theme.BodyFont, TextColor3 = C.InkDim, Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 46), TextXAlignment = Enum.TextXAlignment.Left })
	local grid = Kit.grid(body, UDim2.fromOffset(118, 150), UDim2.new(1, 0, 1, -150), UDim2.fromOffset(0, 74))

	Kit.button(body, {
		Text = "What resets?",
		Icon = Theme.Icon.Info,
		Color = C.Card,
		Dark = C.CardDark,
		Size = UDim2.new(0.3, -8, 0, 54),
		Position = UDim2.new(0, 0, 1, -58),
		OnClick = function()
			Kit.confirm(ctx.gui, "Rebirth: what changes", "RESETS: " .. RESETS .. "\n\nKEEPS: " .. KEEPS)
		end,
	})
	Kit.button(body, {
		Text = "Rare skin reward",
		Icon = Theme.Icon.RareReward,
		Color = C.Card,
		Dark = C.CardDark,
		Size = UDim2.new(0.3, -8, 0, 54),
		Position = UDim2.new(0.3, 0, 1, -58),
		OnClick = function()
			Kit.confirm(ctx.gui, "Exclusive rare skin",
				"Each rebirth lets you CHOOSE one rebirth-exclusive rare skin (never random). You can pick after you rebirth, even if you leave before confirming.\n\nThe rare skin roster is still being designed.")
		end,
	})
	local rebirthButton = Kit.button(body, {
		Text = "REBIRTH",
		Icon = Theme.Icon.Rebirth,
		Color = C.Purple,
		Dark = C.PurpleDark,
		Size = UDim2.new(0.4, 0, 0, 54),
		Position = UDim2.new(0.6, 0, 1, -58),
		OnClick = function()
			Kit.confirm(ctx.gui, "Rebirth not live yet", "You qualify, but the rebirth transaction waits for the owner's reset rules. Nothing was changed.")
		end,
	})

	local function refresh()
		for _, h in handles do
			h:Destroy()
		end
		table.clear(handles)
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
			local cell = Kit.make("Frame", { BackgroundColor3 = if won then C.GreenDark else C.Card, LayoutOrder = i }, grid)
			Kit.round(cell, 14)
			Kit.stroke(cell, if won then C.Green else (Theme.Rarity[def.Rarity] or C.Grey), 3)
			local stage = Kit.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 92), Position = UDim2.fromOffset(4, 4) }, cell)
			local h = Preview.new(stage, def.Id)
			if h then
				table.insert(handles, h)
			else
				Kit.text(stage, "?", { TextColor3 = C.InkDim, Size = UDim2.fromScale(0.5, 0.8), Position = UDim2.fromScale(0.25, 0.1) })
			end
			Kit.text(cell, def.DisplayName, { Size = UDim2.new(1, -8, 0, 24), Position = UDim2.fromOffset(4, 96) })
			Kit.text(cell, if won then "WON" else "NEEDS A WIN", {
				TextColor3 = if won then C.Green else C.InkDim,
				Size = UDim2.new(1, -8, 0, 18),
				Position = UDim2.fromOffset(4, 124),
			})
			if won then
				Kit.icon(cell, Theme.Icon.Victory, UDim2.fromOffset(30, 30), UDim2.new(1, -2, 0, 2), Vector2.new(1, 0))
			end
		end
		local rb = ctx.attr("Rebirths")
		countLabel.Text = string.format("REBIRTH %d", if typeof(rb) == "number" then rb else 0)
		local pct = if required > 0 then done / required else 0
		progress:Set(pct, string.format("%d / %d animals  ·  %d%%", done, required, math.floor(pct * 100)))
		local eligible = ctx.attr("RebirthEligible") == true
		status.Text = if eligible
			then "Ready to rebirth!"
			else "Win one fight with every required animal. Premium animals are never required. Fights are not live yet."
		rebirthButton:SetEnabled(eligible, if eligible then "REBIRTH" else "NOT ELIGIBLE")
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
	return panel
end
