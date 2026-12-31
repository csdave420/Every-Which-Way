--!nocheck
-- Kites and balloons
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local OF, T, HYP, NAN = Js.OF, Js.T, Js.HYP, Js.NAN
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_models = require(Web.Games.Models)
local W_strings = require(Web.Games.Strings)
local W_skills = require(Web.Skills)
local W_wind = require(Web.Wind)
local W_play = require(Web.Player)
local G, PAL, K, damp, lerp, fig, gain, clamp = W_play.G, W_core.PAL, W_skills.k, W_core.damp, W_core.lerp, W_play.fig, W_skills.gain, W_core.clamp
local has, windAt, THREE, rider, save, strand, scene, dampAngle = W_skills.has, W_wind.windAt, W_core.THREE, W_play.rider, W_play.save, W_strings.strand, W_play.scene, W_core.dampAngle
local puff, Builder, sstep, foot, tumble, startFall, MODES, mat = W_play.puff, W_core.Builder, W_core.sstep, W_play.foot, W_play.tumble, W_play.startFall, W_play.MODES, W_core.mat
local matDS, wear, rng, endStrands, thermalAt, lean, LIGHT, people = W_core.matDS, W_play.wear, W_core.rng, W_strings.endStrands, W_wind.thermalAt, W_wind.lean, W_play.LIGHT, W_play.people
local M = {}
local P, T_, B, sin, I, w, cos, hang, SEA, w2, kite, stow
local R, heightAt, bunchI, H, groundAt, V3, face, TR, high, KC, l, BAG
local looseI, wing, diamond, ballG, COL, _m, _q, _p, _s, loose, release, kiteAim
local poseKite, rig, popOne, FX, FZ, nextLoose, c1, collide, inside, BASE, UP, li
local equip, lineMax, most, letFly, flyers, ridge, drifters, extra, flyingBag, skyTick
function wing(a, b, c, pilot)
	local B, nose, S_, tip
	B = Builder.new()
	nose = { [0] = 0, 0.12, 1.9 }
	S_ = 6
	tip = function(s)
		return { [0] = s * 4.9, 0.3, -1.25 }
	end
	for _, s in OF({ [0] = 1, -1 }) do
		local L = function(u)
			return { [0] = lerp(0, tip(s)[0], u), lerp(0.12, 0.3, u) + sin(u * 3.1) * 0.08, lerp(1.9, -1.25, u) }
		end
		local T_ = function(u)
			return { [0] = lerp(0, tip(s)[0], u), lerp(-0.02, 0.3, u) + sin(u * 3.1) * 0.34, lerp(-1.5, -1.45, u) + sin(u * 3.1) * 0.25 }
		end
		for i = 0, S_ - 1e-6 do
			local u = i / S_
			local v = (i + 1) / S_
			local q = ({ [0] = a, b, c, a, b, a })[i]
			if s > 0 then
				B:quad(L(u), T_(u), T_(v), L(v), q)
			else
				B:quad(L(u), L(v), T_(v), T_(u), q)
			end
		end
		B:rod(Js.unpack(Js.cat({ [0] = PAL.dark }, nose, tip(s), { [0] = 0.035 })))
		B:rod(PAL.steel, 0, 0.1, 0.3, s * 0.62, -1.25, 0.15, 0.022):rod(PAL.dark, s * 0.62, -1.25, 0.15, s * 3.2, 0.22, -0.15, 0.007):rod(PAL.dark, s * 3.2, 0.3, -0.15, 0, 0.75, 0.2, 0.007)
	end
	B:rod(Js.unpack(Js.cat({ [0] = PAL.dark }, nose, { [0] = 0, 0, -1.7, 0.035 }))):rod(PAL.steel, -0.62, -1.25, 0.15, 0.62, -1.25, 0.15, 0.022):rod(PAL.steel, 0, 0.1, 0.2, 0, 0.75, 0.2, 0.02)
	if T(pilot) then
		B:box(PAL.blue, 0, -0.72, -0.75, 0.34, 0.26, 1.5)
			:box(pilot, 0, -0.7, 0.05, 0.42, 0.28, 0.6)
			:ball(PAL.mustard, 0, -0.62, 0.5, 0.17)
			:rod(PAL.skin, 0.2, -0.72, 0.2, 0.3, -1.2, 0.2, 0.05)
			:rod(PAL.skin, -0.2, -0.72, 0.2, -0.3, -1.2, 0.2, 0.05)
	end
	return B:mesh(matDS)
end
function diamond(q, s)
	if s == nil then
		s = 1
	end
	local B, T_, D, L, Rr, M_, m
	B = Builder.new()
	T_ = { [0] = 0, 1.05 * s, 0.1 }
	D = { [0] = 0, -1.35 * s, 0.05 }
	L = { [0] = 0.85 * s, 0.25 * s, 0 }
	Rr = { [0] = -0.85 * s, 0.25 * s, 0 }
	M_ = { [0] = 0, 0.25 * s, 0.22 * s }
	B:tri(T_, L, M_, q[0])
		:tri(T_, M_, Rr, q[1])
		:tri(D, M_, L, q[2])
		:tri(D, Rr, M_, q[3])
		:rod(Js.unpack(Js.cat({ [0] = PAL.dark }, T_, D, { [0] = 0.02 * s, 4 })))
		:rod(Js.unpack(Js.cat({ [0] = PAL.dark }, L, Rr, { [0] = 0.02 * s, 4 })))
	m = B:mesh(matDS, true, false)
	m.rotation.order = "YXZ"
	return m
end
function release(x, y, z)
	do
		local _1 = li
		li += 1
		Js.Object.assign(loose[math.fmod(_1, 30)], { on = true, x = x, y = y, z = z, p = math.random() * 6, top = 170 + math.random() * 160 })
	end
end
function equip(id)
	do
		local _3 = T(id)
		if _3 then
			local _2
			do
				if G.locked ~= nil then
					_2 = G.locked(id)
				end
			end
			_3 = T(_2)
		end
		if _3 then
			local _4
			do
				if G.onNeed ~= nil then
					_4 = G.onNeed(id)
				end
			end
			return _4
		end
	end
	wear(nil)
	if not T(id) then
		return
	end
	if id == "hang" then
		save.opt.ride = id
	end
	G.mode = id
	G.sfx("pop")
	fig.helmet.visible = id == "hang"
	fig.pack.visible = id ~= "hang" and id ~= "dive"
	if id == "hang" then
		Js.Object.assign(H, { air = false, v = 0, pitch = 0, bank = 0, vy = 0, t = 0, loop = 0, off = 0 })
	end
	if id == "kite" then
		windAt(P.x, P.y + 10, P.z, w)
		Js.Object.assign(T_, { L = 14, az = w.a, el = 0.7, trick = "", tt = 0 })
		G.cam.yaw = w.a
	end
	if id == "bunch" then
		Js.Object.assign(B, { n = 3, air = false, puff = 0, pop = 2, t = 0 })
	end
	do
		local _5 = BAG[id].start
		if _5 ~= nil then
			_5()
		end
	end
	if T(BAG[id].tip) then
		G.say(BAG[id].tip)
	end
end
M.equip = equip
function kiteAim(k, dt, need, wobble)
	local ax, az, s, f, b, wob, da, de, spin, A, E, g
	windAt(k.p.x, math.max(k.p.y, 2), k.p.z, w)
	ax = w.x - (if k.vx ~= nil then k.vx else 0)
	az = w.z - (if k.vz ~= nil then k.vz else 0)
	s = HYP(ax, az)
	f = clamp((s - need) / 3.2)
	k.az = dampAngle(k.az, math.atan2(ax, az), 0.5 + s * 0.12, dt)
	k.el = if f > 0 then damp(k.el, lerp(0.42, 1.12, f), 0.35 + f, dt) else math.max(-0.2, k.el - dt * 0.32)
	b = G.t * 1.3 + (if k.ph ~= nil then k.ph else 0)
	wob = wobble * (0.4 + f)
	da = sin(b) * 0.09 * wob + sin(b * 2.3) * 0.05 * wob
	de = sin(b * 1.7) * 0.05 * wob
	spin = 0
	if (k.tt or NAN) > 0 then
		k.tt -= dt
		local u = 1 - math.max(k.tt, 0) / TR[k.trick][0]
		local q = u * math.pi * 2
		local r = 0.3 * (if f > 0 then 1 else 0.3)
		if k.trick == "loop" then
			da += sin(q) * r
			de += (cos(q) - 1) * r * 0.75
			spin = q
		end
		if k.trick == "eight" then
			da += sin(q) * r * 1.7
			de += sin(q * 2) * r * 0.8 - r * 0.4 * sin(u * math.pi)
			spin = cos(q) * 1.2 * sin(u * math.pi)
		end
		if k.trick == "dive" then
			de -= sin(u * math.pi) * math.max(0, k.el - 0.16)
			spin = if u < 0.5 then math.pi * sstep(0, 0.2, u) else math.pi * (1 - sstep(0.5, 0.75, u))
		end
	end
	A = k.az + da
	E = k.el + de
	k.p:set(k.hx + sin(A) * cos(E) * k.L, k.hy + sin(E) * k.L, k.hz + cos(A) * cos(E) * k.L)
	g = math.max(heightAt(k.p.x, k.p.z), SEA) + 0.5
	k.down = k.p.y <= g
	if T(k.down) then
		k.p.y = g
	end
	k.A = A
	k.E = E
	k.spin = spin
	k.s = s
	k.f = f
	return f
end
function poseKite(m, k)
	m.position:copy(k.p)
	m.rotation:set(k.E * 0.75 - 0.5, k.A + math.pi, k.spin + sin(G.t * 2 + (if k.ph ~= nil then k.ph else 0)) * 0.07)
end
function rig(k, size, col, eye)
	local sag, a, x, z, q, ox, oy
	sag = k.L * lerp(0.09, 0.03, k.f)
	strand(function(u, o)
		return o:set(lerp(k.hx, k.p.x, u), lerp(k.hy, k.p.y, u) - sin(u * math.pi) * sag, lerp(k.hz, k.p.z, u))
	end, 0xfffaf0, 0.8, eye)
	a = k.A
	x = sin(a)
	z = cos(a)
	q = k.spin
	ox = cos(a) * sin(q) * 1.3 * size
	oy = -cos(q) * 1.35 * size
	strand(function(u, o)
		local r = u * 3.6 * size
		local wv = sin(u * 9 - G.t * 7 + (if k.ph ~= nil then k.ph else 0)) * 0.3 * u * size
		o:set(k.p.x + ox + x * r * 0.85 + cos(a) * wv, k.p.y + oy - r * 0.5 + sin(u * 7 - G.t * 5) * 0.15 * u, k.p.z - sin(a) * sin(q) * 1.3 * size + z * r * 0.85 - sin(a) * wv)
	end, col, 3.2, eye)
end
function popOne(why)
	if (B.n or NAN) < 1 then
		return
	end
	B.n -= 1
	G.sfx("snap")
	puff(P.x + (math.random() - 0.5), P.y + 3.6, P.z + (math.random() - 0.5), 4, 2, 0.14, COL[math.floor(math.random() * 8)])
	if T(why) then
		G.say(why)
	end
end
function letFly()
	for i = 0, B.n - 1e-6 do
		release(P.x + (math.random() - 0.5) * 1.4, P.y + 3.2 + math.random(), P.z + (math.random() - 0.5) * 1.4)
	end
	B.n = 0
end
function FX(i)
	return W_world.FIELD.x + ({ [0] = -62, 45 })[i]
end
function FZ(i)
	return W_world.FIELD.z + ({ [0] = -40, 62 })[i]
end
function skyTick(dt, eye)
	local on
	on = G.mode
	hang.visible = on == "hang"
	kite.visible = on == "kite"
	bunchI.visible = on == "bunch"
	if on ~= "hang" then
		hang.position:set(0, 2.4, 0.25)
		fig.pack.visible = not Js.includes({ [0] = "dive", "swim", "lift", "golf", "putt", "sport" }, on)
	end
	for _, k in OF(flyers) do
		k.next -= dt
		if k.next < 0 and (k.tt or NAN) <= 0 then
			k.trick = ({ [0] = "loop", "eight", "dive" })[math.floor(math.random() * 3)]
			k.tt = TR[k.trick][0] * 1.4
			k.next = 7 + math.random() * 14
		end
		kiteAim(k, dt, 0.5, 0.8)
		if (k.el or NAN) < 0.5 then
			k.el = 0.5
		end
		k.who.yaw = k.A
		poseKite(k.m, k)
		if HYP(eye.x - k.hx, eye.z - k.hz) < 420 then
			rig(k, 1.7, k.col, eye)
		end
	end
	if T(kite.visible) then
		poseKite(kite, T_)
		kite.scale:setScalar(1 + clamp((T_.L - 18) / 60, 0, 1.6))
		rig(T_, 1.15 * kite.scale.x, PAL.coral, eye)
	end
	for _, g in OF(ridge) do
		g.a += g.d * dt * 12.5 / g.r
		lean(g.y, l)
		local y = g.y + sin(G.t * 0.07 + g.r) * 28
		local x = g.x + l.x + sin(g.a) * g.r
		local z = g.z + l.z + cos(g.a) * g.r
		g.m.position:set(x, math.max(y, heightAt(x, z) + 30), z)
		g.m.rotation:set(0.03, g.a + g.d * math.pi / 2, -g.d * 0.32 + sin(G.t * 1.3 + g.r) * 0.04)
	end
	for _, b in OF(drifters) do
		windAt(b.x, b.y, b.z, w2)
		b.x += w2.x * dt
		b.z += w2.z * dt
		local y = 215 + 65 * sin(G.t * 0.021 + b.ph * 3) + sin(G.t * 0.3 + b.ph) * 2
		b.y = math.max(y, heightAt(b.x, b.z) + 45)
		if HYP(b.x, b.z) > 1500 then
			b.x *= -0.96
			b.z *= -0.96
		end
		b.m.g.position:set(b.x, b.y, b.z)
		b.m.flame.visible = sin(G.t * 0.5 + b.ph * 5) > 0.75
	end
	nextLoose -= dt
	if nextLoose < 0 then
		nextLoose = 5 + math.random() * 9
		local q = if math.random() > 0.5 then { [0] = 40, -40 } else { [0] = W_world.FIELD.x, W_world.FIELD.z }
		release(q[0] + math.random() * 24 - 12, BASE + 2, q[1] + math.random() * 24 - 12)
	end
	Js.forEach(loose, function(b, i)
		if T(b.on) then
			windAt(b.x, b.y, b.z, w2)
			b.x += w2.x * dt
			b.z += w2.z * dt
			b.y += (2.6 + sin(G.t * 2 + b.p) * 0.4) * dt
			if b.y > (b.top or NAN) then
				b.on = false
			end
		end
		local s = if T(b.on) then 1 else 0
		looseI:setMatrixAt(i, _m:compose(_p:set(if b.x ~= nil then b.x else 0, if b.y ~= nil then b.y else -50, if b.z ~= nil then b.z else 0), _q:identity(), _s:setScalar(s)))
		if T(b.on) and HYP(eye.x - b.x, eye.z - b.z) < 160 then
			strand(function(u, o)
				return o:set(b.x + sin(u * 4 + G.t * 2 + b.p) * 0.12 * u, b.y - 0.48 - u * 1.4, b.z + cos(u * 3 + G.t) * 0.1 * u)
			end, 0xfffaf0, 0.6, eye)
		end
	end)
	looseI.instanceMatrix.needsUpdate = true
	if T(bunchI.visible) then
		windAt(P.x, P.y + 3, P.z, w2)
		B.sway[0] = damp(B.sway[0], clamp((w2.x - G.vel.x) * 0.1, -1, 1), 3, dt)
		B.sway[1] = damp(B.sway[1], clamp((w2.z - G.vel.z) * 0.1, -1, 1), 3, dt)
		local hx = P.x - cos(G.yaw) * 0.27
		local hz = P.z + sin(G.yaw) * 0.27
		local hy = P.y + 1.95 + (if T(B.air) then 0 else -0.05)
		for i = 0, 11 do
			local show = if i < (B.n or NAN) then 1 else if i == B.n and (B.puff or NAN) > 0 then B.puff else 0
			local a = i * 2.4
			local r = 0.28 + 0.2 * math.sqrt(i) * 1.15
			local y = 1.75 + math.fmod(i, 4) * 0.34 + sin(G.t * 1.7 + i) * 0.05
			local x = hx + sin(a) * r + B.sway[0] * y * 0.6
			local z = hz + cos(a) * r + B.sway[1] * y * 0.6
			bunchI:setMatrixAt(i, _m:compose(_p:set(x, hy + y, z), _q:setFromAxisAngle(UP, a), _s:setScalar(show)))
			if T(show) then
				strand(function(u, o)
					return o:set(lerp(hx, x, u * u * 0.5 + u * 0.5), lerp(hy, hy + y - 0.45, u), lerp(hz, z, u * u * 0.5 + u * 0.5))
				end, 0xfffaf0, 0.6, eye)
			end
		end
		bunchI.instanceMatrix.needsUpdate = true
	end
	for _, f in OF(extra) do
		f(dt, eye)
	end
	endStrands()
end
M.skyTick = skyTick
c1 = THREE.Color.new()
do
	groundAt = W_world.groundAt
	heightAt = W_world.heightAt
	collide = W_world.collide
	inside = W_world.inside
	SEA = W_world.SEA
	BASE = W_world.BASE
end
sin = Js.Math.sin
cos = Js.Math.cos
V3 = THREE.Vector3
P = G.p
I = G.inp
w = {}
w2 = {}
l = {}
BAG = {
	hang = { name = "Hang glider", verb = "Carry", tip = "Run off anything high, into the wind if you can." },
	kite = { name = "Kite", verb = "Fly", tip = "Let out line to climb. In light wind, run to keep it up." },
	bunch = { name = "Party balloons", verb = "Hold", tip = "Hold Blow up to add balloons. Six will hold you up, more will lift you." },
}
M.BAG = BAG
face = function(y)
	if y == nil then
		y = G.yaw
	end
	return { [0] = sin(y), cos(y) }
end
high = function()
	return P.y - math.max(groundAt(P.x, P.z, P.y), SEA)
end
M.face = face
M.high = high
KC = {
	[0] = { [0] = PAL.coral, PAL.mustard, PAL.teal, PAL.cream },
	{ [0] = PAL.blue, PAL.white, PAL.coral, PAL.mustard },
	{ [0] = PAL.teal, PAL.cream, PAL.plum, PAL.coral },
	{ [0] = PAL.mustard, PAL.red, PAL.cream, PAL.blue },
}
hang = wing(PAL.coral, PAL.cream, PAL.mustard)
hang.visible = false
rider:add(hang)
kite = diamond(KC[0], 1.15)
kite.visible = false
scene:add(kite)
ballG = Builder.new():ball(0xffffff, 0, 0, 0, 0.34, 0.42, 0.34, 2):cone(0xffffff, 0, -0.44, 0, 0.07, 0.1, 6):build()
COL = { [0] = PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.plum, PAL.red, PAL.cream, PAL.leaf2 }
bunchI = THREE.InstancedMesh.new(ballG, mat, 12)
looseI = THREE.InstancedMesh.new(ballG, mat, 30)
for _, _6 in OF({ [0] = { [0] = bunchI, 12 }, { [0] = looseI, 30 } }) do
	local m = _6[0]
	local n = _6[1]
	m.frustumCulled = false
	m.castShadow = m == bunchI
	for i = 0, n - 1e-6 do
		m:setColorAt(i, c1:set(COL[math.fmod(i, 8)]))
	end
	scene:add(m)
end
_m = THREE.Matrix4.new()
_q = THREE.Quaternion.new()
_p = V3.new()
_s = V3.new()
UP = V3.new(0, 1, 0)
loose = Js.Array.from({ length = 30 }, function()
	return { on = false }
end)
li = 0
H = Js.ordered({ air = false, v = 0, pitch = 0, bank = 0, vy = 0, t = 0, loop = 0, off = 0, last = -99 }, "air v pitch bank vy t loop off last")
T_ = Js.ordered({ L = 14, az = 0, el = 0.6, p = V3.new(), h = 0, trick = "", tt = 0, last = {}, s = 0 }, "L az el p h trick tt last s")
B = Js.ordered({ n = 0, air = false, puff = 0, pop = 0, t = 0, sway = { [0] = 0, 0 } }, "n air puff pop t sway")
M.H = H
M.T = T_
M.B = B
G.equip = function(id)
	return equip(id)
end
stow = function()
	wear(nil)
	fig.pack.visible = true
end
M.stow = stow
MODES.hang = function(dt)
	local h = H
	local up = I.y * (if T(save.opt.invert) and T(h.air) then -1 else 1)
	windAt(P.x, P.y + 1.5, P.z, w)
	local pk
	do
		local _7
		do
			if G.perk ~= nil then
				_7 = G.perk("hang")
			end
		end
		pk = if _7 ~= nil then _7 else 1
	end
	local Vs = 8 * K("hang", "stall", 0.85)
	do
		if not T(h.air) then
			foot(dt, { v = K("hang", "run", 1.2) * (0.8 + 0.2 * pk), light = true })
			if G.mode ~= "hang" then
				return
			end
			local fx, fz
			do
				local _8 = face()
				fx = _8[0]
				fz = _8[1]
			end
			local run = G.vel.x * fx + G.vel.z * fz
			local as = run - (w.x * fx + w.z * fz)
			local below = P.y - groundAt(P.x + fx * 4.5, P.z + fz * 4.5, P.y)
			h.off = if T(G.ground) then 0 else h.off + dt
			Js.forEach(fig.arm, function(a, i)
				a.rotation.x = -2.9
				a.rotation.z = if T(i) then -0.35 else 0.35
				a.e.rotation.x = -0.1
			end)
			hang.position:set(0, damp(hang.position.y, 2.75, 8, dt), 0.25)
			hang.rotation.x = damp(hang.rotation.x, -0.12, 8, dt)
			h.as = math.max(0, as)
			if (h.off or NAN) > 0.12 and high() > 1.1 or as > Vs * 0.66 and I.y > 0.3 and below > 1.4 then
				h.air = true
				h.v = math.max(as + 1.2, 6.2)
				h.pitch = 0.02
				h.bank = 0
				h.vy = G.vel.y * 0.5
				h.t = 0
				h.yaw = G.yaw
				G.sfx("whoosh")
				if (h.v or NAN) < Vs then
					h.pitch = -0.2
				end
			end
			if T(I.hit.use) then
				stow()
			end
			return
		end
	end
	h.t += dt
	local slow = clamp(h.v / Vs)
	local D = 0.0062 / pk * K("hang", "slim", 0.8)
	local rf = 0.02 + w.s * 0.013 + math.max(0, -w.up) * 0.06
	local bt = G.t * 1.7
	local tp = up * (if up > 0 then 0.4 else 0.62) + clamp(-0.096 - (12.5 - h.v) * 0.03, -0.36, 0.1)
	if slow < 1 then
		tp = math.min(tp, -(1 - slow) * 1.5)
	end
	h.pitch = damp(h.pitch, tp, 2.1, dt) + (sin(bt * 2.3 + P.z * 0.03) + sin(bt * 1.3)) * rf * 0.4 * dt
	h.bank = damp(h.bank, I.x * K("hang", "steep", 1.12, 0.85), 2.4 * K("hang", "roll", 1.45), dt) + (sin(bt * 1.9 + P.x * 0.03) + sin(bt * 3.1)) * rf * dt
	G.yaw -= 9.8 * math.tan(h.bank) / math.max(h.v, 9) * dt
	h.v = math.max(2.5, h.v + (-D * h.v * h.v * (1 + h.bank * h.bank * 0.3) - 9.8 * sin(h.pitch)) * dt)
	h.lift = damp(if h.lift ~= nil then h.lift else 0, (thermalAt(P.x, P.y, P.z, K("hang", "cloud", 660, 460)) + w.up) * 1, 2, dt)
	h.vy = damp(h.vy, sin(h.pitch) * h.v - (1 - slow * slow) * 4.5 + h.lift * (if (h.lift or NAN) > 0 then K("hang", "nose", 1.35) else 1), 6, dt)
	local fx, fz
	do
		local _9 = face()
		fx = _9[0]
		fz = _9[1]
	end
	local c = cos(h.pitch) * h.v
	local along = w.x * fx + w.z * fz
	G.vel:set(fx * c + w.x, h.vy, fz * c + w.z)
	P:addScaledVector(G.vel, dt)
	h.as = h.v
	h.gs = c + along
	h.stall = slow < 0.97
	gain("hang", dt * (0.34 + math.max(0, h.lift) * 0.16))
	if HYP(P.x, P.z) > 2000 then
		G.yaw = dampAngle(G.yaw, math.atan2(-P.x, -P.z), 0.8, dt)
	end
	if T(I.hit.loop) and has("hang", "loop") and (h.loop or NAN) <= 0 then
		h.loop = 1.7
		G.sfx("whoosh")
	end
	if (h.loop or NAN) > 0 then
		h.loop -= dt
		if (h.loop or NAN) <= 0 then
			h.loop = 0
			if G.t - h.last > 8 then
				gain("hang", 5)
				h.last = G.t
			end
			G.say("Loop")
		end
	end
	fig.pose("prone", dt, {})
	hang.position:set(0, damp(hang.position.y, 1.1, 7, dt), damp(hang.position.z, 0.95, 7, dt))
	hang.rotation.x = damp(hang.rotation.x, 0, 7, dt)
	local lp = if (h.loop or NAN) > 0 then sstep(0, 1, 1 - h.loop / 1.7) * math.pi * 2 else 0
	rider.position:copy(P)
	rider.rotation:set(-h.pitch - lp, G.yaw, h.bank)
	if T(I.hit.use) then
		if high() < 25 then
			G.say("Too low to let go. Land first.")
		else
			stow()
			G.vel:set(fx * c * 0.7 + w.x, math.min(h.vy, -2), fz * c * 0.7 + w.z)
			return startFall()
		end
	end
	local g = groundAt(P.x, P.z, P.y + 0.4)
	local wet = heightAt(P.x, P.z) < SEA - 0.5 and g < SEA
	if wet and P.y < SEA + 0.3 then
		stow()
		P.y = SEA - 1
		puff(P.x, SEA, P.z, 14, 4, 0.5, 0xd8f4f5)
		G.sfx("splash")
		return G.say("Splash. Your wing is back in your bag.")
	end
	if inside(P.x, P.y + 1.4, P.z) and P.y > g + 0.5 then
		return tumble(-fx * 4, 1, -fz * 4, "Into the wall.")
	end
	if P.y <= g then
		P.y = g
		local slope = (groundAt(P.x + fx * 3, P.z + fz * 3, P.y + 3) - g) / 3
		local sink = -h.vy + slope * math.max(h.gs, 0)
		if (h.loop or NAN) > 0 or sink > K("hang", "feet", 9, 5.5) or (h.gs or NAN) > K("hang", "feet", 17, 12.5) then
			return tumble(fx * h.gs * 0.5, 2, fz * h.gs * 0.5, if (h.gs or NAN) > 12.5 then "Too fast. Land into the wind, nose up at the last moment." else "Too steep. Nose up just before you land.")
		end
		h.air = false
		h.off = 0
		G.ground = true
		G.vel.y = 0
		G.sfx("land")
		puff(P.x, g, P.z, 5, 1.5, 0.25)
		if (h.t or NAN) > 4 then
			G.say(if sink < 1.6 and (h.gs or NAN) < 9 then "Landed on your feet." else "Good landing.")
			if (h.t or NAN) > 20 then
				gain("hang", if sink < 1.6 and (h.gs or NAN) < 9 then 16 else 8)
			end
			if (h.t or NAN) > (if save.best.hang ~= nil then save.best.hang else 0) then
				save.best.hang = math.floor(h.t + 0.5)
				G.dirty = true
			end
		end
	end
end
TR = Js.ordered({ loop = { [0] = 1.5, 4 }, eight = { [0] = 2.6, 6 }, dive = { [0] = 2, 5 } }, "loop eight dive")
lineMax = function()
	return 60 + 40 * Js.num(has("kite", "line1")) + 70 * Js.num(has("kite", "line2"))
end
M.lineMax = lineMax
MODES.kite = function(dt)
	local held = has("kite", "lift") and not T(T_.down) and (T_.f or NAN) > 0.2
	foot(dt, { light = held, g = if held and not T(G.ground) then 0.3 else 1, j = if held then 1.25 else 1 })
	if G.mode ~= "kite" then
		return
	end
	local r = 9 * K("kite", "reel", 2) * dt
	if T(I.b.out) then
		T_.L = math.min(lineMax(), T_.L + r)
	end
	if T(I.b.reel) then
		T_.L = math.max(7, T_.L - r * 1.2)
	end
	local fx, fz
	do
		local _10 = face()
		fx = _10[0]
		fz = _10[1]
	end
	T_.hx = P.x + fx * 0.35
	T_.hy = P.y + 1.55
	T_.hz = P.z + fz * 0.35
	T_.vx = G.vel.x
	T_.vz = G.vel.z
	if T(I.b.reel) and (T_.el or NAN) < 0.6 then
		T_.el += dt * 0.5
	end
	for _, t in OF(Js.Object.keys(TR)) do
		if T(I.hit[t]) and has("kite", t) and (T_.tt or NAN) <= 0 then
			if (T_.f or NAN) < 0.05 or T_.p.y - P.y < 6 then
				G.say("Get the kite higher first.")
			else
				T_.trick = t
				T_.tt = TR[t][0]
				G.sfx("whoosh")
				if G.t - (if T_.last[t] ~= nil then T_.last[t] else -99) > 6 then
					gain("kite", TR[t][1])
					T_.last[t] = G.t
				end
			end
		end
	end
	kiteAim(T_, dt, 1.7 * K("kite", "light", 0.6), K("kite", "steady", 0.35))
	T_.h = T_.p.y - heightAt(T_.p.x, T_.p.z)
	if T(T_.down) and not T(T_.was) then
		G.say("The kite came down. Reel in, or run into the wind.")
		G.sfx("land")
	end
	T_.was = T_.down
	if not T(T_.down) then
		gain("kite", dt * (0.18 + clamp(T_.h / 90) * 0.5))
		if (T_.h or NAN) > (if save.best.kite ~= nil then save.best.kite else 0) + 1 then
			save.best.kite = math.floor(T_.h + 0.5)
			G.dirty = true
		end
	end
	if T(T_.down) and (T_.f or NAN) > 0.15 then
		T_.el = math.max(T_.el, 0.1)
	end
	if HYP(I.x, I.y) < 0.1 then
		G.yaw = dampAngle(G.yaw, T_.A, 3, dt)
	end
	rider.rotation.y = G.yaw
	local pull = -1.5 - T_.E * 0.8
	fig.arm[1].rotation:set(pull, 0, -0.12)
	fig.arm[1].e.rotation.x = -0.15
	fig.arm[0].rotation:set(pull + 0.35, 0, 0.3)
	fig.arm[0].e.rotation.x = -0.7
	if T(I.hit.use) then
		stow()
	end
end
most = function()
	return K("bunch", "more", 12, 8)
end
MODES.bunch = function(dt)
	if T(I.b.blow) and (B.n or NAN) < most() then
		B.puff += dt / K("bunch", "puff", 0.38, 0.75)
		if (B.puff or NAN) >= 1 then
			B.puff = 0
			B.n += 1
			G.sfx("pop")
		end
	elseif not T(I.b.blow) then
		B.puff = 0
	elseif T(I.hit.blow) then
		G.say("That’s as many as you can hold.")
	end
	if T(I.hit.popone) then
		popOne()
	end
	do
		if not T(B.air) then
			foot(dt, { light = (B.n or NAN) > 1, j = K("bunch", "hop", 1.35) })
			if G.mode ~= "bunch" then
				return
			end
			if not T(G.ground) and (B.n or NAN) > 1 and P.y > SEA or (B.n or NAN) > 6 then
				B.air = true
				B.t = 0
				if (B.n or NAN) > 6 and T(G.ground) then
					G.vel.y = 0.4
				end
			end
		else
			windAt(P.x, P.y + 2, P.z, w)
			B.t += dt
			local fx, fz
			do
				local _11 = face(G.cam.yaw)
				fx = _11[0]
				fz = _11[1]
			end
			local sw = 2.4 * K("bunch", "swim", 2.1)
			local sl = K("bunch", "sail", 1.4)
			G.vel.x = damp(G.vel.x, w.x * sl + (fx * I.y - fz * I.x) * sw, 0.9, dt)
			G.vel.z = damp(G.vel.z, w.z * sl + (fz * I.y + fx * I.x) * sw, 0.9, dt)
			G.vel.y = damp(G.vel.y, (B.n - 6) * (if (B.n or NAN) > 6 then 1.05 else 1.5) + w.up * 0.6, if G.vel.y > (B.n - 6) * 1.5 then 0.8 else 1.3, dt)
			if T(I.hit.dash) and has("bunch", "dash") and (B.n or NAN) > 1 then
				B.n -= 1
				local m = if HYP(I.x, I.y) > 0.2 then { [0] = fx * I.y - fz * I.x, fz * I.y + fx * I.x } else face()
				G.vel.x += m[0] * 15
				G.vel.z += m[1] * 15
				G.vel.y += 3
				G.sfx("rasp")
				puff(P.x, P.y + 1.4, P.z, 6, 2, 0.2)
				gain("bunch", 1)
			end
			if P.y > 650 then
				G.vel.y = math.min(G.vel.y, 0)
			end
			P:addScaledVector(G.vel, dt)
			collide(P, 0.45, P.y, 4)
			local far = HYP(P.x, P.z)
			if far > 1700 then
				G.vel.x -= P.x / far * 8 * dt
				G.vel.z -= P.z / far * 8 * dt
			end
			gain("bunch", dt * 0.36)
			do
				local _12 = P.y > K("bunch", "tough", 520, 290)
				if _12 then
					B.pop -= dt
					_12 = B.pop < 0
				end
				if _12 then
					B.pop = K("bunch", "spare", 3.4, 1.7)
					popOne("They’re popping! The air is thin up here.")
				end
			end
			if HYP(I.x, I.y) > 0.2 then
				G.yaw = dampAngle(G.yaw, G.cam.yaw + math.atan2(-I.x, I.y), 5, dt)
			end
			fig.pose("chute", dt, { x = 0, rate = 2 })
			fig.arm[0].rotation:set(-0.35 + sin(G.t * 1.4) * 0.15, 0, 0.45)
			rider.position:copy(P)
			rider.rotation:set(0, G.yaw, sin(G.t * 1.1) * 0.05)
			local g = groundAt(P.x, P.z, P.y)
			if P.y <= g and G.vel.y <= 0 then
				local v = -G.vel.y
				P.y = g
				B.air = false
				G.ground = true
				G.vel.y = 0
				if (B.t or NAN) > 25 then
					gain("bunch", 9)
				end
				if v > 7.6 and not has("bunch", "soft") then
					return tumble(G.vel.x * 0.5, 2, G.vel.z * 0.5, "Not enough balloons for a soft landing.")
				end
				if v > 2.5 then
					G.sfx("land")
				end
			elseif P.y < SEA - 0.6 then
				stow()
				P.y = SEA - 1
				G.sfx("splash")
				return G.say("Splash.")
			end
			if (B.n or NAN) < 2 then
				local hi = high()
				stow()
				if hi > 20 then
					return startFall()
				end
				G.ground = false
				return
			end
		end
	end
	fig.arm[1].rotation:set(-3, 0, -0.05)
	fig.arm[1].e.rotation.x = -0.05
	if T(I.hit.use) then
		letFly()
		local hi = high()
		local v = G.vel:clone()
		stow()
		G.vel:copy(v)
		if hi > 20 then
			return startFall()
		end
		G.ground = false
	end
end
for _, m in OF({ [0] = "hang", "kite", "bunch" }) do
	LIGHT:add(m)
end
flyingBag = function()
	local _13 = G.mode == "hang" and H.air
	return if T(_13) then _13 else G.mode == "bunch" and B.air
end
M.flyingBag = flyingBag
G.onTeleport = function()
	B.air = false
	H.air = false
	H.off = 0
	H.v = 0
	if G.mode == "bunch" then
		B.n = math.min(B.n, 5)
	end
	if G.mode == "kite" then
		T_.L = math.min(T_.L, 14)
		T_.el = 0.7
	end
end
R = rng(91)
flyers = Js.map(
	{ [0] = { [0] = -250, 1052 }, { [0] = -120, 1058 }, { [0] = 60, 1050 }, { [0] = 215, 1052 }, { [0] = 330, 1040 }, { [0] = FX(0), FZ(0) }, { [0] = FX(1), FZ(1) }, { [0] = 52, -52 } },
	function(_14, i)
		local x = _14[0]
		local z = _14[1]
		local y = heightAt(x, z)
		local k = Js.ordered({
			L = 30 + R() * 34,
			az = 0,
			el = 0.8,
			p = V3.new(x, y + 20, z),
			hx = x,
			hy = y + 1.6,
			hz = z,
			ph = R() * 9,
			tt = 0,
			trick = "loop",
			next = 4 + R() * 9,
			m = diamond(KC[math.fmod(i, 4)], 1.7),
			col = KC[math.fmod(i, 4)][2],
		}, "L az el p hx hy hz ph tt trick next m col")
		scene:add(k.m)
		k.who = { st = -1, x = x, z = z, y = y, yaw = 0, show = 1 }
		Js.push(people, k.who)
		return k
	end
)
ridge = Js.map({ [0] = { [0] = 150, -700, 190, 70, 1 }, { [0] = 120, -560, 150, 48, -1 }, { [0] = -250, -120, 120, 45, 1 }, { [0] = 600, -330, 135, 50, -1 } }, function(_15, i)
	local x = _15[0]
	local z = _15[1]
	local y = _15[2]
	local r = _15[3]
	local d = _15[4]
	local m = wing(
		Js.unpack(
			Js.cat(
				({ [0] = { [0] = PAL.teal, PAL.cream, PAL.coral }, { [0] = PAL.mustard, PAL.plum, PAL.cream }, { [0] = PAL.blue, PAL.white, PAL.mustard }, { [0] = PAL.red, PAL.cream, PAL.teal } })[i],
				{ [0] = KC[i][0] }
			)
		)
	)
	m.rotation.order = "YXZ"
	m.scale:setScalar(1.25)
	scene:add(m)
	return { m = m, x = x, z = z, y = y, r = r, d = d, a = R() * 6 }
end)
drifters = Js.map(
	{ [0] = { [0] = PAL.teal, PAL.cream, PAL.mustard }, { [0] = PAL.blue, PAL.white, PAL.coral }, { [0] = PAL.mustard, PAL.coral, PAL.cream }, { [0] = PAL.red, PAL.cream, PAL.teal } },
	function(c, i)
		local m = W_models.makeBalloon(Js.unpack(c))
		m.g.scale:setScalar(1.15)
		scene:add(m.g)
		return { m = m, x = (R() * 2 - 1) * 900, z = (R() * 2 - 1) * 900, y = 170 + i * 45, ph = R() * 6 }
	end
)
nextLoose = 3
extra = {}
M.extra = extra
M.strand = strand
return M
