--!nonstrict
-- The web game's shared helpers: small sums, the paint box, and the shape builder.
local Three = require(script.Parent.Three)
local Core = {}
Core.THREE = Three
local V, C = Vector3.new, CFrame.new
local Solid, hex = Three.Solid, Three.hex

function Core.clamp(v, a, b)
	a, b = a or 0, b or 1
	return if v < a then a elseif v > b then b else v
end
function Core.lerp(a, b, t)
	return a + (b - a) * t
end
function Core.sstep(a, b, v)
	local t = math.clamp((v - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
function Core.damp(a, b, k, dt)
	return a + (b - a) * (1 - math.exp(-k * dt))
end
local PI2 = math.pi * 2
function Core.wrap(a)
	return (a + math.pi) % PI2 - math.pi
end
function Core.dampAngle(a, b, k, dt)
	return a + Core.wrap(b - a) * (1 - math.exp(-k * dt))
end
-- the web game's own dice, so everything it places by chance lands in the same spots
local function times(a, b) -- the low 32 bits of a product
	return ((a // 65536 * b) % 65536 * 65536 + a % 65536 * b) % 4294967296
end
function Core.rng(seed)
	local s = seed % 4294967296
	return function()
		s = (s + 0x6D2B79F5) % 4294967296
		local t = times(bit32.bxor(s, bit32.rshift(s, 15)), bit32.bor(1, s))
		t = bit32.bxor((t + times(bit32.bxor(t, bit32.rshift(t, 7)), bit32.bor(61, t))) % 4294967296, t)
		return bit32.bxor(t, bit32.rshift(t, 14)) / 4294967296
	end
end
Core.PAL = {
	ink = 0x2a1e3d,
	sky = 0x4aa3dc,
	haze = 0xfde6c8,
	sea = 0x2b9bb0,
	grass = 0x9ccb52,
	grass2 = 0x74ab47,
	field = 0xebc650,
	field2 = 0xc9d65a,
	sand = 0xf3dda3,
	rock = 0xa3908c,
	rock2 = 0x857683,
	snow = 0xf6f8ff,
	ice = 0xbfe6f2,
	road = 0x5b566b,
	pave = 0xdccfbf,
	line = 0xfff3d2,
	dirt = 0xc99f6e,
	coral = 0xf2745a,
	cream = 0xf8e6c6,
	teal = 0x36a398,
	brick = 0xc4503f,
	blue = 0x3f7fd0,
	pale = 0x9acce0,
	mustard = 0xf2b53b,
	plum = 0x7c4c7d,
	white = 0xfffaf0,
	dark = 0x3a3350,
	steel = 0xb9b6c4,
	wood = 0xa8703f,
	leaf = 0x5c9e4a,
	leaf2 = 0x86b944,
	pine = 0x3b7d5c,
	red = 0xe2483d,
	glass = 0x6fb4cf,
	skin = 0xe0a378,
}
local mat = Three.MeshToonMaterial.new({})
Core.mat, Core.matDS, Core.matS, Core.matSDS, Core.matBush, Core.matG = mat, mat, mat, mat, mat, mat
function Core.snowable(m)
	return m
end
function Core.notes(f)
	return require(script.Parent.Js).on[f]
end
Core.cover = { value = 0 }
Core.season = { value = { x = 1, y = 0, z = 0, w = 0 } }
Core.view = { w = 1000, h = 600 }

local Builder = {}
Builder.__index = Builder
Core.Builder = {
	new = function()
		return setmetatable({ prims = {} }, Builder)
	end,
}
local function at(x, y, z, rx, ry, rz): CFrame
	local p = C(x or 0, y or 0, z or 0)
	return if rx or ry or rz then p * CFrame.fromOrientation(rx or 0, ry or 0, rz or 0) else p
end
function Builder.box(b, col, x, y, z, w, h, d, rx, ry, rz)
	Solid.box(b.prims, at(x, y, z, rx, ry, rz), V(math.abs(w), math.abs(h), math.abs(d)), hex(col))
	return b
end
function Builder.cyl(b, col, x, y, z, r, h, rx, ry, rz, _, top)
	Solid.taper(b.prims, at(x, y, z, rx, ry, rz), r, h, top or 1, hex(col))
	return b
end
function Builder.cone(b, col, x, y, z, r, h, _, rx, ry, rz)
	Solid.cone(b.prims, at(x, y, z, rx, ry, rz), r, h, hex(col))
	return b
end
function Builder.ball(b, col, x, y, z, rx, ry, rz)
	ry = ry or rx
	Solid.ball(b.prims, C(x, y, z), rx, ry, rz or rx, hex(col))
	return b
end
function Builder.rod(b, col, ax, ay, az, bx, by, bz, r)
	Solid.rod(b.prims, V(ax, ay, az), V(bx, by, bz), r, hex(col))
	return b
end
local function p3(p): Vector3
	return V(p[0], p[1], p[2])
end
function Builder.tri(b, p, q, r, col)
	Solid.tri(b.prims, p3(p), p3(q), p3(r), 0.03, hex(col))
	return b
end
function Builder.quad(b, p, q, r, s, col)
	Solid.quad(b.prims, p3(p), p3(q), p3(r), p3(s), 0.03, hex(col))
	return b
end
local function list(a) -- counts from 1
	return if a[0] == nil then {} else table.move(a, 0, #a, 1, {})
end
function Builder.prism(b, col, pts, w, ox, oy, oz)
	Solid.prism(b.prims, list(pts), w, ox or 0, oy or 0, oz or 0, hex(col))
	return b
end
function Builder.loft(b, col, sections)
	Solid.loft(b.prims, list(sections), hex(col))
	return b
end
function Builder.mgeo(b, g, col, m)
	local copy = g:clone():scale(m.s.X, m.s.Y, m.s.Z)
	for _, p in copy.prims do
		table.insert(b.prims, { k = p.k, cf = m.cf * p.cf, size = p.size, c = hex(col) })
	end
	return b
end
function Builder.geo(b, g, col, x, y, z, sx, sy, sz, rx, ry, rz)
	local m = Three.Matrix4.new(at(x, y, z, rx, ry, rz), V(sx or 1, sy or 1, sz or 1))
	return Builder.mgeo(b, g, col, m)
end
function Builder.build(b)
	return Three.geometry(b.prims)
end
function Builder.mesh(b, ...)
	local m = ...
	local n = select("#", ...)
	return Three.Mesh.new(Builder.build(b), if type(m) == "table" then m else mat, if n > 0 and select(n, ...) == "map" then "map" else nil)
end

-- a board with words on it
function Core.sign(words, w, h, bg, fg, sub, tag)
	for _, v in { words, w, h, bg, fg, sub, tag } do
		if v == "map" then
			return Three.Mesh.new(nil, nil, "map")
		end
	end
	local o = Three.Mesh.new(Three.PlaneGeometry.new(w, h), Three.MeshBasicMaterial.new({ color = bg or "#1f4fa3" }))
	o.words, o.ink, o.sub = words, fg or "#fff", sub or ""
	return o
end

return Core
