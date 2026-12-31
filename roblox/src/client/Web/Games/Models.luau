--!nocheck
-- Models built from simple shapes
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, OF, NAN = Js.T, Js.OF, Js.NAN
local W_core = require(Web.Core)
local PAL, Builder, lerp, THREE, damp, mat, matDS = W_core.PAL, W_core.Builder, W_core.lerp, W_core.THREE, W_core.damp, W_core.mat, W_core.matDS
local M = {}
local at, grp, M_, wheelGeo, CAR, clamp01, makeFigure, makeBike, makeBMX, makeSkate, makeSnowboard, makeSled
local skierGeo, makeCar, carGeo, makeTruck, makeMoto, makeTrain, makePlane, makeGlider, makeBalloon, makeChute, pedGeo
function makeFigure(_1)
	if _1 == nil then
		_1 = {}
	end
	local top = _1.top
	if top == nil then
		top = PAL.coral
	end
	local legs = _1.legs
	if legs == nil then
		legs = 0x35507e
	end
	local hair = _1.hair
	if hair == nil then
		hair = 0x4a2c2a
	end
	local skin = _1.skin
	if skin == nil then
		skin = PAL.skin
	end
	local f, J, set
	f = { g = THREE.Group.new() }
	J = function(p, x, y, z, b)
		local j = THREE.Group.new()
		j.position:set(x, y, z)
		if T(b) then
			j:add(b:mesh())
		end
		p:add(j)
		return j
	end
	f.hip = J(f.g, 0, 0.92, 0)
	f.body = J(f.hip, 0, 0, 0, Builder.new():box(legs, 0, 0.03, 0, 0.36, 0.2, 0.24):box(top, 0, 0.33, 0, 0.42, 0.46, 0.26):box(PAL.white, 0, 0.33, 0.135, 0.2, 0.14, 0.01))
	f.pack = Builder.new():box(PAL.mustard, 0, 0.36, -0.21, 0.34, 0.42, 0.18):box(PAL.dark, 0, 0.36, -0.31, 0.2, 0.2, 0.03):mesh()
	f.body:add(f.pack)
	f.belly = Builder.new():ball(top, 0, 0.22, 0.03, 0.225, 0.2, 0.19, 3):mesh()
	f.chest = Builder.new():box(top, 0, 0.46, 0, 0.46, 0.2, 0.28):mesh()
	f.chest.visible = false
	f.belly.visible = false
	f.body:add(f.belly, f.chest)
	f.head = J(
		f.body,
		0,
		0.62,
		0,
		Builder.new()
			:cyl(skin, 0, 0, 0, 0.07, 0.12)
			:ball(skin, 0, 0.17, 0, 0.155, 0.175, 0.16, 2)
			:ball(hair, 0, 0.21, -0.03, 0.17, 0.16, 0.165, 2)
			:box(PAL.ink, -0.055, 0.17, 0.145, 0.025, 0.045, 0.02)
			:box(PAL.ink, 0.055, 0.17, 0.145, 0.025, 0.045, 0.02)
	)
	f.helmet = Builder.new():ball(PAL.mustard, 0, 0.23, -0.01, 0.205, 0.17, 0.215, 2):box(PAL.mustard, 0, 0.22, 0.16, 0.26, 0.03, 0.14):box(PAL.white, 0, 0.36, -0.01, 0.06, 0.06, 0.3):mesh()
	f.head:add(f.helmet)
	f.arm = Js.map({ [0] = 1, -1 }, function(s)
		local a = J(f.body, 0.26 * s, 0.5, 0, Builder.new():cyl(top, 0, -0.13, 0, 0.065, 0.28, 0, 0, 0, 8))
		a.e = J(a, 0, -0.27, 0, Builder.new():cyl(skin, 0, -0.11, 0, 0.05, 0.24, 0, 0, 0, 8):ball(skin, 0, -0.25, 0, 0.065))
		return a
	end)
	f.leg = Js.map({ [0] = 1, -1 }, function(s)
		local l = J(f.hip, 0.1 * s, -0.02, 0, Builder.new():cyl(legs, 0, -0.2, 0, 0.085, 0.44, 0, 0, 0, 8))
		l.k = J(l, 0, -0.42, 0, Builder.new():cyl(legs, 0, -0.18, 0, 0.07, 0.4, 0, 0, 0, 8))
		l.f = J(l.k, 0, -0.42, 0, Builder.new():box(PAL.white, 0, -0.01, 0.05, 0.13, 0.11, 0.28):box(PAL.red, 0, -0.055, 0.05, 0.135, 0.03, 0.285))
		l.gear = {}
		local add = function(k, b)
			local m = b:mesh()
			m.visible = false
			l.f:add(m)
			l.gear[k] = m
		end
		local quad = Builder.new():box(PAL.coral, 0, 0, 0.04, 0.15, 0.16, 0.3):box(PAL.dark, 0, -0.09, 0.05, 0.1, 0.03, 0.3)
		for _, x in OF({ [0] = -0.06, 0.06 }) do
			for _, z in OF({ [0] = -0.05, 0.15 }) do
				quad:cyl(PAL.mustard, x, -0.13, z, 0.045, 0.05, 0, 0, math.pi / 2, 8)
			end
		end
		quad:cyl(PAL.red, 0, -0.1, 0.22, 0.03, 0.05)
		add("quad", quad)
		local inl = Builder.new():box(PAL.teal, 0, 0.02, 0.02, 0.15, 0.22, 0.28):box(PAL.white, 0, -0.09, 0.05, 0.04, 0.06, 0.34)
		for i = 0, 3 do
			inl:cyl(PAL.ink, 0, -0.13, -0.08 + i * 0.088, 0.042, 0.035, 0, 0, math.pi / 2, 10)
		end
		add("inline", inl)
		local boot = function(c)
			return Builder.new():box(c, 0, 0.03, 0.03, 0.15, 0.24, 0.29):box(PAL.white, 0, 0.02, 0.17, 0.1, 0.05, 0.03)
		end
		add("ski", boot(PAL.plum):box(PAL.red, 0, -0.1, 0.12, 0.1, 0.03, 1.62):box(PAL.cream, 0, -0.083, 0.12, 0.05, 0.012, 1.4):box(PAL.red, 0, -0.055, 1.01, 0.1, 0.025, 0.24, -0.42, 0, 0))
		add("board", boot(PAL.dark))
		add("sled", boot(PAL.dark))
		add("ice", Builder.new():box(PAL.white, 0, 0.03, 0.02, 0.15, 0.24, 0.28):box(PAL.blue, 0, -0.03, 0.02, 0.155, 0.04, 0.285):box(PAL.steel, 0, -0.12, 0.05, 0.018, 0.09, 0.36))
		return l
	end)
	f.poles = Js.map(f.arm, function(a)
		local m = Builder.new():rod(PAL.dark, 0, -0.25, 0.03, 0, 0.4, -0.96, 0.014):cyl(PAL.mustard, 0, 0.34, -0.87, 0.06, 0.02, -1, 0, 0):mesh()
		m.visible = false
		a.e:add(m)
		return m
	end)
	f.t = 0
	f.p = {}
	f.kind = ""
	set = function(o, x, y, z, k, dt)
		if x == nil then
			x = 0
		end
		if y == nil then
			y = 0
		end
		if z == nil then
			z = 0
		end
		if k == nil then
			k = 14
		end
		if dt == nil then
			dt = 0.016
		end
		o.rotation.x = damp(o.rotation.x, x, k, dt)
		o.rotation.y = damp(o.rotation.y, y, k, dt)
		o.rotation.z = damp(o.rotation.z, z, k, dt)
	end
	f.gear = function(k)
		Js.forEach(f.leg, function(l)
			for _, n in OF(Js.Object.keys(l.gear)) do
				l.gear[n].visible = n == k
			end
		end)
		Js.forEach(f.poles, function(p)
			p.visible = k == "ski"
		end)
		f.g.rotation.y = 0
		do
			local _2 = ({ quad = 0.1, inline = 0.1, ice = 0.1, skate = 0.14, board = 0.075, ski = 0.045 })[k]
			f.lift = if _2 ~= nil then _2 else 0
		end
	end
	f.pose = function(name, dt, o)
		if o == nil then
			o = {}
		end
		f.t += dt * (if o.rate ~= nil then o.rate else 1)
		local s = math.sin(f.t)
		local c = math.cos(f.t)
		local A = f.arm
		local L = f.leg
		local k = if o.k ~= nil then o.k else 14
		local y = 0.92
		local bz = 0
		local by = 0
		local k2 = 8
		local arm = function(i, x, z, e)
			set(A[i], x, 0, z, k, dt)
			set(A[i].e, e, 0, 0, k, dt)
		end
		local leg = function(i, x, z, kn, ft, ry)
			if ft == nil then
				ft = 0
			end
			if ry == nil then
				ry = 0
			end
			set(L[i], x, ry, z, k, dt)
			set(L[i].k, kn, 0, 0, k, dt)
			set(L[i].f, ft, 0, 0, k, dt)
		end
		local bx = 0
		local hx = 0
		local hy = 0
		local gx = 0
		if name == "walk" then
			local a = if o.amp ~= nil then o.amp else 0
			leg(0, -s * a, 0, math.max(0, c) * a * 1.3)
			leg(1, s * a, 0, math.max(0, -c) * a * 1.3)
			arm(0, s * a * 0.9, 0.08, -0.2 - a * 0.7)
			arm(1, -s * a * 0.9, -0.08, -0.2 - a * 0.7)
			y -= math.abs(s) * a * 0.05
			bx = a * 0.14
		elseif name == "jump" then
			leg(0, -0.7, 0.05, 1.1)
			leg(1, -0.2, -0.05, 0.7)
			arm(0, -0.6, 0.9, -0.4)
			arm(1, -0.6, -0.9, -0.4)
			bx = 0.1
		elseif name == "skate" then
			local a = if o.amp ~= nil then o.amp else 0
			local st = if T(o.stop) then 1 else 0
			leg(0, -0.35 - math.max(0, s) * -0.3 * a, math.max(0, s) * 0.55 * a + st * 0.12, 0.6, -0.25)
			leg(1, -0.35 - math.max(0, -s) * -0.3 * a, -math.max(0, -s) * 0.55 * a - st * 0.12, 0.6, -0.25)
			arm(0, -0.2 + s * a, 0.35, -0.6)
			arm(1, -0.2 - s * a, -0.35, -0.6)
			y = 0.85
			bx = 0.3 + 0.15 * a
			hx = -0.25
		elseif name == "tilt" then
			local d = o.dir
			leg(0, -0.3 - d * 0.1, 0.1, 0.45, d * 0.45)
			leg(1, -0.3 - d * 0.1, -0.1, 0.45, d * 0.45)
			arm(0, -0.3, 1.25 + (if o.wob ~= nil then o.wob else 0), -0.2)
			arm(1, -0.3, -1.25 + (if o.wob ~= nil then o.wob else 0), -0.2)
			y = 0.87
			bx = 0.2 + d * 0.12
		elseif name == "bike" then
			local p = f.t
			for _, i in OF({ [0] = 0, 1 }) do
				local q = p + i * math.pi
				local fy = math.sin(q) * 0.17
				local fz = math.cos(q) * 0.17
				leg(i, -1 - fy * 2 - fz * 0.8, 0, 1.25 + fy * 2.6, -0.2)
			end
			arm(0, -1.25, 0.06, -0.25)
			arm(1, -1.25, -0.06, -0.25)
			y = 0.98
			bz = -0.22
			bx = 0.5
			hx = -0.35
			if T(o.stand) then
				y += 0.14 * o.stand
				bz += 0.1 * o.stand
			end
		elseif name == "moto" then
			leg(0, -1.25, 0.28, 1.35, 0)
			leg(1, -1.25, -0.28, 1.35, 0)
			arm(0, -1.15, 0.2, -0.35)
			arm(1, -1.15, -0.2, -0.35)
			y = 0.86
			bz = -0.18
			bx = 0.4 + (if o.tuck ~= nil then o.tuck else 0)
			hx = -0.3
		elseif name == "sit" then
			leg(0, -1.5, 0.1, 1.4)
			leg(1, -1.5, -0.1, 1.4)
			arm(0, -1.1, 0, -0.4)
			arm(1, -1.1, 0, -0.4)
			y = 0.5
		elseif name == "fall" then
			gx = math.pi / 2 - 0.15
			leg(0, 0.25 + s * 0.06, 0.35, 0.7)
			leg(1, 0.25 - s * 0.06, -0.35, 0.7)
			arm(0, -0.3, 1.75 + s * 0.06, -0.8)
			arm(1, -0.3, -1.75 + s * 0.06, -0.8)
			hx = -0.7
		elseif name == "prone" then
			gx = math.pi / 2 - 0.12
			leg(0, 0.06 + s * 0.02, 0.05, 0.12, 0.9)
			leg(1, 0.06 - s * 0.02, -0.05, 0.12, 0.9)
			arm(0, -0.95, 0.18, -0.75)
			arm(1, -0.95, -0.18, -0.75)
			hx = -0.75
		elseif name == "chute" then
			local u = if T(o.flare) then -1.3 else -2.75
			leg(0, -0.25 + s * 0.07, 0.06, 0.35)
			leg(1, -0.25 - s * 0.07, -0.06, 0.35)
			arm(0, u - (if o.x > 0 then 0 else (if o.x ~= nil then o.x else 0) * -0.7), 0.22, -0.35)
			arm(1, u + (if o.x > 0 then o.x * 0.7 else 0), -0.22, -0.35)
		elseif name == "climb" then
			local a = if o.amp ~= nil then o.amp else 0
			arm(0, -2.75 + s * 0.45 * a, 0.22, -0.35 + s * 0.5 * a)
			arm(1, -2.75 - s * 0.45 * a, -0.22, -0.35 - s * 0.5 * a)
			leg(0, -0.95 - s * 0.5 * a, 0.3, 1.35 + s * 0.45 * a, 0.3)
			leg(1, -0.95 + s * 0.5 * a, -0.3, 1.35 - s * 0.45 * a, 0.3)
			y = 0.86
			bx = 0.06
			hx = -0.45
			bz = -0.06
		elseif name == "stand" then
			local c = if o.crouch ~= nil then o.crouch else 0
			local w = if o.wob ~= nil then o.wob else 0
			local p = if o.push ~= nil then o.push else 0
			local sw = if o.ph == nil then s else math.sin(o.ph)
			leg(0, lerp(-0.5, -0.95, c), 0.34, lerp(0.8, 1.62, c), lerp(-0.3, -0.67, c))
			leg(1, lerp(-0.5, -0.95, c) + p * sw * 0.75, -0.34 * (1 - p * 0.5), lerp(0.8, 1.62, c) - p * 0.35, lerp(-0.3, -0.67, c))
			y = lerp(0.8, 0.62, c) - p * 0.03
			bx = lerp(0.2, 0.55, c)
			hx = -bx * 0.4
			hy = 1.05
			if T(o.grab) then
				local g = o.grab
				arm(g.hand, g.x, g.z, if g.e ~= nil then g.e else -0.1)
				arm(1 - g.hand, -0.3, if T(g.hand) then 1.7 else -1.7, -0.3)
				bx = 0.85
				y -= 0.04
			else
				arm(0, -0.25, 1.05 + w, -0.35)
				arm(1, -0.25, -1.05 + w, -0.35)
			end
		elseif name == "ski" then
			local u = if o.tuck ~= nil then o.tuck else 0
			local p = if o.stop ~= nil then o.stop else 0
			local l = if o.steer ~= nil then o.steer else 0
			local r = if o.push ~= nil then o.push else 0
			for _, i in OF({ [0] = 0, 1 }) do
				local q = if T(i) then -1 else 1
				local b = clamp01(-l * q) * 0.3
				leg(i, lerp(-0.55, -1.1, u) - b * 0.6, q * (0.06 + p * 0.2), lerp(1, 1.75, u) + b * 1.2, lerp(-0.45, -0.65, u) - b * 0.6, -q * p * 0.24)
			end
			local d = r * s * 0.55
			arm(0, lerp(-0.75, -1.3, u) + d, 0.3 - u * 0.2, lerp(-0.75, -0.85, u))
			arm(1, lerp(-0.75, -1.3, u) + d, -0.3 + u * 0.2, lerp(-0.75, -0.85, u))
			if T(o.grab) then
				local g = o.grab
				arm(g.hand, g.x, g.z, if g.e ~= nil then g.e else -0.1)
				arm(1 - g.hand, -0.4, if T(g.hand) then 1.5 else -1.5, -0.3)
				for _, i in OF({ [0] = 0, 1 }) do
					leg(i, -1.15, (if T(i) then -1 else 1) * 0.08, 1.9, -0.7, (if T(i) then -1 else 1) * (if g.cross ~= nil then g.cross else 0))
				end
			end
			y = lerp(0.845, 0.635, u) - p * 0.03
			bx = lerp(0.45, 1.05, u) + r * 0.1
			hx = -bx * 0.75
			bz = lerp(-0.05, -0.16, u)
		elseif name == "sled" then
			leg(0, -1.42, 0.16, 0.28, 0.1)
			leg(1, -1.42, -0.16, 0.28, 0.1)
			arm(0, -0.95, 0.16, -0.2)
			arm(1, -0.95, -0.16, -0.2)
			y = 0.36
			bz = -0.28
			bx = -0.12 + (if o.lean ~= nil then o.lean else 0)
			hx = 0.05
		elseif name == "belly" then
			gx = math.pi / 2
			leg(0, 0.04, 0.07, 0.1, 0.8)
			leg(1, 0.04, -0.07, 0.1, 0.8)
			arm(0, -2.5, 0.1, -0.3)
			arm(1, -2.5, -0.1, -0.3)
			y = -0.12
			bz = -0.36
			hx = -0.75
			k2 = 9
		elseif name == "nohand" then
			leg(0, -0.95, 0.06, 1.35, -0.3)
			leg(1, -0.95, -0.06, 1.35, -0.3)
			arm(0, -0.4, 2.1, -0.1)
			arm(1, -0.4, -2.1, -0.1)
			y = 1.04
			bz = -0.2
			bx = 0.05
			hx = -0.1
		elseif name == "superman" then
			leg(0, 0.95, 0.1, 0.1, 0.7)
			leg(1, 0.95, -0.1, 0.1, 0.7)
			arm(0, -1.9, 0.1, -0.1)
			arm(1, -1.9, -0.1, -0.1)
			y = 1.3
			bz = -0.45
			bx = 0.85
			hx = -0.7
		elseif name == "nofoot" then
			leg(0, -0.35, 1.15, 0.15)
			leg(1, -0.35, -1.15, 0.15)
			arm(0, -1.1, 0.1, -0.25)
			arm(1, -1.1, -0.1, -0.25)
			y = 1.1
			bz = -0.24
			bx = 0.4
			hx = -0.3
		elseif name == "swim" then
			local p = o.ph
			local sp = math.sin(p)
			local cp = math.cos(p)
			local spin = function(i, a, z, e)
				local t = math.atan2(math.sin(a), math.cos(a))
				local r = A[i].rotation
				r.x += math.atan2(math.sin(t - r.x), math.cos(t - r.x)) * math.min(1, dt * 18)
				r.z = damp(r.z, z, k, dt)
				set(A[i].e, e, 0, 0, k, dt)
			end
			local kick = function(n, a)
				local q = math.sin(p * n)
				leg(0, 0.05 + q * a, 0.04, 0.12 + math.max(0, -q) * a * 1.4, 0.9)
				leg(1, 0.05 - q * a, -0.04, 0.12 + math.max(0, q) * a * 1.4, 0.9)
			end
			if o.st == "crawl" then
				gx = 1.5
				spin(0, p, 0.12, -0.15 - 0.9 * math.max(0, math.sin(p)))
				spin(1, p + math.pi, -0.12, -0.15 - 0.9 * math.max(0, -math.sin(p)))
				kick(3, 0.26)
				o.twist = sp * 0.42
				hx = -0.25
				hy = 0.75 * math.max(0, sp)
			elseif o.st == "fly" then
				gx = 1.48 + sp * 0.14
				local e = -0.1 - 0.3 * math.max(0, sp)
				local z = 0.25 + 0.5 * math.max(0, sp)
				spin(0, p, z, e)
				spin(1, p, -z, e)
				local q = math.sin(p * 2)
				leg(0, 0.05 + q * 0.3, 0.03, 0.15 + math.max(0, -q) * 0.5, 0.9)
				leg(1, 0.05 + q * 0.3, -0.03, 0.15 + math.max(0, -q) * 0.5, 0.9)
				hx = -0.2 - 0.5 * math.max(0, sp)
				bx = sp * 0.12
			elseif o.st == "breast" or o.st == "glide" then
				gx = 1.46
				local u = math.fmod(p / 6.283, 1)
				local w = if u < 0.4 then math.sin(u / 0.4 * math.pi) else 0
				local f = if u > 0.3 and u < 0.75 then math.sin((u - 0.3) / 0.45 * math.pi) else 0
				arm(0, -3 + w * 1.25, 0.06 + w * 0.95, -0.08 - f * 1.1)
				arm(1, -3 + w * 1.25, -0.06 - w * 0.95, -0.08 - f * 1.1)
				leg(0, 0.04 - f * 0.75, 0.05 + f * 0.6, 0.08 + f * 1.55, 0.7 - f * 0.6)
				leg(1, 0.04 - f * 0.75, -0.05 - f * 0.6, 0.08 + f * 1.55, 0.7 - f * 0.6)
				hx = if o.st == "glide" then -0.35 else -0.45 - w * 0.35
			elseif o.st == "dog" then
				gx = 1.12
				arm(0, -2.05 + sp * 0.55, 0.12, -0.75 + cp * 0.4)
				arm(1, -2.05 - sp * 0.55, -0.12, -0.75 - cp * 0.4)
				kick(1.3, 0.42)
				hx = -0.95
			elseif o.st == "back" then
				gx = -1.44
				arm(0, -0.35 + sp * 0.1, 1.15, -0.15)
				arm(1, -0.35 + sp * 0.1, -1.15, -0.15)
				leg(0, -0.08 + sp * 0.07, 0.12, 0.12, 0.5)
				leg(1, -0.08 - sp * 0.07, -0.12, 0.12, 0.5)
				hx = 0.2
			else
				gx = 0.12
				arm(0, -0.75, 0.75 + sp * 0.4, -0.5)
				arm(1, -0.75, -0.75 - sp * 0.4, -0.5)
				leg(0, -0.55 + sp * 0.3, 0.22, 0.85 - cp * 0.35)
				leg(1, -0.55 - sp * 0.3, -0.22, 0.85 + cp * 0.35)
				hx = -0.12
			end
			k2 = 5
		elseif name == "golf" then
			local a = if o.s ~= nil then o.s else 0
			local q = math.abs(a)
			leg(0, -0.2, 0.17, 0.32, -0.12)
			leg(1, -0.2, -0.17, 0.32, -0.12)
			arm(0, lerp(-0.56, -1.95, q), -0.3 + a * 0.25, lerp(-0.05, if a < 0 then -0.1 else -0.7, q))
			arm(1, lerp(-0.56, -1.95, q), 0.3 + a * 0.25, lerp(-0.05, if a < 0 then -0.7 else -0.1, q))
			o.twist = a * 1.25
			y = 0.885
			bx = if T(o.putt) then 0.5 else 0.4 - q * 0.15
			hx = 0.1
			hy = -a * (if a > 0 then 0.1 else 1)
		elseif name == "tumble" then
			leg(0, -1.4, 0.2, 1.8)
			leg(1, -1.2, -0.2, 1.7)
			arm(0, -1.2, 0.6, -1)
			arm(1, -1.2, -0.6, -1)
			bx = 0.5
			hx = 0.3
			y = 0.6
		end
		f.hip.position.y = damp(f.hip.position.y, y + (if f.lift ~= nil then f.lift else 0), k, dt)
		f.hip.position.z = damp(f.hip.position.z, bz, k, dt)
		set(f.body, bx, if o.twist ~= nil then o.twist else 0, 0, k, dt)
		set(f.head, hx, hy, 0, k, dt)
		f.g.rotation.x = damp(f.g.rotation.x, gx, k2, dt)
	end
	f.raw = function(j)
		local A = f.arm
		local L = f.leg
		f.g.rotation:set(j[6], 0, j[7])
		f.g.position:set(0, 0, 0)
		f.hip.position:set(0, j[0], j[1])
		f.body.rotation:set(j[2], j[3], 0)
		f.head.rotation:set(j[4], j[5], 0)
		for _, i in OF({ [0] = 0, 1 }) do
			local q = 8 + i * 3
			local l = 14 + i * 4
			A[i].rotation:set(j[q], 0, j[q + 1])
			A[i].e.rotation:set(j[q + 2], 0, 0)
			L[i].rotation:set(j[l], 0, j[l + 1])
			L[i].k.rotation:set(j[l + 2], 0, 0)
			L[i].f.rotation:set(j[l + 3], 0, 0)
		end
	end
	f.gear("")
	return f
end
M.makeFigure = makeFigure
function makeBike()
	local rim, c, B, back, fork, front, g
	rim = function(c)
		local b = Builder.new():geo(THREE.TorusGeometry.new(0.33, 0.028, 6, 20):rotateY(math.pi / 2), PAL.ink):cyl(PAL.steel, 0, 0, 0, 0.04, 0.1, 0, 0, math.pi / 2, 8)
		for i = 0, 3 do
			local a = i * math.pi / 4
			b:rod(c, 0, math.sin(a) * 0.32, math.cos(a) * 0.32, 0, -math.sin(a) * 0.32, -math.cos(a) * 0.32, 0.006, 4)
		end
		return b:mesh()
	end
	c = PAL.teal
	B = Builder.new()
		:rod(c, 0, 0.36, -0.52, 0, 0.42, -0.02, 0.02)
		:rod(c, 0, 0.36, -0.52, 0, 0.82, -0.2, 0.016)
		:rod(c, 0, 0.42, -0.02, 0, 0.9, -0.24, 0.024)
		:rod(c, 0, 0.78, -0.18, 0, 0.84, 0.36, 0.026)
		:rod(c, 0, 0.42, -0.02, 0, 0.76, 0.37, 0.028)
		:box(PAL.ink, 0, 0.93, -0.26, 0.15, 0.06, 0.28)
		:cyl(PAL.dark, 0.05, 0.42, -0.02, 0.1, 0.02, 0, 0, math.pi / 2, 12)
	back = at(rim(PAL.steel), 0, 0.36, -0.52)
	fork = at(
		grp(
			Builder.new()
				:rod(PAL.white, 0.05, -0.42, 0.12, 0.05, 0.05, 0, 0.016)
				:rod(PAL.white, -0.05, -0.42, 0.12, -0.05, 0.05, 0, 0.016)
				:rod(PAL.dark, 0, 0.02, 0, 0, 0.22, -0.04, 0.02)
				:rod(PAL.dark, -0.28, 0.24, -0.03, 0.28, 0.24, -0.03, 0.017)
				:box(PAL.red, 0.27, 0.24, -0.05, 0.12, 0.045, 0.045)
				:box(PAL.red, -0.27, 0.24, -0.05, 0.12, 0.045, 0.045)
				:mesh()
		),
		0,
		0.8,
		0.39
	)
	front = at(rim(PAL.steel), 0, -0.44, 0.12)
	fork:add(front)
	g = grp(B:mesh(), back, fork)
	return { g = g, wheels = { [0] = back, front }, fork = fork, r = 0.36 }
end
M.makeBike = makeBike
function makeBMX()
	local rim, c, B, back, front, fork
	rim = function()
		local b = Builder.new():geo(THREE.TorusGeometry.new(0.235, 0.042, 6, 18):rotateY(math.pi / 2), PAL.ink):cyl(PAL.steel, 0, 0, 0, 0.04, 0.34, 0, 0, math.pi / 2, 8)
		for i = 0, 3 do
			local a = i * math.pi / 4
			b:rod(PAL.mustard, 0, math.sin(a) * 0.22, math.cos(a) * 0.22, 0, -math.sin(a) * 0.22, -math.cos(a) * 0.22, 0.008, 4)
		end
		return b:mesh()
	end
	c = PAL.coral
	B = Builder.new()
		:rod(c, 0, 0.28, -0.45, 0, 0.36, -0.04, 0.02)
		:rod(c, 0, 0.28, -0.45, 0, 0.6, -0.2, 0.017)
		:rod(c, 0, 0.36, -0.04, 0, 0.64, -0.21, 0.025)
		:rod(c, 0, 0.6, -0.18, 0, 0.72, 0.3, 0.027)
		:rod(c, 0, 0.36, -0.04, 0, 0.62, 0.32, 0.03)
		:box(PAL.ink, 0, 0.67, -0.23, 0.13, 0.05, 0.24)
		:cyl(PAL.steel, 0.05, 0.36, -0.04, 0.08, 0.02, 0, 0, math.pi / 2, 12)
	back = at(rim(), 0, 0.28, -0.45)
	front = at(rim(), 0, -0.4, 0.1)
	fork = at(
		grp(
			Builder.new()
				:rod(PAL.white, 0.06, -0.4, 0.1, 0.05, 0.05, 0, 0.018)
				:rod(PAL.white, -0.06, -0.4, 0.1, -0.05, 0.05, 0, 0.018)
				:rod(PAL.dark, 0, 0.02, 0, 0, 0.1, -0.03, 0.022)
				:rod(PAL.dark, 0, 0.1, -0.03, 0.2, 0.36, 0, 0.016)
				:rod(PAL.dark, 0, 0.1, -0.03, -0.2, 0.36, 0, 0.016)
				:rod(PAL.dark, -0.12, 0.25, -0.02, 0.12, 0.25, -0.02, 0.013)
				:rod(PAL.dark, -0.32, 0.37, -0.04, 0.32, 0.37, -0.04, 0.017)
				:box(PAL.mustard, 0.29, 0.37, -0.05, 0.12, 0.05, 0.05)
				:box(PAL.mustard, -0.29, 0.37, -0.05, 0.12, 0.05, 0.05)
				:mesh(),
			front
		),
		0,
		0.68,
		0.32
	)
	return { g = grp(B:mesh(), back, fork), wheels = { [0] = back, front }, fork = fork, r = 0.28 }
end
M.makeBMX = makeBMX
function makeSkate()
	local b, m
	b = Builder.new()
		:box(PAL.dark, 0, 0.125, 0, 0.21, 0.022, 0.56)
		:box(PAL.dark, 0, 0.15, 0.345, 0.2, 0.022, 0.17, -0.32, 0, 0)
		:box(PAL.dark, 0, 0.15, -0.345, 0.2, 0.022, 0.17, 0.32, 0, 0)
		:box(PAL.coral, 0, 0.11, 0, 0.205, 0.014, 0.56)
		:box(PAL.coral, 0, 0.135, 0.345, 0.195, 0.014, 0.17, -0.32, 0, 0)
		:box(PAL.coral, 0, 0.135, -0.345, 0.195, 0.014, 0.17, 0.32, 0, 0)
	for _, z in OF({ [0] = -0.2, 0.2 }) do
		b:box(PAL.steel, 0, 0.085, z, 0.14, 0.04, 0.05)
		for _, x in OF({ [0] = -0.09, 0.09 }) do
			b:cyl(PAL.mustard, x, 0.045, z, 0.045, 0.04, 0, 0, math.pi / 2, 10)
		end
	end
	m = b:mesh()
	m.position.y = -0.12
	return at(grp(m), 0, 0.12, 0)
end
M.makeSkate = makeSkate
function makeSnowboard()
	local c, b, m
	c = PAL.teal
	b = Builder.new()
		:box(c, 0, 0.035, 0, 0.27, 0.03, 1.1)
		:cyl(c, 0, 0.05, 0.6, 0.135, 0.03, -0.2, 0, 0, 14)
		:cyl(c, 0, 0.05, -0.6, 0.135, 0.03, 0.2, 0, 0, 14)
		:box(PAL.mustard, 0, 0.053, 0, 0.1, 0.01, 1.05)
		:box(PAL.dark, 0, 0.06, 0.28, 0.24, 0.04, 0.13, 0, 0.3, 0)
		:box(PAL.dark, 0, 0.06, -0.28, 0.24, 0.04, 0.13, 0, -0.3, 0)
	m = b:mesh()
	m.position.y = -0.05
	return at(grp(m), 0, 0.05, 0)
end
M.makeSnowboard = makeSnowboard
function makeSled()
	local b
	b = Builder.new()
	for _, x in OF({ [0] = -0.22, 0.22 }) do
		b:box(PAL.red, x, 0.03, -0.05, 0.04, 0.035, 1.15)
			:rod(PAL.red, x, 0.03, 0.52, x, 0.12, 0.68, 0.02)
			:rod(PAL.red, x, 0.12, 0.68, x, 0.26, 0.66, 0.02)
			:rod(PAL.red, x, 0.26, 0.66, x, 0.26, 0.5, 0.02)
		for _, z in OF({ [0] = -0.42, 0, 0.4 }) do
			b:rod(PAL.red, x, 0.03, z, x, 0.22, z, 0.018)
		end
	end
	for i = 0, 4 do
		b:box(if math.fmod(i, 2) ~= 0 then 0xc08a55 else PAL.wood, -0.2 + i * 0.1, 0.24, -0.02, 0.085, 0.03, 1.15)
	end
	b:box(PAL.wood, 0, 0.215, 0.4, 0.5, 0.03, 0.07)
		:box(PAL.wood, 0, 0.215, -0.42, 0.5, 0.03, 0.07)
		:rod(PAL.cream, -0.2, 0.27, 0.55, 0, 0.3, 0.2, 0.012)
		:rod(PAL.cream, 0.2, 0.27, 0.55, 0, 0.3, 0.2, 0.012)
	return grp(b:mesh())
end
M.makeSled = makeSled
function makeCar(color)
	if color == nil then
		color = PAL.coral
	end
	local g, w, W
	g = grp(CAR(color):mesh())
	w = wheelGeo(0.34, 0.24)
	W = Js.map({ [0] = { [0] = 0.78, 1.28 }, { [0] = -0.78, 1.28 }, { [0] = 0.78, -1.3 }, { [0] = -0.78, -1.3 } }, function(_3, i)
		local x = _3[0]
		local z = _3[1]
		local p = at(THREE.Group.new(), x, 0.34, z)
		local m = M_(w)
		p:add(m)
		p.m = m
		p.front = (i or NAN) < 2
		g:add(p)
		return p
	end)
	return { g = g, W = W, r = 0.34 }
end
M.makeCar = makeCar
function makeTruck()
	local c, cab, g, w, W, t, trailer
	c = PAL.blue
	cab = Builder.new()
		:prism(c, { [0] = { [0] = -0.1, 0.75 }, { [0] = -0.1, 3.1 }, { [0] = 1.75, 3.1, 0.94 }, { [0] = 2.15, 1.9 }, { [0] = 2.2, 0.55 }, { [0] = 0.6, 0.55 } }, 2.35, 0, 0, 0.7)
		:prism(PAL.dark, { [0] = { [0] = 1.82, 2.92, 0.92 }, { [0] = 2.2, 1.98, 0.96 }, { [0] = 2.12, 1.95, 0.96 }, { [0] = 1.7, 2.9, 0.92 } }, 2.3, 0, 0, 0.73)
		:box(PAL.dark, 0, 0.75, -0.9, 1.1, 0.3, 5)
		:box(PAL.steel, 0, 0.6, 2.92, 2.3, 0.4, 0.2)
		:box(PAL.line, 0.85, 0.95, 2.93, 0.4, 0.22, 0.08)
		:box(PAL.line, -0.85, 0.95, 2.93, 0.4, 0.22, 0.08)
		:box(PAL.white, 0, 1.4, 2.9, 1.5, 0.5, 0.06)
		:box(PAL.dark, 1.19, 2.35, 1.55, 0.04, 0.8, 0.9)
		:box(PAL.dark, -1.19, 2.35, 1.55, 0.04, 0.8, 0.9)
		:cyl(PAL.steel, 1, 2, 0.35, 0.1, 3)
		:cyl(PAL.dark, 0, 0.98, -1.9, 0.6, 0.14)
		:box(c, 0, 3.3, 1.2, 1.9, 0.4, 1)
	g = grp(cab:mesh())
	w = wheelGeo(0.5, 0.34, PAL.white)
	W = Js.map({ [0] = { [0] = 1, 2.1 }, { [0] = -1, 2.1 }, { [0] = 1, -1.4 }, { [0] = -1, -1.4 }, { [0] = 1, -2.5 }, { [0] = -1, -2.5 } }, function(_4, i)
		local x = _4[0]
		local z = _4[1]
		local p = at(THREE.Group.new(), x, 0.5, z)
		local m = M_(w)
		p:add(m)
		p.m = m
		p.front = (i or NAN) < 2
		g:add(p)
		return p
	end)
	t = Builder.new()
		:box(PAL.cream, 0, 2.65, -4.4, 2.5, 2.9, 11)
		:box(PAL.coral, 0, 2.3, -4.4, 2.54, 0.7, 11.02)
		:box(PAL.dark, 0, 1.05, -4.4, 1.2, 0.3, 10.6)
		:box(PAL.red, 0.9, 1.35, -9.92, 0.4, 0.2, 0.06)
		:box(PAL.red, -0.9, 1.35, -9.92, 0.4, 0.2, 0.06)
		:box(PAL.steel, 0, 2.7, -9.93, 0.06, 2.6, 0.06)
		:box(PAL.steel, 0.7, 0.55, -1.6, 0.15, 1, 0.15)
		:box(PAL.steel, -0.7, 0.55, -1.6, 0.15, 1, 0.15)
	trailer = grp(t:mesh())
	trailer.W = Js.map({ [0] = { [0] = 1, -7.4 }, { [0] = -1, -7.4 }, { [0] = 1, -8.6 }, { [0] = -1, -8.6 } }, function(_5)
		local x = _5[0]
		local z = _5[1]
		local m = at(M_(w), x, 0.5, z)
		trailer:add(m)
		return m
	end)
	return { g = g, W = W, r = 0.5, trailer = trailer }
end
M.makeTruck = makeTruck
function makeMoto(color)
	if color == nil then
		color = PAL.mustard
	end
	local b, w, back, fork, front
	b = Builder.new()
		:prism(color, { [0] = { [0] = -0.35, 0.72 }, { [0] = -0.3, 0.92, 0.7 }, { [0] = 0.15, 1.02, 0.8 }, { [0] = 0.45, 0.9, 0.7 }, { [0] = 0.4, 0.7 } }, 0.36)
		:box(PAL.ink, 0, 0.84, -0.5, 0.28, 0.1, 0.6)
		:prism(color, { [0] = { [0] = -0.95, 0.86 }, { [0] = -0.95, 0.94, 0.6 }, { [0] = -0.6, 0.9 }, { [0] = -0.6, 0.78 } }, 0.24)
		:box(PAL.dark, 0, 0.52, 0.02, 0.34, 0.36, 0.5)
		:cyl(PAL.steel, 0.2, 0.42, -0.4, 0.055, 0.85, math.pi / 2 - 0.15, 0, 0)
		:rod(PAL.dark, 0.1, 0.34, -0.7, 0.1, 0.5, -0.05, 0.035)
		:rod(PAL.dark, -0.1, 0.34, -0.7, -0.1, 0.5, -0.05, 0.035)
		:box(PAL.red, 0, 0.9, -0.97, 0.16, 0.07, 0.04)
	w = wheelGeo(0.33, 0.15, PAL.steel)
	back = at(M_(w), 0, 0.33, -0.72)
	fork = at(
		grp(
			Builder.new()
				:rod(PAL.steel, 0.1, -0.62, 0.22, 0.08, 0.1, -0.02, 0.028)
				:rod(PAL.steel, -0.1, -0.62, 0.22, -0.08, 0.1, -0.02, 0.028)
				:rod(PAL.dark, -0.36, 0.16, -0.1, 0.36, 0.16, -0.1, 0.02)
				:box(PAL.ink, 0.34, 0.16, -0.12, 0.14, 0.05, 0.05)
				:box(PAL.ink, -0.34, 0.16, -0.12, 0.14, 0.05, 0.05)
				:box(color, 0, -0.22, 0.24, 0.17, 0.04, 0.5)
				:cyl(PAL.line, 0, 0.02, 0.12, 0.11, 0.1, math.pi / 2, 0, 0)
				:mesh()
		),
		0,
		0.95,
		0.5
	)
	front = at(M_(w), 0, -0.62, 0.22)
	fork:add(front)
	return { g = grp(b:mesh(), back, fork), wheels = { [0] = back, front }, fork = fork, r = 0.33 }
end
M.makeMoto = makeMoto
function makeTrain()
	local bog, loco, coach
	bog = function(b, z)
		b:box(PAL.dark, 0, 0.62, z, 1.7, 0.4, 3)
		for _, x in OF({ [0] = -0.74, 0.74 }) do
			for _, d in OF({ [0] = -1, 1 }) do
				b:cyl(PAL.steel, x, 0.5, z + d, 0.42, 0.16, 0, 0, math.pi / 2, 12)
			end
		end
	end
	loco = function()
		local b = Builder.new()
		b:prism(
			PAL.coral,
			{ [0] = { [0] = -8, 0.9 }, { [0] = -8, 3.7, 0.92 }, { [0] = -7.6, 4, 0.84 }, { [0] = 4.8, 4, 0.84 }, { [0] = 6.6, 3.2, 0.8 }, { [0] = 7.9, 2, 0.82 }, { [0] = 8.1, 1, 0.86 } },
			2.9
		)
			:box(PAL.cream, 0, 1.65, -0.8, 2.95, 0.55, 14.3)
			:prism(PAL.dark, { [0] = { [0] = 5.05, 3.92, 0.8 }, { [0] = 6.68, 3.2, 0.77 }, { [0] = 6.9, 2.95, 0.77 }, { [0] = 6.6, 2.9, 0.77 }, { [0] = 5, 3.7, 0.8 } }, 2.98)
			:box(PAL.line, 0.85, 1.45, 8, 0.35, 0.3, 0.12)
			:box(PAL.line, -0.85, 1.45, 8, 0.35, 0.3, 0.12)
			:box(PAL.steel, 0, 0.8, 7.8, 2.4, 0.35, 0.8)
			:box(PAL.dark, 0, 4.15, -2, 1.5, 0.4, 5)
		for _, x in OF({ [0] = -1.42, 1.42 }) do
			b:box(PAL.dark, x, 3.05, 4.2, 0.08, 0.8, 1.1)
			for i = 0, 4 do
				b:box(PAL.plum, x, 2.9, -6 + i * 1.8, 0.08, 0.7, 1.1)
			end
		end
		bog(b, -5)
		bog(b, 5)
		return b:mesh()
	end
	coach = function(c)
		local b = Builder.new()
		b:prism(PAL.cream, { [0] = { [0] = -8, 0.9 }, { [0] = -8, 3.6, 0.94 }, { [0] = -7.8, 3.95, 0.84 }, { [0] = 7.8, 3.95, 0.84 }, { [0] = 8, 3.6, 0.94 }, { [0] = 8, 0.9 } }, 2.9)
			:box(c, 0, 1.35, 0, 2.95, 0.8, 15.9)
			:box(PAL.dark, 0, 1.8, 0, 0.9, 2, 16.6)
		for _, x in OF({ [0] = -1.42, 1.42 }) do
			for i = 0, 5 do
				b:box(PAL.glass, x, 2.7, -5.9 + i * 2.36, 0.1, 0.95, 1.6)
			end
		end
		local m = grp(b:mesh())
		bog(b, 0)
		local B = Builder.new()
		bog(B, -5)
		bog(B, 5)
		m:add(B:mesh())
		m.doors = Js.map({ [0] = -7.1, 7.1 }, function(z)
			local d = Builder.new():box(c, 0, 0, 0, 0.12, 2.1, 1.1):box(PAL.glass, 0, 0.45, 0, 0.14, 0.8, 0.6):mesh()
			d.position:set(-1.45, 2.05, z)
			d.z0 = z
			m:add(d)
			return d
		end)
		return m
	end
	return { [0] = loco(), coach(PAL.teal), coach(PAL.coral), coach(PAL.teal) }
end
M.makeTrain = makeTrain
function makePlane(color)
	if color == nil then
		color = PAL.coral
	end
	local b, prop, disc
	b = Builder.new()
		:loft(PAL.white, {
			[0] = { [0] = -4.2, 0.1, 0.16, 1.75 },
			{ [0] = -2.6, 0.26, 0.34, 1.62 },
			{ [0] = -0.8, 0.52, 0.62, 1.55 },
			{ [0] = 0.9, 0.56, 0.66, 1.5 },
			{ [0] = 2, 0.5, 0.52, 1.42 },
			{ [0] = 2.9, 0.4, 0.42, 1.4 },
			{ [0] = 3.15, 0.16, 0.16, 1.4 },
		})
		:loft(color, { [0] = { [0] = 2.02, 0.515, 0.535, 1.42 }, { [0] = 2.9, 0.415, 0.435, 1.4 }, { [0] = 3.1, 0.2, 0.2, 1.4 } })
		:prism(PAL.dark, { [0] = { [0] = -1, 1.95, 0.8 }, { [0] = -0.7, 2.32, 0.85 }, { [0] = 0.75, 2.32, 0.85 }, { [0] = 1.45, 1.85, 0.8 } }, 1.02)
		:box(color, 0, 2.4, 0.2, 10.6, 0.13, 1.45)
		:box(PAL.white, 4.7, 2.41, 0.2, 1.3, 0.15, 1.47)
		:box(PAL.white, -4.7, 2.41, 0.2, 1.3, 0.15, 1.47)
		:rod(PAL.steel, 0.5, 1.25, 0.3, 2.7, 2.34, 0.3, 0.05)
		:rod(PAL.steel, -0.5, 1.25, 0.3, -2.7, 2.34, 0.3, 0.05)
		:box(color, 0, 1.85, -3.85, 3.5, 0.1, 0.85)
		:prism(color, { [0] = { [0] = -4.5, 1.7 }, { [0] = -4.5, 3.2 }, { [0] = -3.9, 3.2 }, { [0] = -3, 1.85 } }, 0.12)
		:box(color, 0, 1.5, -1.6, 0.8, 0.12, 2.6)
		:rod(PAL.steel, 0.4, 1.1, 0.1, 1.15, 0.4, 0.1, 0.06)
		:rod(PAL.steel, -0.4, 1.1, 0.1, -1.15, 0.4, 0.1, 0.06)
		:rod(PAL.steel, 0, 1.1, 2.3, 0, 0.35, 2.4, 0.06)
	for _, _6 in OF({ [0] = { [0] = 1.2, 0.1 }, { [0] = -1.2, 0.1 }, { [0] = 0, 2.4 } }) do
		local x = _6[0]
		local z = _6[1]
		b:cyl(PAL.ink, x, 0.3, z, 0.3, 0.18, 0, 0, math.pi / 2, 12)
	end
	prop = at(Builder.new():box(PAL.dark, 0, 0, 0, 2.1, 0.16, 0.06):cone(color, 0, 0, 0.14, 0.17, 0.34, 8, math.pi / 2, 0, 0):mesh(), 0, 1.4, 3.2)
	disc = at(
		THREE.Mesh.new(THREE.CircleGeometry.new(1.05, 24), THREE.MeshBasicMaterial.new({ color = 0xffffff, transparent = true, opacity = 0.28, side = THREE.DoubleSide, depthWrite = false })),
		0,
		1.4,
		3.24
	)
	return { g = grp(b:mesh(), prop, disc), prop = prop, disc = disc }
end
M.makePlane = makePlane
function makeGlider(color)
	if color == nil then
		color = PAL.mustard
	end
	local b
	b = Builder.new()
		:loft(PAL.white, {
			[0] = { [0] = -4.4, 0.07, 0.09, 1.05 },
			{ [0] = -2, 0.15, 0.18, 0.95 },
			{ [0] = -0.2, 0.3, 0.4, 0.82 },
			{ [0] = 1.3, 0.36, 0.46, 0.78 },
			{ [0] = 2.4, 0.27, 0.34, 0.7 },
			{ [0] = 3.1, 0.06, 0.08, 0.66 },
		})
		:prism(PAL.dark, { [0] = { [0] = 0.1, 1.1, 0.7 }, { [0] = 0.6, 1.42, 0.6 }, { [0] = 1.5, 1.32, 0.6 }, { [0] = 2.3, 0.92, 0.6 } }, 0.56)
		:box(color, 0, 1.12, 0, 5, 0.09, 0.95)
	for _, s in OF({ [0] = 1, -1 }) do
		b:box(PAL.white, s * 4.6, 1.2, 0.02, 4.4, 0.08, 0.78, 0, 0, s * 0.035):box(color, s * 7.3, 1.31, 0.04, 1.3, 0.07, 0.55, 0, 0, s * 0.05)
	end
	b:prism(color, { [0] = { [0] = -4.6, 0.95 }, { [0] = -4.75, 2.1 }, { [0] = -4.25, 2.1 }, { [0] = -3.7, 1.05 } }, 0.09)
		:box(PAL.white, 0, 2.1, -4.45, 2.6, 0.07, 0.55)
		:cyl(PAL.ink, 0, 0.22, 0.5, 0.22, 0.12, 0, 0, math.pi / 2, 10)
	return { g = grp(b:mesh()) }
end
M.makeGlider = makeGlider
function makeBalloon(a, b, c)
	if a == nil then
		a = PAL.coral
	end
	if b == nil then
		b = PAL.cream
	end
	if c == nil then
		c = PAL.mustard
	end
	local pts, E, env, B, flame
	pts = {}
	for i = 0, 16 do
		local t = i / 16
		local an = lerp(-1.18, math.pi / 2, t)
		Js.push(pts, THREE.Vector2.new(math.max(0.01, math.cos(an) * 7.6 * (if an < 0 then lerp(0.62, 1, (an + 1.18) / 1.18) else 1)), math.sin(an) * (if an < 0 then 9.2 else 7.4)))
	end
	E = Builder.new()
	for i = 1, 16 do
		local p = pts[i]
		local q = pts[i - 1]
		local y = (p.y + q.y) / 2
		E:cyl(if y > 0 and y < 2.4 then c else if math.fmod(i, 2) ~= 0 then a else b, 0, y, 0, (p.x + q.x) / 2, p.y - q.y + 0.02, 0, 0, 0, 24)
	end
	env = at(E:mesh(), 0, 13.4, 0)
	B = Builder.new()
	for _, _7 in OF({ [0] = { [0] = 0, 0.85, 1.8, 0.1 }, { [0] = 0, -0.85, 1.8, 0.1 }, { [0] = 0.85, 0, 0.1, 1.8 }, { [0] = -0.85, 0, 0.1, 1.8 } }) do
		local x = _7[0]
		local z = _7[1]
		local w = _7[2]
		local d = _7[3]
		B:box(PAL.wood, x, 0.62, z, w, 1.1, d):box(PAL.dark, x, 1.2, z, w + 0.06, 0.12, d + 0.06)
	end
	B:box(PAL.wood, 0, 0.1, 0, 1.75, 0.16, 1.75):box(PAL.steel, 0, 3.05, 0, 0.5, 0.3, 0.5)
	for _, x in OF({ [0] = -0.82, 0.82 }) do
		for _, z in OF({ [0] = -0.82, 0.82 }) do
			B:rod(PAL.dark, x, 1.2, z, x * 0.3, 3, z * 0.3, 0.025):rod(PAL.dark, x, 1.2, z, x * 2.1, 5.1, z * 2.1, 0.015)
		end
	end
	flame = at(Builder.new():cone(PAL.mustard, 0, 0.9, 0, 0.3, 1.9, 8):cone(PAL.white, 0, 0.6, 0, 0.15, 1.1, 8):mesh(THREE.MeshBasicMaterial.new({ vertexColors = true }), false, false), 0, 3.2, 0)
	flame.visible = false
	return { g = grp(env, B:mesh(), flame), flame = flame, env = env }
end
M.makeBalloon = makeBalloon
function makeChute()
	local b, n, col, P
	b = Builder.new()
	n = 8
	col = { [0] = PAL.coral, PAL.white, PAL.mustard, PAL.white }
	P = function(i)
		local a = lerp(-0.95, 0.95, i / n)
		return { [0] = math.sin(a) * 4.6, math.cos(a) * 4.6 + 1.3 }
	end
	do
		for i = 0, n - 1e-6 do
			local x, y
			do
				local _8 = P(i)
				x = _8[0]
				y = _8[1]
			end
			local u, v
			do
				local _9 = P(i + 1)
				u = _9[0]
				v = _9[1]
			end
			local c = col[math.fmod(i, 4)]
			local nx = (x + u) / 9.2 * 0.28
			local ny = 0.28
			b:quad({ [0] = x, y, 1.2 }, { [0] = u, v, 1.2 }, { [0] = u, v, -1.3 }, { [0] = x, y, -1.3 }, c)
			b:quad({ [0] = x + nx, y + ny, 0.9 }, { [0] = u + nx, v + ny, 0.9 }, { [0] = u, v, -1.3 }, { [0] = x, y, -1.3 }, c)
			b:quad({ [0] = x, y, 1.2 }, { [0] = u, v, 1.2 }, { [0] = u + nx, v + ny, 0.9 }, { [0] = x + nx, y + ny, 0.9 }, PAL.plum)
		end
	end
	do
		for i = 0, n, 2 do
			local x, y
			do
				local _10 = P(i)
				x = _10[0]
				y = _10[1]
			end
			for _, z in OF({ [0] = 1, -1 }) do
				b:rod(PAL.dark, x, y, z, math.sign(if T(x) then x else 1) * 0.22, 1.55, 0, 0.012, 4)
			end
		end
	end
	return b:mesh(matDS)
end
M.makeChute = makeChute
clamp01 = function(v)
	return if (v or NAN) < 0 then 0 else if (v or NAN) > 1 then 1 else v
end
grp = function(...)
	local c = Js.pack(...)
	local g = THREE.Group.new()
	Js.forEach(c, function(o)
		return g:add(o)
	end)
	return g
end
at = function(o, x, y, z)
	o.position:set(x, y, z)
	return o
end
wheelGeo = function(r, w, hub)
	if hub == nil then
		hub = PAL.steel
	end
	return Builder.new()
		:cyl(PAL.ink, 0, 0, 0, r, w, 0, 0, math.pi / 2, 14)
		:cyl(hub, 0, 0, 0, r * 0.58, w * 1.06, 0, 0, math.pi / 2, 8)
		:box(PAL.white, 0, 0, r * 0.3, w * 1.1, r * 0.16, r * 0.5)
		:build()
end
M_ = function(g)
	local m = THREE.Mesh.new(g, mat)
	m.castShadow = true
	m.receiveShadow = true
	return m
end
skierGeo = function()
	local b = Builder.new()
	for _, x in OF({ [0] = -0.12, 0.12 }) do
		b:box(PAL.ink, x, 0.02, 0.1, 0.1, 0.04, 1.6):cyl(PAL.dark, x, 0.38, 0, 0.08, 0.72)
	end
	b:box(0xffffff, 0, 0.98, 0.1, 0.42, 0.56, 0.3, 0.35, 0, 0)
		:ball(PAL.skin, 0, 1.42, 0.24, 0.15)
		:ball(PAL.mustard, 0, 1.48, 0.22, 0.17, 0.14, 0.17)
		:rod(0xffffff, 0.24, 1.12, 0.2, 0.34, 0.85, 0.5, 0.06)
		:rod(0xffffff, -0.24, 1.12, 0.2, -0.34, 0.85, 0.5, 0.06)
		:rod(PAL.dark, 0.34, 0.9, 0.5, 0.42, 0.15, -0.35, 0.015)
		:rod(PAL.dark, -0.34, 0.9, 0.5, -0.42, 0.15, -0.35, 0.015)
	return b:build()
end
M.skierGeo = skierGeo
CAR = function(c)
	return Builder.new()
		:prism(c, { [0] = { [0] = -2.05, 0.34 }, { [0] = -2.12, 0.62 }, { [0] = -2.05, 0.95 }, { [0] = 0.95, 0.98 }, { [0] = 1.95, 0.8 }, { [0] = 2.1, 0.6 }, { [0] = 2.05, 0.34 } }, 1.78)
		:prism(PAL.dark, { [0] = { [0] = -1.75, 0.93 }, { [0] = -1.3, 1.42, 0.84 }, { [0] = 0.15, 1.42, 0.84 }, { [0] = 0.98, 0.95 } }, 1.64)
		:box(c, 0, 1.45, -0.57, 1.4, 0.08, 1.5)
		:box(PAL.line, 0.62, 0.72, 2.04, 0.34, 0.16, 0.1)
		:box(PAL.line, -0.62, 0.72, 2.04, 0.34, 0.16, 0.1)
		:box(PAL.red, 0.65, 0.78, -2.08, 0.34, 0.14, 0.08)
		:box(PAL.red, -0.65, 0.78, -2.08, 0.34, 0.14, 0.08)
		:box(PAL.steel, 0, 0.42, 2.08, 1.5, 0.14, 0.12)
		:box(PAL.steel, 0, 0.42, -2.1, 1.5, 0.14, 0.12)
		:box(PAL.white, 0, 0.6, -2.12, 0.5, 0.14, 0.06)
end
carGeo = function()
	local b = CAR(0xffffff)
	for _, _11 in OF({ [0] = { [0] = 0.78, 1.28 }, { [0] = -0.78, 1.28 }, { [0] = 0.78, -1.3 }, { [0] = -0.78, -1.3 } }) do
		local x = _11[0]
		local z = _11[1]
		b:cyl(PAL.ink, x, 0.34, z, 0.34, 0.24, 0, 0, math.pi / 2, 12)
	end
	return b:build()
end
M.carGeo = carGeo
pedGeo = function()
	return Builder.new()
		:box(0x4a5273, 0.09, 0.4, 0, 0.14, 0.8, 0.16)
		:box(0x4a5273, -0.09, 0.4, 0, 0.14, 0.8, 0.16)
		:box(0xffffff, 0, 1.08, 0, 0.42, 0.58, 0.25)
		:box(0xffffff, 0.26, 1.05, 0, 0.1, 0.55, 0.13)
		:box(0xffffff, -0.26, 1.05, 0, 0.1, 0.55, 0.13)
		:ball(PAL.skin, 0, 1.58, 0, 0.16, 0.18, 0.16)
		:ball(PAL.plum, 0, 1.64, -0.03, 0.17, 0.15, 0.17)
		:build()
end
M.pedGeo = pedGeo
return M
