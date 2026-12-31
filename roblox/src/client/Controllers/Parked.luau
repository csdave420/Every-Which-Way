--!strict
-- Cars at the kerb, planes at the airfield, boats at the pier: walk up to one and get in, if you've bought that kind.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local State = require(script.Parent.State)
local Tasks = require(script.Parent.Tasks)
local Stage = require(script.Parent.Parent.Web.Stage) :: any
local Js = require(script.Parent.Parent.Web.Js) :: any

local Parked = {}
local S = Config.SCALE
local AWAY = CFrame.new(0, 9000, 0)
local WORDS = {
	car = "Drive this car",
	moto = "Ride this motorcycle",
	truck = "Drive this truck",
	plane = "Fly this plane",
	glider = "Fly this glider",
	balloon = "Take this balloon up",
	boat = "Take this motorboat",
	sail = "Sail this boat",
	sub = "Dive in this submarine",
}
-- half its length and half its width, so you can't walk or ride through it
local SOLID = { car = { 1.25, 1 }, moto = { 0.5, 0.5 }, truck = { 6, 1.25 }, plane = { 2.6, 0.9 }, glider = { 2.4, 0.7 }, balloon = { 0.01, 1.15 } }
-- what, colour, x, z, heading, height
local LIST: { { any } } = {
	{ "car", 0xf2745a, -18, 58, 0, 8 },
	{ "moto", 0xe2483d, -27, 58, 0, 8 },
	{ "truck", 0x3f7fd0, 262, 52, -1.57, 8 },
	{ "car", 0x36a398, -818, 60, 0, 8 },
	{ "car", 0xf2b53b, 775, -618, 0, 8 },
	{ "moto", 0xf2745a, 984, 322, 1.57, 8 },
	{ "car", 0xcfe0dc, 135, 1000, 3.14, 8.02 },
	{ "plane", 0xf2745a, -900, 285, 3.14, 8 },
	{ "plane", 0x36a398, -906, 330, 3.14, 8 },
	{ "glider", 0xf2b53b, 145.5, -966, 0, 262.47 },
	{ "glider", 0xf2745a, -900, -290, 0, 8 },
	{ "balloon", 0xf2745a, 905, 318, 0, 8 },
	{ "balloon", 0x36a398, 948, 362, 0, 8 },
	{ "balloon", 0x7c4c7d, 872, 372, 0, 8 },
	{ "boat", 0xf2745a, 305.4, 1140, 0, 2 },
	{ "boat", 0x36a398, 294.6, 1152, 3.14, 2 },
	{ "boat", 0xf2b53b, -418, 126, 0, 2 },
	{ "sail", 0x3f7fd0, 294.2, 1172, 0, 2 },
	{ "sail", 0xc9694a, 305.8, 1168, 0, 2 },
	{ "sub", 0xf2745a, 300, 1206.5, 1.57, 1.45 },
}
type Item = { id: string, x: number, y: number, z: number, cf: CFrame, base: BasePart, solid: Space.Mover?, gone: boolean }
local items: { Item } = {}

local function away(it: Item, gone: boolean)
	it.gone = gone
	it.base.CFrame = if gone then AWAY else it.cf
	local m = it.solid
	if m then
		m.y = if gone then -999 else it.y
	end
end

function Parked.init()
	for i, q in LIST do -- the prompts go in with everyone else's
		local id = q[1] :: string
		local reach = if id == "truck" or id == "plane" or id == "glider" then 6 else 4.5
		Js.push(Stage.spots, {
			x = q[3],
			y = q[6],
			z = q[4],
			r = reach,
			label = WORDS[id],
			on = function()
				local it = items[i]
				return it ~= nil and not it.gone
			end,
			go = function()
				if State.owns(id) then
					Net.ask("Ride", id)
				else
					Stage.G.onNeed(id)
				end
			end,
		})
	end
end

function Parked.start()
	while not State.ready or not Move.root do
		task.wait(0.5)
	end
	local folder = Instance.new("Folder")
	folder.Name = "Parked"
	folder.Parent = workspace
	for i, q in LIST do
		local id, hex = q[1] :: string, q[2] :: number
		local _, base = Tasks.dummy(id, Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256), folder)
		if base then
			local size = (SOLID :: any)[id]
			local solid = if size then Space.mover(size[1], size[2]) else nil
			local it: Item = { id = id, x = q[3], y = q[6], z = q[4], cf = CFrame.new(q[3] * S, q[6] * S, q[4] * S) * CFrame.Angles(0, q[5] + math.pi, 0), base = base, solid = solid, gone = false }
			if solid then
				solid.x, solid.z, solid.yaw = it.x, it.z, q[5]
			end
			items[i] = it
			away(it, false)
		end
		task.wait()
	end
	while true do -- once you're in one, it isn't parked any more. Another turns up when you've gone.
		task.wait(0.3)
		local best, near = nil, 60
		for _, it in items do
			local d = math.sqrt((it.x - Move.x) ^ 2 + (it.z - Move.z) ^ 2)
			if it.gone and d > 90 then
				away(it, false)
			elseif it.gone and it.id == Move.ride then
				near = 0
			elseif it.id == Move.ride and d < near then
				best, near = it, d
			end
		end
		if best and near > 0 then
			away(best, true)
		end
	end
end

return Parked
