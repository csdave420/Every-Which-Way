--!strict
-- The first thing you see: the island from the air, and where you'd like to start.
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Homes = require(Shared.Data.Homes)
local Net = require(Shared.Net)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local State = require(script.Parent.State)
local Ui = require(script.Parent.Ui)

local Title = {}
Title.open = true
local make, text, button = Ui.make, Ui.text, Ui.button
-- a place on the map, what it's called here, what there is to do, and anything you need to own first
local PLACES: { { string } } = {
	{ "skitop", "Ski Hill", "skis, snowboard, sled" },
	{ "skate", "Skate park", "skateboard, BMX" },
	{ "lake", "Frozen Lake", "ice skates" },
	{ "roof", "Skyline roof", "parachute", "chute" },
	{ "mountain", "Mountain top", "glider, Thunder Run" },
	{ "meadow", "Balloon Meadow", "hot air balloon" },
}
local gui: ScreenGui
local buttons: { { any } } = {}
local flight: RBXScriptConnection? = nil

function Title.close()
	if not Title.open then
		return
	end
	Title.open = false
	Input.blocked = false
	Move.frozen = false
	GuiService.SelectedObject = nil
	if flight then
		flight:Disconnect()
	end
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
	end
	gui:Destroy()
	if Hud.gui then
		Hud.gui.Enabled = true
	end
end

local function fly() -- round and round, high above the town
	local camera, t = workspace.CurrentCamera, 0
	flight = RunService.Heartbeat:Connect(function(dt)
		t += dt
		if camera and Move.mode == "foot" then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.FieldOfView = 50
			local a = t * 0.035 + 2.55
			camera.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 250 - 10, 92 + math.sin(t * 0.11) * 10, math.cos(a) * 250) * 3, Vector3.new(-10, 40, 0) * 3)
		end
		Input.blocked, Move.frozen = true, true
		if Hud.gui then
			Hud.gui.Enabled = false
		end
	end)
end

function Title.init()
	gui = make("ScreenGui", {
		Name = "Title",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 9,
		Parent = State.player:WaitForChild("PlayerGui"),
	})
	local shade = make("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		BackgroundColor3 = Ui.INK,
		BackgroundTransparency = 0.85,
		Size = UDim2.new(1, 0, 1, 80),
		Position = UDim2.fromOffset(0, -80),
		Parent = gui,
	})
	local holder = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(700, 300), Parent = gui })
	Ui.fit(holder)
	local plate = make(
		"Frame",
		{ BackgroundColor3 = Ui.BLUE, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(300, 170), Rotation = -2, Parent = holder },
		{ Ui.round(18), Ui.line(Ui.WHITE, 5), make("Frame", { BackgroundColor3 = Ui.BLUE, Position = UDim2.fromOffset(-9, -9), Size = UDim2.new(1, 18, 1, 18), ZIndex = 0 }, { Ui.round(24) }) }
	)
	text("Everything\nAlpha", 52, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(1, 1), TextColor3 = Ui.WHITE, TextXAlignment = Enum.TextXAlignment.Center, Parent = plate })
	local side = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(372, 272), Parent = holder })
	local first = button("Getting your things…", Ui.GOLD, { Size = UDim2.new(1, 0, 0, 62), TextSize = 24, TextColor3 = Ui.INK, Parent = side }, function()
		if State.ready then
			Fx.sound("win")
			Title.close()
			local home = State.p.opt.home
			if home and State.p.own[home] then
				Net.ask("House", "go", home)
			end
		end
	end)
	for i, p in PLACES do
		local b = button("", Ui.PAPER, {
			Position = UDim2.new(if i % 2 == 1 then 0 else 0.5, if i % 2 == 1 then 0 else 4, 0, 72 + (i - 1) // 2 * 68),
			Size = UDim2.new(0.5, -4, 0, 60),
			Parent = side,
		}, function()
			if State.ready and (not p[4] or State.owns(p[4])) then
				Title.close()
				Net.ask("Travel", p[1])
			end
		end)
		text(p[2], 18, { AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -20, 0, 22), Parent = b })
		text(p[3], 14, { Name = "Sub", AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromOffset(14, 31), Size = UDim2.new(1, -20, 0, 18), TextColor3 = Ui.GREY, Parent = b }, false)
		buttons[i] = { b, p }
	end
	local function ready()
		if not State.ready or not Title.open then
			return
		end
		local home = State.p.opt.home
		first.Text = if home and State.p.own[home] and Homes.homes[home] then "Start at home" else "Start in town"
		for _, b in buttons do
			local shut = b[2][4] ~= nil and not State.owns(b[2][4])
			b[1].BackgroundColor3 = if shut then Ui.PALE else Ui.PAPER
			b[1].Sub.Text = if shut then "you’ll need a parachute" else b[2][3]
		end
		if Input.kind == "pad" then
			GuiService:Select(side)
		end
	end
	State.watch(ready)
	ready()
	TweenService:Create(shade, TweenInfo.new(1.2), { BackgroundTransparency = 0.92 }):Play()
	fly()
	State.player:SetAttribute("Shown", true) -- the loading screen can go
end

return Title
