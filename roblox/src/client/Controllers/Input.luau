--!strict
-- Sticks, keys, controllers and on-screen buttons, turned into the same few actions whatever you're holding.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Input = {}
local K = Enum.KeyCode

-- action = { keys, controller buttons }
local MAP: { [string]: { { Enum.KeyCode } } } = {
	jump = { { K.Space }, { K.ButtonA } },
	sprint = { { K.LeftShift }, { K.ButtonL3, K.ButtonL1 } },
	ride = { { K.F }, { K.DPadUp } },
	menu = { { K.M }, { K.DPadRight } },
	trick = { { K.T }, { K.DPadLeft } },
	push = { { K.W, K.Up }, { K.ButtonR2 } },
	back = { { K.Q }, { K.ButtonL1 } },
	front = { { K.R }, { K.ButtonR1 } },
	grab = { { K.J, K.One }, { K.ButtonX } },
	flip = { { K.K, K.Two }, { K.ButtonY } },
	loop = { { K.L, K.Three }, { K.ButtonB } },
	special = { { K.U, K.Four, K.LeftShift }, { K.ButtonR2 } },
	gas = { {}, { K.ButtonR2 } },
	brake = { {}, { K.ButtonL2 } },
	hand = { { K.Space }, { K.ButtonB, K.ButtonX } },
	boost = { { K.LeftShift }, { K.ButtonA } },
	more = { { K.LeftShift }, { K.ButtonR2, K.ButtonR1 } },
	less = { { K.LeftControl, K.C }, { K.ButtonL2, K.ButtonL1 } },
	stunt = { { K.Space }, { K.ButtonA } },
	open = { { K.Space }, { K.ButtonA } },
	flare = { { K.Space }, { K.ButtonA } },
	hoist = { { K.Space }, { K.ButtonA } },
	drop = { { K.X }, { K.ButtonB } },
	out = { { K.E }, { K.ButtonX } },
	rod = { { K.G }, { K.ButtonX } },
	sonar = { { K.E }, { K.ButtonX } },
	heal = { { K.H }, {} },
	horn = { { K.H }, { K.ButtonL3 } },
	dare = { { K.J }, { K.DPadLeft } },
	quit = { { K.Backspace }, { K.DPadDown } },
}
Input.MAP = MAP

Input.x, Input.y = 0, 0 -- stick: right and forward, from -1 to 1
Input.lookX, Input.lookY = 0, 0 -- right stick
Input.blocked = false -- a menu is open
Input.kind = "keys" -- "keys", "pad" or "touch"
local down: { [string]: number } = {} -- how many buttons hold an action down
local hits: { [string]: boolean } = {} -- pressed since the last frame
local live: { [string]: boolean } = {} -- same, read by this frame's code
local ups: { [string]: (() -> ())? } = {}
local presses: { [string]: { () -> () } } = {}

local actionsFor: { [Enum.KeyCode]: { string } } = {}
for action, sets in MAP do
	for _, set in sets do
		for _, key in set do
			actionsFor[key] = actionsFor[key] or {}
			table.insert(actionsFor[key], action)
		end
	end
end

function Input.press(action: string)
	down[action] = (down[action] or 0) + 1
	hits[action] = true
	for _, fn in presses[action] or {} do
		task.spawn(fn)
	end
end
function Input.release(action: string)
	down[action] = math.max(0, (down[action] or 0) - 1)
	local fn = ups[action]
	if fn then
		task.spawn(fn)
	end
end
function Input.down(action: string): boolean
	return not Input.blocked and (down[action] or 0) > 0
end
function Input.hit(action: string): boolean
	return not Input.blocked and live[action] == true
end
function Input.eat(action: string) -- so one press isn't used twice
	live[action] = nil
end
function Input.onPress(action: string, fn: () -> ())
	presses[action] = presses[action] or {}
	table.insert(presses[action], fn)
end
function Input.onRelease(action: string, fn: () -> ())
	ups[action] = fn
end

-- the games' own buttons, which change from moment to moment: { action, key, controller button }
local extra: { string } = {}
function Input.bind(list: { { any } })
	for _, action in extra do
		for _, set in MAP[action] do
			for _, key in set do
				local at = table.find(actionsFor[key], action)
				if at then
					table.remove(actionsFor[key], at)
				end
			end
		end
	end
	table.clear(extra)
	for _, b in list do
		MAP[b[1]] = { if b[2] then { b[2] } else {}, if b[3] then { b[3] } else {} }
		for _, key in { b[2], b[3] } do
			actionsFor[key] = actionsFor[key] or {}
			table.insert(actionsFor[key], b[1])
		end
		table.insert(extra, b[1])
	end
end
function Input.letGo(prefix: string) -- nothing with this prefix is held any more
	for action in down do
		if action:sub(1, #prefix) == prefix then
			down[action] = 0
		end
	end
end

-- what to call a button in a hint
local PAD: { [Enum.KeyCode]: string } = {
	[K.ButtonA] = "A",
	[K.ButtonB] = "B",
	[K.ButtonX] = "X",
	[K.ButtonY] = "Y",
	[K.ButtonL1] = "LB",
	[K.ButtonR1] = "RB",
	[K.ButtonL2] = "LT",
	[K.ButtonR2] = "RT",
	[K.ButtonL3] = "L3",
	[K.ButtonR3] = "R3",
	[K.DPadUp] = "D-pad ↑",
	[K.DPadDown] = "D-pad ↓",
	[K.DPadLeft] = "D-pad ←",
	[K.DPadRight] = "D-pad →",
}
local WORDS: { [Enum.KeyCode]: string } = { [K.LeftShift] = "Shift", [K.LeftControl] = "Ctrl", [K.Space] = "Space", [K.Backspace] = "Backspace" }
function Input.label(action: string): string
	local set = MAP[action]
	local key = if Input.kind == "pad" then set[2][1] else set[1][1]
	return if not key then "" else PAD[key] or WORDS[key] or key.Name
end

local controls: any = nil
local function kindOf(t: Enum.UserInputType)
	local kind = if t == Enum.UserInputType.Touch then "touch" elseif t.Name:sub(1, 7) == "Gamepad" then "pad" elseif t == Enum.UserInputType.Keyboard or t.Name:sub(1, 5) == "Mouse" then "keys" else nil
	if kind and kind ~= Input.kind then
		Input.kind = kind
		if Input.onKind then
			Input.onKind()
		end
	end
end
Input.onKind = nil :: (() -> ())?

-- called once at the start of every frame
function Input.frame()
	local move = if controls then controls:GetMoveVector() else Vector3.zero
	if Input.blocked then
		move = Vector3.zero
	end
	Input.x, Input.y = math.clamp(move.X, -1, 1), math.clamp(-move.Z, -1, 1)
	live, hits = hits, live
	table.clear(hits)
end

function Input.init()
	UserInputService.InputBegan:Connect(function(input: InputObject)
		kindOf(input.UserInputType)
		if UserInputService:GetFocusedTextBox() then
			return
		end
		for _, action in actionsFor[input.KeyCode] or {} do
			Input.press(action)
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		for _, action in actionsFor[input.KeyCode] or {} do
			Input.release(action)
		end
	end)
	UserInputService.LastInputTypeChanged:Connect(kindOf)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		if input.KeyCode == K.Thumbstick2 then
			local p = input.Position
			Input.lookX = if math.abs(p.X) > 0.15 then p.X else 0
			Input.lookY = if math.abs(p.Y) > 0.15 then p.Y else 0
		end
	end)
	UserInputService.WindowFocusReleased:Connect(function()
		table.clear(down)
	end)
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		Input.kind = "touch"
	end
end

function Input.start()
	local scripts = Players.LocalPlayer:WaitForChild("PlayerScripts")
	local module = scripts:WaitForChild("PlayerModule", 20)
	if module then
		controls = (require(module) :: any):GetControls()
	end
end

return Input
