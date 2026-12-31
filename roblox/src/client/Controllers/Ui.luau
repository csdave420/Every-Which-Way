--!strict
-- Building blocks for everything on screen: one set of colours, one typeface, one way for panels to open.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Pictures = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Data.Pictures)
local Fx = require(script.Parent.Fx)

local Ui = {}
local rgb = Color3.fromRGB
Ui.INK = rgb(42, 30, 61)
Ui.DARK = rgb(58, 51, 80)
Ui.CREAM = rgb(255, 250, 240)
Ui.PAPER = rgb(255, 250, 240)
Ui.CORAL = rgb(242, 116, 90)
Ui.TEAL = rgb(42, 137, 127)
Ui.GOLD = rgb(247, 189, 63)
Ui.RED = rgb(217, 51, 42)
Ui.BLUE = rgb(31, 79, 163)
Ui.GREEN = rgb(47, 158, 106)
Ui.SOFT = rgb(236, 226, 206)
Ui.GREY = rgb(104, 92, 124)
Ui.WHITE = rgb(255, 255, 255)
Ui.PALE = rgb(217, 210, 224) -- the smaller round buttons, and anything you can't press yet

local FACE = "rbxasset://fonts/families/BuilderSans.json"
Ui.BOLD = Font.new(FACE, Enum.FontWeight.ExtraBold)
Ui.MEDIUM = Font.new(FACE, Enum.FontWeight.Medium)
Ui.FAST = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Ui.SPRING = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

export type Props = { [string]: any }
-- make("Frame", { Size = ..., Parent = ... }, { children })
function Ui.make(class: string, props: Props, children: { Instance }?): any
	local o = Instance.new(class) :: any
	for k, v in props do
		if k ~= "Parent" then
			o[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = o
	end
	if props.Parent then
		o.Parent = props.Parent
	end
	return o
end

function Ui.round(n: number): Instance
	return Ui.make("UICorner", { CornerRadius = UDim.new(0, n) })
end
function Ui.line(colour: Color3, thick: number, alpha: number?): Instance
	return Ui.make("UIStroke", { Color = colour, Thickness = thick, Transparency = alpha or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
function Ui.pad(x: number, y: number?): Instance
	local a, b = UDim.new(0, x), UDim.new(0, y or x)
	return Ui.make("UIPadding", { PaddingLeft = a, PaddingRight = a, PaddingTop = b, PaddingBottom = b })
end
function Ui.list(gap: number, across: boolean?, align: Enum.HorizontalAlignment?): Instance
	return Ui.make("UIListLayout", {
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = if across then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
		VerticalAlignment = if across then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	})
end

function Ui.text(words: string, size: number, props: Props?, bold: boolean?): TextLabel
	local label = Ui.make("TextLabel", {
		BackgroundTransparency = 1,
		Text = words,
		TextSize = size,
		TextColor3 = Ui.INK,
		FontFace = if bold == false then Ui.MEDIUM else Ui.BOLD,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	for k, v in props or {} do
		(label :: any)[k] = v
	end
	return label
end

-- one of the pictures from the web game's icon sheet
local CELL = 102.4
function Ui.icon(name: string, size: number, colour: Color3?, props: Props?): ImageLabel
	local at = Pictures.icons[name] or Pictures.icons.star
	local o = Ui.make("ImageLabel", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Image = Pictures.id.icons,
		ImageRectOffset = Vector2.new(at[1], at[2]) * CELL,
		ImageRectSize = Vector2.new(CELL, CELL),
		ImageColor3 = colour or Ui.WHITE,
		Size = UDim2.fromOffset(size, size),
	})
	for k, v in props or {} do
		(o :: any)[k] = v
	end
	return o
end
function Ui.reicon(o: ImageLabel, name: string)
	local at = Pictures.icons[name] or Pictures.icons.star
	o.ImageRectOffset = Vector2.new(at[1], at[2]) * CELL
end

-- The web game has three kinds of button: gold for doing something, white for looking, and pale for not yet.
-- Any colour asked for turns into one of those, except the few that mean something.
local GOLDEN, PLAIN, FAINT = { Ui.TEAL, Ui.CORAL, Ui.GOLD }, { Ui.SOFT, Ui.DARK, Ui.INK, Ui.WHITE, Ui.PAPER }, { Ui.GREY, Ui.PALE }
function Ui.paint(b: any, colour: Color3)
	local back, ink = colour, Ui.WHITE
	if table.find(GOLDEN, colour) then
		back, ink = Ui.GOLD, Ui.INK
	elseif table.find(PLAIN, colour) then
		back, ink = Ui.PAPER, Ui.INK
	elseif table.find(FAINT, colour) then
		back, ink = Ui.PALE, Ui.INK
	end
	b.BackgroundColor3, b.TextColor3 = back, ink
end
function Ui.button(words: string, colour: Color3, props: Props?, press: (() -> ())?): TextButton
	local b = Ui.make("TextButton", {
		Text = words,
		TextSize = 17,
		FontFace = Ui.BOLD,
		AutoButtonColor = true,
		Size = UDim2.new(0, 120, 0, 40),
		Selectable = true,
		BorderSizePixel = 0,
	}, { Ui.round(12), Ui.line(Ui.INK, 2.5) })
	for k, v in props or {} do
		(b :: any)[k] = v
	end
	Ui.paint(b, colour)
	local scale = Ui.make("UIScale", { Parent = b })
	b.Activated:Connect(function()
		Fx.sound("click")
		scale.Scale = 0.93
		TweenService:Create(scale, Ui.SPRING, { Scale = 1 }):Play()
		if press then
			press()
		end
	end)
	return b
end

-- how much screen there is, leaving out Roblox's own bar
function Ui.room(gui: ScreenGui): Vector2
	local size = gui.AbsoluteSize
	local camera = workspace.CurrentCamera
	if size.X < 50 and camera then
		size = camera.ViewportSize - Vector2.new(0, 40)
	end
	return size
end

-- Panels are laid out for a mid-sized screen and scaled to suit phones, tablets, monitors and televisions.
Ui.scale = 1
local fitted: { UIScale } = {}
function Ui.fit(o: GuiObject): GuiObject
	table.insert(fitted, Ui.make("UIScale", { Name = "Fit", Scale = Ui.scale, Parent = o }))
	return o
end
function Ui.resize(n: number)
	Ui.scale = n
	for _, s in fitted do
		s.Scale = n
	end
end

function Ui.pop(o: GuiObject)
	local scale = o:FindFirstChildOfClass("UIScale") or Ui.make("UIScale", { Parent = o })
	local base = if scale.Name == "Fit" then Ui.scale else 1
	scale.Scale = base * 1.14
	TweenService:Create(scale, Ui.SPRING, { Scale = base }):Play()
end

function Ui.clear(o: Instance)
	for _, c in o:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

function Ui.console(): boolean
	return GuiService:IsTenFootInterface()
end

return Ui
