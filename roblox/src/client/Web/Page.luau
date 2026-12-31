--!nonstrict
-- Turns the web game's cards into Roblox screens. It understands the handful of tags those cards use, and gives back
-- pieces the translated code can find, change and listen to, the way it did in a browser.
local GuiService = game:GetService("GuiService")
local Client = script.Parent.Parent
local Fx = require(Client.Controllers.Fx)
local Input = require(Client.Controllers.Input)
local Ui = require(Client.Controllers.Ui)
local Js = require(script.Parent.Js)
local Stage = require(script.Parent.Stage)
local Page = {}
local make, G = Ui.make, Stage.G

Page.ICON = setmetatable({
	golf = "⛳",
	putt = "⛳",
	soccer = "⚽",
	hoops = "🏀",
	football = "🏈",
	baseball = "⚾",
	disc = "🥏",
	archery = "🏹",
	hunt = "🦌",
	fair = "🎡",
	bungee = "🪂",
	fish = "🎣",
	food = "🍔",
	train = "🚆",
}, {
	__index = function()
		return "★"
	end,
})

----- reading the page
type Node = any
local EMPTY = { br = true, input = true, i_ = true }
local function decode(s: string): string
	return (s:gsub("&amp;", "&"):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&nbsp;", " "))
end
local function parse(html: string, root: Node)
	local at, open = 1, root
	while at <= #html do
		local a, b, slash, tag, rest = html:find("<(/?)([%a%d]+)([^>]*)>", at)
		if not a then
			a = #html + 1
		end
		local words = html:sub(at, a - 1)
		if words ~= "" then
			table.insert(open.kids, { words = decode(words), up = open })
		end
		if not b then
			break
		end
		if slash == "/" then
			local n = open
			while n and n.tag ~= tag do
				n = n.up
			end
			if n and n.up then
				open = n.up
			end
		else
			local n = { tag = tag, up = open, kids = {}, at = {}, has = {} }
			for k, v in rest:gmatch('([%w%-]+)="([^"]*)"') do
				n.at[k] = decode(v)
			end
			for word in rest:gsub('"[^"]*"', ""):gmatch("%f[%w]([%a%-]+)%f[^%w%-]") do
				if n.at[word] == nil then
					n.at[word] = ""
				end
			end
			for c in (n.at.class or ""):gmatch("%S+") do
				n.has[c] = true
			end
			table.insert(open.kids, n)
			if not EMPTY[tag] and rest:sub(-1) ~= "/" then
				open = n
			end
		end
		at = b + 1
	end
end
local INLINE = { b = true, span = true, small = true, br = true, i = true, output = true }

-- the words inside something, with bold and small kept
local function rich(n: Node): string
	if n.words then
		return (n.words:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
	end
	if n.tag == "br" then
		return "\n"
	end
	local out = {}
	for i, kid in n.kids do
		out[i] = rich(kid)
	end
	local s = table.concat(out)
	if n.hidden then
		return ""
	elseif n.tag == "b" then
		return `<b>{s}</b>`
	elseif n.tag == "small" then
		return `<font size="13">{s}</font>`
	end
	return s
end
local function plain(n: Node): string
	if n.words then
		return n.words
	end
	local out = {}
	for i, kid in n.kids do
		out[i] = plain(kid)
	end
	return table.concat(out)
end

----- the pieces the game's code holds
local root: Node = nil -- the card that's open
local press: (Node) -> ()
local draw: (Node, Instance, number) -> ()
local wrap: (Node?) -> any

local function find(n: Node, test: (Node) -> boolean, out: { Node })
	for _, kid in n.kids or {} do
		if kid.tag then
			if test(kid) then
				table.insert(out, kid)
			end
			find(kid, test, out)
		end
	end
end
local function matches(one: string): (Node) -> boolean
	local id, class, attr = one:match("^#([%w_%-]+)$"), one:match("^%.([%w_%-]+)$"), one:match("^%[([%w_%-]+)%]$")
	return function(n)
		if id then
			return n.at.id == id
		elseif class then
			return n.has[class] == true
		elseif attr then
			return n.at[attr] ~= nil
		end
		return n.tag == one
	end
end
local function select(from: Node, query: string): { Node }
	local now = { from }
	for part in query:gmatch("%S+") do
		local out = {}
		for _, n in now do
			find(n, matches(part), out)
		end
		now = out
	end
	return now
end
local function refresh(n: Node) -- something changed: rewrite the nearest thing that shows words
	local o = n
	while o do
		if o.label then
			o.label.Text = rich(o)
			o.label.Visible = o.label.Text ~= "" or o.tag ~= "p"
			return
		end
		o = o.up
	end
end
local function restyle(n: Node)
	if n.gui and n.tag == "button" then
		local on = n.has.on
		local quiet = n.has.quiet or not n.has.btn
		Ui.paint(n.gui, if n.off then Ui.GREY elseif on then Ui.BLUE elseif quiet then Ui.SOFT else Ui.CORAL)
		n.gui.AutoButtonColor = not n.off
	end
end
local METHODS = {}
function METHODS.querySelector(e, q: string)
	return wrap(select(e._, q)[1])
end
function METHODS.querySelectorAll(e, q: string)
	local out = {}
	for i, n in select(e._, q) do
		out[i - 1] = wrap(n)
	end
	return out
end
function METHODS.closest(e, tag: string)
	local n = e._
	while n and n.tag ~= tag do
		n = n.up
	end
	return wrap(n)
end
function METHODS.contains(e, other)
	local n = other._
	while n and n ~= e._ do
		n = n.up
	end
	return n ~= nil
end
function METHODS.focus() end
local proxies = setmetatable({}, { __mode = "k" })
local Element = {}
Element.__index = function(e, k)
	local n = rawget(e, "_")
	if METHODS[k] then
		return METHODS[k]
	elseif k == "dataset" then
		local d = {}
		for name, v in n.at do
			local short = name:match("^data%-(.+)$")
			if short then
				d[short] = v
			end
		end
		return setmetatable({}, {
			__index = d,
			__newindex = function(_, name, v)
				n.at["data-" .. name] = v
			end,
		})
	elseif k == "textContent" then
		return plain(n)
	elseif k == "value" then
		return n.value
	elseif k == "nextElementSibling" then
		local list = n.up.kids
		for i = (table.find(list, n) or 0) + 1, #list do
			if list[i].tag then
				return wrap(list[i])
			end
		end
		return nil
	elseif k == "classList" then
		return {
			toggle = function(_, name: string, on: boolean?)
				if on == nil then
					on = not n.has[name]
				end
				if (n.has[name] == true) ~= on then
					n.has[name] = if on then true else nil
					restyle(n)
				end
			end,
			contains = function(_, name: string)
				return n.has[name] == true
			end,
			add = function(_, name: string)
				n.has[name] = true
				restyle(n)
			end,
			remove = function(_, name: string)
				n.has[name] = nil
				restyle(n)
			end,
		}
	elseif k == "style" then
		return {}
	elseif k == "disabled" then
		return n.off == true
	end
	return n[k]
end
Element.__newindex = function(e, k, v)
	local n = rawget(e, "_")
	if k == "textContent" or k == "innerHTML" or (k == "value" and n.tag ~= "input") then
		n.kids = {}
		if k == "innerHTML" then
			parse(v, n)
		else
			table.insert(n.kids, { words = Js.S(v), up = n })
		end
		if n.gui and n.tag == "button" then
			n.gui.Text = plain(n)
		elseif n.box then
			Ui.clear(n.box)
			for i, kid in n.kids do
				if kid.tag then
					draw(kid, n.box, i)
				end
			end
		else
			refresh(n)
		end
	elseif k == "value" then
		n.value = math.clamp(tonumber(v) or 0, n.low, n.high)
		if n.slide then
			n.slide()
		end
	elseif k == "disabled" then
		n.off = v
		restyle(n)
	elseif k == "hidden" then
		n.hidden = v
		refresh(n)
	else
		n[k] = v
	end
end
wrap = function(n: Node?): any
	if not n then
		return nil
	end
	local e = proxies[n]
	if not e then
		e = setmetatable({ _ = n }, Element)
		proxies[n] = e
	end
	return e
end

press = function(n: Node)
	local target = wrap(n)
	local at = n
	while at do
		if at.onclick then
			at.onclick({ target = target })
			return
		end
		at = at.up
	end
end

----- drawing it
local function row(parent: Instance, order: number, props: any?): any
	local f = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, Parent = parent })
	for k, v in props or {} do
		f[k] = v
	end
	return f
end
local function words(n: Node, parent: Instance, order: number, size: number, bold: boolean, props: any?): TextLabel
	local label = Ui.text(rich(n), size, { RichText = true, LayoutOrder = order, Parent = parent }, bold)
	for k, v in props or {} do
		(label :: any)[k] = v
	end
	n.label = label
	return label
end
local function flow(parent: Instance, order: number): any
	local f = row(parent, order)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Wraps = true,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = f,
	})
	return f
end
local function button(n: Node, parent: Instance, order: number)
	local b = Ui.button(plain(n), Ui.CORAL, { Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order, Parent = parent }, function()
		if not n.off then
			press(n)
		end
	end)
	Ui.pad(16, 0).Parent = b
	n.gui = b
	restyle(n)
end
local function columns(n: Node, parent: Instance, order: number, fill: boolean) -- picture, words, then a button
	local f = row(parent, order, { BackgroundTransparency = if fill then 0 else 1, BackgroundColor3 = Ui.SOFT })
	Ui.pad(if fill then 12 else 2, if fill then 10 else 6).Parent = f
	if fill then
		Ui.round(12).Parent = f
	end
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Parent = f,
	})

	local buttons = 0
	for _, kid in n.kids do
		if kid.tag == "button" then
			buttons += 1
		end
	end
	for i, kid in n.kids do
		if kid.words and kid.words:match("%S") then
			Ui.text(kid.words, 26, { Size = UDim2.fromOffset(36, 36), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = i, Parent = f })
		elseif kid.tag == "div" then
			for _, q in kid.kids do -- a name on its own line, then what it is
				if q.tag == "b" and not q.broken then
					q.broken = true
					local after = table.find(kid.kids, q) or 0
					if kid.kids[after + 1] then
						table.insert(kid.kids, after + 1, { tag = "br", up = kid, kids = {}, at = {}, has = {} })
					end
					break
				end
			end
			words(kid, f, i, 16, false, { Size = UDim2.new(1, -46 - buttons * 118, 0, 0) })
		elseif kid.tag == "button" then
			button(kid, f, i)
		elseif kid.tag then
			draw(kid, f, i)
		end
	end
end
local function slider(n: Node, parent: Instance, order: number)
	local f = row(parent, order, { Size = UDim2.new(1, 0, 0, 44), AutomaticSize = Enum.AutomaticSize.None })
	local label, input, output
	for _, kid in n.kids do
		if kid.tag == "span" then
			label = kid
		elseif kid.tag == "input" then
			input = kid
		elseif kid.tag == "output" then
			output = kid
		end
	end
	words(label, f, 1, 15, true, { Size = UDim2.new(0, 110, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
	words(output, f, 3, 15, true, { Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(1, -70, 0, 0), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right })
	local track = make("TextButton", {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Ui.SOFT,
		Position = UDim2.new(0, 116, 0.5, -7),
		Size = UDim2.new(1, -196, 0, 14),
		Parent = f,
	}, { Ui.round(7) })
	local fill = make("Frame", { BackgroundColor3 = Ui.TEAL, Size = UDim2.fromScale(0.5, 1), Parent = track }, { Ui.round(7) })
	local knob = make(
		"Frame",
		{ BackgroundColor3 = Ui.CORAL, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(28, 28), Position = UDim2.fromScale(0.5, 0.5), Parent = track },
		{ Ui.round(14), Ui.line(Ui.WHITE, 3) }
	)
	input.low, input.high = tonumber(input.at.min) or 0, tonumber(input.at.max) or 1
	local by = tonumber(input.at.step) or 1
	input.value = tonumber(input.at.value) or input.low
	input.slide = function()
		local u = (input.value - input.low) / math.max(1e-6, input.high - input.low)
		fill.Size, knob.Position = UDim2.fromScale(u, 1), UDim2.fromScale(u, 0.5)
	end
	input.slide()
	local function set(v: number)
		v = input.low + math.floor((v - input.low) / by + 0.5) * by
		v = math.clamp(v, input.low, input.high)
		if v ~= input.value then
			input.value = v
			input.slide()
			local at = input
			while at do
				if at.oninput then
					at.oninput({ target = wrap(input) })
					break
				end
				at = at.up
			end
		end
	end
	local held = false
	local function drag(p: Vector3)
		set(input.low + math.clamp((p.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1) * (input.high - input.low))
	end
	track.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			held = true
			drag(i.Position)
		elseif i.KeyCode == Enum.KeyCode.DPadRight or i.KeyCode == Enum.KeyCode.Right then
			set(input.value + by * 4)
		elseif i.KeyCode == Enum.KeyCode.DPadLeft or i.KeyCode == Enum.KeyCode.Left then
			set(input.value - by * 4)
		end
	end)
	local service = game:GetService("UserInputService")
	local a = service.InputChanged:Connect(function(i: InputObject)
		if held and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			drag(i.Position)
		end
	end)
	local b = service.InputEnded:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			held = false
		end
	end)
	track.Destroying:Connect(function()
		a:Disconnect()
		b:Disconnect()
	end)
end
local function typing(n: Node, parent: Instance, order: number) -- a name to type
	local f = row(parent, order, { Size = UDim2.new(1, 0, 0, 42), AutomaticSize = Enum.AutomaticSize.None })
	local input
	for _, kid in n.kids do
		if kid.tag == "span" then
			words(kid, f, 1, 15, true, { Size = UDim2.new(0, 110, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
		elseif kid.tag == "input" then
			input = kid
		end
	end
	input.low, input.high = 0, 0
	input.value = input.at.value or ""
	local box = make("TextBox", {
		Text = input.value,
		TextSize = 17,
		FontFace = Ui.BOLD,
		TextColor3 = Ui.INK,
		BackgroundColor3 = Ui.WHITE,
		ClearTextOnFocus = false,
		Position = UDim2.fromOffset(116, 0),
		Size = UDim2.new(1, -120, 1, 0),
		Parent = f,
	}, { Ui.round(10), Ui.line(Ui.SOFT, 2) })
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local text = box.Text:gsub('[<>&"]', ""):sub(1, 14)
		if text ~= box.Text then
			box.Text = text
			return
		end
		input.value = text
		local at = input
		while at do
			if at.oninput then
				at.oninput({ target = wrap(input) })
				break
			end
			at = at.up
		end
	end)
end
local function grid(n: Node, parent: Instance, order: number)
	local across = tonumber((n.at.style or ""):match("%-%-n:(%d+)")) or 11
	local down = math.ceil(#n.kids / across)
	local f = row(parent, order, { Size = UDim2.new(1, 0, 0, down * 32), AutomaticSize = Enum.AutomaticSize.None })
	for i, kid in n.kids do
		local col, line = (i - 1) % across, (i - 1) // across
		local wide = if col == 0 then 1.7 else 1
		local x = if col == 0 then 0 else (0.7 + col) / (across + 0.7)
		local head = kid.has and kid.has.h
		local cell = Ui.text(plain(kid), 15, {
			AutomaticSize = Enum.AutomaticSize.None,
			TextWrapped = false,
			Position = UDim2.new(x, 1, 0, line * 32 + 1),
			Size = UDim2.new(wide / (across + 0.7), -2, 0, 30),
			BackgroundTransparency = 0,
			BackgroundColor3 = if head then Ui.INK elseif kid.has and kid.has.u then Color3.fromRGB(190, 228, 200) elseif kid.has and kid.has.o then Color3.fromRGB(248, 205, 192) else Ui.SOFT,
			TextColor3 = if head then Ui.WHITE else Ui.INK,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = f,
		})
		Ui.round(5).Parent = cell
	end
end
local function target(n: Node, parent: Instance, order: number) -- a target with your arrows in it
	local f = row(parent, order, { Size = UDim2.new(1, 0, 0, 170), AutomaticSize = Enum.AutomaticSize.None })
	for i, kid in n.kids do
		if kid.tag == "circle" then
			local x, y, r = tonumber(kid.at.cx) or 0, tonumber(kid.at.cy) or 0, tonumber(kid.at.r) or 1
			local fill = tonumber((kid.at.fill or "#ffffff"):sub(2), 16) or 0xffffff
			make("Frame", {
				BackgroundColor3 = Color3.fromRGB(fill // 65536, fill // 256 % 256, fill % 256),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, x * 2.5, 0.5, y * 2.5),
				Size = UDim2.fromOffset(r * 5, r * 5),
				ZIndex = i,
				Parent = f,
			}, { Ui.round(999), Ui.line(Ui.INK, 1) })
		end
	end
end
draw = function(n: Node, parent: Instance, order: number)
	local tag, has = n.tag, n.has
	if not tag then
		if n.words:match("%S") then
			words(n, parent, order, 16, false)
		end
	elseif tag == "h3" then
		words(n, parent, order, 19, true)
	elseif tag == "p" then
		local style = n.at.style or ""
		words(n, parent, order, tonumber(style:match("font%-size:(%d+)px")) or 16, style:find("font%-weight:[79]") ~= nil, if style:find("var%(%-%-red%)") then { TextColor3 = Ui.RED } else nil)
	elseif tag == "button" then
		button(n, parent, order)
	elseif tag == "label" then
		if has.nm then
			typing(n, parent, order)
		else
			slider(n, parent, order)
		end
	elseif has.card then
		columns(n, parent, order, true)
	elseif has.row1 then
		columns(n, parent, order, false)
	elseif tag == "svg" then
		target(n, parent, order)
	elseif has.card9 then
		grid(n, parent, order)
	elseif has.pat then -- somebody's patience, running out
		local back = make("Frame", { BackgroundColor3 = Ui.SOFT, Size = UDim2.new(1, 0, 0, 10), LayoutOrder = order, Parent = parent }, { Ui.round(5) })
		local bar = make("Frame", { BackgroundColor3 = Ui.GOLD, Size = UDim2.fromScale(1, 1), Parent = back }, { Ui.round(5) })
		local secs = tonumber((n.at.style or ""):match("%-%-s:([%d%.]+)")) or 20
		game:GetService("TweenService"):Create(bar, TweenInfo.new(secs, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
	elseif has.chips or has.acts then
		local f = flow(parent, order)
		n.box = f
		for i, kid in n.kids do
			if kid.tag then
				draw(kid, f, i)
			end
		end
	elseif INLINE[tag] then
		words(n, parent, order, 16, tag == "b")
	else
		local f = row(parent, order)
		Ui.list(8).Parent = f
		n.box = f
		for i, kid in n.kids do
			draw(kid, f, i)
		end
	end
end

----- opening and closing
local gui: ScreenGui, sheet: Frame, title: TextLabel, body: ScrollingFrame, cross: TextButton
Page.closable = true
local function build()
	gui = make("ScreenGui", {
		Name = "Page",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 6,
		Enabled = false,
		Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"),
	})
	sheet = make(
		"Frame",
		{ BackgroundColor3 = Ui.PAPER, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(640, 460), Parent = gui },
		{ Ui.round(18), Ui.line(Ui.INK, 3) }
	)
	title = Ui.text(
		"",
		26,
		{ Position = UDim2.fromOffset(20, 12), Size = UDim2.new(1, -140, 0, 40), AutomaticSize = Enum.AutomaticSize.None, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd, Parent = sheet }
	)
	cross = Ui.button("Close", Ui.INK, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(92, 40), Parent = sheet }, function()
		Page.close()
	end)
	body = make("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(20, 62),
		Size = UDim2.new(1, -32, 1, -76),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Ui.INK,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = sheet,
	}, { Ui.list(10), make("UIPadding", { PaddingRight = UDim.new(0, 12), PaddingBottom = UDim.new(0, 8) }) })
	Ui.fit(sheet)
	Page.gui = gui
end
local function fit()
	local size = Ui.room(gui)
	local k = Ui.scale
	sheet.Size = UDim2.fromOffset(math.min(660, (size.X - 24) / k), math.min(560, (size.Y - 20) / k))
end

function Page.open(name: string, html: string, o: any?): any
	if not gui then
		build()
	end
	Ui.clear(body)
	root = { tag = "root", kids = {}, at = {}, has = {} }
	parse(html, root)
	title.Text = name
	Page.closable = not (o and o.close == false)
	cross.Visible = Page.closable
	for i, kid in root.kids do
		draw(kid, body, i)
	end
	body.CanvasPosition = Vector2.zero
	fit()
	gui.Enabled = true
	Input.blocked, G.paused = true, true
	Ui.pop(sheet)
	Fx.sound("click")
	if Input.kind == "pad" then
		for _, d in body:GetDescendants() do
			if d:IsA("TextButton") and d.Text ~= "" then
				GuiService.SelectedObject = d
				break
			end
		end
	end
	return wrap(root)
end
function Page.close()
	if gui and gui.Enabled then
		gui.Enabled = false
		root = nil
		Input.blocked, G.paused = false, false
		GuiService.SelectedObject = nil
		if Page.onClose then
			Page.onClose()
		end
	end
end
Page.onClose = nil
function Page.isOpen(): boolean
	return gui ~= nil and gui.Enabled
end

-- what the translated code calls `document`
Js.document = {
	querySelector = function(q: string)
		return if root then wrap(select(root, q)[1]) else nil
	end,
	body = { classList = {
		contains = function(_, name: string)
			return name == "touch" and Input.kind == "touch"
		end,
	} },
	createElement = function()
		return {}
	end,
}
return Page
