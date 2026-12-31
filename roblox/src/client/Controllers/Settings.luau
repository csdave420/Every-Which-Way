--!strict
-- The settings page, and the page that shows what every button does.
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Options = require(Shared.Data.Options)
local Input = require(script.Parent.Input)
local Prefs = require(script.Parent.Prefs)
local State = require(script.Parent.State)
local Ui = require(script.Parent.Ui)

local Settings = {}
type Kit = {
	put: (Instance) -> any,
	heading: (string) -> (),
	note: (string) -> (),
	chips: ({ { string } }, string?, (string) -> ()) -> (),
	card: (string, string, string?, Color3?, (() -> ())?, number?) -> Frame,
	again: () -> (), -- draw the page once more, without moving it
	open: (string) -> (),
	hold: (boolean) -> (), -- stop the page scrolling while a slider moves
}
local make, text, button = Ui.make, Ui.text, Ui.button
local dragging: { (Vector3) -> () } = {} -- the slider under your finger

-- a name, a bar to drag, and a button at each end for anyone without a finger to spare
local function slider(kit: Kit, key: string, name: string, say: (number) -> string, touched: (() -> ())?)
	local o = Options.list[key]
	local low, high, step = o.low :: number, o.high :: number, o.step :: number
	local f = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 42) })
	text(name, 16, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.new(0, 118, 1, 0), Parent = f }, false)
	local value = text("", 15, {
		AutomaticSize = Enum.AutomaticSize.None,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 78, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = f,
	})
	local bar =
		make("TextButton", { Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Position = UDim2.fromOffset(162, 0), Size = UDim2.new(1, -290, 1, 0), Parent = f })
	local back = make("Frame", { BackgroundColor3 = Ui.SOFT, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 12), Parent = bar }, { Ui.round(6) })
	local fill = make("Frame", { BackgroundColor3 = Ui.TEAL, Size = UDim2.fromScale(0, 1), Parent = back }, { Ui.round(6) })
	local knob = make("Frame", { BackgroundColor3 = Ui.WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(24, 24), Parent = back }, { Ui.round(12), Ui.line(Ui.INK, 3) })
	local function show()
		local v = Prefs.get(key)
		local part = (v - low) / (high - low)
		fill.Size, knob.Position = UDim2.fromScale(part, 1), UDim2.fromScale(part, 0.5)
		value.Text = say(v)
	end
	local function to(v: number)
		v = math.clamp(math.floor((v - low) / step + 0.5) * step + low, low, high)
		if math.abs(v - Prefs.get(key)) > 0.001 then
			Prefs.set(key, v)
			show()
			if touched then
				touched()
			end
		end
	end
	for _, b in { { "-", -1, 124 }, { "+", 1, -84 } } :: { { any } } do
		button(b[1], Ui.DARK, {
			AnchorPoint = Vector2.new(if b[2] > 0 then 1 else 0, 0.5),
			Position = if b[2] > 0 then UDim2.new(1, b[3], 0.5, 0) else UDim2.new(0, b[3], 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			TextSize = 20,
			Parent = f,
		}, function()
			to(Prefs.get(key) + step * b[2])
		end)
	end
	bar.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local function drag(at: Vector3)
				to(low + math.clamp((at.X - back.AbsolutePosition.X) / math.max(1, back.AbsoluteSize.X), 0, 1) * (high - low))
			end
			kit.hold(true)
			dragging = { drag }
			drag(input.Position)
			local gone: RBXScriptConnection
			gone = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End or input.UserInputState == Enum.UserInputState.Cancel then
					gone:Disconnect()
					dragging = {}
					kit.hold(false)
				end
			end)
		end
	end)
	show()
	kit.put(f)
end

local function switch(kit: Kit, key: string, name: string)
	local on = Prefs.get(key)
	local f = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 40) })
	text(name, 16, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.new(1, -90, 1, 0), Parent = f }, false)
	button(
		if on then "On" else "Off",
		if on then Ui.TEAL else Ui.GREY,
		{ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(74, 34), TextSize = 16, Parent = f },
		function()
			Prefs.set(key, not Prefs.get(key))
			kit.again()
		end
	)
	kit.put(f)
end
local function pick(kit: Kit, key: string, words: { [string]: string }?)
	local list = {}
	for i, k in Options.list[key].list :: { string } do
		list[i] = { k, words and words[k] or k }
	end
	kit.chips(list, Prefs.get(key), function(k)
		Prefs.set(key, k)
		kit.again()
	end)
end
local function percent(v: number): string
	return `{math.floor(v * 100 + 0.5)}%`
end

local INKED = { [0] = "scenery only", "everything", "bold people", "bold rides" }
local sure = 0
function Settings.draw(kit: Kit, reset: () -> ())
	kit.heading("Comic look")
	local looks, now = {}, nil
	for i, l in Options.looks do
		looks[i] = { l[1], l[1] }
		local same = true
		for key, v in l[2] do
			same = same and math.abs(Prefs.get(key) - v) < 0.02
		end
		if same then
			now = l[1]
		end
	end
	kit.chips(looks, now, function(name)
		for _, l in Options.looks do
			if l[1] == name then
				for key, v in l[2] do
					Prefs.set(key, v)
				end
			end
		end
		kit.again()
	end)
	slider(kit, "line", "Outline", function(v)
		return INKED[math.floor(v + 0.5)]
	end)
	slider(kit, "depth", "Shadow depth", percent)
	slider(kit, "soft", "Edge softness", percent)
	slider(kit, "punch", "Contrast", percent)
	slider(kit, "sat", "Colour", percent)
	switch(kit, "shadow", "Cast shadows")

	kit.heading("Difficulty")
	pick(kit, "pace")
	local pace = Prefs.get("pace")
	kit.note(
		(
			if pace == "Easy"
				then "Experience comes twice as fast. Licence tests have 3 questions, and you need 2 right."
				elseif pace == "Hard" then "Experience comes half as fast. Licence tests have 10 harder questions, and you need 9 right."
				else "Experience comes at the normal speed. Licence tests have 5 questions, and you need 4 right."
		)
	)
	switch(kit, "hurt", "Falls and crashes hurt you")

	kit.heading("Weather, on your screen")
	slider(kit, "wind", "Wind", function(v)
		return if v < 0.6 then "light" elseif v < 1.3 then "normal" else "strong"
	end)
	kit.note("Time of day")
	pick(kit, "time")
	kit.note("Season")
	pick(kit, "year")
	kit.note("Snow on low ground")
	pick(kit, "snow", { Winter = "In winter" })

	kit.heading("Game")
	switch(kit, "sound", "Sound")
	switch(kit, "invert", "Pull back to climb when flying")

	kit.heading("Controller")
	kit.note(if UserInputService.GamepadEnabled then "Connected." else "Connect a controller by Bluetooth or cable, then press any button on it.")
	slider(kit, "look", "Look speed", percent)
	switch(kit, "flip", "Flip looking up and down")
	switch(kit, "rumble", "Vibration")
	kit.card("Buttons", "What every key and button does.", "See them", Ui.TEAL, function()
		kit.open("buttons")
	end)

	if State.player:GetAttribute("Tester") then
		kit.heading("For testing")
		kit.card("Unlock everything", "Every ride, licence and skill, with $100,000. Only testers see this. In chat, /all does the same.", "Unlock", Ui.TEAL, function()
			Net.ask("Cheat", "/all")
		end)
	end

	kit.heading("Start again")
	kit.card("Reset your whole character", "Back to $0 and level 1, with nothing bought. Your settings stay as they are.", if os.clock() < sure then "Really?" else "Reset", Ui.RED, function()
		if os.clock() < sure then
			sure = 0
			reset()
		else
			sure = os.clock() + 5
			kit.again()
		end
	end)
	if not State.saving then
		kit.note("Progress isn’t being saved in this session. Publish the game and turn on API access to save.")
	end
end

-- what each does, in the order you'd want to know it. The second and third are for keys and for a controller.
local HELP: { { string } } = {
	{ "Move, steer and aim", "W A S D", "Left stick" },
	{ "Look around", "Mouse", "Right stick" },
	{ "Jump, or the main action", "Space", "A" },
	{ "Sprint, and climb faster", "Shift", "L3 or LB" },
	{ "Get on or off. Hold to choose what to ride", "F", "D-pad up" },
	{ "Menu", "M", "D-pad right" },
	{ "Use what you’re standing by", "E", "X" },
	{ "Eat something from your bag", "H", "" },
	{ "Quit a race, a job or a test", "Backspace", "D-pad down" },
	{ "Kick or pedal", "W", "RT" },
	{ "Ride or trick mode", "T", "D-pad left" },
	{ "Balance on the back or the front", "Q, R", "LB, RB" },
	{ "Grab, flip, and spin or loop", "J, K, L", "X, Y, B" },
	{ "Special trick, once the bar is full", "U", "RT" },
	{ "Gas and brake", "W, S", "RT, LT" },
	{ "Handbrake", "Space", "B" },
	{ "Nitro or slipstream boost", "Shift", "A" },
	{ "More and less power, or up and down", "Shift, Ctrl", "RT, LT" },
	{ "Horn", "H", "L3" },
	{ "Challenge the street racer beside you", "J", "D-pad left" },
	{ "Fish from a boat, once it has stopped", "G", "X" },
	{ "Climb out of water, or down from a wall", "E, X", "X, B" },
}
function Settings.help(kit: Kit)
	local pad = Input.kind == "pad"
	kit.note("The buttons on screen change with what you’re doing, and show the key or button for each.")
	for _, h in HELP do
		local f = make("Frame", { BackgroundColor3 = Ui.WHITE, Size = UDim2.new(1, -4, 0, 38) }, { Ui.round(8), Ui.pad(12, 0) })
		text(h[1], 15, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.new(1, -220, 1, 0), Parent = f }, false)
		for i = 2, 3 do
			text(h[i], 15, {
				AutomaticSize = Enum.AutomaticSize.None,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, if i == 2 then -108 else 0, 0, 0),
				Size = UDim2.new(0, 104, 1, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = if (i == 3) == pad then Ui.INK else Ui.GREY,
				Parent = f,
			})
		end
		kit.put(f)
	end
	button("Back to settings", Ui.TEAL, { LayoutOrder = 999, Parent = kit.put(make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48) })) }, function()
		kit.open("settings")
	end)
end

UserInputService.InputChanged:Connect(function(input: InputObject)
	local drag = dragging[1]
	if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		drag(input.Position)
	end
end)

return Settings
