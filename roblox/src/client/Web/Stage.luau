--!nonstrict
-- The web game's idea of the player: where you are, what you're pressing, and the figure that acts out each pose.
-- The controller called Arcade keeps this in step with your real character.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Client = script.Parent.Parent
local State = require(Client.Controllers.State)
local Js = require(script.Parent.Js)
local Models = require(script.Parent.Games.Models)
local Three = require(script.Parent.Three)
local Stage = {}
local vec = Three.Vector3.new
local function nothing() end

local G = {
	t = 0,
	mode = "foot",
	p = vec(-40, Config.BASE, 69),
	vel = vec(),
	yaw = math.pi,
	gear = nil,
	veh = nil,
	near = nil,
	target = nil,
	shake = 0,
	ground = true,
	paused = false,
	cam = { yaw = math.pi, pitch = 0.22, zoom = 1, free = 0 },
	inp = { x = 0, y = 0, b = {}, hit = {} },
	say = nothing,
	big = nothing,
	sfx = nothing,
	pay = nothing,
	onHit = nothing,
	onHurt = nothing,
	onTeleport = nothing,
	onCatch = nothing,
	onDo = nothing,
	scored = nothing,
	note = nothing,
	under = false,
	dirty = false,
}
Stage.G = G

-- your save, under the names the web game used; always the latest copy from the server
Stage.save = setmetatable({}, {
	__index = function(_, k)
		local v = State.p[k]
		if v == nil and (k == "log" or k == "paint") then
			v = {}
			State.p[k] = v
		end
		return v
	end,
	__newindex = function(_, k, v)
		State.p[k] = v
	end,
})

Stage.scene = Three.Scene.new()
Stage.fig = Models.makeFigure()
-- your real character already looks like this and moves with it, so only what gets added to it later is drawn here
local function ghost(o)
	o.ghost = true
	for i = 0, #o.children do
		if o.children[i] then
			ghost(o.children[i])
		end
	end
end
ghost(Stage.fig.g)
local rider, pivot, inner = Three.Group.new(), Three.Group.new(), Three.Group.new()
rider.rotation.order = "YXZ"
rider:add(pivot)
pivot:add(inner)
inner:add(Stage.fig.g)
Stage.rider, Stage.pivot, Stage.inner = rider, pivot, inner
Stage.scene:add(rider)

Stage.spots, Stage.people, Stage.vehicles, Stage.traffic, Stage.racers = {}, {}, {}, {}, {}
Stage.MODES, Stage.WATER, Stage.GEAR, Stage.RIDE = {}, {}, {}, {}
Stage.LIGHT = Js.Set.new()
Stage.C = { sta = 100, out = false, press = 0, rest = 0, steep = false }
G.climb = Stage.C
Stage.roll = { v = 0, air = false, bal = 0, lift = 0 }
Stage.train = { v = 0, x = 0, y = -99, z = 0, cars = {}, served = -1, open = false }
G.train = Stage.train

return Stage
