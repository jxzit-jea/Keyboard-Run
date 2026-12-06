--!strict
-- Reusable UI components (client only). Every menu builds from these so buttons, panels, bars, toasts and
-- transitions look and animate the same everywhere. Colours and fonts come from Theme.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local C = Theme.Color

local Kit = {}

local FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local POP = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

function Kit.make(class: string, props: { [string]: any }, parent: Instance?): any
	local o = Instance.new(class)
	for k, v in props do
		(o :: any)[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end
local make = Kit.make

function Kit.round(o: Instance, r: number)
	make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

function Kit.stroke(o: Instance, color: Color3, thickness: number, contextual: boolean?): UIStroke
	return make("UIStroke", {
		Color = color,
		Thickness = thickness,
		ApplyStrokeMode = if contextual then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border,
	}, o)
end

-- Vertical light-to-dark sheen that gives flat frames a dimensional look.
function Kit.sheen(o: Instance, amount: number?)
	local a = amount or 0.25
	make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1 - a, 1 - a, 1 - a)),
	}, o)
end

function Kit.text(parent: Instance, s: string, props: { [string]: any }?): TextLabel
	local l = make("TextLabel", {
		BackgroundTransparency = 1,
		Font = Theme.Font,
		Text = s,
		TextColor3 = C.Ink,
		TextScaled = true,
		Size = UDim2.fromScale(1, 1),
	}, parent)
	local limit = make("UITextSizeConstraint", { MaxTextSize = 40 }, l)
	Kit.stroke(l, C.Outline, 2, true)
	if props then
		for k, v in props do
			if k == "MaxText" then -- not a Roblox property: caps TextScaled text (Theme.TextSize)
				limit.MaxTextSize = v
			else
				(l :: any)[k] = v
			end
		end
	end
	return l
end

function Kit.icon(parent: Instance, image: string, size: UDim2, pos: UDim2?, anchor: Vector2?): ImageLabel
	return make("ImageLabel", {
		BackgroundTransparency = 1,
		Image = image,
		ScaleType = Enum.ScaleType.Fit,
		Size = size,
		Position = pos or UDim2.new(),
		AnchorPoint = anchor or Vector2.zero,
	}, parent)
end

export type ButtonOpts = {
	Text: string?,
	Icon: string?,
	Color: Color3?,
	Dark: Color3?,
	Size: UDim2,
	Position: UDim2?,
	Anchor: Vector2?,
	OnClick: (() -> ())?,
	TextSize: number?,
}
export type Button = {
	Frame: Frame,
	Face: TextButton,
	Label: TextLabel?,
	SetEnabled: (self: Button, on: boolean, text: string?) -> (),
	SetText: (self: Button, text: string) -> (),
}

-- Chunky button: coloured face on a darker lip, squashes on press. Disabled = grey with a reason as text.
function Kit.button(parent: Instance, o: ButtonOpts): Button
	local color, dark = o.Color or C.Gold, o.Dark or C.GoldDark
	local frame = make("Frame", {
		BackgroundColor3 = dark,
		Size = o.Size,
		Position = o.Position or UDim2.new(),
		AnchorPoint = o.Anchor or Vector2.zero,
	}, parent) :: Frame
	Kit.round(frame, 12)
	Kit.stroke(frame, C.Outline, 2)
	local face = make("TextButton", {
		Name = "Face",
		AutoButtonColor = false,
		BackgroundColor3 = color,
		Size = UDim2.new(1, 0, 1, -5),
		Text = "",
	}, frame) :: TextButton
	Kit.round(face, 12)
	Kit.sheen(face, 0.22)
	local scale = make("UIScale", {}, frame) :: UIScale
	local label: TextLabel? = nil
	local hasIcon = o.Icon ~= nil
	if hasIcon then
		Kit.icon(face, o.Icon :: string, UDim2.new(1, -8, 1, -8), UDim2.new(0, 4, 0, 4)).SizeConstraint = Enum.SizeConstraint.RelativeYY
	end
	if o.Text then
		label = Kit.text(face, o.Text, {
			Size = if hasIcon then UDim2.new(1, -8, 0.62, 0) else UDim2.new(1, -12, 0.7, 0),
			Position = if hasIcon then UDim2.new(0, 4, 0.19, 0) else UDim2.new(0, 6, 0.15, 0),
		})
		if hasIcon then
			(label :: TextLabel).TextXAlignment = Enum.TextXAlignment.Right
		end
		if o.TextSize then
			(label :: any).UITextSizeConstraint.MaxTextSize = o.TextSize
		end
	end
	local enabled = true
	face.MouseButton1Down:Connect(function()
		if enabled then
			TweenService:Create(scale, FAST, { Scale = 0.94 }):Play()
		end
	end)
	local function release()
		TweenService:Create(scale, POP, { Scale = 1 }):Play()
	end
	face.MouseButton1Up:Connect(release)
	face.MouseLeave:Connect(release)
	face.MouseEnter:Connect(function()
		if enabled then
			TweenService:Create(scale, FAST, { Scale = 1.04 }):Play()
		end
	end)
	face.Activated:Connect(function()
		if enabled and o.OnClick then
			o.OnClick()
		end
	end)
	local b = { Frame = frame, Face = face, Label = label } :: any
	function b.SetEnabled(_, on: boolean, text: string?)
		enabled = on
		face.BackgroundColor3 = if on then color else C.Grey
		frame.BackgroundColor3 = if on then dark else C.GreyDark
		if text and label then
			label.Text = text
		end
	end
	function b.SetText(_, text: string)
		if label then
			label.Text = text
		end
	end
	return b
end

export type Bar = { Frame: Frame, Set: (self: Bar, frac: number, text: string?) -> (), SetColor: (self: Bar, c: Color3) -> () }

-- Progress / stat bar with an animated fill and centred value text.
function Kit.bar(parent: Instance, color: Color3, size: UDim2, pos: UDim2?): Bar
	local frame = make("Frame", { BackgroundColor3 = C.PanelDark, Size = size, Position = pos or UDim2.new() }, parent) :: Frame
	Kit.round(frame, 8)
	Kit.stroke(frame, C.Outline, 2)
	local fill = make("Frame", { BackgroundColor3 = color, Size = UDim2.fromScale(0, 1) }, frame) :: Frame
	Kit.round(fill, 8)
	Kit.sheen(fill, 0.3)
	local label = Kit.text(frame, "", { Size = UDim2.new(1, -8, 0.8, 0), Position = UDim2.new(0, 4, 0.1, 0), ZIndex = 3 })
	local b = { Frame = frame } :: any
	function b.Set(_, frac: number, text: string?)
		TweenService:Create(fill, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {
			Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1),
		}):Play()
		label.Text = text or ""
	end
	function b.SetColor(_, c: Color3)
		fill.BackgroundColor3 = c
	end
	return b
end

-- Small HUD pill: icon + value text. Returns the value label.
function Kit.chip(parent: Instance, image: string, color: Color3, size: UDim2): (Frame, TextLabel)
	local f = make("Frame", { BackgroundColor3 = C.PanelDark, BackgroundTransparency = 0.1, Size = size }, parent) :: Frame
	Kit.round(f, 14)
	Kit.stroke(f, color, 2.5)
	local ic = Kit.icon(f, image, UDim2.new(1, 4, 1, 4), UDim2.new(0, -6, 0, -2))
	ic.SizeConstraint = Enum.SizeConstraint.RelativeYY
	local l = Kit.text(f, "", {
		Size = UDim2.new(1, -46, 0.72, 0),
		Position = UDim2.new(0, 40, 0.14, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	return f, l
end

-- Corner tag such as "SOON", "DEV", "NEW".
function Kit.tag(parent: Instance, s: string, color: Color3): TextLabel
	local t = Kit.text(parent, s, {
		BackgroundTransparency = 0,
		BackgroundColor3 = color,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 6, 0, -8),
		Size = UDim2.new(0.6, 0, 0, 20),
		ZIndex = 5,
	})
	Kit.round(t, 8)
	return t
end

-- Toasts: one stack per ScreenGui, newest at the bottom, fade out after `seconds`.
local stacks: { [Instance]: Frame } = {}
function Kit.toast(gui: Instance, s: string, color: Color3?, seconds: number?)
	local stack = stacks[gui]
	if not stack or not stack.Parent then
		stack = make("Frame", {
			Name = "Toasts",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 70),
			Size = UDim2.new(0.6, 0, 0.4, 0),
			ZIndex = 50,
		}, gui) :: Frame
		make("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center }, stack)
		stacks[gui] = stack
	end
	local t = Kit.text(stack, s, {
		BackgroundTransparency = 0.05,
		BackgroundColor3 = C.PanelDark,
		Size = UDim2.new(1, 0, 0, 40),
		ZIndex = 50,
	})
	Kit.round(t, 12)
	Kit.stroke(t, color or C.Gold, 2.5)
	local scale = make("UIScale", { Scale = 0.6 }, t)
	TweenService:Create(scale, POP, { Scale = 1 }):Play()
	task.delay(seconds or 3, function()
		TweenService:Create(t, TweenInfo.new(0.3), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
		task.wait(0.3)
		t:Destroy()
	end)
end

export type Panel = {
	Root: Frame,
	Body: Frame,
	Title: TextLabel,
	Open: (self: Panel) -> (),
	Close: (self: Panel) -> (),
	IsOpen: (self: Panel) -> boolean,
	OnClose: ((() -> ())?),
}

-- Centred modal window with a header (icon + title), close button and a body frame. Pops in and out over a
-- dimmed backdrop (tap the backdrop to close). Panel and header carry the faint stud texture of the game.
function Kit.panel(gui: Instance, title: string, image: string, accent: Color3): Panel
	local shade = make("TextButton", {
		Name = title .. "Shade",
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		BackgroundColor3 = C.Shade,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 9,
	}, gui)
	local root = make("Frame", {
		Name = title,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.86, 0.8),
		BackgroundColor3 = C.Panel,
		Visible = false,
		ZIndex = 10,
	}, gui) :: Frame
	make("UISizeConstraint", { MaxSize = Vector2.new(1000, 620) }, root)
	Kit.round(root, 22)
	Kit.stroke(root, accent, 4)
	Kit.sheen(root, 0.18)
	Kit.texture(root, Theme.Texture.Studs, 64, 0.94, Color3.new(1, 1, 1), 22)
	local scale = make("UIScale", { Scale = 1 }, root) :: UIScale
	local header = make("Frame", { BackgroundColor3 = accent, Size = UDim2.new(1, 0, 0, 58) }, root) :: Frame
	Kit.round(header, 22)
	Kit.sheen(header, 0.35)
	make("Frame", { BackgroundColor3 = accent, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20) }, header)
	Kit.texture(header, Theme.Texture.Stripes, 58, 0.9, Color3.new(1, 1, 1), 22)
	make("Frame", { BackgroundColor3 = C.Outline, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, 0) }, header)
	Kit.icon(header, image, UDim2.fromOffset(70, 70), UDim2.new(0, 10, 0.5, -4), Vector2.new(0, 0.5)).ZIndex = 2
	local titleLabel = Kit.text(header, string.upper(title), {
		Size = UDim2.new(1, -170, 0, 40),
		Position = UDim2.new(0, 88, 0, 9),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
	})
	local body = make("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 70),
		Size = UDim2.new(1, -32, 1, -84),
	}, root) :: Frame
	local p = { Root = root, Body = body, Title = titleLabel } :: any
	local closeBtn = Kit.button(header, {
		Icon = Theme.Icon.Close,
		Color = C.Red,
		Dark = C.RedDark,
		Size = UDim2.fromOffset(48, 48),
		Position = UDim2.new(1, -10, 0.5, 0),
		Anchor = Vector2.new(1, 0.5),
		OnClick = function()
			p:Close()
		end,
	})
	closeBtn.Frame.ZIndex = 3
	shade.Activated:Connect(function()
		p:Close()
	end)
	local openCount = 0 -- a close tween finishing after a quick re-open must not hide the panel
	function p.Open(_)
		openCount += 1
		root.Visible = true
		shade.Visible = true
		TweenService:Create(shade, FAST, { BackgroundTransparency = 0.45 }):Play()
		scale.Scale = 0.85
		TweenService:Create(scale, POP, { Scale = 1 }):Play()
		if UserInputService.GamepadEnabled then
			GuiService.SelectedObject = closeBtn.Face
		end
	end
	function p.Close(_)
		if not root.Visible then
			return
		end
		local t = TweenService:Create(scale, FAST, { Scale = 0.85 })
		t:Play()
		TweenService:Create(shade, FAST, { BackgroundTransparency = 1 }):Play()
		local n = openCount
		t.Completed:Once(function()
			if n == openCount then
				root.Visible = false
				shade.Visible = false
			end
		end)
		if p.OnClose then
			p.OnClose()
		end
	end
	function p.IsOpen(_)
		return root.Visible
	end
	return p
end

-- Row of tab buttons; calls onSelect(name) and highlights the active tab. Returns select(name).
function Kit.tabs(parent: Instance, names: { string }, onSelect: (string) -> (), size: UDim2?, pos: UDim2?): (string) -> ()
	local row = make("Frame", { BackgroundTransparency = 1, Size = size or UDim2.new(1, 0, 0, 40), Position = pos or UDim2.new() }, parent)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, row)
	local buttons: { [string]: Button } = {}
	local function select(name: string)
		for n, b in buttons do
			b.Face.BackgroundColor3 = if n == name then C.Gold else C.Card
		end
		onSelect(name)
	end
	for _, n in names do
		buttons[n] = Kit.button(row, {
			Text = n,
			Color = C.Card,
			Dark = C.CardDark,
			Size = UDim2.new(1 / #names, -8, 1, 0),
			OnClick = function()
				select(n)
			end,
		})
	end
	return select
end

-- Scrolling grid that grows with its content.
function Kit.grid(parent: Instance, cell: UDim2, size: UDim2, pos: UDim2?): ScrollingFrame
	local sf = make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = size,
		Position = pos or UDim2.new(),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = C.Gold,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
	}, parent) :: ScrollingFrame
	make("UIGridLayout", { CellSize = cell, CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
	make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 10) }, sf)
	return sf
end

-- Confirmation dialog. okText = nil shows an information dialog with only a close button.
function Kit.confirm(gui: Instance, title: string, body: string, okText: string?, onOk: (() -> ())?)
	local shade = make("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 60,
	}, gui)
	local box = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.6),
		BackgroundColor3 = C.Panel,
		ZIndex = 61,
	}, shade)
	make("UISizeConstraint", { MaxSize = Vector2.new(520, 360) }, box)
	Kit.round(box, 18)
	Kit.stroke(box, C.Gold, 3)
	Kit.text(box, title, { Size = UDim2.new(1, -24, 0, 40), Position = UDim2.fromOffset(12, 10), ZIndex = 62 })
	Kit.text(box, body, {
		Font = Theme.BodyFont,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, -32, 1, -130),
		Position = UDim2.fromOffset(16, 58),
		ZIndex = 62,
	})
	local function close()
		shade:Destroy()
	end
	local cancel = Kit.button(box, {
		Text = if okText then "Cancel" else "OK",
		Color = C.Card,
		Dark = C.CardDark,
		Size = UDim2.new(0.42, 0, 0, 50),
		Position = UDim2.new(if okText then 0.05 else 0.29, 0, 1, -64),
		OnClick = close,
	})
	cancel.Frame.ZIndex = 62
	if okText then
		local ok = Kit.button(box, {
			Text = okText,
			Color = C.Green,
			Dark = C.GreenDark,
			Size = UDim2.new(0.42, 0, 0, 50),
			Position = UDim2.new(0.53, 0, 1, -64),
			OnClick = function()
				close()
				if onOk then
					onOk()
				end
			end,
		})
		ok.Frame.ZIndex = 62
	end
	shade.Activated:Connect(close)
end

-- v2 components (#84) ------------------------------------------------------------------------------------------

-- Settings > Reduced effects writes this local attribute. Shines, glows, rays and burst art check it.
function Kit.effectsOn(): boolean
	local p = Players.LocalPlayer
	return not (p and p:GetAttribute("ReducedEffects") == true)
end

-- Full-size tiled texture layer (stud surface, stripes) below every sibling (ZIndex 0).
function Kit.texture(parent: Instance, image: string, tile: number, transparency: number, color: Color3?, radius: number?): ImageLabel
	local t = make("ImageLabel", {
		Name = "Texture",
		BackgroundTransparency = 1,
		Image = image,
		ImageColor3 = color or Color3.new(1, 1, 1),
		ImageTransparency = transparency,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(tile, tile),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, parent) :: ImageLabel
	if radius then
		Kit.round(t, radius)
	end
	return t
end

-- 1234 -> "1,234"; 12345 -> "12.3K"; 4.5e6 -> "4.50M".
function Kit.abbrev(n: number): string
	local a = math.abs(n)
	local sign = if n < 0 then "-" else ""
	if a >= 1e9 then
		return sign .. string.format("%.2fB", a / 1e9)
	elseif a >= 1e6 then
		return sign .. string.format("%.2fM", a / 1e6)
	elseif a >= 1e4 then
		return sign .. string.format("%.1fK", a / 1e3)
	end
	local s = tostring(math.floor(a)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return sign .. (s:gsub("^,", ""))
end

-- Tweens a number label from its current value to `to` (currency count-up). First call sets it directly.
local counters: { [TextLabel]: NumberValue } = {}
function Kit.countUp(label: TextLabel, to: number, format: ((number) -> string)?)
	local f = format or Kit.abbrev
	local nv = counters[label]
	if not nv then
		local v = Instance.new("NumberValue")
		v.Value = to
		counters[label] = v
		v.Changed:Connect(function(x)
			label.Text = f(x)
		end)
		label.Destroying:Connect(function()
			counters[label] = nil
			v:Destroy()
		end)
		label.Text = f(to)
		return
	end
	TweenService:Create(nv, TweenInfo.new(Theme.Motion.Count, Enum.EasingStyle.Quad), { Value = to }):Play()
end

-- Rarity pips: one diamond stud per tier (Common 1 ... Mythical 6), so rarity reads without colour.
function Kit.pips(parent: Instance, rarity: string, size: number?): Frame
	local style: any = (Theme.RarityStyle :: any)[rarity]
	local color = (Theme.Rarity :: any)[rarity] or C.Grey
	local s = size or 10
	local row = make("Frame", {
		Name = "Pips",
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, s + 4),
	}, parent) :: Frame
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, math.floor(s * 0.35)),
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	for i = 1, (if style then style.Pips else 0) do
		local holder = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(s, s), LayoutOrder = i }, row)
		local d = make("Frame", {
			BackgroundColor3 = color,
			Size = UDim2.fromOffset(s * 0.7, s * 0.7),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Rotation = 45,
		}, holder)
		Kit.stroke(d, C.Outline, 1.5)
	end
	return row
end

-- Diagonal light band sweeping across `o` every few seconds (Epic and above). Off with reduced effects.
function Kit.shine(o: GuiObject, radius: number?)
	if not Kit.effectsOn() then
		return
	end
	local band = make("Frame", {
		Name = "Shine",
		BackgroundColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 30,
	}, o)
	if radius then
		Kit.round(band, radius)
	end
	local g = make("UIGradient", {
		Rotation = 25,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, band)
	local tw = TweenService:Create(g, TweenInfo.new(Theme.Motion.Shine, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1.4), {
		Offset = Vector2.new(1, 0),
	})
	tw:Play()
	band.Destroying:Connect(function()
		tw:Cancel()
	end)
end

-- Applies a rarity treatment to a card: border, gradient, glow (Legendary+) and shine (Epic+). Returns the stroke.
function Kit.rarity(card: GuiObject, rarity: string, radius: number): UIStroke
	local color = Theme.Rarity[rarity] or C.Grey
	local style: any = (Theme.RarityStyle :: any)[rarity] or {}
	local stroke = Kit.stroke(card, color, Theme.Stroke.Card)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(color:Lerp(C.Card, 0.5), C.CardDark) }, card)
	if style.Glow and Kit.effectsOn() then
		make("ImageLabel", {
			Name = "Glow",
			BackgroundTransparency = 1,
			Image = Theme.Texture.Glow,
			ImageColor3 = color,
			ImageTransparency = 0.3,
			Size = UDim2.fromScale(1.05, 0.7),
			Position = UDim2.fromScale(0.5, 0.33),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 0,
		}, card)
	end
	if style.Shine then
		Kit.shine(card, radius)
	end
	return stroke
end

-- Rounded status pill ("EQUIPPED", "COMPLETE", "NEW", "IN DESIGN").
function Kit.pill(parent: Instance, s: string, color: Color3, size: UDim2, pos: UDim2?, anchor: Vector2?): TextLabel
	local t = Kit.text(parent, s, {
		BackgroundTransparency = 0,
		BackgroundColor3 = color,
		Size = size,
		Position = pos or UDim2.new(),
		AnchorPoint = anchor or Vector2.zero,
		ZIndex = 6,
		MaxText = Theme.TextSize.Caption,
	})
	Kit.round(t, 8)
	Kit.stroke(t, C.Outline, 2)
	local pad = make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, t)
	pad.Name = "Pad"
	return t
end

-- Empty / unavailable state: icon, title and honest explanation instead of a blank area.
function Kit.empty(parent: Instance, icon: string, title: string, body: string, size: UDim2, pos: UDim2?): Frame
	local f = make("Frame", { Name = "Empty", BackgroundColor3 = C.CardDark, Size = size, Position = pos or UDim2.new() }, parent) :: Frame
	Kit.round(f, 16)
	Kit.stroke(f, C.GreyDark, 2)
	Kit.texture(f, Theme.Texture.Studs, 48, 0.94, nil, 16)
	Kit.icon(f, icon, UDim2.fromOffset(72, 72), UDim2.new(0.5, 0, 0, 14), Vector2.new(0.5, 0))
	Kit.text(f, title, { Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 92), MaxText = Theme.TextSize.Label })
	Kit.text(f, body, {
		Font = Theme.BodyFont,
		TextColor3 = C.InkDim,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, -32, 1, -136),
		Position = UDim2.fromOffset(16, 128),
		MaxText = Theme.TextSize.Body,
	})
	return f
end

-- "+3 Speed" style text that floats up and fades. `pos` is in `parent` space.
function Kit.floater(parent: Instance, s: string, color: Color3, pos: UDim2)
	local l = Kit.text(parent, s, {
		TextColor3 = color,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(240, 34),
		Position = pos,
		ZIndex = 60,
		MaxText = 30,
	})
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(l, info, { Position = pos + UDim2.fromOffset(0, -64), TextTransparency = 1 }):Play()
	local st = l:FindFirstChildOfClass("UIStroke")
	if st then
		TweenService:Create(st, info, { Transparency = 1 }):Play()
	end
	task.delay(1.15, function()
		l:Destroy()
	end)
end

export type BannerOpts = { Color: Color3?, Sub: string?, Icon: string?, Duration: number?, Burst: boolean?, Y: number? }

-- Big centre announcement (CLASH!, VICTORY, RAMPAGE). Pops in, holds, fades. Rays/burst only with effects on.
function Kit.banner(gui: Instance, title: string, o: BannerOpts?)
	local opts: BannerOpts = o or {}
	local color = opts.Color or C.Gold
	local fx = Kit.effectsOn()
	local cam = workspace.CurrentCamera
	local v = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	local fit = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.55, 1.1)
	local root = make("CanvasGroup", {
		Name = "Banner",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, opts.Y or 0.36),
		Size = UDim2.fromOffset(700, 340),
		ZIndex = 70,
	}, gui)
	local scale = make("UIScale", { Scale = 0.3 * fit }, root) :: UIScale
	local spinner: Tween? = nil
	if fx then
		local rays = make("ImageLabel", {
			BackgroundTransparency = 1,
			Image = Theme.Texture.Rays,
			ImageColor3 = color,
			ImageTransparency = 0.35,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(340, 340),
		}, root)
		spinner = TweenService:Create(rays, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
		;(spinner :: Tween):Play()
	end
	if opts.Burst then
		local function burst(c: Color3, s: number, rot: number)
			make("ImageLabel", {
				BackgroundTransparency = 1,
				Image = Theme.Texture.Burst,
				ImageColor3 = c,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(s, s),
				Rotation = rot,
			}, root)
		end
		burst(C.Outline, 300, 8)
		burst(color, 280, 8)
		burst(C.Outline, 214, -6)
		burst(color:Lerp(Color3.fromRGB(235, 60, 40), 0.65), 200, -6) -- warm core keeps white text readable
	end
	if opts.Icon then
		Kit.icon(root, opts.Icon, UDim2.fromOffset(96, 96), UDim2.new(0.5, 0, 0.5, -112), Vector2.new(0.5, 0.5))
	end
	local label = Kit.text(root, title, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(680, 110),
		MaxText = 96,
		Rotation = -4,
	})
	local st = label:FindFirstChildOfClass("UIStroke")
	if st then
		st.Thickness = 5
	end
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), color:Lerp(Color3.new(1, 1, 1), 0.25)) }, label)
	if opts.Sub then
		Kit.text(root, opts.Sub, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.5, 58),
			Size = UDim2.fromOffset(600, 40),
			MaxText = 32,
		})
	end
	TweenService:Create(scale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = fit }):Play()
	TweenService:Create(label, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
	task.delay(opts.Duration or Theme.Motion.Banner, function()
		local out = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(scale, out, { Scale = fit * 1.12 }):Play()
		TweenService:Create(root, out, { GroupTransparency = 1 }):Play()
		task.wait(0.27)
		if spinner then
			spinner:Cancel()
		end
		root:Destroy()
	end)
end

export type Cooldown = { Run: (self: Cooldown, seconds: number) -> (), Ready: (self: Cooldown) -> boolean }

-- Dark cover that drains from full to empty over `seconds`, with the remaining time in the middle.
function Kit.cooldown(parent: GuiObject, radius: number?): Cooldown
	local cover = make("Frame", {
		Name = "Cooldown",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.4,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		ZIndex = 10,
	}, parent)
	if radius then
		Kit.round(cover, radius)
	end
	local label = Kit.text(parent, "", { ZIndex = 11, Size = UDim2.fromScale(0.7, 0.45), Position = UDim2.fromScale(0.15, 0.27), Visible = false })
	local readyAt = 0
	local c = {} :: any
	function c.Run(_, seconds: number)
		readyAt = os.clock() + seconds
		cover.Size = UDim2.fromScale(1, 1)
		TweenService:Create(cover, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 0) }):Play()
		label.Visible = true
		task.spawn(function()
			while os.clock() < readyAt and label.Parent do
				label.Text = string.format("%.1f", readyAt - os.clock())
				task.wait(0.1)
			end
			label.Visible = false
		end)
	end
	function c.Ready(_)
		return os.clock() >= readyAt
	end
	return c
end

return Kit
