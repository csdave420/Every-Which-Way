--!strict
-- What's around you: ground, walls, water, wind, ramps and rails. Everything here is in metres; the world itself is in studs.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Places = require(Shared.Data.Places) :: any
local Wind = require(Shared.Util.Wind)

local Space = {}
local S, SEA = Config.SCALE, Config.SEA
Space.SEA = SEA
Space.BASE = Config.BASE

-- kinds of ground, in the order the ride tables use
Space.GRASS, Space.ROAD, Space.PAVE, Space.ICE, Space.SAND, Space.SNOW, Space.ROCK, Space.DIRT = 1, 2, 3, 4, 5, 6, 7, 8
local M = Enum.Material
local KIND: { [Enum.Material]: number } = {
	[M.Grass] = 1,
	[M.LeafyGrass] = 1,
	[M.Sandstone] = 1,
	[M.Salt] = 1,
	[M.Ground] = 8,
	[M.Asphalt] = 2,
	[M.Pavement] = 3,
	[M.Concrete] = 3,
	[M.Brick] = 3,
	[M.Ice] = 4,
	[M.Glacier] = 4,
	[M.Sand] = 5,
	[M.Snow] = 6,
	[M.Rock] = 7,
	[M.Slate] = 7,
	[M.Basalt] = 7,
	[M.Cobblestone] = 7,
	[M.Mud] = 8,
	[M.SmoothPlastic] = 3,
	[M.WoodPlanks] = 3,
}
Space.winter = false -- snow lies on the grass in winter, so skis work anywhere

local solid = RaycastParams.new()
solid.FilterType = Enum.RaycastFilterType.Include
solid.IgnoreWater = true
solid.RespectCanCollide = true
local wet = RaycastParams.new()
wet.FilterType = Enum.RaycastFilterType.Include
wet.IgnoreWater = false
Space.solid = solid

-- the ground below a point: height, kind, and which way it faces. nil when that part of the island hasn't loaded yet.
Space.kind = 1
Space.normal = Vector3.yAxis
function Space.ground(x: number, z: number, y: number, up: number?): number?
	local hit = workspace:Raycast(Vector3.new(x, y + (up or 0.7), z) * S, Vector3.new(0, -900, 0), solid)
	if not hit then
		return nil
	end
	local kind = KIND[hit.Material] or 3
	if Space.winter and (kind == 1 or kind == 8) then
		kind = 6
	end
	Space.kind, Space.normal = kind, hit.Normal
	return hit.Position.Y / S
end

-- the same, without disturbing what you're standing on
function Space.height(x: number, z: number, y: number, up: number?): number?
	local hit = workspace:Raycast(Vector3.new(x, y + (up or 0.7), z) * S, Vector3.new(0, -900, 0), solid)
	return hit and hit.Position.Y / S
end

-- the lie of the land from high up, for the wind. Coarse and remembered, because the wind asks a lot.
local cells: { [number]: number } = {}
local asked = 0
function Space.land(x: number, z: number): number
	local i, j = math.floor(x / 16 + 0.5), math.floor(z / 16 + 0.5)
	local key = i * 4096 + j
	local h = cells[key]
	if h then
		return h
	end
	if asked >= 6 then
		return SEA
	end
	asked += 1
	local hit = workspace:Raycast(Vector3.new(i * 16, 320, j * 16) * S, Vector3.new(0, -1200, 0), solid)
	if not hit then
		return SEA
	end
	h = math.max(SEA, hit.Position.Y / S)
	cells[key] = h
	return h
end

-- the surface of any water above the bed here, or nil
function Space.water(x: number, z: number, y: number): number?
	local hit = workspace:Raycast(Vector3.new(x, math.max(y, SEA) + 6, z) * S, Vector3.new(0, -60, 0), wet)
	return if hit and hit.Material == M.Water then hit.Position.Y / S else nil
end

-- a wall ahead of something moving along (dx, dz), looked for at three places across its width.
-- Gives how far away it is and which way it faces.
function Space.wall(x: number, y: number, z: number, dx: number, dz: number, reach: number, half: number): (number?, Vector3?, BasePart?)
	local best, face, part = nil, nil, nil
	for i = -1, 1 do
		local hit = workspace:Raycast(Vector3.new(x + dz * half * i, y, z - dx * half * i) * S, Vector3.new(dx, 0, dz) * reach * S, solid)
		if hit and hit.Normal.Y < 0.2 and hit.Normal.Y > -0.7 then
			local d = hit.Distance / S
			if not best or d < best then
				best, face, part = d, hit.Normal, hit.Instance :: BasePart
			end
		end
	end
	return best, face, part
end

function Space.roof(x: number, y: number, z: number, reach: number): boolean
	return workspace:Raycast(Vector3.new(x, y, z) * S, Vector3.new(0, reach * S, 0), solid) ~= nil
end

function Space.ray(from: Vector3, way: Vector3): RaycastResult?
	return workspace:Raycast(from * S, way * S, solid)
end

-- the air right now
local air: Wind.Air = { x = 0, z = 0, up = 0, a = 0, s = 0 }
Space.power = 1
function Space.wind(x: number, y: number, z: number): Wind.Air
	return Wind.at(Space.time(), Space.power, x, y, z, Space.land, air)
end
function Space.lift(x: number, y: number, z: number, top: number): number
	return Wind.lift(Space.time(), Space.power, x, y, z, top)
end
function Space.time(): number
	return workspace:GetServerTimeNow() % 200000
end

-- the quarter pipe or bank you're on, for going straight up off its lip
export type Ramp = { x: number, z: number, hx: number, hz: number, c: number, s: number, y0: number, y1: number, pow: number }
function Space.ramp(x: number, z: number, y: number): Ramp?
	for _, r in Places.ramps do
		local dx, dz = x - r.x, z - r.z
		if dx * dx + dz * dz < 900 then
			local lx, lz = dx * r.c - dz * r.s, dx * r.s + dz * r.c
			if math.abs(lx) < r.hx and math.abs(lz) < r.hz + 0.3 and y > r.y0 - 0.6 and y < r.y1 + 0.8 then
				return r
			end
		end
	end
	return nil
end

-- things that move and are solid: traffic, rivals and the train. Each is a line down its middle, and how wide it is.
export type Mover = { x: number, y: number, z: number, yaw: number, v: number, len: number, r: number, stop: number }
Space.movers = {} :: { Mover }
function Space.mover(len: number, r: number): Mover
	local m = { x = 0, y = -999, z = 0, yaw = 0, v = 0, len = len, r = r, stop = 0 }
	table.insert(Space.movers, m)
	return m
end
-- have you run into one? Also says which way it pushes you, and how far.
function Space.meet(x: number, y: number, z: number, r: number): (Mover?, number, number, number)
	for _, m in Space.movers do
		local dx, dz = x - m.x, z - m.z
		local far = m.len + m.r + r
		if dx * dx + dz * dz < far * far and math.abs(y - m.y) < 2.4 then
			local sx, sz = math.sin(m.yaw), math.cos(m.yaw)
			local along = math.clamp(dx * sx + dz * sz, -m.len, m.len)
			dx -= sx * along
			dz -= sz * along
			local d = math.sqrt(dx * dx + dz * dz)
			if d < m.r + r and d > 0.001 then
				return m, dx / d, dz / d, m.r + r - d
			end
		end
	end
	return nil, 0, 0, 0
end

function Space.init()
	task.spawn(function()
		solid.FilterDescendantsInstances = { workspace.Terrain, workspace:WaitForChild("Map") }
		wet.FilterDescendantsInstances = { workspace.Terrain }
	end)
	game:GetService("RunService").Heartbeat:Connect(function()
		asked = 0
	end)
end

return Space
