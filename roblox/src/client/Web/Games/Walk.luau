--!nocheck
-- Walking with your hands full, and the people about town
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local HYP, T, NAN, LEN, OF = Js.HYP, Js.T, Js.NAN, Js.LEN, Js.OF
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_models = require(Web.Games.Models)
local W_stage = require(Web.Stage)
local W_moves = require(Web.Moves)
local G, PAL, THREE, damp, lerp, rider, train, puff = W_stage.G, W_core.PAL, W_core.THREE, W_core.damp, W_core.lerp, W_stage.rider, W_stage.train, W_moves.puff
local mat, clamp, dampAngle, rng, scene, fig, people, wear = W_core.mat, W_core.clamp, W_core.dampAngle, W_core.rng, W_stage.scene, W_stage.fig, W_stage.people, W_moves.wear
local tumble, startFall = W_moves.tumble, W_moves.startFall
local M = {}
local P, pedI, I, _m, _o, R, peds, sin, waiting, groundAt, cos, V3
local _q, _e, _p, SEA, BASE, _s, collide, face, blockLoop, foot, crowds
function foot(dt, o)
	if o == nil then
		o = nil
	end
	local fx, fz, m0, m, wq, wx, wz, g, lvl, wade, swim, sp
	local k, h, v
	do
		local _1 = face(G.cam.yaw)
		fx = _1[0]
		fz = _1[1]
	end
	m0 = HYP(I.x, I.y)
	m = math.min(1, m0)
	wq = 1 / math.max(1, m0)
	wx = (fx * I.y - fz * I.x) * wq
	wz = (fz * I.y + fx * I.x) * wq
	g = groundAt(P.x, P.z, P.y)
	do
		local _2
		do
			if G.waterAt ~= nil then
				_2 = G.waterAt(P.x, P.z)
			end
		end
		lvl = if _2 ~= nil then _2 else SEA
	end
	wade = if P.y < lvl then clamp((lvl - g) / 1.2) else 0
	swim = lvl - g > 1.2 and P.y < lvl - 0.6
	do
		local _4 = if swim then 3 else if m > 0.85 then if T(o and o.light) then 6.2 else 5 else m * 4
		local _3 = o and o.v
		sp = _4 * (if _3 ~= nil then _3 else 1) * (if G.legs ~= nil then G.legs else 1) * (1 - wade * 0.55)
	end
	k = if T(G.ground) then 12 else 3
	if wade > 0.1 and T(G.ground) and math.random() < dt * 5 * HYP(G.vel.x, G.vel.z) then
		puff(P.x, lvl, P.z, 1, 1.1 + wade, 0.1, 0xd8f4f5)
	end
	G.vel.x = damp(G.vel.x, if m > 0.05 then wx / m * sp else 0, k, dt)
	G.vel.z = damp(G.vel.z, if m > 0.05 then wz / m * sp else 0, k, dt)
	if m > 0.05 then
		G.yaw = dampAngle(G.yaw, math.atan2(wx, wz), 11, dt)
	end
	if T(G.ground) and not swim then
		local h2 = groundAt(P.x + G.vel.x * 0.12, P.z + G.vel.z * 0.12, P.y)
		local v = HYP(G.vel.x, G.vel.z)
		if v > 0.5 and (h2 - g) / (v * 0.12) > 1.05 then
			G.vel.x *= 0.2
			G.vel.z *= 0.2
		end
	end
	P.x += G.vel.x * dt
	P.z += G.vel.z * dt
	collide(P, 0.36, P.y)
	if swim then
		wear(nil)
		G.say("That doesn’t swim. It’s back in your bag.")
		return
	end
	do
		if T(G.ground) and T(I.hit.jump) then
			do
				local _5 = o and o.j
				G.vel.y = 7.4 * (if _5 ~= nil then _5 else 1)
			end
			G.ground = false
			G.sfx("hop")
		end
	end
	h = groundAt(P.x, P.z, P.y)
	do
		local _8 = G.vel.y
		local _7
		if G.vel.y < 0 or not T(o) then
			local _6 = o and o.g
			_7 = if _6 ~= nil then _6 else 1
		else
			_7 = 1
		end
		G.vel.y = _8 - (21 * _7 * dt)
	end
	P.y += G.vel.y * dt
	if P.y <= h or T(G.ground) and P.y - h < 0.55 and G.vel.y <= 0 then
		local vy = G.vel.y
		P.y = h
		if not T(G.ground) and vy < -5 then
			puff(P.x, h, P.z, 5, 1.4, 0.22)
			G.sfx("land")
		end
		G.ground = true
		G.vel.y = 0
		if vy < -17 then
			return tumble(G.vel.x, 2, G.vel.z, "That was a long way down.", 16 + (-17 - vy) * 4)
		end
		if vy < -13.5 then
			do
				if G.onHurt ~= nil then
					G.onHurt((-13.5 - vy) * 3)
				end
			end
		end
	else
		G.ground = false
	end
	if not T(o and o.light) and not T(G.ground) and G.vel.y < -8 and P.y - math.max(h, SEA) > 13 then
		return startFall()
	end
	v = HYP(G.vel.x, G.vel.z)
	fig.pose(if T(G.ground) or swim then "walk" else "jump", dt, { amp = math.min(v / 7, 1) * 0.95 + (if swim then 0.3 else 0), rate = 4 + v * 1.35 })
	rider.position:copy(P)
	rider.rotation:set(0, G.yaw, 0)
end
M.foot = foot
function crowds(dt, sp)
	local nearTown
	nearTown = HYP(P.x, P.z) < 420
	Js.forEach(peds, function(c, i)
		c.s += c.v * c.dir * dt
		if not nearTown then
			pedI:setMatrixAt(i, _m:makeScale(0, 0, 0))
			return
		end
		Js.at(c.path, c.s, _o)
		local near = (sp or NAN) > 2.5 and HYP(P.x - _o.x, P.z - _o.z) < 4 + sp * 0.5
		c.dodge = damp(c.dodge, if near then 1 else 0, if near then 6 else 1, dt)
		local k = c.dodge * 0.09
		local x
		do
			c.x = lerp(_o.x, c.cx, k)
			x = c.x
		end
		local z
		do
			c.z = lerp(_o.z, c.cz, k)
			z = c.z
		end
		_m:compose(_p:set(x, BASE + 0.06 + math.abs(sin(c.s * 3.2)) * 0.06 + c.dodge * 0.12, z), _q:setFromEuler(_e:set(0, math.atan2(_o.tx * c.dir, _o.tz * c.dir), sin(c.s * 3.2) * 0.06)), _s)
		pedI:setMatrixAt(i, _m)
	end)
	Js.forEach(waiting, function(w, i)
		local gone = train.served == w.st and train.open
		local was = w.show
		w.show = damp(w.show, if T(gone) then 0 else 1, if T(gone) then 1.6 else 0.06, dt)
		if T(w.set) and math.abs(was - w.show) < 0.00001 then
			return
		end
		w.set = true
		local k = if (w.show or NAN) < 0.02 then 0 else w.show
		_m:compose(_p:set(w.x, w.y, w.z), _q:setFromEuler(_e:set(0, w.yaw, 0)), V3.new(k, k, k))
		pedI:setMatrixAt(LEN(peds) + i, _m)
	end)
	for i = 0, 89 do
		local w = people[i]
		if not T(w) or T(w.hide) then
			pedI:setMatrixAt(LEN(peds) + LEN(waiting) + i, _m:makeScale(0, 0, 0))
		else
			pedI:setMatrixAt(LEN(peds) + LEN(waiting) + i, _m:compose(_p:set(w.x, w.y, w.z), _q:setFromEuler(_e:set(0, if w.yaw ~= nil then w.yaw else 0, 0)), _s))
		end
	end
end
M.crowds = crowds
do
	groundAt = W_world.groundAt
	collide = W_world.collide
	SEA = W_world.SEA
	BASE = W_world.BASE
end
sin = Js.Math.sin
cos = Js.Math.cos
V3 = THREE.Vector3
P = G.p
I = G.inp
face = function(y)
	if y == nil then
		y = G.yaw
	end
	return { [0] = sin(y), cos(y) }
end
R = rng(5)
blockLoop = function(cx, cz, h, rad)
	local Q = {}
	local c = { [0] = { [0] = h, -h, -1 }, { [0] = h, h, 0 }, { [0] = -h, h, 1 }, { [0] = -h, -h, 2 } }
	for _, _9 in OF(c) do
		local x = _9[0]
		local z = _9[1]
		local q = _9[2]
		for i = 0, 3 do
			local a = (q + i / 3) * math.pi / 2
			Js.push(Q, { [0] = cx + x - math.sign(x) * rad + cos(a) * rad, cz + z - math.sign(z) * rad + sin(a) * rad })
		end
	end
	return W_world.Path.new("loop", Q, { closed = true, step = 3 })
end
peds = {}
M.peds = peds
for i = 0, 25 do
	local b = ({ [0] = { [0] = 1, 2 }, { [0] = 1, 1 }, { [0] = 2, 2 }, { [0] = 2, 1 }, { [0] = 0, 2 }, { [0] = 3, 1 }, { [0] = 1, 3 }, { [0] = 2, 0 } })[math.fmod(i, 8)]
	Js.push(peds, {
		path = blockLoop(-120 + b[0] * 80, -120 + b[1] * 80, 34.2, 3),
		dir = if R() > 0.5 then 1 else -1,
		s = R() * 260,
		v = 1 + R() * 0.7,
		dodge = 0,
		x = 0,
		z = 0,
		cx = -120 + b[0] * 80,
		cz = -120 + b[1] * 80,
	})
end
waiting = Js.flatMap(W_world.stations, function(st, i)
	return Js.Array.from({ length = 7 }, function(_, k)
		local f = -22 + k * 7 + R() * 3
		local s = 6 + R() * 1.4
		local tx = sin(st.yaw)
		local tz = cos(st.yaw)
		return { st = i, x = st.px + tx * f - tz * s, z = st.pz + tz * f + tx * s, y = BASE + 1, yaw = st.yaw + math.pi / 2 + (R() - 0.5), show = 1 }
	end)
end)
M.waiting = waiting
pedI = THREE.InstancedMesh.new(W_models.pedGeo(), mat, LEN(peds) + LEN(waiting) + 90)
pedI.far = 170
scene:add(pedI)
do
	local c = THREE.Color.new()
	local T_ = { [0] = PAL.white, PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.cream, PAL.plum }
	for i = 0, pedI.count - 1e-6 do
		pedI:setColorAt(i, c:set(T_[math.fmod(i * 3 + 1, 7)]))
	end
end
_m = THREE.Matrix4.new()
_q = THREE.Quaternion.new()
_e = THREE.Euler.new(0, 0, 0, "YXZ")
_p = V3.new()
_s = V3.new(1, 1, 1)
_o = {}
return M
