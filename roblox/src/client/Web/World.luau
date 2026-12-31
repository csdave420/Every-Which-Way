--!nonstrict
-- The lie of the land, exactly as the web game has it, so balls, arrows and animals behave the same.
-- It's kept as numbers, so it works even where Roblox hasn't loaded the scenery yet. Metres throughout.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Packed = require(script.Parent.LandKinds)
local Core = require(script.Parent.Core)
local Three = require(script.Parent.Three)
local World = {}
for k, v in require(script.Parent.LandPlaces) :: any do
	World[k] = v
end
World.SEA, World.BASE = Config.SEA, Config.BASE
local SEA = Config.SEA
local floor, clamp, abs, sqrt = math.floor, math.clamp, math.abs, math.sqrt

local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local value = {}
for i = 1, 64 do
	value[LETTERS:byte(i)] = i - 1
end
local function unpackText(s: string): buffer
	local n = #s // 4 * 3
	if s:sub(-2) == "==" then
		n -= 2
	elseif s:sub(-1) == "=" then
		n -= 1
	end
	local b = buffer.create(n + 3)
	local at = 0
	for i = 1, #s, 4 do
		local p, q, r, t = s:byte(i, i + 3)
		local v = value[p] * 262144 + value[q] * 4096 + (value[r] or 0) * 64 + (value[t] or 0)
		buffer.writeu8(b, at, v // 65536)
		buffer.writeu8(b, at + 1, v // 256 % 256)
		buffer.writeu8(b, at + 2, v % 256)
		at += 3
	end
	return b
end

----- heights, on a grid 10 m apart
local N, HALF, CELL = 321, 1600, 10
local H = buffer.create(N * N * 4)
do
	local b = unpackText(require(script.Parent.LandHeights))
	local at = 0
	local prev, row = table.create(N, 0), table.create(N, 0)
	for j = 0, N - 1 do
		local last = 0
		for i = 1, N do
			local z, by = 0, 1
			while true do
				local c = buffer.readu8(b, at)
				at += 1
				z += (c % 128) * by
				if c < 128 then
					break
				end
				by *= 128
			end
			local e = if z % 2 == 0 then z / 2 else -(z + 1) / 2
			last = last + prev[i] - (if i > 1 then prev[i - 1] else 0) + e
			row[i] = last
			buffer.writef32(H, (j * N + i - 1) * 4, last / 100)
		end
		prev, row = row, prev
	end
end
local readf = buffer.readf32
local function heightAt(x: number, z: number): number
	local u, v = clamp((x + HALF) / CELL, 0, N - 1.001), clamp((z + HALF) / CELL, 0, N - 1.001)
	local i, j = floor(u), floor(v)
	local a, b, k = u - i, v - j, (j * N + i) * 4
	local h1, h2 = readf(H, k + 4), readf(H, k + N * 4)
	if a + b <= 1 then
		local h = readf(H, k)
		return h + (h1 - h) * a + (h2 - h) * b
	end
	local h = readf(H, k + N * 4 + 4)
	return h + (h2 - h) * (1 - a) + (h1 - h) * (1 - b)
end
World.heightAt = heightAt

----- what the ground is made of, in 2 m squares
local KS, KN = 2, 1600
local K = buffer.create(KN * KN)
do
	local b = unpackText(Packed.kinds)
	local at, n = 0, KN * KN
	local i = 0
	while at < n do
		local v = buffer.readu16(b, i)
		i += 2
		local long = v % 8192
		buffer.fill(K, at, v // 8192, long)
		at += long
	end
end
local function kindAt(x: number, z: number): number
	return buffer.readu8(K, clamp(floor((z + HALF) / KS), 0, KN - 1) * KN + clamp(floor((x + HALF) / KS), 0, KN - 1))
end
World.kindAt = kindAt

----- solid things: boxes (0), cylinders (1) and ramps (2), sorted into 40 m squares
local HC = 40
local grid: { [number]: { any } } = {}
World.trees = {}
local function insert(o, R: number)
	for i = floor((o.x - R) / HC), floor((o.x + R) / HC) do
		for j = floor((o.z - R) / HC), floor((o.z + R) / HC) do
			local k = i * 1000 + j
			local list = grid[k]
			if not list then
				list = {}
				grid[k] = list
			end
			table.insert(list, o)
		end
	end
	return o
end
do
	local b = unpackText(Packed.solids)
	local at = 0
	local function s16(d: number): number
		return buffer.readi16(b, at + d)
	end
	for _ = 1, Packed.n do
		local flag = buffer.readu8(b, at)
		local t, kind = flag % 4, flag // 4 % 16
		local o: any = { t = t, x = s16(1) / 18, z = s16(3) / 18, y0 = s16(9) / 100, y1 = s16(11) / 100, k = if kind > 0 then kind - 1 else nil }
		if t == 1 then
			o.r = s16(5) / 100
			if flag >= 64 then
				o.tree = flag // 64 - 1
				World.trees[if World.trees[0] == nil then 0 else #World.trees + 1] = { [0] = o.x, o.z }
			end
			insert(o, o.r)
		else
			local yaw = s16(13) / 10000
			o.hx, o.hz, o.c, o.s = s16(5) / 100, s16(7) / 100, math.cos(yaw), math.sin(yaw)
			o.h, o.pow = s16(15) / 100, buffer.readu16(b, at + 17) / 1000
			insert(o, sqrt(o.hx * o.hx + o.hz * o.hz))
		end
		at += 19
	end
end
local NONE = {}
local function near(x: number, z: number): { any }
	return grid[floor(x / HC) * 1000 + floor(z / HC)] or NONE
end
-- the games' own solid things are already in the list above, so adding one again does nothing
function World.addBox(x, z, hx, hz, y0, y1, yaw)
	return { t = 0, x = x, z = z, hx = hx, hz = hz, y0 = y0, y1 = y1, c = math.cos(yaw or 0), s = math.sin(yaw or 0) }
end
function World.addCyl(x, z, r, y0, y1)
	return { t = 1, x = x, z = z, r = r, y0 = y0, y1 = y1 }
end
function World.addRamp()
	return {}
end

World.surf = { k = 0, ramp = nil }
local surf = World.surf
local STEP = 0.8
local function rampH(o, lz: number): number
	return o.y0 + o.h * clamp((lz + o.hz) / (2 * o.hz), 0, 1) ^ o.pow
end
function World.groundAt(x: number, z: number, y: number?): number
	y = y or 1e9
	local h, k = heightAt(x, z), kindAt(x, z)
	surf.k = if Core.cover.value > 0.45 and (k == 0 or k == 4 or k == 7) then 5 else k
	surf.ramp = nil
	for _, o in near(x, z) do
		local dx, dz = x - o.x, z - o.z
		if o.t == 1 then
			if o.r > 0.2 and o.y1 > h and y >= o.y1 - STEP and dx * dx + dz * dz < o.r * o.r then
				h, surf.k = o.y1, 2
			end
			continue
		end
		local lx, lz = dx * o.c - dz * o.s, dx * o.s + dz * o.c
		if abs(lx) > o.hx or abs(lz) > o.hz then
			continue
		end
		local t = if o.t == 2 then rampH(o, lz) else o.y1
		if y >= t - STEP and t > h then
			h, surf.k, surf.ramp = t, o.k or 2, if o.t == 2 then o else nil
		end
	end
	return h
end

local hit = { x = 0, z = 0, on = false, o = nil }
World.hit = hit
-- pushes a circle out of anything solid, and says which way it was pushed
function World.collide(p, r: number, y: number, tall: number?)
	tall = tall or 1.7
	hit.on = false
	for _, o in near(p.x, p.z) do
		if o.y1 <= y + STEP * 0.85 or o.y0 >= y + tall then
			continue
		end
		local dx, dz = p.x - o.x, p.z - o.z
		if o.t == 1 then
			local d, m = sqrt(dx * dx + dz * dz), r + o.r
			if d < m and d > 1e-4 then
				p.x, p.z = o.x + dx / d * m, o.z + dz / d * m
				hit.x, hit.z, hit.on, hit.o = dx / d, dz / d, true, o
			end
			continue
		end
		local lx, lz = dx * o.c - dz * o.s, dx * o.s + dz * o.c
		if o.t == 2 and rampH(o, clamp(lz, -o.hz, o.hz)) <= y + STEP * 0.85 then
			continue
		end
		local ex, ez = lx - clamp(lx, -o.hx, o.hx), lz - clamp(lz, -o.hz, o.hz)
		local d = sqrt(ex * ex + ez * ez)
		if d >= r then
			continue
		end
		local nx, nz, push
		if d > 1e-4 then
			nx, nz, push = ex / d, ez / d, r - d
		else
			local px, pz = o.hx - abs(lx), o.hz - abs(lz)
			if px < pz then
				nx, nz, push = if lx < 0 then -1 else 1, 0, px + r
			else
				nx, nz, push = 0, if lz < 0 then -1 else 1, pz + r
			end
		end
		local wx, wz = nx * o.c + nz * o.s, -nx * o.s + nz * o.c
		p.x += wx * push
		p.z += wz * push
		hit.x, hit.z, hit.on, hit.o = wx, wz, true, o
	end
	return if hit.on then hit else nil
end
function World.inside(x: number, y: number, z: number): boolean
	for _, o in near(x, z) do
		if o.t ~= 0 or y > o.y1 or y < o.y0 then
			continue
		end
		local dx, dz = x - o.x, z - o.z
		if abs(dx * o.c - dz * o.s) < o.hx + 0.3 and abs(dx * o.s + dz * o.c) < o.hz + 0.3 then
			return true
		end
	end
	return y < heightAt(x, z) + 0.3
end
function World.pondAt(x: number, z: number)
	for i = 0, #World.ponds do
		local p = World.ponds[i]
		local dx, dz = x - p.x, z - p.z
		if dx * dx + dz * dz < (p.r + 9) ^ 2 and heightAt(x, z) < p.y - 0.04 then
			return p
		end
	end
	return nil
end

----- lines through points: the railway and the pavements
local Path = {}
Path.__index = Path
World.Path = Path
local function flat(x: number, z: number): number
	return World.BASE
end
function Path.new(_, pts, o)
	local list = {}
	for i = 0, #pts do
		list[i] = Three.Vector3.new(pts[i][0], pts[i][2] or 0, pts[i][1])
	end
	o = o or {}
	local c = Three.CatmullRomCurve3.new(list, o.closed, "centripetal")
	c.arcLengthDivisions = o.fine or 200
	local len = c:getLength()
	local n = floor(len / (o.step or 4) + 0.5)
	local self = setmetatable({ len = len, n = n, step = len / n, closed = o.closed, w = o.w, P = {} }, Path)
	for i = 0, if o.closed then n - 1 else n do
		local p, t = c:getPointAt(i / n), c:getTangentAt(i / n)
		local l = sqrt(t.x * t.x + t.z * t.z)
		self.P[i] = { x = p.x, y = (o.elev or flat)(p.x, p.z), z = p.z, tx = t.x / l, tz = t.z / l }
	end
	return self
end
function Path.at(self, s: number, o)
	o = o or {}
	local m = #self.P + 1
	local f = s / self.step
	f = if self.closed then f % m else clamp(f, 0, m - 1.001)
	local i = floor(f)
	local t = f - i
	local a, b = self.P[i], self.P[(i + 1) % m]
	o.x, o.y, o.z = a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t
	o.tx, o.tz, o.br = a.tx + (b.tx - a.tx) * t, a.tz + (b.tz - a.tz) * t, a.br
	return o
end
function Path.nearest(self, x: number, z: number)
	local best, k = 1e9, 0
	for i = 0, #self.P do
		local p = self.P[i]
		local d = (p.x - x) ^ 2 + (p.z - z) ^ 2
		if d < best then
			best, k = d, i
		end
	end
	return { s = k * self.step, d = sqrt(best) }
end

-- the ski hill
local SKI = { x = -640, z = -1010, R = 400, yaw = math.atan2(68, 370), top = 128 }
World.SKI = SKI
local su, sw = math.sin(SKI.yaw), math.cos(SKI.yaw)
function World.skiAt(u, v)
	v = v or 0
	return { [0] = SKI.x + su * u - sw * v, SKI.z + sw * u + su * v }
end
function World.skiR(x, z)
	return sqrt((x - SKI.x) ^ 2 + (z - SKI.z) ^ 2)
end
World.runs = {}
for i, r in require(script.Parent.LandRuns) do
	local path = Path.new(r.name, r.pts, { w = r.w })
	path.name, path.title = r.name, r.title
	World.runs[i] = path
end

-- scenery the web game shows and hides; here it's simply part of the map
local still = { visible = true, position = Three.Vector3.new() }
World.sky, World.sea, World.clouds, World.leafy, World.seabed = still, still, still, Core.mat, {}
World.surfaceAt = SEA

return World
