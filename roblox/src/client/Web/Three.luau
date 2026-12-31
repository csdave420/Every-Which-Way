--!nonstrict
-- Just enough of the web game's 3D library to run its games here: vectors, turns, and a tree of objects that ends up as parts.
-- Everything is in metres; it becomes studs only when parts are placed. Nothing here collides with anything.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Three = {}
local STUD = Config.SCALE
local V, C = Vector3.new, CFrame.new
local ZERO, ONE, ID = Vector3.zero, Vector3.one, CFrame.identity

local function class(): any
	local c = {}
	c.__index = c
	return c
end

----- vectors
local Vec = class()
local function vec(x: number?, y: number?, z: number?): any
	return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, Vec)
end
Three.Vector3 = { new = vec }
Three.Vector2 = {
	new = function(x: number?, y: number?): any
		return vec(x, y, 0)
	end,
}
local function real(v: any): Vector3
	return V(v.x, v.y, v.z)
end
Three.real = real
local function put(v: any, p: Vector3): any
	v.x, v.y, v.z = p.X, p.Y, p.Z
	return v
end
function Vec.set(v, x, y, z)
	v.x, v.y, v.z = x, y, z or 0
	return v
end
function Vec.setScalar(v, s)
	v.x, v.y, v.z = s, s, s
	return v
end
function Vec.copy(v, o)
	v.x, v.y, v.z = o.x, o.y, o.z
	return v
end
function Vec.clone(v)
	return vec(v.x, v.y, v.z)
end
function Vec.add(v, o)
	v.x += o.x
	v.y += o.y
	v.z += o.z
	return v
end
function Vec.sub(v, o)
	v.x -= o.x
	v.y -= o.y
	v.z -= o.z
	return v
end
function Vec.addVectors(v, a, b)
	v.x, v.y, v.z = a.x + b.x, a.y + b.y, a.z + b.z
	return v
end
function Vec.subVectors(v, a, b)
	v.x, v.y, v.z = a.x - b.x, a.y - b.y, a.z - b.z
	return v
end
function Vec.addScaledVector(v, o, s)
	v.x += o.x * s
	v.y += o.y * s
	v.z += o.z * s
	return v
end
function Vec.multiplyScalar(v, s)
	v.x *= s
	v.y *= s
	v.z *= s
	return v
end
function Vec.divideScalar(v, s)
	return Vec.multiplyScalar(v, 1 / s)
end
function Vec.multiply(v, o)
	v.x *= o.x
	v.y *= o.y
	v.z *= o.z
	return v
end
function Vec.dot(v, o)
	return v.x * o.x + v.y * o.y + v.z * o.z
end
function Vec.crossVectors(v, a, b)
	v.x, v.y, v.z = a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x
	return v
end
function Vec.cross(v, o)
	return Vec.crossVectors(v, vec(v.x, v.y, v.z), o)
end
function Vec.length(v)
	return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
end
function Vec.lengthSq(v)
	return v.x * v.x + v.y * v.y + v.z * v.z
end
function Vec.normalize(v)
	local l = Vec.length(v)
	return Vec.multiplyScalar(v, 1 / (if l == 0 then 1 else l))
end
function Vec.setLength(v, l)
	return Vec.multiplyScalar(Vec.normalize(v), l)
end
function Vec.negate(v)
	return Vec.multiplyScalar(v, -1)
end
function Vec.lerp(v, o, k)
	v.x += (o.x - v.x) * k
	v.y += (o.y - v.y) * k
	v.z += (o.z - v.z) * k
	return v
end
function Vec.lerpVectors(v, a, b, k)
	v.x, v.y, v.z = a.x + (b.x - a.x) * k, a.y + (b.y - a.y) * k, a.z + (b.z - a.z) * k
	return v
end
function Vec.distanceToSquared(v, o)
	return (v.x - o.x) ^ 2 + (v.y - o.y) ^ 2 + (v.z - o.z) ^ 2
end
function Vec.distanceTo(v, o)
	return math.sqrt(Vec.distanceToSquared(v, o))
end
function Vec.applyMatrix4(v, m)
	return put(v, m.cf * (real(v) * m.s))
end
function Vec.applyQuaternion(v, q)
	return put(v, q.cf * real(v))
end
function Vec.applyAxisAngle(v, axis, a)
	return put(v, CFrame.fromAxisAngle(real(axis), a) * real(v))
end
function Vec.setFromMatrixPosition(v, m)
	return put(v, m.cf.Position)
end
function Vec.toArray(v)
	return { [0] = v.x, v.y, v.z }
end
function Vec.equals(v, o)
	return v.x == o.x and v.y == o.y and v.z == o.z
end

----- turns
local Eul = class()
local function euler(x, y, z, order)
	return setmetatable({ x = x or 0, y = y or 0, z = z or 0, order = order or "XYZ" }, Eul)
end
Three.Euler = { new = euler }
function Eul.set(e, x, y, z, order)
	e.x, e.y, e.z = x, y, z
	if order then
		e.order = order
	end
	return e
end
function Eul.copy(e, o)
	return Eul.set(e, o.x, o.y, o.z, o.order)
end
local function turn(e): CFrame
	return if e.order == "YXZ" then CFrame.fromOrientation(e.x, e.y, e.z) else CFrame.Angles(e.x, e.y, e.z)
end

local Quat = class()
local function quat()
	return setmetatable({ cf = ID }, Quat)
end
Three.Quaternion = { new = quat }
function Quat.identity(q)
	q.cf = ID
	return q
end
function Quat.copy(q, o)
	q.cf = o.cf
	return q
end
function Quat.clone(q)
	return Quat.copy(quat(), q)
end
function Quat.setFromEuler(q, e)
	q.cf = turn(e)
	return q
end
function Quat.setFromAxisAngle(q, axis, a)
	q.cf = CFrame.fromAxisAngle(real(axis), a)
	return q
end
local function between(a: Vector3, b: Vector3): CFrame
	local d, axis = a:Dot(b), a:Cross(b)
	if axis.Magnitude < 1e-6 then
		if d > 0 then
			return ID
		end
		axis = if math.abs(a.X) < 0.9 then a:Cross(Vector3.xAxis) else a:Cross(Vector3.yAxis)
		return CFrame.fromAxisAngle(axis.Unit, math.pi)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, d))
end
function Quat.setFromUnitVectors(q, a, b)
	q.cf = between(real(a), real(b))
	return q
end
function Quat.setFromRotationMatrix(q, m)
	q.cf = m.cf.Rotation
	return q
end
function Quat.multiply(q, o)
	q.cf *= o.cf
	return q
end
function Quat.premultiply(q, o)
	q.cf = o.cf * q.cf
	return q
end
function Quat.slerp(q, o, k)
	q.cf = q.cf:Lerp(o.cf, k)
	return q
end
function Quat.invert(q)
	q.cf = q.cf:Inverse()
	return q
end
function Quat.normalize(q)
	q.cf = q.cf:Orthonormalize()
	return q
end

----- placings: where, which way, and how big
local Mat = class()
local function matrix(cf: CFrame?, s: Vector3?): any
	return setmetatable({ cf = cf or ID, s = s or ONE }, Mat)
end
Three.Matrix4 = { new = matrix }
function Mat.identity(m)
	m.cf, m.s = ID, ONE
	return m
end
function Mat.copy(m, o)
	m.cf, m.s = o.cf, o.s
	return m
end
function Mat.clone(m)
	return matrix(m.cf, m.s)
end
function Mat.compose(m, p, q, s)
	m.cf, m.s = C(p.x, p.y, p.z) * q.cf, V(s.x, s.y, s.z)
	return m
end
function Mat.decompose(m, p, q, s)
	put(p, m.cf.Position)
	q.cf = m.cf.Rotation
	put(s, m.s)
	return m
end
local function times(a, b): (CFrame, Vector3)
	if a.s == ONE then
		return a.cf * b.cf, b.s
	end
	return a.cf * (b.cf.Rotation + b.cf.Position * a.s), b.s * a.s
end
function Mat.multiplyMatrices(m, a, b)
	m.cf, m.s = times(a, b)
	return m
end
function Mat.multiply(m, b)
	return Mat.multiplyMatrices(m, m, b)
end
function Mat.premultiply(m, a)
	return Mat.multiplyMatrices(m, a, m)
end
function Mat.makeScale(m, x, y, z)
	m.cf, m.s = ID, V(x, y, z)
	return m
end
function Mat.makeTranslation(m, x, y, z)
	m.cf, m.s = if type(x) == "table" then C(x.x, x.y, x.z) else C(x, y, z), ONE
	return m
end
function Mat.makeRotationX(m, a)
	m.cf, m.s = CFrame.Angles(a, 0, 0), ONE
	return m
end
function Mat.makeRotationY(m, a)
	m.cf, m.s = CFrame.Angles(0, a, 0), ONE
	return m
end
function Mat.makeRotationZ(m, a)
	m.cf, m.s = CFrame.Angles(0, 0, a), ONE
	return m
end
function Mat.makeRotationFromEuler(m, e)
	m.cf, m.s = turn(e), ONE
	return m
end
function Mat.makeRotationFromQuaternion(m, q)
	m.cf, m.s = q.cf, ONE
	return m
end
function Mat.makeBasis(m, x, y, z)
	m.cf, m.s = CFrame.fromMatrix(ZERO, real(x), real(y), real(z)), ONE
	return m
end
function Mat.setPosition(m, x, y, z)
	if type(x) == "table" then
		x, y, z = x.x, x.y, x.z
	end
	m.cf = m.cf.Rotation + V(x, y, z)
	return m
end
function Mat.extractRotation(m, o)
	m.cf, m.s = o.cf.Rotation, ONE
	return m
end
function Mat.lookAt(m, eye, to, up)
	local z = real(eye) - real(to)
	z = if z.Magnitude < 1e-9 then Vector3.zAxis else z.Unit
	local x = real(up):Cross(z)
	if x.Magnitude < 1e-6 then
		x = Vector3.xAxis:Cross(z)
	end
	x = x.Unit
	m.cf, m.s = CFrame.fromMatrix(ZERO, x, z:Cross(x), z), m.s
	return m
end
function Mat.invert(m)
	local s = V(1 / m.s.X, 1 / m.s.Y, 1 / m.s.Z)
	local back = m.cf:Inverse()
	m.cf, m.s = back.Rotation + back.Position * s, s
	return m
end

----- colours
local Col = class()
local function colour(r, g, b)
	local c = setmetatable({ r = 1, g = 1, b = 1 }, Col)
	if g ~= nil then
		c.r, c.g, c.b = r, g, b
	elseif r ~= nil then
		Col.set(c, r)
	end
	return c
end
Three.Color = { new = colour }
function Col.setHex(c, h)
	c.r, c.g, c.b = bit32.rshift(h, 16) / 255, bit32.band(bit32.rshift(h, 8), 255) / 255, bit32.band(h, 255) / 255
	return c
end
function Col.set(c, v)
	if type(v) == "table" then
		c.r, c.g, c.b = v.r, v.g, v.b
		return c
	elseif type(v) == "string" then
		return Col.setHex(c, tonumber(v:sub(2, 7), 16) or 0xffffff)
	end
	return if v then Col.setHex(c, v) else c
end
Col.copy = Col.set
function Col.setRGB(c, r, g, b)
	c.r, c.g, c.b = r, g, b
	return c
end
function Col.clone(c)
	return colour(c.r, c.g, c.b)
end
function Col.lerp(c, o, k)
	c.r += (o.r - c.r) * k
	c.g += (o.g - c.g) * k
	c.b += (o.b - c.b) * k
	return c
end
function Col.multiplyScalar(c, k)
	c.r *= k
	c.g *= k
	c.b *= k
	return c
end
function Col.getHex(c)
	return math.floor(c.r * 255 + 0.5) * 65536 + math.floor(c.g * 255 + 0.5) * 256 + math.floor(c.b * 255 + 0.5)
end
local function shade(c): Color3
	return Color3.new(math.clamp(c.r, 0, 1), math.clamp(c.g, 0, 1), math.clamp(c.b, 0, 1))
end
local function hex(h: any): Color3
	return if type(h) == "table" then shade(h) elseif type(h) == "string" then Color3.fromHex(h) else Color3.fromRGB(bit32.rshift(h, 16), bit32.band(bit32.rshift(h, 8), 255), bit32.band(h, 255))
end
Three.hex = hex

----- shapes: a geometry is a list of simple solids { kind, placing, size, colour }
type Prim = { k: string, cf: CFrame, size: Vector3, c: Color3? }
local Geo = class()
local function geometry(prims: { Prim }?): any
	return setmetatable({ prims = prims or {}, attributes = {} }, Geo)
end
Three.geometry = geometry
Three.BufferGeometry = { new = geometry }
local function moved(g, f)
	for i, p in g.prims do
		g.prims[i] = f(p)
	end
	return g
end
local function grown(cf: CFrame, size: Vector3, s: Vector3): (CFrame, Vector3) -- stretch something that may be turned
	if s == ONE then
		return cf, size
	end
	local r = cf.Rotation
	local x, y, z = (r.XVector * s).Magnitude, (r.YVector * s).Magnitude, (r.ZVector * s).Magnitude
	return r + cf.Position * s, V(size.X * x, size.Y * y, size.Z * z)
end
function Geo.rotateX(g, a)
	return moved(g, function(p)
		return { k = p.k, cf = CFrame.Angles(a, 0, 0) * p.cf, size = p.size, c = p.c }
	end)
end
function Geo.rotateY(g, a)
	return moved(g, function(p)
		return { k = p.k, cf = CFrame.Angles(0, a, 0) * p.cf, size = p.size, c = p.c }
	end)
end
function Geo.rotateZ(g, a)
	return moved(g, function(p)
		return { k = p.k, cf = CFrame.Angles(0, 0, a) * p.cf, size = p.size, c = p.c }
	end)
end
function Geo.translate(g, x, y, z)
	return moved(g, function(p)
		return { k = p.k, cf = p.cf + V(x, y, z), size = p.size, c = p.c }
	end)
end
function Geo.scale(g, x, y, z)
	return moved(g, function(p)
		local cf, size = grown(p.cf, p.size, V(x, y, z))
		return { k = p.k, cf = cf, size = size, c = p.c }
	end)
end
function Geo.clone(g)
	return geometry(table.clone(g.prims))
end
function Geo.setAttribute(g, name, a)
	g.attributes[name] = a
	return g
end
for _, name in { "setIndex", "computeVertexNormals", "computeBoundingSphere", "toNonIndexed", "setDrawRange", "dispose" } do
	Geo[name] = function(g)
		return g
	end
end
local Attr = class()
function Attr.setUsage(a)
	return a
end
function Attr.setXYZ(a, i, x, y, z)
	a.array[i * 3], a.array[i * 3 + 1], a.array[i * 3 + 2] = x, y, z
	return a
end
Three.BufferAttribute = {
	new = function(array, n)
		return setmetatable({ array = array, itemSize = n }, Attr)
	end,
}
Three.Float32BufferAttribute = Three.BufferAttribute

-- Shapes are the web game's own, brought in as meshes: "b" a box, "w" a wedge, "c8_1" a rod with 8 sides, "k8" a cone, "s1" a ball.
-- `size` is how big the shape's box is.
local Shapes = game:GetService("ReplicatedStorage"):WaitForChild("Shapes")
local NATURAL: { [string]: Vector3 } = {} -- the size of each one when its radius and height are 1
for _, o in Shapes:GetChildren() do
	if o:IsA("MeshPart") and o.Name:sub(1, 5) == "unit_" then
		NATURAL[o.Name:sub(6)] = o.Size / STUD
	end
end
local Solid = {}
Three.Solid = Solid
function Solid.box(out: { Prim }, cf: CFrame, size: Vector3, c: Color3?)
	table.insert(out, { k = "b", cf = cf, size = size, c = c })
end
local function round(out: { Prim }, k: string, cf: CFrame, x: number, y: number, z: number, c: Color3?)
	table.insert(out, { k = k, cf = cf, size = NATURAL[k] * V(x, y, z), c = c })
end
function Solid.cyl(out: { Prim }, cf: CFrame, r: number, h: number, c: Color3?)
	round(out, if r < 0.05 then "c6_1" elseif r < 0.3 then "c8_1" elseif r < 1.2 then "c12_1" else "c20_1", cf, r, h, r, c)
end
function Solid.taper(out: { Prim }, cf: CFrame, r: number, h: number, top: number, c: Color3?)
	if top < 0.06 then
		return Solid.cone(out, cf, r, h, c)
	elseif top > 1.02 then -- wider at the top: the same shape upside down
		return Solid.taper(out, cf * CFrame.Angles(math.pi, 0, 0), r * top, h, 1 / top, c)
	elseif top > 0.93 then
		return Solid.cyl(out, cf, r, h, c)
	end
	round(out, if top > 0.775 then "c10_85" elseif top > 0.6 then "c10_7" elseif top > 0.37 then "c10_5" else "c10_25", cf, r, h, r, c)
end
function Solid.cone(out: { Prim }, cf: CFrame, r: number, h: number, c: Color3?)
	round(out, if r < 0.8 then "k8" else "k14", cf, r, h, r, c)
end
function Solid.ball(out: { Prim }, cf: CFrame, x: number, y: number, z: number, c: Color3?)
	round(out, if math.max(x, y, z) > 0.13 then "s2" else "s1", cf, x, y, z, c)
end
-- a right-angled wedge: the square corner at r, legs to a and b, w wide
function Solid.wedge(out: { Prim }, r: Vector3, a: Vector3, b: Vector3, w: number, c: Color3?)
	local u, v = a - r, b - r
	if u.Magnitude < 0.015 or v.Magnitude < 0.015 then
		return
	end
	local y, z = v.Unit, -u.Unit
	table.insert(out, { k = "w", cf = CFrame.fromMatrix((a + b) / 2, y:Cross(z), y, z), size = V(w, v.Magnitude, u.Magnitude), c = c })
end
function Solid.tri(out: { Prim }, a: Vector3, b: Vector3, c: Vector3, w: number, col: Color3?)
	local la, lb, lc = (b - c).Magnitude, (c - a).Magnitude, (a - b).Magnitude
	if lb > la and lb >= lc then
		a, b, c = b, c, a
	elseif lc > la and lc > lb then
		a, b, c = c, a, b
	end
	local base = c - b
	if base.Magnitude < 1e-6 then
		return
	end
	local d = base.Unit
	local foot = b + d * (a - b):Dot(d)
	if (a - foot).Magnitude < 0.015 then
		return
	end
	Solid.wedge(out, foot, b, a, w, col)
	Solid.wedge(out, foot, c, a, w, col)
end
function Solid.quad(out: { Prim }, a: Vector3, b: Vector3, c: Vector3, d: Vector3, w: number, col: Color3?)
	local e, f = b - a, d - a
	local le, lf = e.Magnitude, f.Magnitude
	if math.min(le, lf) > 0.01 and ((a + c) - (b + d)).Magnitude < 0.04 * math.max(le, lf) + 0.01 and math.abs(e:Dot(f)) < 0.03 * le * lf then
		local x = e.Unit
		local y = x:Cross(f.Unit).Unit
		Solid.box(out, CFrame.fromMatrix((a + c) / 2, x, y, x:Cross(y)), V(le, w, lf), col)
	else
		Solid.tri(out, a, b, c, w, col)
		Solid.tri(out, a, c, d, w, col)
	end
end
function Solid.rod(out: { Prim }, a: Vector3, b: Vector3, r: number, c: Color3?)
	local d = b - a
	if d.Magnitude > 1e-6 then
		Solid.cyl(out, between(Vector3.yAxis, d.Unit) + (a + b) / 2, r, d.Magnitude, c)
	end
end
function Solid.ring(out: { Prim }, r: number, tube: number, arc: number?, c: Color3?) -- a hoop facing along Z
	local all = math.abs((arc or 2 * math.pi) - 2 * math.pi) < 0.01
	local n = math.max(3, math.ceil((if r < 0.5 then 12 else 18) * (arc or 2 * math.pi) / (2 * math.pi)))
	local stepBy = (arc or 2 * math.pi) / n
	for i = 0, n - 1 do
		local a = (i + (if all then 0 else 0.5)) * stepBy
		Solid.box(out, CFrame.Angles(0, 0, a) * C(r, 0, 0), V(tube * 1.8, 2 * r * math.tan(stepBy / 2) * 1.08, tube * 1.8), c)
	end
end
-- an outline in (z, y), widened to both sides of x: boxes and wedges where the bottom is flat, triangles otherwise
function Solid.prism(out: { Prim }, pts: { any }, w: number, ox: number, oy: number, oz: number, c: Color3?)
	local n = #pts
	local lo, z0, z1, wide = math.huge, math.huge, -math.huge, 0
	for _, p in pts do
		lo, z0, z1 = math.min(lo, p[1]), math.min(z0, p[0]), math.max(z1, p[0])
		wide += (p[2] or 1) / n
	end
	w *= wide
	local b0, b1, count = math.huge, -math.huge, 0
	local steps: { number } = {}
	for _, p in pts do
		if math.abs(p[1] - lo) < 1e-6 then
			b0, b1 = math.min(b0, p[0]), math.max(b1, p[0])
			count += 1
		end
		if not table.find(steps, p[0]) then
			table.insert(steps, p[0])
		end
	end
	if count >= 2 and math.abs(b0 - z0) < 1e-6 and math.abs(b1 - z1) < 1e-6 then
		table.sort(steps)
		local function high(z: number): number
			local h = lo
			for i = 1, n do
				local p, q = pts[i], pts[i % n + 1]
				local a, b = math.min(p[0], q[0]), math.max(p[0], q[0])
				if a < z and z < b then
					h = math.max(h, p[1] + (q[1] - p[1]) * (z - p[0]) / (q[0] - p[0]))
				end
			end
			return h
		end
		for i = 1, #steps - 1 do
			local a, b = steps[i], steps[i + 1]
			if b - a > 0.004 then
				local m = 1e-4 * (b - a)
				local ha, hb = high(a + m), high(b - m)
				local l = math.min(ha, hb)
				if l - lo > 0.01 then
					Solid.box(out, C(ox, oy + (lo + l) / 2, oz + (a + b) / 2), V(w, l - lo, b - a), c)
				end
				if math.abs(ha - hb) > 0.01 then
					local r, e = if hb > ha then b else a, if hb > ha then a else b
					Solid.wedge(out, V(ox, oy + l, oz + r), V(ox, oy + l, oz + e), V(ox, oy + math.max(ha, hb), oz + r), w, c)
				end
			end
		end
		return
	end
	-- cut the outline into triangles, one ear at a time
	local left: { number } = {}
	local area = 0
	for i = 1, n do
		local p, q = pts[i], pts[i % n + 1]
		area += p[0] * q[1] - q[0] * p[1]
	end
	for i = 1, n do
		left[i] = if area > 0 then i else n + 1 - i
	end
	local function side(a: any, b: any, q: any): number
		return (b[0] - a[0]) * (q[1] - a[1]) - (q[0] - a[0]) * (b[1] - a[1])
	end
	local function at(i: number): Vector3
		return V(ox, oy + pts[i][1], oz + pts[i][0])
	end
	while #left >= 3 do
		local cut = false
		for k = 1, #left do
			local i, j, l = left[(k - 2) % #left + 1], left[k], left[k % #left + 1]
			local s = side(pts[i], pts[j], pts[l])
			if s > 1e-9 then
				local clear = true
				for _, q in left do
					if q ~= i and q ~= j and q ~= l and side(pts[i], pts[j], pts[q]) >= 0 and side(pts[j], pts[l], pts[q]) >= 0 and side(pts[l], pts[i], pts[q]) >= 0 then
						clear = false
						break
					end
				end
				if clear then
					Solid.tri(out, at(i), at(j), at(l), w, c)
					table.remove(left, k)
					cut = true
					break
				end
			elseif math.abs(s) <= 1e-9 then
				table.remove(left, k)
				cut = true
				break
			end
		end
		if not cut then
			break
		end
	end
end
-- a body through rounded sections { z, half width, half height, middle y, colour }
function Solid.loft(out: { Prim }, sections: { any }, c: Color3?)
	for i = 1, #sections - 1 do
		local a, b = sections[i], sections[i + 1]
		local long = b[0] - a[0]
		if math.abs(long) > 0.01 then
			-- each stretch is a tapered tube; turn it so its wide end is the wide end
			local ra, rb = (a[1] + a[2]) / 2, (b[1] + b[2]) / 2
			local col = if a[4] then hex(a[4]) else c
			local wide, thin = if ra > rb then a else b, math.min(ra, rb) / math.max(ra, rb, 1e-6)
			local up = if (ra > rb) == (long > 0) then 1 else -1 -- the thin end points this way along the body
			local cf = C(0, (a[3] + b[3]) / 2, (a[0] + b[0]) / 2) * CFrame.Angles(math.pi / 2 * up, 0, 0)
			local k = if thin > 0.93 then "c12_1" elseif thin > 0.775 then "c10_85" elseif thin > 0.6 then "c10_7" elseif thin > 0.37 then "c10_5" else "c10_25"
			round(out, k, cf, wide[1], math.abs(long) * 1.01, wide[2], col)
		end
	end
end

local function shapes(f: (out: { Prim }, ...any) -> ()): any
	return {
		new = function(...)
			local out = {}
			f(out, ...)
			return geometry(out)
		end,
	}
end
Three.BoxGeometry = shapes(function(out, w, h, d)
	Solid.box(out, ID, V(w, h, d))
end)
Three.SphereGeometry = shapes(function(out, r)
	Solid.ball(out, ID, r, r, r)
end)
Three.IcosahedronGeometry = Three.SphereGeometry
Three.CylinderGeometry = shapes(function(out, top, r, h)
	Solid.taper(out, ID, r, h, top / math.max(r, 1e-6))
end)
Three.ConeGeometry = shapes(function(out, r, h)
	Solid.cone(out, ID, r, h)
end)
Three.PlaneGeometry = shapes(function(out, w, h)
	Solid.box(out, ID, V(w, h, 0.02))
end)
Three.CircleGeometry = shapes(function(out, r)
	round(out, "c20_1", CFrame.Angles(math.pi / 2, 0, 0), r, 0.02, r)
end)
Three.RingGeometry = shapes(function(out, a, b)
	local r, w = (a + b) / 2, b - a
	for i = 0, 17 do
		Solid.box(out, CFrame.Angles(0, 0, i * math.pi / 9) * C(r, 0, 0), V(w, 2 * r * math.tan(math.pi / 18) * 1.08, 0.02))
	end
end)
Three.TorusGeometry = shapes(function(out, r, tube, _, _, arc)
	Solid.ring(out, r, tube, arc)
end)
Three.ShapeGeometry = shapes(function() end)
local Shape = class()
Three.Shape = {
	new = function()
		return setmetatable({}, Shape)
	end,
}
for _, name in { "moveTo", "lineTo", "absarc", "arc", "quadraticCurveTo" } do
	Shape[name] = function(s)
		return s
	end
end

----- materials: a colour and how solid it is
local Paint = class()
local function material(o)
	o = o or {}
	local m = setmetatable({ opacity = o.opacity or 1, transparent = o.transparent, visible = true, map = o.map, glow = o.glow }, Paint)
	m.color = colour(o.color or 0xffffff)
	return m
end
function Paint.clone(m)
	return material({ color = m.color, opacity = m.opacity, glow = m.glow })
end
function Paint.dispose() end
Three.MeshBasicMaterial = { new = material }
Three.MeshToonMaterial = Three.MeshBasicMaterial
Three.SpriteMaterial = Three.MeshBasicMaterial
Three.ShaderMaterial = {
	new = function()
		local m = material()
		m.uniforms = setmetatable({}, {
			__index = function(t, k)
				t[k] = { value = vec() }
				return t[k]
			end,
		})
		return m
	end,
}
Three.CanvasTexture = {
	new = function()
		return {}
	end,
}
Three.DoubleSide, Three.RepeatWrapping, Three.DynamicDrawUsage = 2, 1000, 1

----- curves through points
local Curve = class()
Three.CatmullRomCurve3 = {
	new = function(points, closed, kind, tension)
		return setmetatable({ points = points, closed = closed == true, kind = kind or "centripetal", tension = tension or 0.5, arcLengthDivisions = 200 }, Curve)
	end,
}
local function cubic(a: number, b: number, c: number, d: number, t0: number, t1: number, t2: number, t: number): number
	local m1 = ((b - a) / t0 - (c - a) / (t0 + t1) + (c - b) / t1) * t1
	local m2 = ((c - b) / t1 - (d - b) / (t1 + t2) + (d - c) / t2) * t1
	return b + m1 * t + (-3 * b + 3 * c - 2 * m1 - m2) * t * t + (2 * b - 2 * c + m1 + m2) * t * t * t
end
function Curve.getPoint(c, t, into)
	local p = c.points
	local n = if p[0] == nil then 0 else #p + 1
	local at = (n - (if c.closed then 0 else 1)) * t
	local i = math.floor(at)
	local w = at - i
	if c.closed then
		i = i % n
	elseif w == 0 and i == n - 1 then
		i, w = n - 2, 1
	end
	local p1, p2 = p[i % n], p[(i + 1) % n]
	local function beyond(a, b)
		return vec(2 * a.x - b.x, 2 * a.y - b.y, 2 * a.z - b.z)
	end
	local p0 = if c.closed or i > 0 then p[(i - 1) % n] else beyond(p[0], p[1])
	local p3 = if c.closed or i + 2 < n then p[(i + 2) % n] else beyond(p[n - 1], p[n - 2])
	local e = if c.kind == "chordal" then 0.5 elseif c.kind == "catmullrom" then 0 else 0.25
	local a, b, d = Vec.distanceToSquared(p0, p1) ^ e, Vec.distanceToSquared(p1, p2) ^ e, Vec.distanceToSquared(p2, p3) ^ e
	if b < 1e-4 then
		b = 1
	end
	if a < 1e-4 then
		a = b
	end
	if d < 1e-4 then
		d = b
	end
	return Vec.set(into or vec(), cubic(p0.x, p1.x, p2.x, p3.x, a, b, d, w), cubic(p0.y, p1.y, p2.y, p3.y, a, b, d, w), cubic(p0.z, p1.z, p2.z, p3.z, a, b, d, w))
end
local function lengths(c)
	if not c.len then
		local len, sum, last = { [0] = 0 }, 0, Curve.getPoint(c, 0)
		for i = 1, c.arcLengthDivisions do
			local q = Curve.getPoint(c, i / c.arcLengthDivisions)
			sum += Vec.distanceTo(q, last)
			len[i], last = sum, q
		end
		c.len = len
	end
	return c.len
end
function Curve.getLength(c)
	return lengths(c)[c.arcLengthDivisions]
end
local function even(c, u) -- the same share of the length, not of the points
	local len, n = lengths(c), c.arcLengthDivisions
	local want = u * len[n]
	local lo, hi = 0, n
	while lo < hi do
		local mid = math.floor((lo + hi) / 2)
		if len[mid] < want then
			lo = mid + 1
		else
			hi = mid
		end
	end
	local i = math.max(0, lo - 1)
	local gap = len[math.min(n, i + 1)] - len[i]
	return (i + (if gap > 0 then (want - len[i]) / gap else 0)) / n
end
function Curve.getPointAt(c, u, into)
	return Curve.getPoint(c, even(c, u), into)
end
function Curve.getTangent(c, t, into)
	local a, b = math.max(0, t - 1e-4), math.min(1, t + 1e-4)
	return Vec.normalize(Vec.subVectors(into or vec(), Curve.getPoint(c, b), Curve.getPoint(c, a)))
end
function Curve.getTangentAt(c, u, into)
	return Curve.getTangent(c, even(c, u), into)
end
function Curve.getSpacedPoints(c, n)
	local out = {}
	for i = 0, n do
		out[i] = Curve.getPointAt(c, i / n)
	end
	return out
end

----- objects
local Obj = class()
local function object(kind: string?): any
	return setmetatable({
		position = vec(),
		rotation = euler(),
		quaternion = quat(),
		scale = vec(1, 1, 1),
		visible = true,
		children = {},
		parent = nil,
		matrixWorld = matrix(),
		matrix = matrix(),
		matrixAutoUpdate = true,
		userData = {},
		up = vec(0, 1, 0),
		kind = kind,
		r1 = 0,
		r2 = 0,
		r3 = 0,
		q1 = ID,
	}, Obj)
end
Three.Object3D = { new = object }
Three.Group = { new = object }
Three.Scene = {
	new = function()
		local o = object()
		o.fog = { color = colour(0xffffff), near = 1, far = 1000 }
		return o
	end,
}
function Obj.add(o, ...)
	for i = 1, select("#", ...) do
		local child = select(i, ...)
		if child then
			if child.parent then
				Obj.remove(child.parent, child)
			end
			child.parent = o
			local n = #o.children
			o.children[if o.children[0] == nil then 0 else n + 1] = child
		end
	end
	return o
end
function Obj.remove(o, child)
	local list = o.children
	local n = if list[0] == nil then -1 else #list
	for i = 0, n do
		if list[i] == child then
			for j = i, n do
				list[j] = list[j + 1]
			end
			child.parent = nil
			child.gone = true
			break
		end
	end
	return o
end
function Obj.traverse(o, f)
	f(o)
	for i = 0, #o.children do
		if o.children[i] then
			Obj.traverse(o.children[i], f)
		end
	end
end
local function localTurn(o): CFrame -- which way something is turned: by its angles if they changed, or else as it was set
	local r, q = o.rotation, o.quaternion
	if r.x ~= o.r1 or r.y ~= o.r2 or r.z ~= o.r3 then
		o.r1, o.r2, o.r3 = r.x, r.y, r.z
		q.cf = turn(r)
	end
	return q.cf
end
Three.turned = localTurn
local function place(o, up)
	local m = o.matrixWorld
	local cf, size
	if o.matrixAutoUpdate then
		local p, s = o.position, o.scale
		cf, size = localTurn(o) + V(p.x, p.y, p.z), V(s.x, s.y, s.z)
	else
		cf, size = o.matrix.cf, o.matrix.s
	end
	if up then
		if up.s ~= ONE then
			cf = cf.Rotation + cf.Position * up.s
			size *= up.s
		end
		cf = up.cf * cf
	end
	m.cf, m.s = cf, size
	if o.bind then
		local held = o.bind()
		if held then
			m.cf = held
		end
	end
end
local function refresh(o)
	place(o, o.parent and o.parent.matrixWorld)
	for i = 0, #o.children do
		if o.children[i] then
			refresh(o.children[i])
		end
	end
end
local function lineage(o)
	if o.parent then
		lineage(o.parent)
	end
	place(o, o.parent and o.parent.matrixWorld)
end
Obj.updateMatrixWorld = refresh
function Obj.updateWorldMatrix(o, parents, kids)
	if parents and o.parent then
		lineage(o.parent)
	end
	if kids then
		refresh(o)
	else
		place(o, o.parent and o.parent.matrixWorld)
	end
end
function Obj.getWorldPosition(o, v)
	lineage(o)
	return put(v, o.matrixWorld.cf.Position)
end
function Obj.getWorldQuaternion(o, q)
	lineage(o)
	q.cf = o.matrixWorld.cf.Rotation
	return q
end
function Obj.localToWorld(o, v)
	return Vec.applyMatrix4(v, o.matrixWorld)
end
function Obj.lookAt(o, x, y, z)
	local to = if type(x) == "table" then real(x) else V(x, y, z)
	local at = real(o.position)
	if (to - at).Magnitude > 1e-6 then -- things face along +Z
		local f = (to - at).Unit
		local side = Vector3.yAxis:Cross(f)
		side = if side.Magnitude < 1e-6 then Vector3.xAxis else side.Unit
		o.quaternion.cf = CFrame.fromMatrix(ZERO, side, f:Cross(side), f)
	end
end
function Obj.rotateX(o, a)
	o.quaternion.cf = localTurn(o) * CFrame.Angles(a, 0, 0)
	return o
end
function Obj.rotateY(o, a)
	o.quaternion.cf = localTurn(o) * CFrame.Angles(0, a, 0)
	return o
end
function Obj.rotateZ(o, a)
	o.quaternion.cf = localTurn(o) * CFrame.Angles(0, 0, a)
	return o
end
function Obj.clone(o)
	local c = object(o.kind)
	c.geometry, c.material, c.visible, c.count = o.geometry, o.material, o.visible, o.count
	Vec.copy(c.position, o.position)
	Vec.copy(c.scale, o.scale)
	Eul.copy(c.rotation, o.rotation)
	c.quaternion.cf, c.r1, c.r2, c.r3 = o.quaternion.cf, o.r1, o.r2, o.r3
	for i = 0, #o.children do
		if o.children[i] then
			Obj.add(c, Obj.clone(o.children[i]))
		end
	end
	return c
end

Three.Mesh = {
	new = function(geo, mat, tag)
		local o = object(if tag == "map" or mat == "map" then nil else "mesh")
		o.geometry, o.material = geo or geometry(), if type(mat) == "table" then mat else material()
		return o
	end,
}
Three.Sprite = {
	new = function(mat, tag)
		return Three.Mesh.new(geometry(), mat, tag)
	end,
}
Three.Points = Three.Mesh
Three.InstancedMesh = {
	new = function(geo, mat, n, tag)
		local o = object(if tag == "map" then nil else "many")
		o.geometry, o.material, o.count = geo, if type(mat) == "table" then mat else material(), n
		o.at, o.size, o.tint, o.dirty = {}, {}, {}, {}
		o.instanceMatrix, o.instanceColor = {
			setUsage = function(q)
				return q
			end,
		}, {}
		return o
	end,
}
function Obj.setMatrixAt(o, i, m)
	o.at[i], o.size[i], o.dirty[i] = m.cf, m.s, true
end
function Obj.getMatrixAt(o, i, m)
	m.cf, m.s = o.at[i] or ID, o.size[i] or ONE
end
function Obj.setColorAt(o, i, c)
	local t = shade(c)
	if o.tint[i] ~= t then
		o.tint[i], o.repaint = t, true
	end
end

----- drawing: objects become parts, made the first time they're seen
local folder: Folder
local people: Model? = nil -- anyone with a face, kept together so they can be outlined
local SKIN = "e0a378"
local AWAY = C(0, 9000, 0)
local BASIC = Enum.Material.SmoothPlastic
type Piece = { part: BasePart, ink: BasePart?, prim: Prim, s: Vector3?, off: CFrame, wide: number }
local parts: { BasePart }, places: { CFrame } = {}, {}
local count = 0
Three.made = 0
Three.lines = true -- draw an ink line round everything
local BACK = CFrame.Angles(0, math.pi, 0) -- Studio turned the wedge round when it came in
local function stamp(name: string): BasePart
	local part = (Shapes:FindFirstChild(name) :: BasePart):Clone()
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.CFrame = AWAY
	part.Parent = folder
	Three.made += 1
	return part
end
local function piece(prim: Prim): Piece
	local part = stamp("unit_" .. prim.k)
	part.Material = BASIC
	part.CastShadow = prim.size.X * prim.size.Y * prim.size.Z > 0.004
	-- how wide its line is, from its middle size
	local z = prim.size
	local lo, hi = math.min(z.X, z.Y, z.Z), math.max(z.X, z.Y, z.Z)
	local mid = z.X + z.Y + z.Z - lo - hi
	local wide = if mid < 0.035 then 0 else math.min(math.clamp(0.014 + 0.012 * mid, 0.016, 0.1), 0.35 * lo + 0.012)
	return { part = part, ink = if wide > 0 and Three.lines then stamp("ink_" .. prim.k) else nil, prim = prim, s = nil, off = ID, wide = wide }
end
local function pieces(geo): { Piece }
	local out, face = table.create(#geo.prims), false
	for i, prim in geo.prims do
		out[i] = piece(prim)
		face = face or (prim.c ~= nil and prim.c:ToHex():lower() == SKIN)
	end
	if face then
		if not people then
			local model = Instance.new("Model")
			model.Name = "People"
			model.Parent = folder
			people = model
		end
		for _, p in ipairs(out) do
			p.part.Parent = people
			if p.ink then
				p.ink.Parent = people
			end
		end
	end
	return out
end
local function paint(list: { Piece }, mat, tint: Color3?)
	local m = mat.color
	local clear = if mat.transparent or mat.opacity < 1 then math.clamp(1 - mat.opacity, 0, 1) else 0
	for _, p in ipairs(list) do
		local c = p.prim.c or Color3.new(1, 1, 1)
		if tint then
			c = Color3.new(c.R * tint.R, c.G * tint.G, c.B * tint.B)
		end
		p.part.Color = Color3.new(math.min(1, c.R * m.r), math.min(1, c.G * m.g), math.min(1, c.B * m.b))
		p.part.Transparency = clear
		if mat.glow then
			p.part.Material = Enum.Material.Neon
		end
		if p.ink then
			p.ink.Transparency = if clear > 0.05 or mat.glow then 1 else 0
		end
	end
end
local function show(list: { Piece }, cf: CFrame, s: Vector3)
	for _, p in ipairs(list) do
		if p.s ~= s then
			p.s = s
			local at, size = grown(p.prim.cf, p.prim.size, s)
			p.off = at.Rotation + at.Position * STUD
			if p.prim.k == "w" then
				p.off *= BACK
			end
			size *= STUD
			p.part.Size = V(math.max(0.05, size.X), math.max(0.05, size.Y), math.max(0.05, size.Z))
			if p.ink then
				local w = p.wide * 2 * STUD
				p.ink.Size = p.part.Size + V(w, w, w)
			end
		end
		count += 1
		local at = cf * p.off
		parts[count], places[count] = p.part, at
		if p.ink then
			count += 1
			parts[count], places[count] = p.ink, at
		end
	end
end
local function hide(list: { Piece })
	for _, p in ipairs(list) do
		count += 1
		parts[count], places[count] = p.part, AWAY
		if p.ink then
			count += 1
			parts[count], places[count] = p.ink, AWAY
		end
	end
end
local function studs(cf: CFrame): CFrame
	return cf.Rotation + cf.Position * STUD
end
local function tone(m): number
	return m.color.r + m.color.g * 3 + m.color.b * 7 + m.opacity * 13
end

local eye = ZERO
local frame = 0
Three.FAR = 700 -- metres: moving things further off than this aren't shown
local FAR2, MID2 = Three.FAR ^ 2, 160 ^ 2 -- between these, they're moved every few frames, which looks the same from there
local function away(at: Vector3): number
	local dx, dz = at.X - eye.X, at.Z - eye.Z
	return dx * dx + dz * dz
end
local function draw(o, up, seen: boolean)
	seen = seen and o.visible ~= false and o.material ~= nil and o.material.visible ~= false or seen and o.visible ~= false and o.material == nil
	if not seen then
		if o.shown then -- hide it, and everything on it, once
			o.shown = false
			if o.pieces then
				hide(o.pieces)
				o.last = nil
			end
			if o.many then
				for i, list in o.many do
					hide(list)
					o.dirty[i] = true
				end
			end
			for i = 0, #o.children do
				if o.children[i] then
					draw(o.children[i], up, false)
				end
			end
		end
		return
	end
	o.shown = true
	place(o, up)
	local m = o.matrixWorld
	if o.kind == "mesh" and not o.ghost then
		if not o.pieces or o.built ~= o.geometry then
			if o.pieces then
				for _, p in o.pieces do
					p.part:Destroy()
					if p.ink then
						p.ink:Destroy()
					end
				end
			end
			o.pieces, o.built, o.tone, o.last = pieces(o.geometry), o.geometry, nil, nil
		end
		local t = tone(o.material)
		if o.tone ~= t then
			o.tone = t
			paint(o.pieces, o.material)
		end
		if o.last ~= m.cf or o.lastS ~= m.s then
			o.last, o.lastS = m.cf, m.s
			if m.s.X * m.s.Y * m.s.Z == 0 then
				hide(o.pieces)
			else
				show(o.pieces, studs(m.cf), m.s)
			end
		end
	elseif o.kind == "many" then
		o.many = o.many or {}
		local t = tone(o.material)
		local again = o.repaint or o.tone ~= t
		o.repaint, o.tone = false, t
		local far = o.last ~= m.cf
		o.last = m.cf
		for i, cf in o.at do
			local list = o.many[i]
			local s = o.size[i]
			local d2 = away(cf.Position)
			if i >= o.count or s.X == 0 and s.Y == 0 or d2 > (if o.far then o.far * o.far else FAR2) then
				if list and not list.gone then
					list.gone = true
					hide(list)
				end
				o.dirty[i] = true
				continue
			end
			if not o.dirty[i] and not far and not again or list and not again and d2 > MID2 and (frame + i) % 4 ~= 0 then
				continue
			end
			if not list then
				list = pieces(o.geometry)
				o.many[i] = list
				paint(list, o.material, o.tint[i])
			elseif again and (list.tint ~= o.tint[i] or list.tone ~= t) then
				paint(list, o.material, o.tint[i])
			end
			list.tint, list.tone, list.gone = o.tint[i], t, false
			o.dirty[i] = nil
			if m.cf == ID and m.s == ONE then
				show(list, studs(cf), s)
			else
				show(list, studs(m.cf * (cf.Rotation + cf.Position * m.s)), s * m.s)
			end
		end
	end
	for i = 0, #o.children do
		if o.children[i] then
			draw(o.children[i], m, true)
		end
	end
end
Three.near = 0
function Three.draw(scene)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Games"
		folder.Parent = workspace
	end
	count = 0
	frame += 1
	for i = 0, #scene.children do
		local o = scene.children[i]
		if not o then
			continue
		end
		local q = o.position
		local d2 = 0
		if q.x ~= 0 or q.z ~= 0 then
			d2 = away(V(q.x, 0, q.z))
		elseif o.geometry and o.geometry.prims[1] then -- built where it stands
			local first = o.geometry.prims[1].cf.Position
			if first.Magnitude > 50 then
				d2 = away(first)
			end
		end
		if d2 > FAR2 then
			draw(o, nil, false)
		elseif d2 < MID2 or (frame + i) % 4 == 0 or not o.shown then
			draw(o, nil, true)
		end
	end
	if count > 0 then
		for i = #parts, count + 1, -1 do
			parts[i], places[i] = nil, nil
		end
		workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
	Three.moved = count
end
Three.moved = 0
function Three.eye(at: Vector3)
	eye = at
end

return Three
