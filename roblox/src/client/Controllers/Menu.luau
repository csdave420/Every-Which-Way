--!strict
-- Everything that opens in a panel: the map, shop, skills, jobs, races, licences, stats, records and settings,
-- plus food stands, licence tests and choosing what to ride.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Events = require(Shared.Util.Events)
local FoodList = require(Shared.Data.Food) :: any
local Goods = require(Shared.Data.Shop) :: any
local JobList = require(Shared.Data.Jobs)
local Pictures = require(Shared.Data.Pictures)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Places = require(Shared.Data.Places) :: any
local Progress = require(Shared.Util.Progress)
local Trees = require(Shared.Data.Trees) :: any
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Homes = require(Shared.Data.Homes)
local Fitness = require(Shared.Util.Fitness)
local TestList = require(Shared.Data.Tests)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Settings = require(script.Parent.Settings)
local State = require(script.Parent.State)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Ui)
local Wheel = require(script.Parent.Wheel)
local Air = require(script.Parent.Parent.Modes.Air)

local Menu = {}
local make, text, button = Ui.make, Ui.text, Ui.button

local gui: ScreenGui, shade: TextButton, panel: any, title: TextLabel, body: ScrollingFrame, tabs: ScrollingFrame, foot: TextLabel
local open: string? = nil
local detail: any = nil -- which store, tree or kind of event is showing
local boards: { any } = {}
local tabButtons: { [string]: TextButton } = {}
local TABS = {
	{ "map", "Map", "map" },
	{ "shop", "Shop", "shop" },
	{ "bag", "Bag", "bag" },
	{ "skills", "Skills", "tree" },
	{ "jobs", "Jobs", "work" },
	{ "events", "Events", "trophy" },
	{ "friends", "Friends", "pals" },
	{ "licences", "Licences", "pass" },
	{ "stats", "Stats", "stats" },
	{ "records", "Records", "star" },
	{ "settings", "Settings", "look" },
}
Menu.bag = nil :: any -- Arcade, once the games have loaded
Menu.target = nil :: Vector3? -- the place you've asked to be pointed to

local tall = 560 -- the panel's height before scaling
local function fits() -- the panel fills a phone, and sits in the middle of anything bigger
	local size = Ui.room(gui)
	local s = math.clamp(Ui.scale, 0.78, 1.3)
	local w, h = math.min(880, (size.X - 20) / s), math.min(580, (size.Y - 14) / s)
	local fit = panel:FindFirstChildOfClass("UIScale")
	if fit and (fit.Scale ~= s or math.abs(tall - h) > 1 or math.abs(panel.Size.X.Offset - w) > 1) then
		fit.Scale = s
		tall = h
		panel.Size = UDim2.fromOffset(w, h)
	end
end

local draw: { [string]: () -> () } = {}
local show: (string, any?) -> ()

local function close()
	if not open then
		return
	end
	open = nil
	Input.blocked = false
	GuiService.SelectedObject = nil
	local out = TweenService:Create(panel, Ui.FAST, { GroupTransparency = 1 })
	out:Play()
	shade.Visible = false
	task.delay(0.17, function()
		if not open then
			panel.Visible = false
		end
	end)
end
Menu.close = close

----- pieces
local mapFrame: any = nil
local order = 0
local function put(o: Instance): any
	order += 1
	(o :: any).LayoutOrder = order
	o.Parent = body
	return o
end
local function heading(words: string)
	put(text(words, 20))
end
local function note(words: string)
	put(text(words, 15, { TextColor3 = Ui.GREY }, false))
end
local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end
-- which picture goes with a row, from the words in it
local WORDS: { { string } } = {
	{ "bmx", "bmx" }, { "boating", "boat" }, { "bicycle", "bike" }, { "bike", "bike" }, { "courier", "bike" }, { "paper", "round" }, { "skateboard", "skate" }, { "roller", "quad" }, { "inline", "inline" }, { "ice skate", "ice" },
	{ "snowboard", "board" }, { "sled", "sled" }, { "ski", "ski" }, { "motorcycle", "moto" }, { "truck", "truck" }, { "haul", "truck" }, { "taxi", "car" }, { "street", "car" }, { "drift", "wheel" }, { "car", "car" },
	{ "sail", "sail" }, { "submarine", "sub" }, { "boat", "boat" }, { "ferry", "boat" }, { "diving", "dive" }, { "salvage", "dive" }, { "scuba", "dive" }, { "parachut", "chute" }, { "hang glid", "hang" }, { "glider", "glider" },
	{ "balloons", "bunch" }, { "balloon", "balloon" }, { "plane", "plane" }, { "pilot", "plane" }, { "racer", "bike" }, { "flight", "plane" }, { "air", "plane" }, { "kite", "kite" }, { "fish", "fish" }, { "catch", "fish" }, { "train", "train" }, { "rail", "train" },
	{ "climb", "climb" }, { "window", "climb" }, { "swim", "swim" }, { "lifeguard", "swim" }, { "archery", "archery" }, { "bow", "archery" }, { "hunt", "hunt" }, { "bungee", "bungee" }, { "disc", "disc" }, { "frisbee", "disc" },
	{ "mini", "putt" }, { "golf", "golf" }, { "soccer", "soccer" }, { "basketball", "hoops" }, { "football", "football" }, { "baseball", "baseball" }, { "comet", "fair" }, { "fair", "fair" }, { "hot dog", "food" }, { "burger", "food" },
	{ "food", "food" }, { "eat", "food" }, { "first aid", "aid" }, { "patched", "aid" }, { "home", "home" }, { "house", "home" }, { "chalet", "home" }, { "shop", "shop" }, { "store", "shop" }, { "models", "shop" }, { "licence", "pass" },
	{ "player", "pals" }, { "friend", "pals" }, { "race", "flag" }, { "run", "flag" }, { "button", "menu" }, { "reset", "gear" }, { "again", "gear" }, { "unlock", "star" },
}
local function picture(name: string, words: string): string?
	for _, from in { name:lower(), words:lower() } do
		for _, w in WORDS do
			if from:find("%f[%a]" .. w[1] .. (if #w[1] < 4 then "%f[%A]" else "")) then
				return w[2]
			end
		end
	end
	return nil
end
-- a row with a picture, a title and words on the left, and a button on the right
local function card(name: string, words: string, act: string?, colour: Color3?, press: (() -> ())?, height: number?): Frame
	local f = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, height or 64) }, {
		make("Frame", { Name = "Under", BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.86, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2) }),
	})
	local known, rest = name:match("^#(%w+) (.+)$") -- "#skate Pro deck": which picture, when the words don't say
	name = rest or name
	local icon = known or (if name:sub(1, 1) == "@" then nil else picture(name, words))
	local left = 4
	if icon then
		left = 62
		local ready = press ~= nil and colour ~= Ui.GREY or colour == Ui.GREEN
		local tile = make("Frame", { Name = "Tile", BackgroundColor3 = if ready then Ui.BLUE else Color3.fromRGB(188, 178, 198), Position = UDim2.new(0, 4, 0.5, -23), Size = UDim2.fromOffset(46, 46), Parent = f }, { Ui.round(10) })
		Ui.icon(icon, 34, Ui.WHITE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = tile })
	end
	local mark = name:sub(1, 5)
	if mark == "@yes " or mark == "@not " then -- right or wrong
		left, name = 44, name:sub(6)
		Ui.icon(if mark == "@yes " then "tick" else "close", 28, if mark == "@yes " then Ui.GREEN else Ui.RED, { Position = UDim2.new(0, 4, 0.5, -14), Parent = f })
	end
	local wide = -left - (if act then 136 else 14)
	text(
		name,
		18,
		{ AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromOffset(left, 9), Size = UDim2.new(1, wide, 0, 20), TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f }
	)
	text(
		words,
		15,
		{ AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromOffset(left, 29), Size = UDim2.new(1, wide, 1, -33), TextYAlignment = Enum.TextYAlignment.Top, Parent = f },
		false
	)
	if act then
		button(act, colour or Ui.TEAL, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -4, 0.5, 0),
			Size = UDim2.fromOffset(116, 42),
			TextSize = 16,
			AutoButtonColor = press ~= nil,
			Selectable = press ~= nil,
			Parent = f,
		}, press)
	end
	put(f)
	return f
end
local function second(f: Frame, act: string, colour: Color3, press: () -> ()) -- another button beside a card's first
	button(act, colour, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -128, 0.5, 0), Size = UDim2.fromOffset(84, 42), TextSize = 15, Parent = f }, press)
	for _, o in f:GetChildren() do
		if o:IsA("TextLabel") then
			o.Size -= UDim2.fromOffset(92, 0)
		end
	end
end
local function chips(list: { { string } }, now: string?, pick: (string) -> ())
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, {
		make("UIGridLayout", { CellSize = UDim2.fromOffset(128, 34), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, c in list do
		local on = c[1] == now
		button(c[2], if on then Ui.BLUE else Ui.SOFT, { TextSize = 14, LayoutOrder = i, Parent = row }, function()
			pick(c[1])
		end)
	end
	put(row)
end

----- the map
local arrow: ImageLabel? = nil
-- the everyday places, for when you just need the closest one
local NEAR: { { name: string, colour: Color3, list: { { number } } } } =
	{ { name = "Food", colour = Color3.fromRGB(226, 118, 32), list = {} }, { name = "First aid", colour = Ui.GREEN, list = {} }, { name = "Store", colour = Color3.fromRGB(124, 76, 125), list = {} } }
for _, q in FoodList.stands do
	table.insert(NEAR[1].list, { q.x, q.z })
end
for _, q in FoodList.aid do
	table.insert(NEAR[2].list, { q[1], q[3] })
end
for _, q in Goods.stores do
	table.insert(NEAR[3].list, { q.x, q.z })
end
local HALF, ZOOM = Pictures.HALF, 1.12 -- the sea round the edge isn't worth showing
local function onMap(x: number, z: number): UDim2
	return UDim2.fromScale(0.5 + x / (2 * HALF) * ZOOM, 0.5 + z / (2 * HALF) * ZOOM)
end
local function buildMap(): Frame
	local cut = 512 * (1 - 1 / ZOOM)
	return make("ImageLabel", {
		Name = "Island",
		BackgroundColor3 = Color3.fromRGB(43, 155, 176),
		Image = Pictures.id.map,
		ImageRectOffset = Vector2.new(cut, cut),
		ImageRectSize = Vector2.new(1024 - 2 * cut, 1024 - 2 * cut),
		Size = UDim2.fromScale(1, 1),
	}, { Ui.round(12), Ui.line(Ui.INK, 3), make("UIAspectRatioConstraint", { AspectRatio = 1 }) })
end
local SIDE: { [string]: string } = { sports = "left", yard = "right", skate = "right", harbour = "right", beach = "left", meadow = "down", fair = "up" }
draw.map = function()
	local side0 = math.min(440, tall - 84) -- the map is square, and fits without scrolling
	local holder = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, side0) })
	put(holder)
	local f = mapFrame or buildMap()
	mapFrame = f
	f.Parent = holder
	for _, c in f:GetChildren() do
		if c.Name == "Spot" or c.Name == "You" then
			c:Destroy()
		end
	end
	local function pin(x: number, z: number, c: Color3, size: number, press: () -> ()): TextButton
		local b = make(
			"TextButton",
			{ Name = "Spot", AnchorPoint = Vector2.new(0.5, 0.5), Position = onMap(x, z), Size = UDim2.fromOffset(size, size), BackgroundColor3 = c, Text = "", ZIndex = 3, Parent = f },
			{ Ui.round(size // 2), Ui.line(Ui.INK, if size > 12 then 2.5 else 1.5) }
		)
		b.Activated:Connect(press)
		return b
	end
	for _, group in NEAR do
		for _, q in group.list do
			pin(q[1], q[2], group.colour, 9, function()
				Menu.target = Vector3.new(q[1], Config.BASE, q[2])
				close()
			end)
		end
	end
	for _, m in Places.map do
		local b = pin(m.x, m.z, Ui.GOLD, if m.small then 9 else 13, function()
			show("map", m.id)
		end)
		if m.small and m.id ~= detail then
			continue -- named only once you've picked it, or they'd cover each other
		end
		-- names go below their pin, except where that would cover another
		local way = SIDE[m.id] or (if m.z > 900 then "up" else "down")
		local label = make("TextButton", {
			AutoButtonColor = false,
			Selectable = false,
			AnchorPoint = Vector2.new(if way == "left" then 1 elseif way == "right" then 0 else 0.5, if way == "up" then 1 elseif way == "down" then 0 else 0.5),
			Position = UDim2.new(if way == "left" then 0 elseif way == "right" then 1 else 0.5, if way == "left" then -5 elseif way == "right" then 5 else 0, if way == "up" then 0 elseif way == "down" then 1 else 0.5, if way == "up" then -5 elseif way == "down" then 5 else 0),
			Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Ui.BLUE,
			Text = m.name,
			TextSize = 13,
			FontFace = Ui.BOLD,
			TextColor3 = Ui.WHITE,
			ZIndex = 4,
			Parent = b,
		}, { Ui.round(7), Ui.line(Ui.WHITE, 2), Ui.pad(7, 0) })
		label.Activated:Connect(function()
			show("map", m.id)
		end)
	end
	arrow = Ui.icon("me", 34, Ui.WHITE, { Name = "You", AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5, Parent = f })
	-- the places, or the one you picked
	local side = make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromOffset(side0 + 14, 0),
		Size = UDim2.new(1, -side0 - 14, 1, 0),
		Parent = holder,
	}, { Ui.list(6), Ui.pad(3, 3) })
	local picked = nil
	for _, m in Places.map do
		if m.id == detail then
			picked = m
		end
	end
	if picked then
		text(picked.name, 22, { LayoutOrder = 1, Parent = side })
		text(`{Num.comma(math.sqrt((picked.x - Move.x) ^ 2 + (picked.z - Move.z) ^ 2))} metres away.`, 15, { LayoutOrder = 2, TextColor3 = Ui.GREY, Parent = side }, false)
		button("Take the bus", Ui.TEAL, { Size = UDim2.new(1, -8, 0, 42), LayoutOrder = 3, Parent = side }, function()
			Net.ask("Travel", picked.id)
			close()
		end)
		button("Point me there", Ui.INK, { Size = UDim2.new(1, -8, 0, 42), LayoutOrder = 4, Parent = side }, function()
			Menu.target = Vector3.new(picked.x, Config.BASE, picked.z)
			close()
		end)
	else
		text("Nearest", 17, { LayoutOrder = -9, Parent = side })
		local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 36), LayoutOrder = -8, Parent = side }, { Ui.list(6, true) })
		for i, group in NEAR do
			button(group.name, group.colour, { Size = UDim2.new(1 / #NEAR, -5, 1, 0), TextSize = 14, LayoutOrder = i, Parent = row }, function()
				local best, d = nil, math.huge
				for _, q in group.list do
					local far = (q[1] - Move.x) ^ 2 + (q[2] - Move.z) ^ 2
					if far < d then
						best, d = q, far
					end
				end
				if best then
					Menu.target = Vector3.new(best[1], Config.BASE, best[2])
					close()
				end
			end)
		end
		text("Pick a place", 17, { LayoutOrder = 1, Parent = side })
		for i, m in Places.map do
			button(m.name, Ui.SOFT, { Size = UDim2.new(1, -8, 0, 34), TextColor3 = Ui.INK, TextSize = 15, LayoutOrder = i + 1, Parent = side }, function()
				show("map", m.id)
			end)
		end
	end
end

----- the shop
local STORES = { "wheels", "motor", "alpine", "marine", "hangar", "sports" }
local function homes()
	note("Your own front door. Going home puts you back in full health.")
	for _, id in Homes.order do
		local h = Homes.homes[id]
		if State.p.own[id] then
			card(h.name, h.text, "Go home", Ui.TEAL, function()
				close()
				Net.ask("House", "go", id)
			end)
		else
			card(h.name, h.text, Num.cash(h.price), if State.p.money >= h.price then Ui.CORAL else Ui.GREY, function()
				Net.ask("House", "buy", id)
			end)
		end
	end
end
local dye = "top"
local function colours()
	local list = {}
	for _, id in Homes.dyes do
		if id == "top" or id == "legs" or State.owns(id) then
			table.insert(list, { id, Homes.paint[id][1] })
		end
	end
	chips(list, dye, function(id)
		dye = id
		show("shop", "colours")
	end)
	note(`A new colour for your {Homes.paint[dye][1]:lower()} is {Num.cash(Homes.paint[dye][2])}.` .. (if dye == "top" or dye == "legs" then " It covers your avatar’s own clothes." else ""))
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, {
		make("UIGridLayout", { CellSize = UDim2.fromOffset(136, 56), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, c in Homes.colours do
		local on = State.p.paint[dye] == c[2]
		local dark = c[2] ~= 0xf8e6c6 and c[2] ~= 0xf2b53b
		button(if on then `{c[1]} ✓` else c[1], colour(c[2]), { TextColor3 = if dark then Ui.WHITE else Ui.INK, LayoutOrder = i, Parent = row }, function()
			Net.ask("Dye", dye, i)
		end)
	end
	put(row)
end
local function near(store: any): boolean
	return (Move.x - store.x) ^ 2 + (Move.z - store.z) ^ 2 < 20 * 20
end
draw.shop = function()
	local id = if type(detail) == "string" and (Goods.stores[detail] or detail == "homes" or detail == "colours") then detail else "wheels"
	detail = id
	local store = Goods.stores[id]
	local list = {}
	for _, s in STORES do
		table.insert(list, { s, Goods.stores[s].name })
	end
	table.insert(list, { "homes", "Homes" })
	table.insert(list, { "colours", "Colours" })
	chips(list, id, function(s)
		show("shop", s)
	end)
	if id == "homes" then
		return homes()
	elseif id == "colours" then
		return colours()
	end
	local here = near(store)
	heading(store.name)
	note(if here then "You’re here, so every model is for sale." else `{store.what}. Your first of anything can be bought right here. For better models, visit the store.`)
	if not here then
		card("Better models", "They’re kept at the store itself.", "Point me", Ui.INK, function()
			Menu.target = Vector3.new(store.x, Config.BASE, store.z)
			close()
		end)
	end
	for _, what in store.items do
		local item = Goods.able[what]
		for tier, m in item.models do
			local own = State.p.own[what .. tier]
			local using = own and State.tier(what) == tier
			if tier > 1 and not here and not own then
				continue
			end
			local words = if tier == 1 then item.what elseif tier == 2 then `A better {item.name:lower()}: faster, with more grip and jump.` else `The best {item.name:lower()} there is.`
			if own then
				card(
					`#{what} {m.name}`,
					words,
					if #item.models == 1 then "Yours" elseif using then "In use" else "Use this",
					if using then Ui.GREY else Ui.TEAL,
					if using or #item.models == 1
						then nil
						else function()
							Net.ask("Model", what, tier)
						end
				)
			else
				local can = State.p.money >= m.price
				card(`#{what} {m.name}`, words, Num.cash(m.price), if can then Ui.CORAL else Ui.GREY, function()
					if can then
						Net.ask("Buy", what, tier)
					else
						Hud.say(`You need {Num.cash(m.price - State.p.money)} more. Jobs pay, and the paper round needs nothing at all.`)
					end
				end)
			end
		end
	end
end

----- skill trees
draw.skills = function()
	local id = if type(detail) == "string" and Trees.trees[detail] then detail else nil
	if not id then
		note("Using something earns experience in it. Experience earns points, and points buy skills.")
		for _, t in Trees.order do
			if State.owns(t) or (State.p.xp[t] or 0) > 0 then
				local x = State.p.xp[t] or 0
				local points = Progress.points(State.p, t)
				local _, need = Progress.toward(t, x)
				card(
					`{Trees.trees[t].name}, level {Progress.level(t, x)}`,
					(if points > 0 then `{points} to spend. ` else "") .. (if need > 0 then `{Num.comma(need)} XP to the next level.` else "Top level."),
					if points > 0 then "Spend" else "Open",
					if points > 0 then Ui.CORAL else Ui.TEAL,
					function()
						show("skills", t)
					end
				)
			end
		end
		if order < 2 then
			note("Buy climbing lessons, a bike or a skateboard to begin.")
		end
		return
	end
	local tree = Trees.trees[id]
	local points = Progress.points(State.p, id)
	button("‹ All skills", Ui.SOFT, { TextColor3 = Ui.INK, Size = UDim2.fromOffset(120, 34), TextSize = 15, LayoutOrder = 0, Parent = body }, function()
		show("skills")
	end)
	heading(`{tree.name}: {points} {if points == 1 then "point" else "points"} to spend`)
	local grid = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	put(grid)
	local wide = 1 / #tree.cols
	for c, col in tree.cols do
		local column = make(
			"Frame",
			{ BackgroundTransparency = 1, Position = UDim2.fromScale((c - 1) * wide, 0), Size = UDim2.new(wide, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = grid },
			{ Ui.list(8) }
		)
		text(col.title, 16, { TextColor3 = Ui.GREY, LayoutOrder = 0, Parent = column })
		for i, s in col.skills do
			local have = Progress.has(State.p, id, s.id)
			local can = Progress.canLearn(State.p, id, s.id)
			local b = make("TextButton", {
				Text = "",
				AutoButtonColor = can,
				BackgroundColor3 = if have then Ui.TEAL elseif can then Ui.WHITE else Ui.SOFT,
				Size = UDim2.new(1, 0, 0, 104),
				LayoutOrder = i,
				Parent = column,
			}, { Ui.round(12), Ui.line(if can then Ui.CORAL else Ui.SOFT, if can then 2.5 else 1.5) })
			text(s.name, 16, {
				AutomaticSize = Enum.AutomaticSize.None,
				Position = UDim2.fromOffset(10, 6),
				Size = UDim2.new(1, -20, 0, 20),
				TextColor3 = if have then Ui.WHITE else Ui.INK,
				TextWrapped = false,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = b,
			})
			text(s.text, 13, {
				AutomaticSize = Enum.AutomaticSize.None,
				Position = UDim2.fromOffset(10, 27),
				Size = UDim2.new(1, -20, 1, -32),
				TextColor3 = if have then Ui.CREAM else Ui.GREY,
				TextYAlignment = Enum.TextYAlignment.Top,
				Parent = b,
			}, false)
			b.Activated:Connect(function()
				if can then
					Fx.sound("chime")
					Net.ask("Learn", id, s.id)
				elseif not have then
					Hud.say(if points < 1 then "You need a skill point. Keep using it to earn more." else "Learn the one above it first.")
				end
			end)
		end
	end
	if Progress.spent(State.p, id) > 0 then
		card("Start this tree again", "Get every point back to spend differently. It’s free.", "Take back", Ui.GREY, function()
			Net.ask("Refund", id)
		end)
	end
end

----- jobs
draw.jobs = function()
	note("Finish quickly for a tip. Every three times you do a job, its pay goes up.")
	for _, id in JobList.order do
		local j = JobList.jobs[id]
		local done = State.p.jobs[id] or 0
		local pay = math.floor(j.base * (1 + math.min(5, done // 3) * 0.1))
		local lacks = j.uses and not State.owns(j.uses)
		local lic = if j.uses and TestList.tests[j.uses] then j.uses else nil
		if lacks and j.uses then
			local item = Goods.able[j.uses]
			card(j.name, `Needs {item.name:lower()}, from {Num.cash(item.models[1].price)}. Pays about {Num.cash(pay)}.`, "Shop", Ui.GREY, function()
				show("shop", item.store)
			end)
		elseif lic and not State.p.lic[lic] then
			card(j.name, `Needs a licence. Pays about {Num.cash(pay)}.`, "Take test", Ui.INK, function()
				close()
				Net.ask("Quiz", lic)
			end)
		else
			card(j.name, `{j.text} About {Num.cash(pay)}.`, "Start", Ui.CORAL, function()
				close()
				Net.ask("Job", id)
			end)
		end
	end
	heading("Shifts")
	note("At the hot dog cart, on the bungee bridge, and at Comet Park. Work one shift for the park and every ride is free.")
	for _, id in { "dogs", "jumpm", "ftick", "fsnack", "fclean", "fmasc", "fmech", "fop" } do
		local d = JobList.shifts[id]
		local n = State.p.jobs[id] or 0
		local about = `About {Num.cash(d.base * (1 + math.min(5, n // 3) * 0.1))}.` .. (if n > 0 then ` Done {n} {if n == 1 then "time" else "times"}.` else "")
		if d.uses and not State.owns(d.uses) then
			card(d.name, `Needs {Goods.able[d.uses].name:lower()} first. {about}`, "Shop", Ui.GREY, function()
				show("shop", Goods.able[d.uses].store)
			end)
		elseif d.need and not State.p.lic[d.need] then
			card(d.name, `Needs a licence. {about}`, "Take test", Ui.INK, function()
				close()
				Net.ask("Quiz", d.need)
			end)
		else
			card(d.name, `{d.text} {about}`, "Start", Ui.CORAL, function()
				close()
				if Menu.bag then
					Menu.bag.work(id)
				end
			end)
		end
	end
end

----- your bag: food, and the things you play with
draw.bag = function()
	local A = Menu.bag
	local n = 0
	for _, v in State.p.bag do
		n += v
	end
	heading(`Food: {n} of {Homes.BAG}`)
	if n == 0 then
		note("Nothing yet. Every food stand sells food to go.")
	end
	for id in FoodList.food do
		local many = State.p.bag[id]
		if many then
			local f = FoodList.food[id]
			card(
				f.name .. (if many > 1 then ` ×{many}` else ""),
				`{f.health} health` .. (if f.pep > 0 then `, and 15 more stamina for {f.pep // 60} minutes` else ""),
				if id == "aid" then "Use" else "Eat",
				Ui.CORAL,
				function()
					Net.ask("Snack", id)
				end
			)
		end
	end
	heading("Gear")
	if not A then
		return
	end
	for _, id in A.BAG do
		local item, out = Goods.able[id], Move.mode == id
		if not State.owns(id) then
			card(`#{id} {item.name}`, item.what .. ".", Num.cash(item.models[1].price), Ui.GREY, function()
				show("shop", item.store)
			end)
		elseif TestList.tests[id] and not State.p.lic[id] then
			card(`#{id} {item.name}`, item.what .. ". Needs a licence.", "Take test", Ui.INK, function()
				close()
				Net.ask("Quiz", id)
			end)
		else
			card(`#{id} {item.models[State.tier(id)].name}`, item.what .. ".", if out then "Put away" else "Take out", if out then Ui.GREY else Ui.TEAL, function()
				close()
				A.use(id)
			end)
		end
	end
	card("Catch log", "Every fish and animal on the island, and your biggest of each.", "Open", Ui.INK, function()
		close()
		A.log()
	end)
	local any = false
	for id, name in { cap = "Comet cap", balloon = "Star balloon", teddy = "Big teddy" } :: { [string]: string } do
		if State.p.own["pz_" .. id] then
			if not any then
				any = true
				heading("Prizes")
			end
			local on = State.p.opt["wear_" .. id] ~= false
			card(name, "From the prize booth at Comet Park.", if on then "Take off" else "Wear", if on then Ui.GREY else Ui.TEAL, function()
				State.p.opt["wear_" .. id] = not on
				show("bag")
			end)
		end
	end
end

----- the people you're playing with
Menu.phrases = { "Hello!", "Follow me", "Race you", "Nice one!", "Help!", "Over here", "Well done", "Bye!" }
draw.friends = function()
	local Players = game:GetService("Players")
	local others = 0
	heading("Say something")
	local list = {}
	for i, words in Menu.phrases do
		list[i] = { tostring(i), words }
	end
	chips(list, nil, function(i)
		close()
		Net.ask("Phrase", tonumber(i))
	end)
	heading("On the island")
	for _, p in Players:GetPlayers() do
		if p == State.player then
			continue
		end
		others += 1
		local root = p.Character and p.Character.PrimaryPart
		local d = if root then math.sqrt((root.Position.X / Config.SCALE - Move.x) ^ 2 + (root.Position.Z / Config.SCALE - Move.z) ^ 2) else nil
		card(
			p.DisplayName,
			if not d then "On the island" elseif d < 40 then "Right beside you" elseif d > 950 then `{math.floor(d / 100) / 10} km away` else `{math.floor(d / 10) * 10} m away`,
			"Go to",
			Ui.TEAL,
			function()
				close()
				Net.ask("Visit", p.UserId)
			end
		)
	end
	if others == 0 then
		note("Nobody else is here right now. Friends who join your server show up in this list.")
	end
	heading("Race friends")
	note("Pick a course, and everyone on the island gets twelve seconds to join in.")
	for _, e in Events.list do
		if e.kind == "clock" then
			card(e.name, e.text, "Race", Ui.CORAL, function()
				close()
				Net.ask("Race", e.id, "friends")
			end)
		end
	end
	heading("Pass and play")
	card("Two to four players, one device", "Take turns at the same event, and the best score wins.", "Set up", Ui.INK, function()
		close()
		if Menu.bag then
			Menu.bag.party()
		end
	end)
end

----- races and other events
local KINDS = { { "clock", "Against the clock" }, { "street", "Street races" }, { "slope", "Downhill" }, { "drift", "Drift events" }, { "tricks", "Trick runs" } }
draw.events = function()
	local kind = if type(detail) == "string" then detail else "clock"
	chips(KINDS, kind, function(k)
		show("events", k)
	end)
	for _, e in Events.list do
		if e.kind ~= kind then
			continue
		end
		local shut = e.after ~= nil and not State.p.won[e.after .. "_1"]
		local best = State.p.best[if e.kind == "slope" then e.id:sub(1, -2) else e.id]
		local words = e.text
			.. (
				if e.kind == "clock"
					then ` Gold is {Num.clock(e.marks[1][1])}.`
					elseif e.kind == "drift" or e.kind == "tricks" then ` {Num.comma(e.marks[#e.marks][1])} for a prize.`
					else ` {Num.cash(e.marks[1][2])} for first.`
			)
		if best then
			words ..= " Your best: " .. (if e.kind == "drift" or e.kind == "tricks" then Num.comma(best) else Num.clock(best)) .. "."
		end
		if e.marks[1] and State.p.won[e.id .. "_1"] then
			words ..= " Won!"
		end
		card(
			e.name,
			if shut then "Win the one before it to open this." else words,
			if shut then "Locked" else "Go",
			if shut then Ui.GREY else Ui.CORAL,
			if shut
				then nil
				else function()
					close()
					Net.ask("Race", e.id)
				end,
			74
		)
	end
end

----- licences
local papers: { [string]: boolean } = {} -- written tests passed this visit
draw.licences = function()
	note(
		`Tests are {if State.p.opt.pace == "Easy" then "3 questions, 2 right" elseif State.p.opt.pace == "Hard" then "10 questions, 9 right" else "5 questions, 4 right"} to pass, then a practical. Three faults and you try again. Change the difficulty in Settings.`
	)
	for _, id in TestList.order do
		local t = TestList.tests[id]
		local need = if id == "boat" then State.owns("boat") or State.owns("sail") else State.owns(id)
		if State.p.lic[id] then
			card(t.name, "You have this licence.", "Passed", Ui.GREEN, nil)
		elseif not need then
			card(t.name, "Buy one first, then take the test.", "Shop", Ui.GREY, function()
				show("shop", Goods.able[id].store)
			end)
		elseif t.needs and not State.p.lic[t.needs] then
			card(t.name, `You need a {TestList.tests[t.needs].name:lower()} licence first.`, "Locked", Ui.GREY, nil)
		else
			card(t.name, t.brief, if papers[id] then "Practical" else "Take test", Ui.CORAL, function()
				close()
				Net.ask(if papers[id] then "Practical" else "Quiz", id)
			end, 78)
		end
	end
end

----- stats
draw.stats = function()
	local total, count, wins = 0, 0, 0
	for _, id in Trees.order do
		total += Progress.level(id, State.p.xp[id] or 0) - 1
		count += if State.owns(id) then 1 else 0
	end
	for _ in State.p.won do
		wins += 1
	end
	local p = State.p
	local h = Move.humanoid
	local respect = Fitness.respect(p)
	for _, row in
		{
			{ "Health", if h then h.Health / h.MaxHealth * 100 else 100, "Food and first aid bring it back.", Ui.RED },
			{ "Respect", respect, `{Fitness.rank(respect)}. Licences, jobs, wins and records raise it, and every job pays more.`, Ui.GOLD },
			{ "Stamina", Fitness.get(p, "sta"), "Sprint, ride and swim to raise it. You sprint, climb and swim for longer.", Ui.TEAL },
			{ "Muscle", Fitness.get(p, "mus"), "Climb and swim to raise it. You climb faster.", Ui.TEAL },
			{ "Fat", Fitness.get(p, "fat"), "Rich food adds it and exercise burns it. You run slower, but falls hurt less.", Ui.TEAL },
			{ "Style", Fitness.style(p), "New colours, prizes, vehicles and homes raise it. You earn bigger tips.", Ui.CORAL },
		} :: { { any } }
	do
		local f = make("Frame", { BackgroundColor3 = Ui.WHITE, Size = UDim2.new(1, -4, 0, 62) }, { Ui.round(10) })
		text(row[1], 18, { AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(100, 22), Parent = f })
		local back = make("Frame", { BackgroundColor3 = Ui.SOFT, Position = UDim2.fromOffset(118, 12), Size = UDim2.new(1, -184, 0, 16), Parent = f }, { Ui.round(8), Ui.line(Ui.INK, 2) })
		make("Frame", { BackgroundColor3 = row[4], Size = UDim2.fromScale(math.clamp(row[2] / 100, 0.02, 1), 1), Parent = back }, { Ui.round(8) })
		text(tostring(math.floor(row[2] + 0.5)), 18, {
			AutomaticSize = Enum.AutomaticSize.None,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 8),
			Size = UDim2.fromOffset(44, 22),
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = f,
		})
		text(row[3], 13, {
			AutomaticSize = Enum.AutomaticSize.None,
			Position = UDim2.fromOffset(14, 33),
			Size = UDim2.new(1, -28, 0, 26),
			TextColor3 = Ui.GREY,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = f,
		}, false)
		put(f)
	end
	heading(`Overall level {total + 1}`)
	local s = State.p.stat
	local function far(m: number?): string
		local n = m or 0
		return if n >= 1000 then `{math.floor(n / 100) / 10} km` else `{math.floor(n)} m`
	end
	for _, row in
		{
			{ "Money earned", Num.cash(s.earned or 0) },
			{ "Things you can do", `{count} of {#Trees.order}` },
			{ "Prizes won", tostring(wins) },
			{ "Races won", tostring(s.wins or 0) },
			{ "Combos landed", Num.comma(s.combos or 0) },
			{ "Travelled on foot", far(s.ran) },
			{ "Ridden and skated", far(s.rode) },
			{ "Swum", far(s.swam) },
			{ "Climbed", far(s.climb) },
			{ "Train passengers carried", Num.comma(s.riders or 0) },
			{ "Meals eaten", tostring(s.ate or 0) },
			{ "Trips to first aid", tostring(s.faints or 0) },
		}
	do
		local f = make("Frame", { BackgroundColor3 = Ui.WHITE, Size = UDim2.new(1, -4, 0, 36) }, { Ui.round(8), Ui.pad(12, 0) })
		text(row[1], 16, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(0.7, 1), Parent = f }, false)
		text(row[2], 17, {
			AutomaticSize = Enum.AutomaticSize.None,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.4, 1),
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = f,
		})
		put(f)
	end
	heading("Skills")
	for _, id in Trees.order do
		local x = State.p.xp[id] or 0
		if State.owns(id) or x > 0 then
			local part = Progress.toward(id, x)
			local f = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 30) })
			text(Trees.trees[id].name, 15, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.new(0, 150, 1, 0), Parent = f })
			local back = make("Frame", { BackgroundColor3 = Ui.SOFT, Position = UDim2.new(0, 156, 0.5, -7), Size = UDim2.new(1, -230, 0, 14), Parent = f }, { Ui.round(7) })
			make("Frame", { BackgroundColor3 = Ui.TEAL, Size = UDim2.fromScale(math.clamp(part, 0.02, 1), 1), Parent = back }, { Ui.round(7) })
			text(tostring(Progress.level(id, x)), 18, {
				AutomaticSize = Enum.AutomaticSize.None,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 60, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = f,
			})
			put(f)
		end
	end
end

draw.records = function()
	note("The best from everyone who plays. Updated every few minutes.")
	local any = false
	for _, b in boards do
		if #b.rows > 0 then
			any = true
			heading(b.title)
			for i, row in b.rows do
				put(text(`{i}.  {row.name}   {if b.low then Num.clock(row.value) else Num.comma(row.value)}`, 16, nil, false))
			end
		end
	end
	if not any then
		note("Nothing here yet. Set the first one!")
	end
end

local kit = {
	put = put,
	heading = heading,
	note = note,
	chips = chips,
	card = card,
	again = function()
		local at = body.CanvasPosition
		show(open :: string, detail)
		body.CanvasPosition = at
	end,
	open = function(tab: string)
		body.CanvasPosition = Vector2.zero
		show(tab)
	end,
	hold = function(still: boolean)
		body.ScrollingEnabled = not still
	end,
}
draw.settings = function()
	Settings.draw(kit, function()
		close()
		Net.ask("Reset")
	end)
end
draw.buttons = function()
	Settings.help(kit)
end

----- opened from the world, not from a tab
draw.food = function()
	local i = tonumber(detail) or 1
	local s = FoodList.stands[i]
	local carried = 0
	for _, v in State.p.bag do
		carried += v
	end
	note(`You have {Num.cash(State.p.money)}. Your bag: {carried} of {Homes.BAG}.`)
	if s.id == "town" then
		card("Work here", JobList.shifts.dogs.text, "Start", Ui.TEAL, function()
			close()
			if Menu.bag then
				Menu.bag.work("dogs")
			end
		end)
	end
	for _, id in FoodList.menus[s.kind].menu do
		local f = FoodList.food[id]
		local h = Move.humanoid
		local hurt = h ~= nil and h.Health < h.MaxHealth - 1
		local c = card(
			f.name,
			`{f.health} health` .. (if f.pep > 0 then `, and 15 more stamina for {f.pep // 60} minutes` else "") .. (if hurt then "" else ". You’re in full health"),
			Num.cash(f.price),
			if State.p.money >= f.price then Ui.CORAL else Ui.GREY,
			function()
				Net.ask("Eat", i, id)
				close()
			end
		)
		second(c, "To go", Ui.TEAL, function()
			Net.ask("Stock", i, id)
		end)
	end
end

draw.aid = function()
	local kit = FoodList.food.aid
	card("Get patched up", "Free. Back to full health.", "Heal me", Ui.CORAL, function()
		Net.ask("Aid")
		close()
	end)
	card(kit.name, `{kit.health} health, anywhere you like. It goes in your bag.`, Num.cash(kit.price), if State.p.money >= kit.price then Ui.TEAL else Ui.GREY, function()
		Net.ask("Stock", 0, "aid")
	end)
	note("Falls, crashes and traffic hurt. Food brings your health back, and coffee, lemonade and hot chocolate give you more climbing stamina for a while.")
end

draw.ride = function()
	local any = false
	for _, id in Goods.order do
		if State.owns(id) and require(Shared.Data.Fit)[id] and id ~= "chute" then
			any = true
			card(`#{id} {Goods.able[id].models[State.tier(id)].name}`, Goods.able[id].what .. ".", if Move.ride == id then "Put away" else "Ride", if Move.ride == id then Ui.GREY else Ui.CORAL, function()
				close()
				if Move.ride == id then
					Move.off()
				else
					Net.ask("Ride", id)
				end
			end)
		end
	end
	if not any then
		note("Nothing to ride yet. A skateboard is $35 and a bike is $60. The paper round pays about $30 and needs nothing at all.")
		card("Paper round", "Five newspapers, five doors.", "Start", Ui.CORAL, function()
			close()
			Net.ask("Job", "round")
		end)
		card("Shop", "Bikes, boards and skates.", "Open", Ui.TEAL, function()
			show("shop", "wheels")
		end)
	end
end

----- a licence test
type Test = { id: string, list: { any }, need: number, i: number, picks: { number } }
local test: Test? = nil
local marked: any = nil
draw.test = function()
	local t = test
	if marked then
		heading(if marked.pass then "You passed!" else "Not this time")
		note(
			(if #marked.notes > 0 then `{marked.score} right out of {#marked.notes}. ` else "")
				.. (if marked.pass then "Now show what you can do in the practical." else "Have a read, then try again whenever you like.")
		)
		if marked.pass then
			local t = TestList.tests[marked.id]
			card(`{t.name}: practical`, t.brief .. (if t.limit then ` Speed limit {t.limit} km/h.` else ""), "Start", Ui.CORAL, function()
				close()
				Net.ask("Practical", marked.id)
			end, 96)
		end
		for i, n in marked.notes do
			local q = marked.list[i]
			card((if n.good then "@yes " else "@not ") .. (q and q.a[n.right] or ""), n.why, nil, nil, nil, 78)
		end
		button("Done", Ui.TEAL, { LayoutOrder = 999, Parent = body }, close)
		return
	end
	if not t then
		return
	end
	local q = t.list[t.i]
	note(`Question {t.i} of {#t.list}. {t.need} right to pass.`)
	put(text(q.q, 21))
	local sign = if q.sign then Pictures.signs[q.sign] else nil
	if sign then
		put(make("ImageLabel", {
			BackgroundTransparency = 1,
			Image = Pictures.id.signs,
			ImageRectOffset = Vector2.new(sign[1], sign[2]) * 256,
			ImageRectSize = Vector2.new(256, 256),
			Size = UDim2.fromOffset(130, 130),
		}))
	end
	for k, words in q.a do
		put(button(words, Ui.WHITE, { TextColor3 = Ui.INK, Size = UDim2.new(1, -4, 0, 52), TextWrapped = true }, function()
			t.picks[t.i] = k
			t.i += 1
			if t.i > #t.list then
				Net.ask("Answer", t.picks)
				note("Marking your paper…")
			else
				show("test")
			end
		end))
	end
end

-- the end of a practical
local result: any = nil
draw.result = function()
	local r = result
	local t = TestList.tests[r.id]
	heading(if r.ok then `{t.name} licence` else "Not this time")
	note(if r.ok then "Passed. It’s yours for good." else "Three faults, or one big one, and you try again. Nothing lost.")
	if #r.faults > 0 then
		note(`{#r.faults} {if #r.faults == 1 then "fault" else "faults"}: {table.concat(r.faults, ", ")}.`)
	elseif r.ok then
		note("No faults at all.")
	end
	if not r.ok then
		card("Have another go", "The written test still counts.", "Try again", Ui.CORAL, function()
			close()
			Net.ask("Practical", r.id)
		end)
	end
	put(button("Done", Ui.TEAL, {}, close))
end
function Menu.result(id: string, ok: boolean, faults: { string })
	result = { id = id, ok = ok, faults = faults }
	show("result")
end

local TITLES: { [string]: string } = { food = "What would you like?", aid = "First aid", ride = "What shall we ride?", test = "Licence test", result = "Licence test", buttons = "Buttons" }

show = function(tab: string, which: any?)
	fits()
	if tab ~= open or which ~= nil or tab == "skills" then
		detail = which
	end
	local fresh = open == nil
	open = tab
	order = 0
	Input.blocked = true
	if mapFrame then -- the island takes a moment to draw, so it's kept
		mapFrame.Parent = nil
	end
	Ui.clear(body)
	arrow = nil
	title.Text = TITLES[tab] or "Everything Alpha"
	for id, b in tabButtons do
		Ui.paint(b, if id == tab then Ui.GOLD else Ui.DARK)
		b.BackgroundTransparency = if id == tab then 0 else 1
		local edge = b:FindFirstChildOfClass("UIStroke")
		if edge then
			edge.Enabled = id == tab
		end
	end
	local plain = TITLES[tab] ~= nil
	tabs.Visible = not plain
	body.Position = if plain then UDim2.fromOffset(16, 62) else UDim2.fromOffset(150, 62)
	body.Size = if plain then UDim2.new(1, -32, 1, -76) else UDim2.new(1, -164, 1, -76)
	draw[tab]()
	foot.Text = Num.cash(State.p.money)
	if fresh then
		body.CanvasPosition = Vector2.zero
		shade.Visible = true
		panel.Visible = true
		panel.GroupTransparency = 1
		TweenService:Create(panel, Ui.FAST, { GroupTransparency = 0 }):Play()
	end
	if Input.kind == "pad" then
		GuiService:Select(body)
	end
end
Menu.show = show

local function build()
	gui = make("ScreenGui", {
		Name = "Menu",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 5,
		Parent = State.player:WaitForChild("PlayerGui"),
	})
	shade = make("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Ui.INK,
		BackgroundTransparency = 0.55,
		Size = UDim2.new(1, 0, 1, 80),
		Position = UDim2.fromOffset(0, -80),
		Visible = false,
		Selectable = false,
		Parent = gui,
	})
	shade.Activated:Connect(function(input: InputObject?) -- only outside the panel: empty space inside it doesn't close it
		if input then
			local p, at, size = input.Position, panel.AbsolutePosition, panel.AbsoluteSize
			if p.X > at.X and p.X < at.X + size.X and p.Y > at.Y and p.Y < at.Y + size.Y then
				return
			end
		end
		close()
	end)
	panel = make(
		"CanvasGroup",
		{ Active = true, BackgroundColor3 = Ui.PAPER, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(860, 560), Visible = false, Parent = gui },
		{ Ui.round(18), Ui.line(Ui.INK, 4) }
	)
	make("UIScale", { Parent = panel })
	local head = make("Frame", { BackgroundColor3 = Ui.BLUE, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 54), Parent = panel })
	title = text("Everything Alpha", 26, { AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Ui.CREAM, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(0.6, 0, 1, 0), Parent = head })
	foot = text("$0", 20, {
		AutomaticSize = Enum.AutomaticSize.None,
		TextColor3 = Ui.GOLD,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -112, 0, 0),
		Size = UDim2.new(0.3, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = head,
	})
	button("Close", Ui.PAPER, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(82, 38), Parent = head }, close)
	tabs = make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromOffset(10, 62),
		Size = UDim2.new(0, 134, 1, -72),
		Parent = panel,
	}, { Ui.list(6), Ui.pad(3, 3) })
	for i, t in TABS do
		local b = button(t[2], Ui.DARK, { Size = UDim2.new(1, -4, 0, 42), LayoutOrder = i, TextXAlignment = Enum.TextXAlignment.Left, Parent = tabs }, function()
			show(t[1])
		end)
		make("UIPadding", { PaddingLeft = UDim.new(0, 40), Parent = b })
		Ui.icon(t[3], 26, Ui.INK, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -34, 0.5, 0), Parent = b })
		tabButtons[t[1]] = b
	end
	body = make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Ui.GREY,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = panel,
		SelectionGroup = true,
	}, { Ui.list(8), Ui.pad(3, 3) })
end

local lastGear: string? = nil -- if the last thing you had out came from your bag
local function toggle() -- put away what you're on, or get the last thing back out
	if State.busy then
		Hud.say("You’re busy. Finish or quit that first.")
	elseif Move.mode == "climb" or Move.mode == "tumble" then
		return
	elseif Move.web then
		if Menu.bag then
			Menu.bag.away()
		end
	elseif Move.ride then
		lastGear = nil
		if (Move.mode == "fly" or Move.mode == "balloon" or Move.mode == "hang") and math.max(Air.height, Move.y - 8) > 12 then
			Air.off()
		else
			Move.off()
		end
	else
		local last = State.p.opt.last
		if lastGear and Menu.bag and State.owns(lastGear) then
			Menu.bag.use(lastGear)
		elseif last and State.owns(last) then
			Net.ask("Ride", last)
		else
			show("ride")
		end
	end
end

function Menu.init()
	build()
	Hud.onMenu = function(which: string?)
		if open then
			close()
		else
			show(which or "map")
		end
	end
	-- tap Ride to get on or off; hold it to choose
	local since, chosen, playing = 0, false, false
	local function choose() -- everything you can ride or take out, on a wheel
		local list: { Wheel.Item } = {}
		for _, id in Goods.order do
			local ride = require(Shared.Data.Fit)[id] ~= nil and id ~= "chute"
			local bag = Menu.bag and table.find(Menu.bag.BAG, id) ~= nil
			if (ride or bag) and State.owns(id) then
				table.insert(list, { id = id, icon = id, name = Goods.able[id].name, sub = if ride then "Ride" else "Take out" })
			end
		end
		if #list < 2 then
			show("ride")
			return
		end
		Wheel.show(list, Move.ride or (if Move.web then Move.mode else nil), function(id)
			lastGear = nil
			if id == Move.ride then
				Move.off()
			elseif Menu.bag and table.find(Menu.bag.BAG, id) then
				Menu.bag.use(id)
			else
				if Move.web and Menu.bag then
					Menu.bag.away()
					task.wait(0.4)
				end
				Net.ask("Ride", id)
			end
		end)
	end
	local function pressRide()
		if Wheel.open then
			Wheel.shut(false)
			return
		end
		if open then
			close()
			return
		end
		since, chosen, playing = os.clock(), false, Move.web
		if playing and Menu.bag then
			lastGear = if table.find(Menu.bag.BAG, Move.mode) then Move.mode else nil
		end
		local mine = since
		task.delay(0.32, function()
			if since == mine and not chosen then
				chosen = true
				if not State.busy then
					choose()
				end
			end
		end)
	end
	local function releaseRide()
		if playing and not Move.web then -- the game took this press as "Put away" or "Quit" already
			playing = false
		elseif since > 0 and not chosen then
			toggle()
		elseif Wheel.open and chosen then
			Wheel.letGo()
		end
		since = 0
	end
	Input.onPress("ride", pressRide)
	Input.onRelease("ride", releaseRide)
	Hud.rideButton.MouseButton1Down:Connect(pressRide)
	Hud.rideButton.MouseButton1Up:Connect(releaseRide)
	Input.onPress("menu", function()
		if Hud.onMenu then
			Hud.onMenu()
		end
	end)
	Net.hear("Fetch", function(what, which)
		if what == "quiz" then
			Net.ask("Quiz", which)
		end
	end)
	Net.hear("Quiz", function(id, list, need)
		test = { id = id, list = list, need = need, i = 1, picks = {} }
		marked = nil
		show("test")
	end)
	Net.hear("Marked", function(id, pass, score, notes)
		papers[id] = pass or nil :: any
		marked = { id = id, pass = pass, score = score, notes = notes, list = if test then test.list else {} }
		test = nil
		show("test")
		Fx.sound(if pass then "win" else "bad")
	end)
	Net.hear("Boards", function(b)
		boards = b
	end)
	local greeted = false
	State.watch(function(key)
		if key == nil and not greeted then
			greeted = true
			if next(State.p.own) == nil and State.p.money == 0 then
				while Title.open do
					task.wait(0.3)
				end
				Hud.big("Welcome", "You have $0 and two good legs. Press the briefcase to find work: the paper round needs nothing.")
			end
		end
		if open and open ~= "test" and open ~= "map" and key ~= "opt" and key ~= "xp" and key ~= "best" and (key ~= "stat" or open == "stats") then
			local at = body.CanvasPosition
			show(open, detail)
			body.CanvasPosition = at
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		local what, which = prompt:GetAttribute("Do"), prompt:GetAttribute("Which")
		if what == "food" then
			show("food", which)
		elseif what == "aid" then
			show("aid")
		elseif what == "store" then
			show("shop", which)
		elseif what == "licences" or what == "jobs" then
			show(what)
		elseif what == "events" then
			show("events", which)
		elseif what == "event" then
			Net.ask("Race", which)
		elseif what == "lift" then
			Net.ask("Tower", which)
		end
	end)
	local t = 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		t += dt
		if t < 0.15 then
			return
		end
		t = 0
		fits()
		ProximityPromptService.Enabled = not Input.blocked and (Move.mode == "foot" or Move.web or (Move.ride ~= nil and Move.speed < 3)) and not State.busy
		if arrow and open == "map" then
			arrow.Position = onMap(Move.x, Move.z)
			arrow.Rotation = 180 - math.deg(Move.yaw)
		end
	end)
end

return Menu
