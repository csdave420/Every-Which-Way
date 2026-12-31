--!strict
-- What's on screen while you play: money, health, stamina, messages, speed, scores, and the buttons.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Trees = require(Shared.Data.Trees) :: any
local Config = require(Shared.Config)
local FoodList = require(Shared.Data.Food) :: any
local Goods = require(Shared.Data.Shop) :: any
local Pictures = require(Shared.Data.Pictures)
local Progress = require(Shared.Util.Progress)
local Fx = require(script.Parent.Fx)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local State = require(script.Parent.State)
local Ui = require(script.Parent.Ui)
local Modes = script.Parent.Parent.Modes
local Air = require(Modes.Air)
local Drive = require(Modes.Drive)
local Fly = require(Modes.Fly)
local Foot = require(Modes.Foot)
local Roll = require(Modes.Roll)
local Water = require(Modes.Water)

local Hud = {}
local make, text = Ui.make, Ui.text
local gui: ScreenGui

local moneyText: TextLabel, healthBar: Frame, staminaBar: Frame, stamina: Frame, staminaName: TextLabel
local nameText: TextLabel, speedText: TextLabel, unitText: TextLabel, nextBar: Frame, nextText: TextLabel, mini: ImageLabel, needleMe: ImageLabel, badge: TextLabel
local dots: { Frame } = {}
local sayBox: Frame, sayText: TextLabel, bigBox: any, bigTitle: TextLabel, bigText: TextLabel, xpBox: Frame, stack: Frame
local needleBox: Frame, needle: Frame, rushBox: Frame, rushBar: Frame
local comboBox: Frame, comboName: TextLabel, comboPoints: TextLabel, windBox: Frame, windArrow: ImageLabel, windText: TextLabel
local touchBox: Frame, hintBox: Frame
local sayUntil, bigUntil = 0, 0
local drawMap: () -> ()

Hud.rideButton = (nil :: any) :: TextButton
function Hud.say(words: string)
	sayText.Text = words
	sayBox.Visible = true
	sayUntil = os.clock() + 2.4 + #words * 0.045
	Ui.pop(sayBox)
end

function Hud.big(title: string, words: string)
	bigTitle.Text, bigText.Text = title, words
	bigBox.Visible = true
	bigBox.GroupTransparency = 0
	bigUntil = os.clock() + 4.2
	Ui.pop(bigBox)
	Fx.sound("win")
end

-- experience drops, stacked and added together while they're showing
type Drop = { frame: any, label: TextLabel, n: number, untilT: number, shown: number }
local drops: { [string]: Drop } = {}
local function xp(id: string, n: number, why: string?)
	local d = drops[id]
	if not d then
		local frame = make(
			"CanvasGroup",
			{ BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 58), Parent = xpBox },
			{ Ui.pad(3, 3) }
		)
		local plate = make("Frame", { BackgroundColor3 = Ui.PAPER, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), Parent = frame }, { Ui.round(12), Ui.line(Ui.INK, 3), Ui.pad(13, 0) })
		local label =
			text("", 16, { TextWrapped = false, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, RichText = true, LineHeight = 1.02, Parent = plate })
		d = { frame = frame, label = label, n = 0, untilT = 0, shown = 0 }
		drops[id] = d
	end
	local drop = d :: Drop
	drop.n += n
	drop.untilT = os.clock() + 2.6
	drop.frame.GroupTransparency = 0
	drop.label.Text = `<font color="#1F4FA3" size="20">{why or Trees.trees[id].name}</font>\n+{math.max(1, math.floor(drop.n + 0.5))} {if why then Trees.trees[id].name:lower() .. " " else ""}experience`
	if n >= 5 then
		Ui.pop(drop.frame)
	end
end

----- buttons
local SLOTS = { { -80, -86, 86 }, { -176, -62, 68 }, { -166, -146, 66 }, { -84, -186, 66 }, { -254, -54, 58 }, { -246, -128, 58 }, { -168, -224, 58 }, { -72, -262, 54 } }
local held: { [InputObject]: string } = {}
local lastKey = ""

function Hud.buttons()
	local list = Move.buttons()
	local touchNow = Input.kind == "touch"
	local key = Input.kind .. Move.mode
	for _, b in list do
		key ..= b[1] .. b[2]
	end
	if key == lastKey then
		return
	end
	lastKey = key
	Ui.clear(touchBox)
	Ui.clear(hintBox)
	if touchNow then
		local n = math.max(0.8, Ui.scale)
		local first = if Move.mode == "foot" then 2 else 0 -- leave room for Roblox's jump button on foot
		for i, b in list do
			local slot = SLOTS[i + first]
			if not slot then
				break
			end
			local action = b[1]
			local main = i == 1
			local button = make("TextButton", {
				Name = action,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, slot[1] * n, 1, slot[2] * n),
				Size = UDim2.fromOffset(slot[3] * n, slot[3] * n),
				Text = b[2],
				TextWrapped = true,
				TextScaled = true,
				FontFace = Ui.BOLD,
				TextColor3 = Ui.INK,
				BackgroundColor3 = if main then Ui.GOLD else Ui.PALE,
				BackgroundTransparency = if main then 0 else 0.12,
				AutoButtonColor = false,
				Parent = touchBox,
			}, {
				Ui.round(60),
				Ui.line(Ui.INK, 3),
				Ui.pad(7 * n, slot[3] * 0.3 * n),
			})
			button:SetAttribute("Main", main)
			button.InputBegan:Connect(function(input: InputObject)
				if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
					held[input] = action
					button.BackgroundColor3 = Ui.WHITE
					Input.press(action)
				end
			end)
		end
	else
		for i, b in list do
			local word = Input.label(b[1])
			if word ~= "" then
				local row = make(
					"Frame",
					{ BackgroundColor3 = if i == 1 then Ui.GOLD else Ui.PALE, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i, Parent = hintBox },
					{ Ui.round(15), Ui.line(Ui.INK, 2.5), Ui.pad(11, 0), Ui.list(7, true) }
				)
				text(b[2], 15, { TextWrapped = false, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Parent = row })
				local cap = make(
					"Frame",
					{ BackgroundColor3 = Ui.INK, Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = row },
					{ Ui.round(5), Ui.pad(6, 0) }
				)
				text(word, 13, { TextColor3 = Ui.WHITE, TextWrapped = false, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Parent = cap })
			end
		end
	end
end

local function outlined(o: TextLabel, thick: number?): TextLabel
	make("UIStroke", { Color = Ui.INK, Thickness = thick or 2.2, Parent = o })
	return o
end
local function bar(parent: Instance, wide: number, high: number, colour: Color3, edge: number): (Frame, Frame)
	local back = make("Frame", { BackgroundColor3 = Ui.INK, Size = UDim2.fromOffset(wide, high), Parent = parent }, { Ui.round(high // 2), Ui.pad(edge, edge) })
	local fill = make("Frame", { BackgroundColor3 = colour, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = back }, { Ui.round(high // 2) })
	return back, fill
end

local ROUND = 112 -- how big the round map is
local round: Frame, speedRow: Frame
function Hud.under(): number -- how far down the map and what's beside it reach, for anything that goes below
	local y = if round then round.AbsolutePosition.Y + round.AbsoluteSize.Y + 10 else 150
	return if rushBox and rushBox.Visible then y + rushBox.AbsoluteSize.Y + 8 else y
end
local MENU: { { string } } = { { "licences", "pass" }, { "jobs", "work" }, { "skills", "tree" }, { "friends", "pals" }, { "shop", "shop" }, { "settings", "look" } }
local function build()
	gui = make("ScreenGui", {
		Name = "Hud",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 1,
		Parent = State.player:WaitForChild("PlayerGui"),
	})
	Hud.gui = gui

	-- top left: the round map, with what you're on, how fast, and your health beside it
	local dash = make("Frame", { Name = "Dash", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(330, 130), Parent = gui })
	local ring = make("Frame", { BackgroundColor3 = Ui.INK, Size = UDim2.fromOffset(ROUND + 14, ROUND + 14), Parent = dash }, { Ui.round(80) })
	make("Frame", { BackgroundColor3 = Ui.WHITE, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), Parent = ring }, { Ui.round(80) })
	mini = make("ImageLabel", {
		BackgroundColor3 = Color3.fromRGB(43, 155, 176),
		Image = Pictures.id.map,
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.fromOffset(ROUND, ROUND),
		ZIndex = 2,
		Parent = ring,
	}, { Ui.round(80) })
	needleMe = Ui.icon("mewhite", 26, Ui.WHITE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 6, Parent = mini })
	local open = make("TextButton", { Name = "Map", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, Selectable = false, Parent = ring }, { Ui.round(80) })
	open.Activated:Connect(function()
		if Hud.onMenu then
			Hud.onMenu("map")
		end
	end)
	round = ring
	local info = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(ROUND + 24, 2), Size = UDim2.fromOffset(190, 126), Parent = dash }, { Ui.list(3) })
	nameText = outlined(text("On foot", 17, { TextColor3 = Ui.WHITE, TextWrapped = false, LayoutOrder = 1, Parent = info }))
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 2, Parent = info }, { Ui.list(5, true) })
	speedRow = row
	speedText = outlined(text("0", 40, { TextColor3 = Ui.WHITE, TextWrapped = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 1, Parent = row }), 3)
	unitText = outlined(text("km/h", 16, { TextColor3 = Ui.WHITE, TextWrapped = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0.6, 0), LayoutOrder = 2, Parent = row }))
	local back
	back, nextBar = bar(info, 140, 10, Ui.GOLD, 2)
	back.LayoutOrder = 3
	nextText = outlined(text("", 14, { TextColor3 = Ui.WHITE, TextWrapped = false, LayoutOrder = 4, Parent = info }))
	local life = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 5, Parent = info }, { Ui.list(5, true) })
	Ui.icon("heart", 21, Color3.fromRGB(255, 90, 71), { LayoutOrder = 1, Parent = life })
	back, healthBar = bar(life, 112, 14, Color3.fromRGB(255, 90, 71), 3)
	back.LayoutOrder = 2
	Ui.line(Ui.WHITE, 1.5).Parent = back
	moneyText = outlined(text("$0", 19, { TextColor3 = Ui.GOLD, TextWrapped = false, LayoutOrder = 6, Parent = info }), 2.4)

	-- top right: a blue square for each part of the menu
	local menu = make("Frame", { Name = "Menu", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.fromOffset(104, 160), Parent = gui }, {
		make("UIGridLayout", { CellSize = UDim2.fromOffset(48, 48), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, m in MENU do
		local b = make("TextButton", { Name = m[1], Text = "", BackgroundColor3 = Ui.BLUE, LayoutOrder = i, Selectable = false, Parent = menu }, { Ui.round(12) })
		make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), Parent = b }, { Ui.round(9), Ui.line(Ui.WHITE, 2) })
		Ui.icon(m[2], 32, Ui.WHITE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = b })
		b.Activated:Connect(function()
			Fx.sound("click")
			if Hud.onMenu then
				Hud.onMenu(m[1])
			end
		end)
		if m[1] == "skills" then -- how many points you have to spend
			badge = text("", 14, {
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 7, 0, -7),
				Size = UDim2.fromOffset(22, 22),
				TextWrapped = false,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 0,
				BackgroundColor3 = Ui.GOLD,
				Visible = false,
				Parent = b,
			})
			for _, o in { Ui.round(11), Ui.line(Ui.INK, 2), Ui.pad(5, 0) } do
				o.Parent = badge
			end
		end
	end
	Hud.rideButton = make("TextButton", {
		Name = "Ride",
		Text = "Ride",
		TextSize = 18,
		FontFace = Ui.BOLD,
		TextColor3 = Ui.WHITE,
		BackgroundColor3 = Ui.BLUE,
		AutoButtonColor = true,
		Selectable = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 180),
		Size = UDim2.fromOffset(104, 44),
		Parent = gui,
	}, { Ui.round(22), Ui.line(Ui.INK, 3) })
	-- your stamina, or your air, only while it's going down
	stamina = make(
		"Frame",
		{ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0.72, 0), Size = UDim2.fromOffset(220, 42), Visible = false, Parent = gui },
		{ Ui.list(3, false, Enum.HorizontalAlignment.Center) }
	)
	staminaName = outlined(text("Stamina", 16, { TextColor3 = Ui.WHITE, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1, Parent = stamina }))
	back, staminaBar = bar(stamina, 200, 18, Color3.fromRGB(70, 201, 111), 4)
	back.LayoutOrder = 2
	Ui.line(Ui.WHITE, 2).Parent = back

	-- one column under the top bar: experience, then headlines, then messages, so they can't cover each other
	stack = make(
		"Frame",
		{ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(620, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = gui },
		{ Ui.list(8, false, Enum.HorizontalAlignment.Center) }
	)
	xpBox = make(
		"Frame",
		{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = stack },
		{ Ui.list(4, false, Enum.HorizontalAlignment.Center) }
	)
	bigBox = make(
		"CanvasGroup",
		{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Visible = false, Parent = stack },
		{ Ui.pad(5), Ui.list(0, false, Enum.HorizontalAlignment.Center) }
	)
	local plate = make(
		"Frame",
		{ BackgroundColor3 = Ui.GOLD, Size = UDim2.fromOffset(430, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = bigBox },
		{ Ui.round(16), Ui.line(Ui.INK, 4), Ui.pad(22, 13), Ui.list(3, false, Enum.HorizontalAlignment.Center) }
	)
	bigTitle = text("", 29, { TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1, Parent = plate })
	bigText = text("", 17, { TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2, Parent = plate }, false)

	sayBox = make(
		"Frame",
		{ BackgroundColor3 = Ui.PAPER, Size = UDim2.fromOffset(380, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Visible = false, Parent = stack },
		{ Ui.round(12), Ui.line(Ui.INK, 3), Ui.pad(16, 9) }
	)
	sayText = text("", 17, { TextXAlignment = Enum.TextXAlignment.Center, Parent = sayBox }, false)

	rushBox = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 150), Size = UDim2.fromOffset(140, 32), Visible = false, Parent = gui }, { Ui.list(2) })
	outlined(text("Rush", 15, { TextColor3 = Ui.WHITE, LayoutOrder = 1, Parent = rushBox }))
	back, rushBar = bar(rushBox, 132, 13, Color3.fromRGB(95, 195, 232), 3)
	back.LayoutOrder = 2
	Ui.line(Ui.WHITE, 1.5).Parent = back

	needleBox = make("Frame", {
		BackgroundColor3 = Ui.PAPER,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.62, 0),
		Size = UDim2.fromOffset(250, 24),
		Visible = false,
		Parent = gui,
	}, { Ui.round(8), Ui.line(Ui.INK, 3) })
	make("Frame", { BackgroundColor3 = Ui.GREEN, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.36, 0, 1, -6), Parent = needleBox }, { Ui.round(6) })
	needle = make(
		"Frame",
		{ BackgroundColor3 = Ui.RED, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 7, 1, 12), Parent = needleBox },
		{ Ui.round(3), Ui.line(Ui.INK, 1.5) }
	)

	comboBox = make(
		"Frame",
		{ BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(460, 66), Visible = false, Parent = gui },
		{ Ui.list(0, false, Enum.HorizontalAlignment.Center) }
	)
	comboName = text("", 20, { TextColor3 = Ui.CREAM, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1, Parent = comboBox })
	make("UIStroke", { Color = Ui.INK, Thickness = 2, Parent = comboName })
	comboPoints = text("", 30, { TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2, Parent = comboBox })
	make("UIStroke", { Color = Ui.INK, Thickness = 2.5, Parent = comboPoints })

	windBox = make(
		"Frame",
		{ BackgroundColor3 = Ui.PAPER, AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(348, 14), Size = UDim2.fromOffset(66, 66), Visible = false, Parent = gui },
		{ Ui.round(33), Ui.line(Ui.INK, 3) }
	)
	windArrow = Ui.icon("arrow", 34, Ui.BLUE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Parent = windBox })
	windText = text("", 12, {
		TextXAlignment = Enum.TextXAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromScale(0, 0.7),
		Size = UDim2.fromScale(1, 0.22),
		TextWrapped = false,
		Parent = windBox,
	})

	touchBox = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	hintBox = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(200, 300), Parent = gui }, {})
	local hints = Ui.list(5, false, Enum.HorizontalAlignment.Right)
	hints.Parent = hintBox;
	(hints :: UIListLayout).VerticalAlignment = Enum.VerticalAlignment.Bottom
	for _, o in { dash, menu, Hud.rideButton, stack, stamina, rushBox, needleBox, comboBox, windBox, hintBox } :: { any } do
		Ui.fit(o)
	end
end

Hud.gui = nil :: ScreenGui?
Hud.onMenu = nil :: ((string?) -> ())?

-- the round map: the web game's own picture, sliding under you, with everything useful as a dot
type Spot = { x: number, z: number, c: Color3, r: number }
local spots: { Spot } = {}
local TARGET, FRIEND = Color3.fromRGB(217, 51, 42), Color3.fromRGB(95, 195, 232)
for _, q in FoodList.stands do
	table.insert(spots, { x = q.x, z = q.z, c = Color3.fromRGB(255, 143, 58), r = 8 })
end
for _, q in FoodList.aid do
	table.insert(spots, { x = q[1], z = q[3], c = Ui.GREEN, r = 9 })
end
for _, q in Goods.stores do
	table.insert(spots, { x = q.x, z = q.z, c = Color3.fromRGB(124, 76, 125), r = 9 })
end
Hud.target = nil :: Vector3? -- where you're being pointed
local span = 240
function drawMap()
	local mode = Move.mode
	local want = if mode == "fly" or mode == "fall" then 900 elseif mode == "hang" or mode == "balloon" or mode == "train" or mode == "bunch" then 620 elseif mode == "drive" then 380 else 240
	span += (want - span) * 0.06
	local k = 1024 / (2 * Pictures.HALF)
	local w = span * k
	mini.ImageRectSize = Vector2.new(w, w)
	mini.ImageRectOffset = Vector2.new((Move.x + Pictures.HALF) * k - w / 2, (Move.z + Pictures.HALF) * k - w / 2)
	needleMe.Rotation = 180 - math.deg(Move.yaw)
	local n = 0
	local function dot(x: number, z: number, c: Color3, r: number, edge: boolean?)
		local a, b = (x - Move.x) / span * ROUND, (z - Move.z) / span * ROUND
		local d = math.sqrt(a * a + b * b)
		if d > ROUND * 0.46 then
			if not edge then
				return
			end
			a, b = a / d * ROUND * 0.44, b / d * ROUND * 0.44
		end
		n += 1
		local o = dots[n]
		if not o then
			o = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4, Parent = mini }, { Ui.round(9), Ui.line(Ui.INK, 1.6) })
			dots[n] = o
		end
		o.Visible = true
		o.BackgroundColor3 = c
		o.Size = UDim2.fromOffset(r, r)
		o.Position = UDim2.new(0.5, a, 0.5, b)
	end
	for _, q in spots do
		dot(q.x, q.z, q.c, q.r)
	end
	for _, p in Players:GetPlayers() do
		local root = p ~= State.player and p.Character and p.Character.PrimaryPart
		if root then
			dot(root.Position.X / Config.SCALE, root.Position.Z / Config.SCALE, FRIEND, 10, true)
		end
	end
	local t = Hud.target
	if t then
		dot(t.X, t.Z, TARGET, 11, true)
	end
	for i = n + 1, #dots do
		dots[i].Visible = false
	end
end

local slow = 0
local function step(dt: number)
	local h = Move.humanoid
	local now = os.clock()
	if h then
		healthBar.Size = UDim2.fromScale(math.clamp(h.Health / h.MaxHealth, 0, 1), 1)
	end
	local under = Foot.under
	local left = if under then Foot.air / Foot.airMax() else Move.stamina / State.staminaMax()
	stamina.Visible = not Move.web and (under or left < 0.985)
	if stamina.Visible then
		left = math.clamp(left, 0, 1)
		staminaBar.Size = UDim2.fromScale(left, 1)
		staminaBar.BackgroundColor3 = if Move.puffed or left < 0.22 then Color3.fromRGB(255, 90, 71) elseif left < 0.5 then Ui.GOLD else Color3.fromRGB(70, 201, 111)
		staminaName.Text = if under then "Air" else "Stamina"
	end
	drawMap()
	if sayBox.Visible and now > sayUntil then
		sayBox.Visible = false
	end
	if bigBox.Visible and now > bigUntil then
		bigBox.GroupTransparency += dt * 3
		if bigBox.GroupTransparency >= 1 then
			bigBox.Visible = false
		end
	end
	for id, d in drops do
		if now > d.untilT then
			d.frame.GroupTransparency += dt * 3
			if d.frame.GroupTransparency >= 1 then
				d.frame:Destroy()
				drops[id] = nil
			end
		end
	end
	local mode = Move.mode
	local rolling, driving = mode == "roll", mode == "drive"
	needleBox.Visible = rolling and Roll.balance ~= 0
	if needleBox.Visible then
		needle.Position = UDim2.fromScale(0.5 - math.clamp(Roll.needle, -1, 1) * 0.48, 0.5)
	end
	rushBox.Visible = rolling and Roll.tricking()
	if rushBox.Visible then
		rushBox.Position = UDim2.fromOffset(14, round.AbsolutePosition.Y + round.AbsoluteSize.Y + 10 - gui.AbsolutePosition.Y)
		rushBar.Size = UDim2.fromScale(if Roll.full > 0 then math.min(1, Roll.full / 20) else Roll.rush, 1)
		rushBar.BackgroundColor3 = if Roll.full > 0 then Ui.GOLD else Color3.fromRGB(95, 195, 232)
	end
	-- the trick or drift you're building
	if rolling and #Roll.combo > 0 then
		comboBox.Visible = true
		comboName.Text = Roll.combo[#Roll.combo]
		comboPoints.Text = `{Num.comma(Roll.points)} × {#Roll.combo}`
		comboPoints.TextColor3 = Ui.GOLD
	elseif driving and (Drive.points > 0 or Move.t - Drive.lastAt < 1.6) then
		comboBox.Visible = true
		if Drive.points > 0 then
			comboName.Text = if Move.t - Drive.saidAt < 1 then Drive.said elseif Drive.drift ~= 0 then `Drift {math.floor(Drive.angle)}°` else "Keep it going"
			comboPoints.Text = `{Num.comma(math.floor(Drive.points / 10) * 10)} × {Drive.mult}`
			comboPoints.TextColor3 = Ui.GOLD
		else
			comboName.Text = ""
			comboPoints.Text = if Drive.last < 0 then "Lost it" else Num.comma(Drive.last)
			comboPoints.TextColor3 = if Drive.last < 0 then Ui.CORAL else Ui.WHITE
		end
	else
		comboBox.Visible = false
	end

	slow += dt
	if slow < 0.1 then
		return
	end
	slow = 0
	-- what you're on, and how fast
	local id: any = Move.ride or (if Trees.trees[mode] then mode else nil)
	local tree = if id then Trees.trees[id] else nil
	nameText.Text = if mode == "fall" or mode == "chute" then "Parachute" elseif tree then tree.name elseif mode == "swim" then "Swimming" elseif mode == "climb" then "Climbing" else "On foot"
	local playing = Move.web and tree == nil -- a game shows its own name and numbers
	nameText.Visible, speedRow.Visible = not playing, not playing
	speedText.Text = tostring(math.floor(math.abs(Move.speed) * 3.6 + 0.5))
	local note = if mode == "fly"
		then `{math.max(0, math.floor(Fly.height))} m up`
			.. (if Move.ride == "plane" then `, power {math.floor(Fly.throttle * 100 + 0.5)}%` elseif Fly.lift > 0.8 then ", rising air" else "")
			.. (if Fly.stall and Fly.airborne then ", TOO SLOW" else "")
		elseif mode == "hang" then `{math.max(0, math.floor(Fly.height))} m up` .. (if Fly.lift > 0.8 then ", rising air" else "")
		elseif mode == "balloon" then `{math.max(0, math.floor(Air.height))} m up, heat {math.floor(Air.heat * 100 + 0.5)}%`
		elseif mode == "fall" or mode == "chute" then `{math.max(0, math.floor(Air.height))} m to go`
		elseif mode == "sub" then `{math.floor(Water.depth)} m deep`
		elseif mode == "boat" and Move.ride == "sail" and Water.irons then "Turn away from the wind"
		elseif driving and Drive.nitro > 0 then `{Drive.nitro} boost`
		else ""
	local skill: string? = if mode == "swim" then "swim" elseif mode == "climb" then "climb" elseif mode == "fall" or mode == "chute" then "chute" else id
	if skill and Trees.trees[skill] then
		local toward, need = Progress.toward(skill, State.p.xp[skill] or 0)
		nextBar.Size = UDim2.fromScale(math.clamp(toward, 0.02, 1), 1)
		nextText.Text = if note ~= "" then note elseif need > 0 then "Next skill point" else "Top level"
	else
		nextText.Text = note
	end;
	(nextBar.Parent :: Frame).Visible = skill ~= nil
	nextText.Visible = nextText.Text ~= ""
	Hud.rideButton.Text = if Move.web then "Put away" elseif Move.ride then "Get off" else "Ride"
	local spare = 0
	for tid in Trees.trees do
		spare += Progress.points(State.p, tid)
	end
	badge.Visible, badge.Text = spare > 0, tostring(spare)
	windBox.Visible = mode == "fly" or mode == "hang" or mode == "balloon" or mode == "chute" or mode == "fall" or Move.ride == "sail"
	if windBox.Visible then
		local w = Space.wind(Move.x, Move.y + 2, Move.z)
		local camera = workspace.CurrentCamera
		local look = if camera then camera.CFrame.LookVector else Vector3.zAxis
		windArrow.Rotation = math.deg(math.atan2(look.X, look.Z) - w.a)
		windText.Text = `{math.floor(w.s * 3.6)} km/h`
	end
	Hud.buttons()
end

local shown = 0
function Hud.init()
	build()
	task.spawn(function() -- the chat box would cover the round map, so it goes at the bottom instead
		local chat = TextChatService:WaitForChild("ChatWindowConfiguration", 20)
		if chat and chat:IsA("ChatWindowConfiguration") then
			chat.VerticalAlignment = Enum.VerticalAlignment.Bottom
		end
	end)
	task.spawn(function() -- Roblox's own list of players would sit on top of the buttons. Friends and Records show the same things.
		for _ = 1, 8 do
			local done = pcall(function()
				StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
				StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false) -- there's a health bar beside the map already
			end)
			if done then
				return
			end
			task.wait(1)
		end
	end)
	Move.say = Hud.say
	Move.onMode = Hud.buttons
	Input.onKind = Hud.buttons
	Net.hear("Say", Hud.say)
	Net.hear("Big", Hud.big)
	Net.hear("Xp", function(id, _, got, why)
		xp(id, got, why)
	end)
	Net.hear("Cash", function(_, amount: number)
		if amount ~= 0 then
			Fx.sound("coin")
			local colour = if amount > 0 then Ui.GREEN else Ui.CORAL
			moneyText.TextColor3 = colour
			TweenService:Create(moneyText, TweenInfo.new(0.9), { TextColor3 = Ui.GOLD }):Play()
		end
	end)
	local value = make("NumberValue", {})
	value.Changed:Connect(function(v: number)
		moneyText.Text = Num.cash(v)
	end)
	State.watch(function(key)
		if (key == nil or key == "money") and State.p.money ~= shown then
			shown = State.p.money
			TweenService:Create(value, TweenInfo.new(0.5), { Value = shown }):Play()
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		local action = held[input]
		if action then
			held[input] = nil
			Input.release(action)
			local button = touchBox:FindFirstChild(action)
			if button and button:IsA("TextButton") then
				button.BackgroundColor3 = if button:GetAttribute("Main") then Ui.GOLD else Ui.PALE
			end
		end
	end)
	local function fit()
		local size = Ui.room(gui)
		Ui.resize(math.clamp(math.min(size.Y / 600, size.X / 900), 0.74, 1.25) * (if Ui.console() then 1.2 else 1))
		stack.Position = UDim2.new(0.5, 0, 0, 12)
		rushBox.Position = UDim2.fromOffset(14, 16 + 132 * Ui.scale)
		windBox.Position = UDim2.fromOffset(12 + 330 * Ui.scale, 14)
		Hud.rideButton.Position = UDim2.new(1, -12, 0, 10 + 172 * Ui.scale)
		lastKey = ""
		Hud.buttons()
	end
	fit()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			task.defer(fit)
		end)
	end
	game:GetService("RunService").Heartbeat:Connect(step)
end

return Hud
