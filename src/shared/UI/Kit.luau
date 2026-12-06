--!strict
-- Reusable UI components (client only). Every menu builds from these so buttons, panels, bars, toasts and
-- transitions look and animate the same everywhere. Colours and fonts come from Theme.
local GuiService = game:GetService("GuiService")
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
	make("UITextSizeConstraint", { MaxTextSize = 40 }, l)
	Kit.stroke(l, C.Outline, 2, true)
	if props then
		for k, v in props do
			(l :: any)[k] = v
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

export type Bar = { Frame: Frame, Set: (self: Bar, frac: number, text: string?) -> () }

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

-- Centred modal window with a header (icon + title), close button and a body frame. Pops in and out.
function Kit.panel(gui: Instance, title: string, image: string, accent: Color3): Panel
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
	local scale = make("UIScale", { Scale = 1 }, root) :: UIScale
	local header = make("Frame", { BackgroundColor3 = accent, Size = UDim2.new(1, 0, 0, 58) }, root) :: Frame
	Kit.round(header, 22)
	Kit.sheen(header, 0.35)
	make("Frame", { BackgroundColor3 = accent, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -20) }, header)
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
	function p.Open(_)
		root.Visible = true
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
		t.Completed:Once(function()
			root.Visible = false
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

return Kit
