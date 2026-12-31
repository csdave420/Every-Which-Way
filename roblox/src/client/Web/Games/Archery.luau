--!nocheck
-- Archery
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local NAN, T, OF, S, LEN = Js.NAN, Js.T, Js.OF, Js.S, Js.LEN
local W_sport = require(Web.Games.Sport)
local W_core = require(Web.Core)
local W_play = require(Web.Player)
local W_sky = require(Web.Games.Sky)
local G, PAL, FLOOR, P, SP, hyp, sin, cos = W_sport.G, W_sport.PAL, W_sport.FLOOR, W_sport.P, W_sport.SP, W_sport.hyp, W_sport.sin, W_sport.cos
local clamp, R, I, V3, lerp, scene, abs, THREE = W_sport.clamp, W_sport.R, W_sport.I, W_sport.V3, W_sport.lerp, W_sport.scene, W_sport.abs, W_sport.THREE
local Builder, lv, gain, has, K, save, W, sign = W_sport.Builder, W_sport.lv, W_sport.gain, W_sport.has, W_sport.K, W_sport.save, W_sport.W, W_sport.sign
local damp, wrap, result, windAt, rider, live, mat, fig = W_sport.damp, W_sport.wrap, W_sport.result, W_sport.windAt, W_sport.rider, W_sport.live, W_sport.mat, W_sport.fig
local puff, ath, drawCrew, strand, matS, sstep, MODES, LIGHT = W_sport.puff, W_sport.ath, W_sport.drawCrew, W_sky.strand, W_sport.matS, W_sport.sstep, W_sport.MODES, W_sport.LIGHT
local GAMES, begin, drawYou, foot, peds, waiting, traffic, people = W_sport.GAMES, W_sport.begin, W_sport.drawYou, W_play.foot, W_play.peds, W_play.waiting, W_play.traffic, W_play.people
local BAG, stow, extra = W_sky.BAG, W_sky.stow, W_sky.extra
local M = {}
local S_, B, tri, eyeV, LANES, shafts, NET, fr, LINE, mine, EYE, heightAt
local w, BUTTS, NA, clear, tip, to, bal, lift, four, rest, pool, m4
local hp, face, FREE, start, tell, DROP, speed, p4, nil_, c4, theirs, lens
local SIGHT, over, windK, step, marks, q4, np, land, FY, FOAM, ALL, hold
local aim, close, TURN, stance, line, fresh, sum, scored, dots, groundAt, SEA, DRAG
local HALF, ar, s4, loose, wing, COL, flags, butt, TRAIL, animal, foam, makeBow
local stay, shoot, look, dirOf, follow, wn, wd, rn, ranger, carrying, pose, score
local clockOn, station, opt, target, shutter, go, bagHands, collide, drift, e4, advance
function step(a, dt)
	local k, rx, rz, s
	windAt(a.x, a.y, a.z, w)
	k = if a.kw ~= nil then a.kw else 1
	rx = a.vx - w.x * k
	rz = a.vz - w.z * k
	s = hyp(rx, a.vy, rz) * DRAG * dt
	a.vx -= rx * s
	a.vz -= rz * s
	a.vy -= a.vy * s + 9.8 * dt
	a.x += a.vx * dt
	a.y += a.vy * dt
	a.z += a.vz * dt
end
function lift(D, v)
	if v == nil then
		v = speed(1)
	end
	local key, lo, hi
	key = Js.toFixed(v, 1) .. "|" .. Js.toFixed(D, 1)
	if marks[key] ~= nil then
		return marks[key]
	end
	lo = -0.05
	hi = 0.6
	for i = 0, 19 do
		local e = (lo + hi) / 2
		local x = 0
		local y = -DROP
		local vx = cos(e) * v
		local vy = sin(e) * v
		while x < (D or NAN) and y > -90 do
			local s = hyp(vx, vy) * DRAG / 90
			vx -= vx * s
			vy -= vy * s + 9.8 / 90
			local n = math.min(1, (D - x) / (vx / 90))
			x += vx / 90 * n
			y += vy / 90 * n
		end
		if y > 0 then
			hi = e
		else
			lo = e
		end
	end
	marks[key] = (lo + hi) / 2
	return marks[key]
end
M.lift = lift
function drift(D)
	local a, v, e, x0, z0
	a = Js.ordered({ x = P.x, y = P.y + EYE, z = P.z, kw = windK() }, "x y z kw")
	v = speed(1)
	e = lift(D, v) + B.el
	Js.Object.assign(a, { vx = sin(B.yaw) * cos(e) * v, vy = sin(e) * v, vz = cos(B.yaw) * cos(e) * v })
	x0 = a.x
	z0 = a.z
	do
		local i = 0
		while i < 200 and hyp(a.x - x0, a.z - z0) < (D or NAN) do
			step(a, 1 / 60)
			i += 1
		end
	end
	return ((a.x - x0) * -cos(B.yaw) + (a.z - z0) * sin(B.yaw)) / D
end
function loose(x, y, z, yaw, el, v, o)
	if o == nil then
		o = {}
	end
	local a
	a = pool[np]
	np = math.fmod(np, NA - 2) + 1
	Js.Object.assign(a, {
		on = true,
		fly = true,
		x = x,
		y = y,
		z = z,
		vx = sin(yaw) * cos(el) * v,
		vy = sin(el) * v,
		vz = cos(yaw) * cos(el) * v,
		x0 = x,
		z0 = z,
		y0 = y,
		t = 0,
		hit = nil,
		kw = windK(),
		pop = nil,
		who = 0,
		sy = 0,
		sp = 0,
		foe = false,
	}, o)
	G.sfx("loose")
	return a
end
function advance(a, dt)
	local v, n
	v = hyp(a.vx, a.vy, a.vz)
	n = math.max(1, math.ceil(v * dt / (if T(a.pop) then 0.12 else 0.25)))
	do
		for i = 0, n - 1e-6 do
			local x = a.x
			local y = a.y
			local z = a.z
			step(a, dt / n)
			a.t += dt / n
			do
				local _1
				do
					if a.pop ~= nil then
						_1 = a.pop(a)
					end
				end
				if T(_1) then
					continue
				end
			end
			local h
			do
				local _2 = butt(a, x, y, z)
				local _4 = if _2 ~= nil then _2 else foam(a, x, y, z)
				if _4 == nil then
					local _3
					do
						if a.strike ~= nil then
							_3 = a.strike(a, x, y, z)
						end
					end
					_4 = _3
				end
				h = _4
			end
			if T(h) then
				return land(a, h)
			end
			local g = groundAt(a.x, a.z, a.y + 0.4)
			local sea
			do
				local _7
				if g < SEA then
					_7 = SEA
				else
					local _5
					do
						local _6 = W.pondAt(a.x, a.z)
						if _6 ~= nil then
							_5 = _6.y
						end
					end
					_7 = if _5 ~= nil then _5 else -99
				end
				sea = _7
			end
			if sea > g and a.y < sea then
				puff(a.x, sea, a.z, 5, 1.5, 0.14, 0xd8f4f5)
				G.sfx("splash")
				a.fly = false
				a.on = false
				a.hit = { t = "water" }
				return
			end
			if a.y <= g then
				a.y = g
				return land(a, { t = "ground" })
			end
			hp.x = a.x
			hp.z = a.z
			local c = collide(hp, 0.02, a.y - 0.05, 0.1)
			if T(c) and c.o.t ~= 2 and (c.o.y1 or NAN) > a.y then
				a.x = hp.x
				a.z = hp.z
				return land(a, { t = if c.o.tree ~= nil then "tree" else "wall" })
			end
		end
	end
	if (a.t or NAN) > 9 then
		a.fly = false
		a.on = false
		a.hit = { t = "gone" }
	end
end
function land(a, h)
	local v, k
	a.fly = false
	do
		local _8 = hyp(a.vx, a.vy, a.vz)
		v = if T(_8) then _8 else 1
	end
	k = if h.t == "ground" then 0.16 else 0.1
	a.dx = a.vx / v
	a.dy = a.vy / v
	a.dz = a.vz / v
	a.x += a.dx * k
	a.y += a.dy * k
	a.z += a.dz * k
	a.sy = math.atan2(a.dx, a.dz)
	a.sp = math.asin(clamp(a.dy, -1, 1))
	a.wob = 1
	a.hit = h
	h.d = hyp(a.x - a.x0, a.z - a.z0)
	if h.t == "game" then
		a.on = false
	end
	G.sfx(if Js.includes({ [0] = "butt", "foam", "game" }, h.t) then "thunk" else "knock")
end
function butt(a, x, y, z)
	if (a.vz or NAN) >= 0 or a.x < -340 or a.x > -294 then
		return nil
	end
	for _, b in OF(BUTTS) do
		if (z or NAN) > b.z and a.z <= b.z then
			local k = (z - b.z) / (z - a.z)
			local X = lerp(x, a.x, k)
			local Y = lerp(y, a.y, k)
			local h = math.max(0.5, b.r + 0.1)
			if abs(X - b.x) < h and abs(Y - b.y) < h then
				a.x = X
				a.y = Y
				a.z = b.z
				local u = X - b.x
				local v = Y - b.y
				local r = math.max(0, hyp(u, v) - 0.006)
				local s = if r > (b.r or NAN) then 0 else math.min(10, 10 - math.floor(r / b.r * 10))
				return { t = "butt", b = b, u = u, v = v, s = s, x = r < b.r / 20, r = hyp(u, v) }
			end
		end
	end
	if (z or NAN) > NET and a.z <= NET and a.y < FLOOR + 4.6 and a.x > -336.5 and a.x < -297.5 then
		a.z = NET
		return { t = "net" }
	end
	return nil
end
function foam(a, x, y, z)
	do
		for _, q in OF(ALL) do
			if abs(a.x - q.x) > 3 or abs(a.z - q.z) > 3 then
				continue
			end
			local s0 = (x - q.x) * q.nx + (z - q.z) * q.nz
			local s1 = (a.x - q.x) * q.nx + (a.z - q.z) * q.nz
			if s0 * s1 > 0 or s0 == s1 then
				continue
			end
			local k = s0 / (s0 - s1)
			local X = lerp(x, a.x, k) - q.x
			local Z = lerp(z, a.z, k) - q.z
			local v = lerp(y, a.y, k) - q.y
			local u = X * q.nz - Z * q.nx
			if abs(u) > 1.3 or v > 2.2 or v < 0 then
				continue
			end
			local on = false
			for _, p in OF(q.parts) do
				if p[0] == "e" and ((u - p[2]) / (p[4] + 0.01)) ^ 2 + ((v - p[3]) / (p[5] + 0.01)) ^ 2 < 1 or p[0] == "f" and hyp(u - p[2], v - p[3]) < (p[4] or NAN) then
					on = true
				end
				if p[0] == "r" then
					local dx = p[4] - p[2]
					local dy = p[5] - p[3]
					local t = clamp(((u - p[2]) * dx + (v - p[3]) * dy) / (dx * dx + dy * dy))
					if hyp(u - p[2] - dx * t, v - p[3] - dy * t) < p[6] + 0.012 then
						on = true
					end
				end
			end
			if not on then
				continue
			end
			local r = hyp(u - q.vit[0], v - q.vit[1]) - 0.006
			local S_ = q.vit[2]
			local s = if r < 0.045 * S_ then 11 else if r < 0.09 * S_ then 10 else if r < 0.17 * S_ then 8 else 5
			local side
			do
				local _9 = math.sign(s0)
				side = if _9 ~= 0 then _9 else 1
			end
			a.x = q.x + u * q.nz + q.nx * q.face * side * 0.8
			a.z = q.z - u * q.nx + q.nz * q.face * side * 0.8
			a.y = q.y + v
			return { t = "foam", q = q, s = s, u = u, v = v }
		end
	end
	return nil
end
function makeBow(c)
	local g, b, limb, rod
	g = THREE.Group.new()
	b = Builder.new()
		:rod(c, 0, -0.27, 0.035, 0, -0.09, 0.05, 0.021)
		:rod(c, 0, -0.09, 0.05, 0, 0.09, 0.05, 0.019)
		:rod(c, 0, 0.09, 0.05, 0, 0.27, 0.035, 0.021)
		:box(PAL.ink, 0, -0.01, 0.015, 0.036, 0.13, 0.05)
		:rod(PAL.dark, 0.02, 0.2, 0.05, 0.02, 0.2, 0.2, 0.006, 4)
		:cyl(PAL.mustard, 0.02, 0.2, 0.2, 0.022, 0.012, math.pi / 2, 0, 0, 10)
	limb = Js.map({ [0] = 1, -1 }, function(s)
		local j = THREE.Group.new()
		j.position:set(0, s * 0.26, 0.035)
		j:add(
			Builder.new()
				:rod(PAL.cream, 0, 0, 0, 0, s * 0.24, -0.05, 0.016)
				:rod(PAL.cream, 0, s * 0.24, -0.05, 0, s * 0.46, -0.13, 0.013)
				:rod(PAL.cream, 0, s * 0.46, -0.13, 0, s * 0.55, -0.1, 0.01)
				:mesh()
		)
		g:add(j)
		return j
	end)
	rod = Builder.new():rod(PAL.ink, 0, -0.05, 0.07, 0, -0.05, 0.72, 0.009, 5):cyl(PAL.steel, 0, -0.05, 0.74, 0.02, 0.06, math.pi / 2, 0, 0, 8):mesh()
	rod.castShadow = false
	g:add(b:mesh(), rod)
	g.visible = false
	g.rotation.order = "YXZ"
	scene:add(g)
	return { g = g, limb = limb, rod = rod, nock = V3.new(), on = false, d = 0 }
end
function hold(b, hands, yaw, el, d, arrow)
	b.on = true
	b.d = d
	b.g.visible = true
	b.g.position:copy(hands[0])
	b.g.rotation:set(-el * d + (1 - d) * 0.5, yaw, (1 - d) * 0.25)
	b.limb[0].rotation.x = -d * 0.3
	b.limb[1].rotation.x = d * 0.3
	b.rod.visible = b == mine and has("archery", "steady")
	b.g:updateMatrixWorld(true)
	b.nock:set(0, 0, -0.16):applyMatrix4(b.g.matrixWorld):lerp(hands[1], if (d or NAN) > 0.05 then clamp(d * 1.6) else 0)
	b.arrow = arrow
end
function face(yaw, el)
	if el == nil then
		el = 0
	end
	B.cy = yaw
	G.cam.yaw = yaw
	B.yaw = G.cam.yaw
	B.el = el
	B.cp = 0.2
	G.cam.pitch = 0.2
end
M.face = face
function rest()
	Js.Object.assign(B, { st = "ready", draw = 0, hold = 0, u = 0, used = not not T(I.b.draw), tired = false, sx = 0, sy = 0 })
end
M.rest = rest
function aim(dt, o)
	local rad, k, q, go, T_, late, beat
	rad = B.fov * HALF
	k = rad / 1.01
	q = function(v)
		return v * abs(v) * 0.85 + v * 0.15
	end
	B.yaw = wrap(B.yaw + wrap(G.cam.yaw - B.cy) * k - q(clamp(I.x, -1, 1)) * rad * 0.62 * dt)
	B.el = clamp(B.el - (G.cam.pitch - B.cp) * k + q(clamp(I.y, -1, 1)) * rad * 0.62 * dt, -0.7, 1.1)
	if T(o.side) then
		B.yaw = o.side[0] + clamp(wrap(B.yaw - o.side[0]), -o.side[1], o.side[1])
	end
	B.cy = B.yaw
	G.cam.yaw = B.cy
	B.cp = 0.2
	G.cam.pitch = 0.2
	B.t += dt
	if not T(I.b.draw) then
		B.used = false
	end
	if B.st == "ready" then
		B.draw = math.max(0, B.draw - dt * 3)
		if T(I.b.draw) and not T(B.used) then
			B.st = "draw"
			B.hold = 0
			B.click = false
			B.tired = false
			G.sfx("creak")
		end
	end
	go = false
	if B.st == "draw" then
		B.draw = math.min(1, B.draw + dt / ((if T(o.fast) then 0.55 else 1.05) * K("archery", "draw", 0.65)))
		if (B.draw or NAN) >= 1 then
			if not T(B.click) then
				B.click = true
				G.sfx("clicker")
			end
			B.hold += dt
		end
		if T(I.hit.letdown) or (B.hold or NAN) > stay() + 6 then
			if not T(I.hit.letdown) then
				G.say("Your arms gave out. Rest a second, then draw again.")
			end
			B.st = "ready"
			B.used = true
		elseif not T(I.b.draw) then
			if (B.draw or NAN) < 0.6 then
				B.st = "ready"
			else
				go = true
			end
		end
	end
	T_ = B.t
	late = math.max(0, B.hold - stay())
	B.tired = late > 0
	B.amp = M.tremble() * (if (B.draw or NAN) < 1 then 3.2 else 1 + 2.2 * math.exp(-B.hold / 0.42)) + late * 0.0011
	beat = math.exp(-math.fmod(T_ * 1.15, 1) * 9) * 0.35
	B.sx = B.amp * (sin(T_ * 1.9) + 0.6 * sin(T_ * 3.7 + 1.3) + 0.22 * sin(T_ * 7.3)) * 0.62
	B.sy = B.amp * (cos(T_ * 1.55 + 0.6) + 0.6 * sin(T_ * 3.1) + 0.22 * cos(T_ * 8.1) + beat) * 0.62
	return go
end
function shoot(o)
	local v, e, n, a
	v = speed(B.draw)
	e = if has("archery", "loose") then 0 else 0.0006 * lv(0.3, 1, 1.5)
	n = function()
		return (R() + R() + R() - 1.5) * 1.2 * e
	end
	a = loose(P.x, P.y + EYE - DROP, P.z, B.yaw + B.sx + n(), B.el + B.sy + lift(o.D0) + n(), v, { pop = o.pop, set = o.set, strike = o.strike })
	B.st = "ready"
	B.draw = 0
	B.hold = 0
	B.used = true
	B.kick = 1
	return a
end
function lens(dt, o, snap)
	if snap == nil then
		snap = false
	end
	local u, V, yaw, el, g, f, far
	do
		B.u = damp(B.u, sstep(0.2, 0.95, B.draw), 14, dt)
		u = B.u
	end
	do
		if B.view == nil then
			B.view = { eye = V3.new(), look = V3.new(), fresh = true }
		end
		V = B.view
	end
	yaw = B.yaw + B.sx * u
	el = B.el + B.sy * u
	dirOf(yaw, el, fr)
	eyeV:set(P.x - cos(yaw) * 0.8, P.y + 1.9, P.z + sin(yaw) * 0.8):addScaledVector(fr, -3.5)
	g = heightAt(eyeV.x, eyeV.z) + 0.3
	if eyeV.y < g then
		eyeV.y = g
	end
	look:set(P.x, P.y + EYE, P.z)
	eyeV:lerp(look, u)
	f = math.exp(lerp(Js.Math.log(44), Js.Math.log(o.fov * M.zoomK()), u))
	far = V.eye:distanceTo(eyeV)
	if T(V.fresh) or T(snap) or far > 9 or u > 0.1 then
		V.eye:copy(eyeV)
	else
		V.eye:lerp(eyeV, 1 - math.exp(-11 * dt))
	end
	V.fresh = false
	V.yaw = yaw
	V.el = el
	B.fov = f
	V.fov = f
	V.hide = u > 0.45
	V.look:copy(P):addScaledVector(fr, math.min(o.D0, 40) * u)
end
function follow(a, dt)
	local V, v
	V = B.view
	do
		local _10 = hyp(a.vx, a.vy, a.vz)
		v = if T(_10) then _10 else 1
	end
	fr:set(a.vx / v, a.vy / v, a.vz / v)
	eyeV:set(a.x, a.y + 0.16, a.z):addScaledVector(fr, -1.9)
	V.eye:lerp(eyeV, 1 - math.exp(-26 * dt))
	V.yaw = math.atan2(fr.x, fr.z)
	V.el = damp(V.el, math.asin(fr.y) - 0.03, 12, dt)
	B.fov = damp(V.fov, 48, 7, dt)
	V.fov = B.fov
	V.hide = V.eye:distanceTo(P) < 3.2
	V.look:set(a.x, a.y, a.z)
end
function close(x, y, z, yaw, d, dt, k)
	if k == nil then
		k = 9
	end
	local V
	do
		if B.view == nil then
			B.view = { eye = V3.new(), look = V3.new() }
		end
		V = B.view
	end
	eyeV:set(x - sin(yaw) * d, y + d * 0.1, z - cos(yaw) * d)
	if V.eye:distanceTo(eyeV) > 14 then
		V.eye:copy(eyeV)
	else
		V.eye:lerp(eyeV, 1 - math.exp(-k * dt))
	end
	V.yaw = yaw
	V.el = -0.1
	B.fov = damp(clamp(if V.fov ~= nil then V.fov else 40, 30, 60), 40, 8, dt)
	V.fov = B.fov
	V.hide = V.eye:distanceTo(P) < 2
	V.look:set(x, y, z)
end
M.sight = function(o)
	local L
	SIGHT.on = B.st == "draw" and (B.u or NAN) > 0.3 and not T(G.paused)
	if not T(SIGHT.on) then
		return
	end
	L = lift(o.D0)
	if has("archery", "wind") and Js.performance.now() - wn > 120 then
		wn = Js.performance.now()
		wd = drift(if T(o.pins) then clamp(if T(B.far) then B.far else o.D0, 5, 90) else o.D0)
	end
	Js.Object.assign(SIGHT, {
		fade = clamp((B.u - 0.3) / 0.4),
		size = B.amp * 1.75,
		tired = B.tired,
		full = (B.draw or NAN) >= 1,
		steady = (B.draw or NAN) >= 1 and (B.hold or NAN) > 0.5,
		wind = if has("archery", "wind") then math.tan(wd) else 0,
		far = if T(o.range) and T(B.far) then math.floor(B.far + 0.5) else 0,
	})
	SIGHT.pins = if T(o.pins)
		then Js.map(o.pins, function(D, i)
			return { up = math.tan(lift(D) - L), t = S(D) .. " m", c = ({ [0] = 0x6fd06f, 0xf7bd3f, 0xf2745a })[i] }
		end)
		else { [0] = { up = 0, t = "", c = 0xf7bd3f } }
end
function ranger(dt)
	local x, y, z
	rn -= dt
	if rn > 0 then
		return
	end
	rn = 0.1
	dirOf(B.yaw, B.el, fr)
	x = P.x
	y = P.y + EYE
	z = P.z
	B.far = 0
	do
		local _11
		do
			if B.also ~= nil then
				_11 = B.also()
			end
		end
		for _, q in OF(Js.cat(if _11 ~= nil then _11 else {}, ALL, BUTTS)) do
			local dx = q.x - P.x
			local dz = q.z - P.z
			local D = hyp(dx, dz)
			if D < 4 or D > 110 or abs(wrap(math.atan2(dx, dz) - B.yaw)) * D > 1.4 + D * 0.01 then
				continue
			end
			local e = math.atan2(q.y + (if T(q.vit) then q.vit[1] else 0) - P.y - EYE, D) - B.el
			if e < 0.03 + 1 / D and e > -0.075 - 1 / D then
				B.far = D
				return
			end
		end
	end
	for i = 1, 259 do
		local ox = x
		local oy = y
		local oz = z
		x += fr.x * 0.5
		y += fr.y * 0.5
		z += fr.z * 0.5
		local t = { x = x, y = y, z = z, vz = fr.z }
		if T(butt(t, ox, oy, oz)) or T(foam(t, ox, oy, oz)) or y < heightAt(x, z) or T(W.inside(x, y, z)) then
			B.far = hyp(x - P.x, z - P.z)
			return
		end
	end
end
M.clearShot = function()
	local a, v, e, who
	a = Js.ordered({ x = P.x, y = P.y + EYE - DROP, z = P.z, kw = windK() }, "x y z kw")
	v = speed(B.draw)
	e = B.el + lift(FREE.D0)
	Js.Object.assign(a, { vx = sin(B.yaw) * cos(e) * v, vy = sin(e) * v, vz = cos(B.yaw) * cos(e) * v })
	who = Js.filter(
		Js.cat(
			peds,
			waiting,
			Js.filter(people, function(p)
				return if T(p) then not T(p.hide) else p
			end)
		),
		function(p)
			return p.x ~= nil and hyp(p.x - P.x, p.z - P.z) < 170
		end
	)
	for i = 0, 239 do
		step(a, 1 / 60)
		local g = heightAt(a.x, a.z)
		if a.y < g - 0.3 then
			break
		end
		if a.y > g + 5 then
			continue
		end
		for _, p in OF(who) do
			if hyp(p.x - a.x, p.z - a.z) < 1.5 and abs(a.y - (if p.y ~= nil then p.y else g) - 1) < 1.9 then
				return false
			end
		end
		for _, c in OF(traffic) do
			if hyp(c.x - a.x, c.z - a.z) < 3 and a.y < c.y + 2.2 then
				return false
			end
		end
	end
	return true
end
M.carry = function(dt, o)
	local FREE, me, s
	FREE = o
	me = G.mode
	wing(dt)
	if T(I.hit.use) then
		B.view = nil
		rest()
		stow()
		return
	end
	s = B.shot
	if T(s) and T(s.hit) then
		local _ = (if o.told ~= nil then o.told else M.told)(s)
		B.shot = nil
	end
	do
		if B.st == "ready" and (B.draw or NAN) <= 0 and not ((B.wait or NAN) > 0) then
			B.view = nil
			B.u = 0
			foot(dt, { light = false, v = if o.walk ~= nil then o.walk else 1 })
			if G.mode ~= me then
				return
			end
			if not T(I.b.draw) then
				B.used = false
			end
			do
				if T(I.b.draw) and not T(B.used) then
					do
						local _13 = not T(G.ground)
						if not _13 then
							local _12
							do
								if o.no ~= nil then
									_12 = o.no()
								end
							end
							_13 = T(_12)
						end
						if _13 then
							B.used = true
							return
						end
					end
					face(G.cam.yaw, clamp(0.2 - G.cam.pitch, -0.6, 0.9))
					G.yaw = B.yaw
					B.fov = 44
					aim(dt, FREE)
					lens(dt, FREE, true)
				end
			end
			return
		end
	end
	G.vel:set(0, 0, 0)
	G.cam.free = 1
	if (B.wait or NAN) > 0 then
		B.wait -= dt
		if T(s and s.fly) then
			if (s.t or NAN) > 0.1 then
				follow(s, dt)
			else
				lens(dt, FREE)
			end
		elseif s ~= B.shot or not T(s) then
			B.wait = math.min(B.wait, if B.hang ~= nil then B.hang else 0)
		end
		if (B.wait or NAN) <= 0 then
			B.view = nil
			B.used = not not T(I.b.draw)
			G.cam.yaw = B.yaw
		end
		pose(dt)
		return
	end
	if T(aim(dt, FREE)) then
		if not T(M.clearShot()) then
			B.st = "ready"
			B.used = true
			G.say("Hold it. Someone’s in the way.")
		else
			B.shot = shoot(FREE)
			B.wait = 4
			B.hang = 0.9
		end
	end
	ranger(dt)
	lens(dt, FREE)
	pose(dt)
end
M.told = function(a)
	local h, d
	h = a.hit
	d = math.floor(if h.d ~= nil then h.d else 0 + 0.5)
	if h.t == "butt" then
		score(h.s, h.b.l.D, h.x, 0.6)
		G.say(if T(h.s) then S(if T(h.x) then "Dead centre" else h.s) .. " at " .. S(h.b.l.D) .. " m." else "Off the rings, but on the target.")
	elseif h.t == "foam" then
		gain("archery", h.s * 0.3, { [0] = S(h.s) .. " points" })
		G.say(S(h.q.name) .. ": " .. S(h.s) .. " points from " .. S(d) .. " m.")
	elseif h.t == "tree" then
		gain("archery", 0.5 + d * 0.02)
		G.say("Into a tree at " .. S(d) .. " m.")
	elseif h.t == "ground" or h.t == "wall" then
		if d > 25 then
			gain("archery", 0.3)
		end
		if d > (if save.best.arrow ~= nil then save.best.arrow else 0) then
			save.best.arrow = d
			G.dirty = true
			if d > 60 then
				G.say(S(d) .. " m, your longest shot yet.")
			end
		end
	end
end
function pose(dt)
	local a, s
	a = B.a
	a.x = P.x
	a.z = P.z
	a.vy = 0
	a.y = 0
	a.vz = a.y
	a.vx = a.vz
	s = B.yaw - TURN * clamp(B.draw * 3)
	a.yaw = s
	a.look = s
	stance(a, B.draw)
	live(a, dt)
	G.yaw = B.yaw
	rider.position:copy(P)
	rider.rotation:set(0, s, 0)
	fig.raw(a.j)
end
function stance(a, d, kick)
	a.act = "bow"
	a.stay = true
	a.dur = 1000000000
	a.u = if (kick or NAN) > 0 then 1 else d * 0.9
end
M.practice = function()
	start("practice")
	to(if S_.last ~= nil then S_.last else 0)
	G.say("Hold Draw, line the pin up on the gold, wait for the ring to turn green, then let go.")
end
M.round = function()
	start("round")
	to(0)
	G.say("Three arrows from each distance: 18, 30, 50 and 70 metres.")
end
M.match = function()
	start("match")
	to(3)
	Js.Object.assign(S_, { pts = { [0] = 0, 0 }, ends = { [0] = {}, {} }, turn = 0, set = 1, off = false })
	clockOn()
	G.say("Olympic rules. Best three arrows take the set for 2 points, and the first to 6 wins.")
end
M.balloons = function()
	start("balloons")
	S_.lane = 1
	S_.x = -317
	S_.z = LINE
	line()
	S_.t = 60
	S_.pops = 0
	S_.B = Js.Array.from({ length = 9 }, function(_, i)
		return fresh(i, true)
	end)
	G.say("One minute. Pop all you can. Gold ones are worth three.")
end
M.trail = function()
	start("trail", { [0] = -300, -337, math.pi })
	S_.i = 0
	station()
	G.say("Judge the distance yourself, then use the closest pin. The middle of the rings scores 11.")
end
function station()
	local q
	q = FOAM[S_.i]
	S_.q = q
	S_.x = q.peg[0]
	S_.z = q.peg[1]
	S_.n = 0
	face(q.yaw + math.pi + (if math.fmod(q.i, 2) ~= 0 then 0.06 else -0.06), math.atan2(q.rise + 0.4 - EYE, q.D) + 0.02)
	if T(B.view) then
		B.view.fresh = true
	end
	if T(S_.i) then
		G.say("Target " .. S(S_.i + 1) .. ": " .. Js.toLowerCase(q.name) .. ".")
	end
end
function fresh(i, first)
	local gold, D
	gold = R() < 0.16
	D = 14 + R() * 26
	bal:setColorAt(i, c4:set(if gold then 0xfbd23c else ({ [0] = PAL.coral, PAL.teal, PAL.blue, PAL.plum, PAL.red })[math.floor(R() * 5)]))
	bal.instanceColor.needsUpdate = true
	return {
		x = -317 + (R() - 0.5) * D * 0.7,
		z = LINE - D,
		y = FLOOR + (if T(first) then 0.5 + R() * 4 else -0.4),
		vy = (0.55 + R() * 0.6) * lv(0.75, 1, 1.35) * (if gold then 1.35 else 1),
		gold = gold,
		p = R() * 6,
	}
end
M.popper = function(a)
	for i = 0, 8 do
		local b = S_.B[i]
		if hyp(a.x - b.x, (a.y - b.y) * 0.85, a.z - b.z) < 0.3 then
			local n = if T(b.gold) then 3 else 1
			S_.pops += n
			a.n = (if a.n ~= nil then a.n else 0) + 1
			puff(b.x, b.y, b.z, 7, 2.2, 0.1, if T(b.gold) then 0xfbd23c else 0xffffff)
			G.sfx("pop")
			gain("archery", if T(b.gold) then 2.6 else 1, if (a.n or NAN) > 1 then { [0] = S(a.n) .. " with one arrow" } else nil)
			S_.B[i] = fresh(i)
			return true
		end
	end
	return false
end
function shutter(a, dt)
	local h, b
	h = a.hit
	b = target()
	if S_.kind == "trail" then
		close(b.x, b.y + b.vit[1] * 0.9, b.z, b.yaw + math.pi, 2.5 + b.vit[2] * 0.9, dt)
	else
		close(b.x, b.y, b.z, math.pi, b.r * 2.6 + 0.7, dt)
	end
	if (h and h.s) ~= nil then
		SP.tags = {
			[0] = {
				t = if T(h.x) then "X" else if T(h.s) then h.s else "M",
				x = a.x,
				y = a.y + (if S_.kind == "trail" then 0.1 else 0.035 + BUTTS[S_.lane * 2].r * 0.13),
				z = a.z,
				cls = if (h.s or NAN) >= 9 then "hit good" else "hit",
			},
		}
	end
end
M.foeShoots = function()
	local s, g, u, v, x, y, V
	local b = BUTTS[7]
	s = lv(0.2, 0.128, 0.088)
	g = function()
		return (R() + R() + R() + R() - 2) * 1.73 * s
	end
	u = g()
	v = g()
	x = S_.fx
	y = FLOOR + EYE - DROP
	V = 56
	S_.a = loose(x, y, LINE, math.pi - math.atan2(u, 70), lift(70, V) + (v + FY - FLOOR - EYE) / 70, V, { kw = 0, who = 1, set = 1, foe = true })
end
function scored()
	local h, s, rec
	h = S_.a.hit
	s = if h.s ~= nil then h.s else 0
	if h.s == nil then
		h.s = 0
	end
	h.who = if S_.st == "foe" then 1 else 0
	rec = { s = s, x = h.x, u = h.u, v = h.v }
	S_.st = "hit"
	S_.t = if h.t == "butt" or h.t == "foam" then 1.7 else if h.t == "late" then 0.4 else 1
	S_.hold = S_.t
	if T(h.who) then
		Js.push(S_.ends[1], rec)
		return
	end
	if S_.kind == "match" then
		Js.push(S_.ends[0], rec)
	else
		Js.push(S_["end"], rec)
	end
	S_.tot += s
	if S_.kind == "trail" then
		if T(s) then
			gain("archery", ({ [11] = 5, [10] = 4, [8] = 2.6, [5] = 1.3 })[s], { [0] = S(s) .. " points" })
		end
		G.say(if T(s) then S(s) .. " points. It was " .. S(math.floor(S_.q.D + 0.5)) .. " m away." else if h.t == "late" then "" else "Missed. It was " .. S(math.floor(S_.q.D + 0.5)) .. " m away.")
		if s == 11 then
			G.sfx("win")
		end
	else
		score(s, LANES[S_.lane].D, h.x, if S_.kind == "practice" then 0.6 else 1)
		if s >= 10 then
			G.sfx("chime")
		end
		if not T(s) and h.t ~= "late" then
			G.say("Missed. Follow the flags, and aim off into the wind.")
		end
	end
end
M.next_ = function()
	local k, a, b, need
	k = S_.kind
	S_.a = nil
	if k == "practice" then
		S_.st = "aim"
		if LEN(S_["end"]) >= 6 then
			S_["end"] = {}
			clear()
		end
		if T(B.view) then
			B.view.fresh = true
		end
		line()
		return
	end
	if k == "round" then
		S_.st = "aim"
		if T(M.last3()) then
			Js.push(S_.card, sum(S_["end"]))
			S_["end"] = {}
			clear()
			if S_.lane == 3 then
				return over()
			end
			to(S_.lane + 1)
			G.say(S(LANES[S_.lane].D) .. " m. You have " .. S(S_.tot) .. " so far.")
		else
			to(S_.lane)
		end
		return
	end
	do
		if k == "trail" then
			S_.st = "aim"
			do
				S_.n += 1
				local _14 = S_.n
				if _14 >= 2 then
					S_["end"] = {}
					clear()
					do
						S_.i += 1
						local _15 = S_.i
						if _15 >= LEN(FOAM) then
							return over()
						end
					end
					station()
				else
					local y = B.yaw
					local e = B.el
					face(y, e)
					if T(B.view) then
						B.view.fresh = true
					end
				end
			end
			return
		end
	end
	do
		local _16 = S_.ends
		a = _16[0]
		b = _16[1]
	end
	need = if T(S_.off) then 1 else 3
	if LEN(a) >= need and LEN(b) >= need then
		return M.endSet()
	end
	S_.turn = if T(S_.turn) then 0 else 1
	if LEN(if T(S_.turn) then b else a) >= need then
		S_.turn = if T(S_.turn) then 0 else 1
	end
	go()
end
function go()
	if T(S_.turn) then
		S_.st = "foe"
		S_.t = 0
		S_.a = nil
		S_.wait = 1.45 + R() * 0.4
	else
		S_.st = "aim"
		clockOn()
		to(3)
	end
end
M.endSet = function()
	local a, b, x, y
	do
		local _17 = S_.ends
		a = _17[0]
		b = _17[1]
	end
	x = sum(a)
	y = sum(b)
	S_.st = "set"
	S_.t = 2.8
	do
		if T(S_.off) then
			local m = function(q)
				return if q.u == nil then 9 else hyp(q.u, q.v)
			end
			local win = if x ~= y then x > y else m(a[0]) < m(b[0])
			do
				local _18 = if win then 0 else 1
				S_.pts[_18] = 6
			end
			G.big(
				S(x) .. " to " .. S(y),
				if x == y then if win then "Yours is closer to the middle" else "Theirs is closer to the middle" else if win then "You win the shoot-off" else "They win the shoot-off"
			)
			G.sfx(if win then "win" else "bad")
			return
		end
	end
	if x > y then
		S_.pts[0] += 2
	elseif y > x then
		S_.pts[1] += 2
	else
		S_.pts[0] += 1
		S_.pts[1] += 1
	end
	if x > y then
		gain("archery", 6, { [0] = "Set won" })
	end
	G.big(S(x) .. " to " .. S(y), if x > y then "You take set " .. S(S_.set) else if x < y then "They take set " .. S(S_.set) else "A point each")
	G.sfx(if x >= y then "win" else "chime")
end
M.nextSet = function()
	local a, b
	clear()
	do
		local _19 = S_.pts
		a = _19[0]
		b = _19[1]
	end
	if a >= 6 or b >= 6 then
		return over()
	end
	S_.ends = { [0] = {}, {} }
	S_.set += 1
	if a == 5 and b == 5 then
		S_.off = true
		G.say("Five all. One arrow each, closest to the middle wins.")
	end
	S_.turn = if a <= b then 0 else 1
	S_.a = nil
	go()
end
function over()
	local k, best, a, b, win
	k = S_.kind
	best = function(id, n)
		local was = if save.best[id] ~= nil then save.best[id] else 0
		if (n or NAN) > was then
			save.best[id] = n
			G.dirty = true
			return was > 0
		end
		return false
	end
	if k == "round" then
		do
			if G.scored ~= nil then
				G.scored("arch12", S_.tot)
			end
		end
		local n = S_.tot
		local b = best("arch12", n)
		local m = if n >= 105 then 80 else if n >= 90 then 50 else if n >= 70 then 25 else 0
		return result(S(n) .. " out of 120", Js.join(
			Js.map(LANES, function(l, i)
				return S(S_.card[i]) .. " at " .. S(l.D) .. " m"
			end),
			", "
		) .. "." .. (if T(b) then " Your best round yet." else ""), { money = m, xp = 6 + n / 7, win = n >= 90 })
	end
	if k == "trail" then
		do
			if G.scored ~= nil then
				G.scored("arch3d", S_.tot)
			end
		end
		local n = S_.tot
		local b = best("arch3d", n)
		local m = if n >= 150 then 90 else if n >= 120 then 55 else if n >= 85 then 25 else 0
		return result(S(n) .. " out of 176", "Eight animals, sixteen arrows." .. (if T(b) then " Your best trail yet." else ""), { money = m, xp = 8 + n / 8, win = n >= 110 })
	end
	if k == "balloons" then
		do
			if G.scored ~= nil then
				G.scored("archpop", S_.pops)
			end
		end
		local n = S_.pops
		local b = best("archpop", n)
		return result(
			S(n) .. " " .. (if n == 1 then "point" else "points"),
			"One minute of balloons." .. (if T(b) then " That’s your best yet." else ""),
			{ money = math.min(60, n * 2), xp = 4 + n * 0.4, win = n >= 15 }
		)
	end
	do
		local _20 = S_.pts
		a = _20[0]
		b = _20[1]
	end
	win = a > b
	if win then
		save.stat.bows = (if save.stat.bows ~= nil then save.stat.bows else 0) + 1
	end
	result(
		if win then "You win the match" else "They win the match",
		S(a) .. " to " .. S(b) .. " in set points" .. (if T(S_.off) then ", after a shoot-off" else "") .. ".",
		{ money = if win then lv(40, 70, 110) else 0, xp = if win then 26 else 9, win = win }
	)
end
M.hudOf = function(clk)
	local l, R0
	windAt(S_.x, FLOOR + 3, S_.z - 20, w)
	SP.wind = w
	SP.sub = ""
	l = LANES[S_.lane]
	do
		SP.rows = {}
		R0 = SP.rows
	end
	if S_.kind == "match" then
		SP.name = "Match, 70 m"
		SP.num = S(S_.pts[0]) .. "–" .. S(S_.pts[1])
		SP.unit = "set points"
		Js.push(
			R0,
			if T(S_.off) then "Shoot-off" else "Set " .. S(S_.set),
			"You " .. S(tell(S_.ends[0])),
			"Them " .. S(tell(S_.ends[1])),
			dots(S_.ends[if S_.st == "foe" or S_.st == "hit" and T(S_.a and S_.a.foe) then 1 else 0], l.r)
		)
		if T(clk) then
			SP.sub = S(clk) .. " s to shoot"
		end
	end
	do
		if S_.kind == "round" then
			SP.name = "Four distances"
			SP.num = S(S_.tot)
			SP.unit = "points"
			do
				local _22 = S(l.D) .. " m, arrow " .. S(math.min(3, LEN(S_["end"]) + (if S_.st == "hit" then 0 else 1))) .. " of 3"
				local _21 = tell(S_["end"])
				Js.push(R0, _22, if T(_21) then _21 else "Best score is 120", dots(S_["end"], l.r))
			end
		end
	end
	do
		if S_.kind == "practice" then
			SP.name = "Practice"
			SP.num = S(l.D)
			SP.unit = "m"
			do
				local _23 = tell(S_["end"])
				Js.push(R0, if T(_23) then _23 else S(({ [0] = "40", "80", "80", "122" })[S_.lane]) .. " cm face", dots(S_["end"], l.r))
			end
		end
	end
	if S_.kind == "trail" then
		SP.name = "Target trail"
		SP.num = S(S_.tot)
		SP.unit = "points"
		Js.push(R0, "Target " .. S(math.min(8, S_.i + 1)) .. " of 8", S_.q.name, "Arrow " .. S(math.min(2, S_.n + 1)) .. " of 2" .. (if LEN(S_["end"]) ~= 0 then ": " .. S(tell(S_["end"])) else ""))
	end
	if S_.kind == "balloons" then
		SP.name = "Balloon pop"
		SP.num = S(S_.pops)
		SP.unit = if S_.pops == 1 then "point" else "points"
		Js.push(R0, S(math.ceil(math.max(0, S_.t))) .. " s left")
	end
end
do
	groundAt = W.groundAt
	collide = W.collide
	heightAt = W.heightAt
	SEA = W.SEA
end
w = {}
EYE = 1.56
DROP = 0.12
DRAG = 0.0019
HALF = math.pi / 180
B = Js.ordered({
	st = "ready",
	draw = 0,
	hold = 0,
	yaw = 0,
	el = 0,
	sx = 0,
	sy = 0,
	amp = 0.001,
	used = false,
	view = nil,
	fov = 44,
	u = 0,
	tired = false,
	a = ath({ id = 0 }),
	far = 0,
	shot = nil,
	t = 0,
	cy = 0,
	cp = 0.2,
}, "st draw hold yaw el sx sy amp used view fov u tired a far shot t cy cp")
M.B = B
speed = function(p)
	return 52 * K("archery", "limbs", 1.12) * K("archery", "limbs2", 1.12) * (0.4 + 0.6 * p)
end
windK = function()
	return lv(0.35, 0.75, 1)
end
marks = {}
NA = 60
ar = Builder.new():rod(0x6b6678, 0, 0, -0.72, 0, 0, -0.02, 0.0085, 6):cone(PAL.steel, 0, 0, -0.012, 0.011, 0.05, 6, math.pi / 2):cyl(0xffffff, 0, 0, -0.735, 0.013, 0.03, math.pi / 2)
for i = 0, 2 do
	local a = i / 3 * 6.283
	ar:box(0xffffff, cos(a) * 0.028, sin(a) * 0.028, -0.63, 0.05, 0.006, 0.13, 0, 0, a)
end
shafts = THREE.InstancedMesh.new(ar:build(), mat, NA)
shafts.frustumCulled = false
shafts.castShadow = false
scene:add(shafts)
pool = Js.Array.from({ length = NA }, function()
	return { on = false, fly = false }
end)
m4 = THREE.Matrix4.new()
q4 = THREE.Quaternion.new()
p4 = V3.new()
s4 = V3.new()
e4 = THREE.Euler.new(0, 0, 0, "YXZ")
nil_ = THREE.Matrix4.new():makeScale(0, 0, 0)
c4 = THREE.Color.new()
np = 1
for i = 0, NA - 1e-6 do
	shafts:setMatrixAt(i, nil_)
	shafts:setColorAt(i, c4:set(PAL.coral))
end
wing = function(dt)
	for _, a in OF(pool) do
		if T(a.fly) then
			advance(a, dt)
		end
	end
end
M.wing = wing
clear = function(keep)
	for _, a in OF(pool) do
		if a ~= keep and a.set ~= nil then
			a.fly = false
			a.on = false
			a.set = nil
		end
	end
end
M.clear = clear
hp = {}
LINE = -31
NET = -107
FY = FLOOR + 1.3
tri = Builder.new()
LANES = Js.map({ [0] = { [0] = 18, 0.2, -331.5 }, { [0] = 30, 0.4, -323 }, { [0] = 50, 0.4, -314.5 }, { [0] = 70, 0.61, -306 } }, function(_24)
	local D = _24[0]
	local r = _24[1]
	local x = _24[2]
	return { D = D, r = r, x = { [0] = x, x + 3.6 }, z = LINE - D }
end)
BUTTS = Js.flatMap(LANES, function(l)
	return Js.map(l.x, function(x)
		return { x = x, y = FY, z = l.z, r = l.r, l = l }
	end)
end)
M.LANES = LANES
M.BUTTS = BUTTS
COL = { [0] = "#fdfaf0", "#fdfaf0", "#2f2a35", "#2f2a35", "#3a9ad4", "#3a9ad4", "#e2493c", "#e2493c", "#fbd23c", "#fbd23c" }
M.targetFace = function()
	local B = Builder.new()
	for i = 0, 4 do
		B:cyl(COL[i * 2], 0, 0, i * 0.02, 1 - i * 0.2, 0.016, math.pi / 2)
	end
	return B:mesh()
end
flags = {}
do
	local x0 = -336.5
	local x1 = -297.5
	local cx = (x0 + x1) / 2
	local wd = x1 - x0
	for i = 0, 3 do
		tri:box(({ [0] = 0x5fb863, 0x53a957 })[math.fmod(i, 2)], x0 + wd * (i + 0.5) / 4, FLOOR - 0.01, (LINE + NET) / 2, wd / 4, 0.07, LINE - NET)
	end
	tri:box(PAL.white, cx, FLOOR + 0.005, LINE, wd, 0.07, 0.12):box(PAL.mustard, cx, FLOOR + 0.005, LINE + 4.6, wd, 0.07, 0.1)
	for _, b in OF(BUTTS) do
		local h = math.max(0.5, b.r + 0.1)
		tri:box(0xdcb878, b.x, b.y, b.z - 0.09, h * 2, h * 2, 0.15):box(0xc49a58, b.x, b.y, b.z - 0.175, h * 2 + 0.06, 0.1, 0.05):box(0xc49a58, b.x, b.y, b.z - 0.175, 0.1, h * 2 + 0.06, 0.05)
		for _, s in OF({ [0] = -1, 1 }) do
			tri:rod(PAL.wood, b.x + s * h * 0.8, FLOOR, b.z - 0.02, b.x + s * 0.12, b.y + h + 0.12, b.z - 0.2, 0.045)
		end
		tri:rod(PAL.wood, b.x, FLOOR, b.z - 1.1, b.x, b.y + h, b.z - 0.2, 0.045):box(PAL.wood, b.x, b.y - h - 0.04, b.z - 0.06, h * 1.9, 0.07, 0.16)
		local f = M.targetFace()
		f.position:set(b.x, b.y, b.z + 0.002)
		f.scale:setScalar(b.r)
		f.receiveShadow = true
		scene:add(f)
		local p = b.y + h + 0.12
		tri:rod(PAL.steel, b.x, p, b.z - 0.2, b.x, p + 0.62, b.z - 0.2, 0.012, 4)
		local fl = Builder.new()
			:tri({ [0] = 0, 0.25, 0 }, { [0] = 0, 0, 0 }, { [0] = 0, 0.125, 0.42 }, PAL.mustard)
			:tri({ [0] = 0, 0.25, 0 }, { [0] = 0, 0.125, 0.42 }, { [0] = 0, 0, 0 }, PAL.mustard)
			:mesh()
		fl.position:set(b.x, p + 0.36, b.z - 0.2)
		fl.castShadow = false
		scene:add(fl)
		Js.push(flags, fl)
	end
	for _, l in OF(LANES) do
		local s = sign(S(l.D) .. " m", 1.5, 0.62, "#1f4fa3", "map")
		s.position:set(l.x[0] + 1.8, FLOOR + 0.42, l.z + 0.5)
		scene:add(s)
		tri:rod(PAL.dark, l.x[0] + 1.8, FLOOR, l.z + 0.46, l.x[0] + 1.8, FLOOR + 0.4, l.z + 0.46, 0.03)
	end
	for i = 0, 8 do
		tri:rod(PAL.dark, x0 + wd * i / 8, FLOOR, NET, x0 + wd * i / 8, FLOOR + 4.6, NET, 0.06)
	end
	for _, y in OF({ [0] = 0.1, 4.55 }) do
		tri:rod(PAL.dark, x0, FLOOR + y, NET, x1, FLOOR + y, NET, 0.04)
	end
	for i = 0, 23 do
		tri:rod(0x3f8f63, x0 + wd * i / 24, FLOOR + 0.1, NET, x0 + wd * (i + 1) / 24, FLOOR + 4.55, NET, 0.016, 3)
			:rod(0x3f8f63, x0 + wd * (i + 1) / 24, FLOOR + 0.1, NET, x0 + wd * i / 24, FLOOR + 4.55, NET, 0.016, 3)
	end
	local sz = -19.5
	tri:box(PAL.pave, cx, FLOOR + 0.03, sz, 24, 0.14, 5):prism(PAL.coral, { [0] = { [0] = -3.2, 0 }, { [0] = 0, 1.1 }, { [0] = 3.2, 0 } }, 25, cx, FLOOR + 2.9, sz)
	for _, x in OF({ [0] = -11.4, 0, 11.4 }) do
		for _, z in OF({ [0] = -2.1, 2.1 }) do
			tri:rod(PAL.white, cx + x, FLOOR, sz + z, cx + x, FLOOR + 2.95, sz + z, 0.08, 8)
		end
	end
	for _, x in OF({ [0] = -6, 6 }) do
		tri:box(PAL.wood, cx + x, FLOOR + 0.46, sz + 0.6, 5, 0.09, 0.5)
		for _, e in OF({ [0] = -2, 2 }) do
			tri:box(PAL.wood, cx + x + e, FLOOR + 0.24, sz + 0.6, 0.12, 0.4, 0.44)
		end
		tri:rod(PAL.wood, cx + x - 2.4, FLOOR + 1.15, sz + 1.9, cx + x + 2.4, FLOOR + 1.15, sz + 1.9, 0.05)
		for i = 0, 4 do
			local X = cx + x - 2 + i
			local c = ({ [0] = PAL.red, PAL.blue, PAL.teal, PAL.plum, PAL.mustard })[i]
			tri:rod(c, X, FLOOR + 0.8, sz + 1.8, X, FLOOR + 1.35, sz + 1.8, 0.035)
				:rod(PAL.cream, X, FLOOR + 1.35, sz + 1.8, X, FLOOR + 1.85, sz + 1.66, 0.02)
				:rod(PAL.cream, X, FLOOR + 0.8, sz + 1.8, X, FLOOR + 0.3, sz + 1.66, 0.02)
		end
	end
	W.addBox(cx - 6, sz + 0.6, 2.5, 0.3, FLOOR - 1, FLOOR + 0.5)
	W.addBox(cx + 6, sz + 0.6, 2.5, 0.3, FLOOR - 1, FLOOR + 0.5)
	local s = sign("ARCHERY", 6, 1.2, "#1f4fa3", "map")
	s.position:set(cx, FLOOR + 3.5, sz + 3.25)
	scene:add(s)
	local s2 = s:clone()
	s2.position.z = sz - 3.25
	s2.rotation.y = math.pi
	scene:add(s2)
end
four = function(c, o)
	local L, H, r, wd, n, h, leg, sn
	do
		L = o.L
		H = o.H
		r = o.r
		wd = o.wd
		n = o.n
		h = o.h
		leg = o.leg
		sn = o.sn
	end
	local X = L * 0.8
	local q = {
		[0] = { [0] = "e", c, 0, H, L, r, wd },
		{ [0] = "e", c, L * 0.52, H + 0.02, L * 0.5, r * 1.1, wd * 1.02 },
		{ [0] = "r", c, X, H + r * 0.3, X + n[0], H + n[1], h * 0.85 },
		{ [0] = "e", c, X + n[0] + h * 0.2, H + n[1] + h * 0.2, h * 1.25, h, h * 0.85 },
		{ [0] = "r", if o.nose ~= nil then o.nose else c, X + n[0] + h * 0.6, H + n[1] + h * 0.1, X + n[0] + h * 0.6 + sn, H + n[1] - h * 0.25, h * 0.42 },
	}
	for _, u in OF({ [0] = -0.68, -0.5, 0.55, 0.74 }) do
		Js.push(q, { [0] = "r", if o.sock ~= nil then o.sock else c, L * u, H - r * 0.3, L * (u + 0.02), 0.02, leg, (if u == -0.5 or u == 0.74 then -1 else 1) * wd * 0.5 })
	end
	for _, s in OF({ [0] = -1, 1 }) do
		Js.push(q, { [0] = "c", c, X + n[0] - h * 0.1, H + n[1] + h * 1.35, h * 0.32, h * (if o.ear ~= nil then o.ear else 0.9), s * h * 0.5 })
	end
	Js.push(q, { [0] = "b", PAL.ink, X + n[0] + h * 0.75, H + n[1] + h * 0.4, 0.022, h * 0.8 })
	local _25
	do
		if o.more ~= nil then
			_25 = o.more(X + n[0], H + n[1])
		end
	end
	return Js.concat(q, if _25 ~= nil then _25 else {})
end
M.ZOO = {
	deer = {
		[0] = "White-tailed deer",
		{ [0] = 0.27, 0.98, 1 },
		four(0xb9803f, {
			L = 0.56,
			H = 1,
			r = 0.25,
			wd = 0.19,
			n = { [0] = 0.26, 0.5 },
			h = 0.12,
			leg = 0.043,
			sn = 0.17,
			nose = 0x8a5a2c,
			more = function(x, y)
				return Js.cat(
					{ [0] = { [0] = "e", 0xf6ead2, -0.57, 1.1, 0.1, 0.06, 0.05 } },
					Js.flatMap({ [0] = -1, 1 }, function(s)
						return {
							[0] = { [0] = "r", 0xe9d7b0, x, y + 0.12, x - 0.12, y + 0.42, 0.018, s * 0.1 },
							{ [0] = "r", 0xe9d7b0, x - 0.12, y + 0.42, x + 0.06, y + 0.6, 0.015, s * 0.17 },
							{ [0] = "r", 0xe9d7b0, x - 0.07, y + 0.3, x + 0.08, y + 0.4, 0.013, s * 0.13 },
						}
					end)
				)
			end,
		}),
	},
	boar = {
		[0] = "Wild boar",
		{ [0] = 0.22, 0.55, 0.95 },
		four(0x5f4c47, {
			L = 0.55,
			H = 0.56,
			r = 0.28,
			wd = 0.21,
			n = { [0] = 0.18, 0 },
			h = 0.18,
			leg = 0.058,
			sn = 0.26,
			nose = 0x8a6a62,
			ear = 0.7,
			more = function(x, y)
				return {
					[0] = { [0] = "r", 0x3a2d2c, -0.4, 0.82, 0.4, 0.87, 0.035 },
					{ [0] = "r", 0xfff6e0, x + 0.27, y - 0.06, x + 0.31, y + 0.1, 0.017, 0.08 },
					{ [0] = "r", 0xfff6e0, x + 0.27, y - 0.06, x + 0.31, y + 0.1, 0.017, -0.08 },
				}
			end,
		}),
	},
	bear = {
		[0] = "Black bear",
		{ [0] = 0.27, 0.74, 1.3 },
		four(0x3a3444, { L = 0.74, H = 0.76, r = 0.4, wd = 0.33, n = { [0] = 0.16, 0.1 }, h = 0.21, leg = 0.12, sn = 0.17, nose = 0xb58a5c, ear = 0.42 }),
	},
	fox = {
		[0] = "Red fox",
		{ [0] = 0.13, 0.43, 0.68 },
		four(0xe07a35, {
			L = 0.32,
			H = 0.43,
			r = 0.13,
			wd = 0.1,
			n = { [0] = 0.12, 0.16 },
			h = 0.085,
			leg = 0.026,
			sn = 0.13,
			nose = 0xf6ead2,
			sock = 0x3a2d2c,
			ear = 1.3,
			more = function()
				return { [0] = { [0] = "r", 0xe07a35, -0.3, 0.44, -0.62, 0.34, 0.065 }, { [0] = "e", 0xfff6e0, -0.68, 0.32, 0.09, 0.055, 0.055 } }
			end,
		}),
	},
	wolf = {
		[0] = "Grey wolf",
		{ [0] = 0.21, 0.75, 0.9 },
		four(0x8f93a5, {
			L = 0.5,
			H = 0.75,
			r = 0.2,
			wd = 0.16,
			n = { [0] = 0.24, 0.2 },
			h = 0.13,
			leg = 0.042,
			sn = 0.2,
			nose = 0xdfe2ea,
			ear = 1.1,
			more = function()
				return { [0] = { [0] = "r", 0x747889, -0.5, 0.78, -0.78, 0.5, 0.055 }, { [0] = "e", 0xdfe2ea, 0.1, 0.64, 0.36, 0.1, 0.15 } }
			end,
		}),
	},
	ram = {
		[0] = "Mountain sheep",
		{ [0] = 0.22, 0.82, 1 },
		four(0xcdb48c, {
			L = 0.54,
			H = 0.84,
			r = 0.29,
			wd = 0.22,
			n = { [0] = 0.2, 0.28 },
			h = 0.125,
			leg = 0.05,
			sn = 0.14,
			nose = 0xf6ead2,
			ear = 0.5,
			more = function(x, y)
				return Js.flatMap({ [0] = 0, 1, 2, 3, 4, 5 }, function(i)
					return Js.map({ [0] = -1, 1 }, function(s)
						local a = 2.2 + i * 0.95
						local b = a + 0.95
						local q = 0.17 - i * 0.014
						local k = 0.17 - (i + 1) * 0.014
						return { [0] = "r", 0xe2c98f, x - 0.1 + cos(a) * q, y + 0.1 + sin(a) * q, x - 0.1 + cos(b) * k, y + 0.1 + sin(b) * k, 0.042 - i * 0.005, s * 0.13 }
					end)
				end)
			end,
		}),
	},
	turkey = {
		[0] = "Wild turkey",
		{ [0] = 0.02, 0.5, 0.68 },
		{
			[0] = { [0] = "f", 0x6b4a38, -0.2, 0.66, 0.4 },
			{ [0] = "f", 0xe0b070, -0.19, 0.66, 0.33 },
			{ [0] = "f", 0x54392e, -0.18, 0.66, 0.3 },
			{ [0] = "e", 0x54392e, 0, 0.5, 0.26, 0.22, 0.18 },
			{ [0] = "e", 0x7a5540, -0.04, 0.52, 0.19, 0.13, 0.2 },
			{ [0] = "r", 0xb5563f, 0.2, 0.6, 0.28, 0.84, 0.032 },
			{ [0] = "e", 0x8fb3d9, 0.3, 0.87, 0.06, 0.05, 0.04 },
			{ [0] = "r", PAL.mustard, 0.34, 0.865, 0.41, 0.85, 0.014 },
			{ [0] = "r", PAL.red, 0.35, 0.84, 0.345, 0.74, 0.016 },
			{ [0] = "b", PAL.ink, 0.32, 0.885, 0.013, 0.04 },
			{ [0] = "r", 0xd98a4a, 0.02, 0.32, 0.04, 0.02, 0.018, 0.06 },
			{ [0] = "r", 0xd98a4a, 0.06, 0.32, 0.08, 0.02, 0.018, -0.06 },
		},
	},
	hare = {
		[0] = "Hare",
		{ [0] = 0, 0.24, 0.6 },
		{
			[0] = { [0] = "e", 0xa98660, -0.02, 0.22, 0.2, 0.17, 0.12 },
			{ [0] = "e", 0x9a7853, -0.1, 0.17, 0.14, 0.15, 0.14 },
			{ [0] = "e", 0xa98660, 0.17, 0.38, 0.095, 0.08, 0.065 },
			{ [0] = "r", 0xa98660, 0.13, 0.43, 0.05, 0.68, 0.026, 0.035 },
			{ [0] = "r", 0xa98660, 0.13, 0.43, 0.06, 0.68, 0.026, -0.035 },
			{ [0] = "e", 0xfff6e0, -0.23, 0.16, 0.055, 0.055, 0.055 },
			{ [0] = "r", 0xa98660, 0.1, 0.2, 0.14, 0.02, 0.028, 0.05 },
			{ [0] = "r", 0xa98660, 0.1, 0.2, 0.14, 0.02, 0.028, -0.05 },
			{ [0] = "b", PAL.ink, 0.2, 0.4, 0.014, 0.058 },
		},
	},
}
TRAIL = {
	[0] = { [0] = "turkey", { [0] = -300, -341 }, { [0] = -303, -357 } },
	{ [0] = "deer", { [0] = -292, -352 }, { [0] = -262, -364 } },
	{ [0] = "fox", { [0] = -270, -372 }, { [0] = -251, -384 } },
	{ [0] = "boar", { [0] = -258, -391 }, { [0] = -290, -399 } },
	{ [0] = "hare", { [0] = -296, -404 }, { [0] = -298, -418 } },
	{ [0] = "bear", { [0] = -288, -421 }, { [0] = -256, -428 } },
	{ [0] = "wolf", { [0] = -248, -424 }, { [0] = -208, -418 } },
	{ [0] = "ram", { [0] = -236, -404 }, { [0] = -206, -372 } },
}
animal = function(_26, i)
	local id = _26[0]
	local peg = _26[1]
	local at = _26[2]
	local name, vit, parts
	do
		local _27 = M.ZOO[id]
		name = _27[0]
		vit = _27[1]
		parts = _27[2]
	end
	local x, z
	do
		x = at[0]
		z = at[1]
	end
	local y = heightAt(x, z)
	local yaw = math.atan2(peg[0] - x, peg[1] - z)
	return {
		id = id,
		name = name,
		vit = vit,
		parts = parts,
		peg = peg,
		x = x,
		y = y,
		z = z,
		yaw = yaw,
		nx = sin(yaw),
		nz = cos(yaw),
		i = i,
		D = hyp(peg[0] - x, peg[1] - z),
		rise = y - heightAt(Js.unpack(peg)),
	}
end
FOAM = Js.map(TRAIL, animal)
ALL = Js.cat(FOAM, { [0] = animal({ [0] = "deer", { [0] = -196, 520 }, { [0] = -222, 527 } }, 8) })
M.FOAM = FOAM
M.ALL = ALL
do
	for _, q in OF(ALL) do
		local b = Builder.new()
		for _, p in OF(q.parts) do
			local t, c
			do
				t = p[0]
				c = p[1]
			end
			if t == "e" then
				b:ball(c, p[2], p[3], 0, p[4], p[5], p[6], 2)
			end
			if t == "r" then
				b:rod(c, p[2], p[3], if p[7] ~= nil then p[7] else 0, p[4], p[5], if p[7] ~= nil then p[7] else 0, p[6], 7)
			end
			if t == "c" then
				b:cone(c, p[2], p[3], p[6], p[4], p[5], 5)
			end
			if t == "f" then
				b:cyl(c, p[2], p[3], -0.03 + p[4] * -0.02 + (p[2] + 0.2) * 2, p[4], 0.04, math.pi / 2, 0, 0, 18)
			end
			if t == "b" then
				b:ball(c, p[2], p[3], p[5], p[4])
			end
		end
		local u, v, s
		do
			local _28 = q.vit
			u = _28[0]
			v = _28[1]
			s = _28[2]
		end
		local wide = math.max(Js.unpack(Js.map(
			Js.filter(q.parts, function(p)
				return p[0] == "e" and hyp(p[2] - u, p[3] - v) < (p[4] or NAN)
			end),
			function(p)
				return p[6]
			end
		)))
		for _, _29 in OF({ [0] = { [0] = 0.17, 0xf6ead2, 0 }, { [0] = 0.155, 0xe59a5a, 1 }, { [0] = 0.09, 0xf6ead2, 2 }, { [0] = 0.078, 0xd9573f, 3 }, { [0] = 0.045, 0xfbd23c, 4 } }) do
			local r = _29[0]
			local c = _29[1]
			local k = _29[2]
			b:cyl(c, u, v, wide + 0.004 + k * 0.003, r * s, 0.012, math.pi / 2, 0, 0, 22)
		end
		b:box(PAL.wood, 0, 0.015, 0, q.vit[2] * 0.9, 0.05, 0.3)
		local m = b:mesh()
		m.position:set(q.x, q.y, q.z)
		m.rotation.y = q.yaw
		scene:add(m)
		q.face = wide
		if (q.i or NAN) > 7 then
			continue
		end
		local px, pz
		do
			local _30 = q.peg
			px = _30[0]
			pz = _30[1]
		end
		local py = heightAt(px, pz)
		tri:rod(PAL.red, px - q.nz * 0.7, py - 0.1, pz + q.nx * 0.7, px - q.nz * 0.7, py + 0.75, pz + q.nx * 0.7, 0.045):ball(PAL.white, px - q.nz * 0.7, py + 0.8, pz + q.nx * 0.7, 0.07)
		local g = sign(S(q.i + 1), 0.5, 0.5, "#d95f45", "map")
		g.position:set(px - q.nz * 0.7, py + 1.12, pz + q.nx * 0.7)
		g.rotation.y = q.yaw
		scene:add(g)
		for i = 0, 2 do
			local side = (if math.fmod(i, 2) ~= 0 then 1 else -1) * (1.3 + math.fmod(q.i * 3 + i * 5, 7) * 0.22)
			local back = 1.5 + i * 0.7
			local bx = q.x - q.nx * back + q.nz * side
			local bz = q.z - q.nz * back - q.nx * side
			local k = 0.4 + math.fmod(i * 7 + q.i * 3, 5) * 0.08
			tri:ball(({ [0] = PAL.leaf2, 0x3f8f4f, 0x57a357 })[i], bx, heightAt(bx, bz) + k * 0.5, bz, k, k * 0.8, k, 1)
		end
	end
end
do
	local x, z
	do
		local _31 = TRAIL[0][1]
		x = _31[0]
		z = _31[1]
	end
	local s = sign("TARGET TRAIL", 3.4, 0.9, "#36a398", "#fff", "Eight foam animals", "map")
	local sx = x + 4
	local sz = z + 2
	local y = heightAt(sx, sz)
	s.position:set(sx, y + 1.7, sz)
	scene:add(s)
	for _, d in OF({ [0] = -1.4, 1.4 }) do
		tri:rod(PAL.wood, sx + d, y - 0.1, sz - 0.06, sx + d, y + 2.1, sz - 0.06, 0.05)
	end
end
scene:add(tri:mesh(matS, "map"))
mine = makeBow(PAL.red)
theirs = makeBow(PAL.blue)
tip = V3.new()
M.nocked = { [0] = m4:clone(), m4:clone() }
M.tremble = function()
	return 0.00125 * lv(0.5, 1, 1.35) * K("archery", "steady", 0.7) * (if G.mode == "hunt" then K("hunt", "calm", 0.75) else 1)
end
stay = function()
	return 3 * K("archery", "breath", 2)
end
M.zoomK = function()
	return K("archery", "scope", 0.7)
end
eyeV = V3.new()
fr = V3.new()
look = V3.new()
dirOf = function(yaw, el, out)
	return out:set(sin(yaw) * cos(el), sin(el), cos(yaw) * cos(el))
end
wn = 0
wd = 0
SIGHT = Js.ordered({ on = false, pins = {} }, "on pins")
M.SIGHT = SIGHT
rn = 0
BAG.archery = {
	name = "Bow and arrows",
	verb = "Carry",
	tip = "Hold Draw to pull the string, aim, then let go. The range is at the sports park.",
	start = function()
		rest()
		B.view = nil
		B.shot = nil
		B.a.act = ""
	end,
}
for _, m in OF({ [0] = "archery", "hunt" }) do
	LIGHT:add(m)
end
carrying = function()
	return G.mode == "archery" or G.mode == "hunt"
end
M.carrying = carrying
FREE = { D0 = 35, pins = { [0] = 20, 35, 50 }, fov = 15 }
MODES.archery = function(dt)
	return M.carry(dt, FREE)
end
M.PINS = FREE
TURN = 0.95
score = function(s, D, x, k)
	if k == nil then
		k = 1
	end
	local n = (if (s or NAN) >= 10 then if T(x) then 4.2 else 3.4 else if s == 9 then 2.4 else s * 0.2) * lerp(0.7, 1.25, clamp((D - 18) / 52)) * k
	if n > 0 then
		gain("archery", n, { [0] = if T(x) then "Dead centre" else if s == 10 then "Ten" else S(s) .. " " .. (if s == 1 then "point" else "points") })
	end
end
S_ = Js.ordered(
	{ kind = "", st = "", lane = 0, ["end"] = {}, card = {}, tot = 0, t = 0, foe = ath({ id = 2, shirt = 0x2f6fc4, short = 0x2a3a5c, trim = 0xffffff, cap = 0x2f6fc4, hat = 1 }) },
	"kind st lane end card tot t foe"
)
M.HOME = { [0] = -317, -26, math.pi }
start = function(kind, back)
	if back == nil then
		back = M.HOME
	end
	begin("archery", kind, { [0] = 0, 0 }, back)
	rest()
	B.view = nil
	B.kick = 0
	Js.Object.assign(S_, { kind = kind, st = "aim", ["end"] = {}, card = {}, tot = 0, t = 0, a = nil, i = 0, n = 0, best = 0, clock = 0 })
	B.a.act = ""
	clear()
end
M.near = function(D, r, yaw, el)
	local a = R() * 6.283
	local k = r / D * (1.2 + R() * 0.7)
	face(yaw + cos(a) * k, el + sin(a) * k)
end
line = function()
	return if S_.kind == "balloons" then face(math.pi, 0.06) else M.near(LANES[S_.lane].D, LANES[S_.lane].r, math.pi, math.atan2(FY - FLOOR - EYE, LANES[S_.lane].D))
end
to = function(i)
	S_.lane = i
	S_.x = LANES[i].x[0]
	S_.z = LINE
	line()
	if T(B.view) then
		B.view.fresh = true
	end
end
Js.on[M.practice].kind = "practice"
Js.on[M.round].kind = "round"
Js.on[M.match].kind = "match"
Js.on[M.balloons].kind = "balloons"
Js.on[M.trail].kind = "trail"
clockOn = function()
	S_.clock = lv(0, 20, 20)
end
bal = (function()
	local m = THREE.InstancedMesh.new(Builder.new():ball(0xffffff, 0, 0, 0, 0.24, 0.29, 0.24, 2):cone(0xffffff, 0, -0.31, 0, 0.05, 0.07, 6):build(), mat, 9)
	m.frustumCulled = false
	m.castShadow = true
	m.visible = false
	for i = 0, 8 do
		m:setColorAt(i, c4:set(PAL.coral))
	end
	scene:add(m)
	return m
end)()
opt = function()
	local _37
	if S_.kind == "trail" then
		local _33 = 35
		local _34 = { [0] = 20, 35, 50 }
		local _35 = clamp(330 / S_.q.D * S_.q.vit[2] ^ 0.6, 8, 22)
		local _36 = { [0] = S_.q.yaw + math.pi, 0.5 }
		local _32 = lv(true, false, false)
		_37 = { D0 = _33, pins = _34, fov = _35, side = _36, range = if T(_32) then _32 else has("archery", "range"), set = 1 }
	else
		_37 = if S_.kind == "balloons"
			then { D0 = 25, fov = 27, side = { [0] = math.pi, 0.7 }, fast = true, pop = M.popper, set = 1 }
			else { D0 = LANES[S_.lane].D, fov = LANES[S_.lane].r * 2 / LANES[S_.lane].D / HALF / 0.36, side = { [0] = math.pi, 0.3 }, set = 1 }
	end
	return _37
end
target = function()
	return if S_.kind == "trail" then S_.q else BUTTS[S_.lane * 2 + (if T(S_.turn) then 1 else 0)]
end
M.last3 = function()
	return LEN(S_["end"]) >= 3
end
sum = function(L)
	return Js.reduce(L, function(a, q)
		return a + q.s
	end, 0)
end
GAMES.archery = {
	S = S_,
	bye = function()
		return if S_.kind == "practice" then "Good shooting." else nil
	end,
	step = function(dt)
		wing(dt)
		local y = B.a
		local o = opt()
		SP.meter = nil
		SP.tags = {}
		P.y = if S_.kind == "trail" then groundAt(S_.x, S_.z) else FLOOR
		P.x = S_.x
		P.z = S_.z
		local clk = ""
		if S_.kind == "balloons" then
			S_.t -= dt
			for i = 0, 8 do
				local b = S_.B[i]
				b.y += b.vy * dt
				b.x += sin(G.t * 0.9 + b.p) * 0.25 * dt
				if b.y > FLOOR + 8.5 then
					S_.B[i] = fresh(i)
				end
			end
			if (S_.t or NAN) <= 0 then
				return over()
			end
		end
		if S_.st == "aim" then
			if (S_.clock or NAN) > 0 then
				S_.clock -= dt
				clk = math.ceil(S_.clock)
				if (S_.clock or NAN) <= 0 then
					G.say("Out of time. That arrow counts as a miss.")
					rest()
					S_.a = Js.ordered({ hit = { t = "late", s = 0 }, dx = 0, dz = 1, x = 0, y = -50, z = 0 }, "hit dx dz x y z")
					return scored()
				end
			end
			if S_.kind == "practice" and (T(I.hit.less) or T(I.hit.more)) then
				local n = clamp(S_.lane + (if T(I.hit.more) then 1 else -1), 0, 3)
				if n ~= S_.lane and B.st == "ready" then
					S_["end"] = {}
					clear()
					S_.last = n
					to(n)
					G.say(S(LANES[n].D) .. " m, with " .. (if n == 0 then "a 40" else if n == 3 then "a 122" else "an 80") .. " cm face.")
				end
			end
			if T(aim(dt, o)) then
				S_.a = shoot(o)
				if S_.kind ~= "balloons" then
					S_.st = "fly"
					S_.t = 0
				end
			end
			if S_.kind == "trail" then
				ranger(dt)
			end
			if T(SP.on) then
				lens(dt, o)
			end
			if B.st == "draw" and (B.draw or NAN) < 1 then
				SP.meter = { v = B.draw, zone = { [0] = 1, 1.2 } }
			end
		elseif S_.st == "fly" then
			S_.t += dt
			B.kick = 1
			B.draw = 0
			if T(S_.a.fly) then
				if (S_.t or NAN) > 0.08 then
					follow(S_.a, dt)
				end
			else
				scored()
			end
		elseif S_.st == "hit" then
			S_.t -= dt
			if S_.a.hit.t ~= "late" then
				shutter(S_.a, dt)
			end
			if (S_.t or NAN) <= 0 or T(I.hit.draw) and (S_.t or NAN) < S_.hold - 0.35 then
				SP.tags = {}
				B.used = true
				M.next_()
				if not T(SP.on) then
					return
				end
			end
		elseif S_.st == "foe" then
			S_.t += dt
			local u = clamp(S_.t / 1.3)
			local b = target()
			S_.fd = if T(S_.a) then 0 else u
			local V
			do
				if B.view == nil then
					B.view = { eye = V3.new(), look = V3.new() }
				end
				V = B.view
			end
			if not T(S_.a) then
				eyeV:set(S_.fx + 1.5, FLOOR + 1.75, LINE + 2.4)
				if V.eye:distanceTo(eyeV) > 9 then
					V.eye:copy(eyeV)
				else
					V.eye:lerp(eyeV, 1 - math.exp(-7 * dt))
				end
				V.yaw = math.pi + 0.42
				V.el = -0.05
				B.fov = 46
				V.fov = 46
				V.hide = false
				V.look:copy(P)
				if (S_.t or NAN) > (S_.wait or NAN) then
					M.foeShoots()
				end
			elseif T(S_.a.fly) then
				if hyp(S_.a.x - S_.fx, S_.a.z - LINE) > 14 then
					shutter(S_.a, dt)
				end
			else
				scored()
			end
		elseif S_.st == "set" then
			S_.t -= dt
			local b = BUTTS[6]
			close(b.x + 1.8, b.y, b.z, math.pi, 4.6, dt)
			if (S_.t or NAN) <= 0 or T(I.hit.draw) and (S_.t or NAN) < 1.6 then
				B.used = true
				M.nextSet()
				if not T(SP.on) then
					return
				end
			end
		end
		if not T(SP.on) then
			return
		end
		y.x = S_.x
		y.z = S_.z
		y.y = P.y - FLOOR
		y.vy = 0
		y.vz = 0
		y.vx = y.vz
		y.yaw = B.yaw - TURN
		y.look = y.yaw
		stance(y, B.draw, if S_.st == "fly" then 1 else 0)
		local keep = y.y
		y.y = 0
		live(y, dt)
		y.y = keep
		drawYou(y)
		G.yaw = B.yaw
		hold(mine, y.hand, B.yaw, B.el, math.max(B.draw, if S_.st == "fly" and (S_.t or NAN) < 0.5 then 0.02 else 0), S_.st == "aim")
		mine.g.visible = not T(B.view and B.view.hide)
		if S_.kind == "match" then
			local f = S_.foe
			S_.fx = LANES[3].x[1]
			f.x = S_.fx
			f.z = LINE
			f.y = 0
			f.vz = 0
			f.vx = 0
			f.yaw = math.pi - TURN
			f.look = f.yaw
			stance(f, if S_.st == "foe" and not T(S_.a) then clamp(((if S_.fd ~= nil then S_.fd else 0) - 0.1) * 1.3) else 0, if S_.st == "foe" and T(S_.a and S_.a.fly) then 1 else 0)
			live(f, dt)
			drawCrew({ [0] = f })
			hold(theirs, f.hand, math.pi, 0, if S_.st == "foe" and not T(S_.a) then clamp(((if S_.fd ~= nil then S_.fd else 0) - 0.1) * 1.3) else 0, not (S_.st == "foe" and T(S_.a)))
		else
			drawCrew({})
		end
		bal.visible = S_.kind == "balloons"
		if T(bal.visible) then
			Js.forEach(S_.B, function(b, i)
				return bal:setMatrixAt(i, m4:makeTranslation(b.x, b.y, b.z))
			end)
			bal.instanceMatrix.needsUpdate = true
		end
		M.hudOf(clk)
	end,
	pads = function(add)
		if S_.st == "aim" then
			add("draw", if B.st == "draw" then "Let go" else "Draw", "Space", "main big")
			if B.st == "draw" then
				add("letdown", "Let down", "KeyQ")
			elseif S_.kind == "practice" then
				if T(S_.lane) then
					add("less", "Closer", "KeyQ")
				end
				if (S_.lane or NAN) < 3 then
					add("more", "Further", "KeyE")
				end
			end
		elseif S_.st == "hit" or S_.st == "set" then
			add("draw", "Next", "Space", "main")
		end
	end,
	stop = function()
		B.view = nil
		rest()
		bal.visible = false
		theirs.on = false
		mine.on = false
		theirs.g.visible = mine.on
		mine.g.visible = theirs.g.visible
		clear()
	end,
}
dots = function(L, r)
	return '<svg class="face" viewBox="-34 -34 68 68">'
		.. Js.join(
			Js.map(COL, function(c, i)
				return if math.fmod(i, 2) ~= 0 then "" else '<circle r="' .. S((10 - i) * 3) .. '" fill="' .. S(c) .. '" stroke="#2a1e3d" stroke-width="' .. S(if T(i) then 0.6 else 2) .. '"/>'
			end),
			""
		)
		.. Js.join(
			Js.map(
				Js.filter(L, function(q)
					return q.u ~= nil
				end),
				function(q, i, A)
					return '<circle cx="'
						.. Js.toFixed(clamp(q.u / r, -1.1, 1.1) * 30, 1)
						.. '" cy="'
						.. Js.toFixed(clamp(-q.v / r, -1.1, 1.1) * 30, 1)
						.. '" r="'
						.. S(if i == LEN(A) - 1 then 3.6 else 2.8)
						.. '" fill="'
						.. (if i == LEN(A) - 1 then "#7fe08a" else "#fff")
						.. '" stroke="#2a1e3d" stroke-width="1.500"/>'
				end
			),
			""
		)
		.. "</svg>"
end
tell = function(L)
	return Js.join(
		Js.map(L, function(q)
			return if T(q.x) then "X" else if T(q.s) then q.s else "M"
		end),
		"  "
	)
end
bagHands = { [0] = V3.new(), V3.new() }
Js.push(extra, function(dt, eye)
	local bag = carrying()
	local game_ = G.mode == "sport" and SP.skill == "archery"
	if not T(bag) and not game_ then
		if T(B.view) then
			B.view = nil
		end
		if T(mine.g.visible) then
			mine.g.visible = false
		end
		mine.on = false
	end
	if not T(bag) and not game_ then
		for _, a in OF(pool) do
			if T(a.fly) then
				a.fly = false
				a.on = false
			end
		end
	end
	if T(bag) then
		rider:updateMatrixWorld(true)
		for _, i in OF({ [0] = 0, 1 }) do
			bagHands[i]:set(0, -0.3, 0.03):applyMatrix4(fig.arm[i].e.matrixWorld)
		end
		hold(mine, bagHands, G.yaw, B.el, B.draw, B.st == "draw" or (B.draw or NAN) > 0)
		mine.g.visible = not T(B.view and B.view.hide)
	end
	M.sight(if T(bag) then Js.Object.assign({}, FREE, { range = has("archery", "range") or G.mode == "hunt" and has("hunt", "range") }) else if game_ then opt() else FREE)
	local zoomed = if T(B.view) then (B.fov or NAN) < 30 else B.view
	shafts:setMatrixAt(0, nil_)
	shafts:setMatrixAt(NA - 1, nil_)
	Js.forEach({ [0] = mine, theirs }, function(b, i)
		if not T(b.on) or not T(b.g.visible) then
			return
		end
		local u, l
		do
			local _38 = b.limb
			u = _38[0]
			l = _38[1]
		end
		local A = tip:set(0, 0.55, -0.1):applyMatrix4(u.matrixWorld):toArray()
		local C = tip:set(0, -0.55, -0.1):applyMatrix4(l.matrixWorld):toArray()
		local n = b.nock
		strand(function(t, o)
			return if (t or NAN) < 0.5
				then o:set(lerp(A[0], n.x, t * 2), lerp(A[1], n.y, t * 2), lerp(A[2], n.z, t * 2))
				else o:set(lerp(n.x, C[0], t * 2 - 1), lerp(n.y, C[1], t * 2 - 1), lerp(n.z, C[2], t * 2 - 1))
		end, 0xfff6e0, 0.8, eye)
		if T(b.arrow) then
			tip:set(0.02, 0.03, 0.1):applyMatrix4(b.g.matrixWorld):sub(n)
			local D = math.max(0.74, tip:length())
			tip:normalize()
			q4:setFromUnitVectors(p4:set(0, 0, 1), tip)
			shafts:setMatrixAt(if T(i) then NA - 1 else 0, m4:compose(p4:copy(n):addScaledVector(tip, D), q4, s4:set(1, 1, D / 0.74)))
		end
	end)
	for i = 1, NA - 1 - 1e-6 do
		local a = pool[i]
		if not T(a.on) then
			shafts:setMatrixAt(i, nil_)
			continue
		end
		local yaw = a.sy
		local pit = a.sp
		local k = 1
		if T(a.fly) then
			yaw = math.atan2(a.vx, a.vz)
			pit = math.atan2(a.vy, hyp(a.vx, a.vz))
			local d = eye:distanceTo(p4:set(a.x, a.y, a.z))
			k = if T(zoomed) then 1 else clamp(d * 0.1, 1, 4)
			local L = math.min(5, hyp(a.x - a.x0, a.y - a.y0, a.z - a.z0))
			local v = hyp(a.vx, a.vy, a.vz)
			if d > 7 and L > 0.5 then
				strand(function(t, o)
					return o:set(a.x - a.vx / v * L * t, a.y - a.vy / v * L * t, a.z - a.vz / v * L * t)
				end, 0xffffff, 0.9, eye)
			end
		elseif (a.wob or NAN) > 0 then
			a.wob -= dt * 2.2
			pit += sin(a.wob * 40) * 0.03 * math.max(0, a.wob)
		end
		shafts:setMatrixAt(i, m4:compose(p4:set(a.x, a.y, a.z), q4:setFromEuler(e4:set(-pit, yaw, 0)), s4:set(k, k, k)))
		if a.col ~= a.who then
			a.col = a.who
			shafts:setColorAt(i, c4:set(if T(a.who) then 0x3f7fd0 else PAL.coral))
			shafts.instanceColor.needsUpdate = true
		end
	end
	shafts.instanceMatrix.needsUpdate = true
	if abs(P.x + 317) < 260 and abs(P.z + 60) < 260 then
		Js.forEach(flags, function(f, i)
			local b = BUTTS[i]
			windAt(b.x, FLOOR + 3, b.z, w)
			f.rotation:set(clamp(0.9 - w.s * 0.22, 0, 0.9), w.a + sin(G.t * 5 + i) * 0.12, 0, "YXZ")
		end)
	end
end)
G.onTeleport = (function(was)
	return function()
		was()
		if T(carrying()) then
			rest()
			B.view = nil
			B.wait = 0
			B.shot = nil
		end
	end
end)(G.onTeleport)
return M
