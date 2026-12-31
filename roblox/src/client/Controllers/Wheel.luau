--!strict
-- The ride wheel: hold the Ride button to open it, point at what you want, and let go.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Input = require(script.Parent.Input)
local State = require(script.Parent.State)
local Ui = require(script.Parent.Ui)
local Fx = require(script.Parent.Fx)

local Wheel = {}
export type Item = { id: string, icon: string, name: string, sub: string }
local make, text = Ui.make, Ui.text
local gui: ScreenGui, ring: Frame, middle: TextLabel, below: TextLabel
local items: { Item } = {}
local spots: { TextButton } = {}
local picked = 0
local now: string? = nil
local held = false -- opened by holding the button; letting go chooses
local pick: ((string) -> ())? = nil
local last = Vector2.zero
local big = 66 -- how large each one is drawn: smaller when there are a lot of them
Wheel.open = false

local function show()
	for i, b in spots do
		local on = i == picked or items[i].id == now
		b.BackgroundColor3 = if on then Ui.GOLD else Ui.BLUE
		local icon = b:FindFirstChild("Icon")
		if icon and icon:IsA("ImageLabel") then
			icon.ImageColor3 = if on then Ui.INK else Ui.WHITE
		end
		local s = if i == picked then big * 1.25 else big
		b.Size = UDim2.fromOffset(s, s)
		b.ZIndex = if i == picked then 3 else 2
	end
	local it = items[picked]
	middle.Text = if it then it.name else "Choose a ride"
	below.Text = if it then (if it.id == now then "Put away" else it.sub) elseif not held then "Tap one" elseif Input.kind == "touch" then "Slide, then let go" else "Point, then let go"
end

function Wheel.shut(take: boolean)
	if not Wheel.open then
		return
	end
	Wheel.open = false
	gui.Enabled = false
	Input.blocked = false
	local it = items[picked]
	if take and it and pick then
		pick(it.id)
	end
end
-- the button was let go. Nothing chosen yet? Stay open, so you can tap one.
function Wheel.letGo()
	if picked > 0 then
		Wheel.shut(true)
	else
		held = false
		show()
	end
end

function Wheel.show(list: { Item }, current: string?, choose: (string) -> ())
	items, now, pick, picked, held = list, current, choose, 0, true
	for _, b in spots do
		b:Destroy()
	end
	table.clear(spots)
	local r = if #list > 12 then 172 else 146
	big = math.clamp(2 * math.pi * r / #list - 3, 36, 66)
	for i, it in list do
		local a = (i - 1) / #list * math.pi * 2
		local b = make("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, math.sin(a) * r, 0.5, -math.cos(a) * r),
			Size = UDim2.fromOffset(big, big),
			Text = "",
			BackgroundColor3 = Ui.BLUE,
			AutoButtonColor = false,
			Parent = ring,
		}, { Ui.round(40), Ui.line(Ui.WHITE, 3), Ui.icon(it.icon, 10, Ui.WHITE, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.68, 0.68) }) })
		b.Activated:Connect(function()
			picked = i
			Wheel.shut(true)
		end)
		b.MouseEnter:Connect(function()
			picked = i
			show()
		end)
		spots[i] = b
	end
	Wheel.open = true
	Input.blocked = true
	gui.Enabled = true
	last = UserInputService:GetMouseLocation()
	show()
	Ui.pop(ring)
	Fx.sound("click")
end

local function aim(x: number, y: number, dead: number)
	local n = 0
	if math.sqrt(x * x + y * y) > dead then
		local a = math.atan2(x, y) % (2 * math.pi)
		n = math.floor(a / (2 * math.pi / #items) + 0.5) % #items + 1
	end
	if n ~= picked and (n > 0 or held) then
		picked = n
		Fx.sound("tick", 1.4, 0.5)
		show()
	end
end

function Wheel.init()
	gui = make("ScreenGui", {
		Name = "Wheel",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 7,
		Enabled = false,
		Parent = State.player:WaitForChild("PlayerGui"),
	})
	local shade = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.5, Position = UDim2.fromOffset(0, -80), Size = UDim2.new(1, 0, 1, 80), Selectable = false, Parent = gui })
	shade.Activated:Connect(function()
		Wheel.shut(false)
	end)
	ring = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(410, 410), Parent = gui })
	Ui.fit(ring)
	local hub = make(
		"Frame",
		{ BackgroundColor3 = Ui.PAPER, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(170, 170), Parent = ring },
		{ Ui.round(85), Ui.line(Ui.INK, 3) }
	)
	middle =
		text("", 20, { AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromScale(0.08, 0.2), Size = UDim2.fromScale(0.84, 0.34), TextXAlignment = Enum.TextXAlignment.Center, Parent = hub })
	below = text("", 14, {
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromScale(0.1, 0.54),
		Size = UDim2.fromScale(0.8, 0.28),
		TextColor3 = Ui.GREY,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = hub,
	}, false)
	local stick = Vector2.zero
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if not Wheel.open then
			return
		end
		if input.KeyCode == Enum.KeyCode.Thumbstick1 or input.KeyCode == Enum.KeyCode.Thumbstick2 then
			stick = Vector2.new(input.Position.X, input.Position.Y)
			if stick.Magnitude > 0.5 then
				aim(stick.X, stick.Y, 0.5)
			end
		elseif input.UserInputType == Enum.UserInputType.Touch and held then -- sliding a thumb out from the Ride button
			local d = Vector2.new(input.Position.X, input.Position.Y) - last
			aim(d.X, -d.Y, 24)
		end
	end)
	RunService.Heartbeat:Connect(function()
		if Wheel.open and held and Input.kind == "keys" then
			local mouse = UserInputService:GetMouseLocation()
			if (mouse - last).Magnitude > 14 then -- only once it's been moved
				last = Vector2.new(-1e4, 0)
				local d = mouse - workspace.CurrentCamera.ViewportSize / 2
				aim(d.X, -d.Y, 60)
			end
		end
	end)
end

return Wheel
