--!nocheck
-- The sports park
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local NAN, T, LEN, OF, S = Js.NAN, Js.T, Js.LEN, Js.OF, Js.S
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_skills = require(Web.Skills)
local W_wind = require(Web.Wind)
local W_play = require(Web.Player)
local G, PAL, damp, THREE, clamp, rider, fig, scene = W_play.G, W_core.PAL, W_core.damp, W_core.THREE, W_core.clamp, W_play.rider, W_play.fig, W_play.scene
local wear, Builder, mat, lerp, dampAngle, gain, level, windAt = W_play.wear, W_core.Builder, W_core.mat, W_core.lerp, W_core.dampAngle, W_skills.gain, W_skills.mode, W_wind.windAt
local MODES, LIGHT, teleport, matS, sign, sstep, wrap, has = W_play.MODES, W_play.LIGHT, W_play.teleport, W_core.matS, W_core.sign, W_core.sstep, W_core.wrap, W_skills.has
local K, puff, spots, save = W_skills.k, W_play.puff, W_play.spots, W_play.save
local M = {}
local J, SP, bl, wh, O, part, M3, keys, T4, hyp, mt, M5
local N, M4, M2, sin, V3, FLOOR, finish, abs, I, pp, balls, cos
local POSE, M0, M1, qq, nil_, BM, air, bench, P, run, BAT, QB
local NMAX, people, drawCrew, R, BASE, mix, READY, WIDE, UP, SQUAT, PT, eu
local one, cc, SKIN, HAIR, showBall, eye, GAMES, PARK, addBox, heightAt, lv, ath
local act, go, drive, apart, live, crowd, drawYou, fly, lob, spin, inField, begin
local result, watch, stamina, SOC, FB, HP, BB
function go(a, tx, tz, sp, dt, acc, near)
	if acc == nil then
		acc = 7
	end
	if near == nil then
		near = 0.12
	end
	local dx, dz, d, v
	dx = tx - a.x
	dz = tz - a.z
	d = hyp(dx, dz)
	v = if d < (near or NAN) then 0 else math.min(sp, d * 4.5)
	a.vx = damp(a.vx, if T(d) then dx / d * v else 0, acc, dt)
	a.vz = damp(a.vz, if T(d) then dz / d * v else 0, acc, dt)
	return d
end
M.go = go
function drive(a, wx, wz, sp, dt, acc)
	if acc == nil then
		acc = 9
	end
	a.vx = damp(a.vx, wx * sp, acc, dt)
	a.vz = damp(a.vz, wz * sp, acc, dt)
end
M.drive = drive
function apart(A, r, hard)
	if r == nil then
		r = 0.8
	end
	if hard == nil then
		hard = 0.5
	end
	for i = 0, LEN(A) - 1 do
		for k = i + 1, LEN(A) - 1e-6 do
			local a = A[i]
			local b = A[k]
			local dx = b.x - a.x
			local dz = b.z - a.z
			local d = hyp(dx, dz)
			if d < (r or NAN) and d > 0.001 and abs(a.y - b.y) < 1.2 then
				local q = (r - d) * hard / d
				a.x -= dx * q
				a.z -= dz * q
				b.x += dx * q
				b.z += dz * q
			end
		end
	end
end
M.apart = apart
function live(a, dt)
	local v, am, yaw, T_, k
	a.x += a.vx * dt
	a.z += a.vz * dt
	if a.y > 0 or (a.vy or NAN) > 0 then
		a.y += a.vy * dt
		a.vy -= 13 * dt
		if a.y <= 0 then
			a.y = 0
			a.vy = 0
		end
	end
	v = hyp(a.vx, a.vz)
	am = clamp(v / 6.5)
	a.ph += (2.6 + v * 1.42) * dt
	do
		local _1 = T(a.act)
		if _1 then
			a.u += dt / a.dur
			_1 = a.u >= 1
		end
		if _1 then
			if T(a.stay) then
				a.u = 1
			else
				a.act = ""
			end
		end
	end
	yaw = if a.look ~= nil then a.look else if v > 0.5 then math.atan2(a.vx, a.vz) else a.yaw
	a.yaw = dampAngle(a.yaw, yaw, if a.turn ~= nil then a.turn else 10, dt)
	T_ = if v > 0.4 or not T(a.st) then run(am, a.ph) else POSE[a.st](0)
	if T(a.st) and v > 0.4 and a.st ~= "ready" then
		local S_ = POSE[a.st](0)
		for i = 8, 13 do
			T_[i] = S_[i]
		end
		T_[2] = S_[2]
	end
	if T(a.dribble) then
		local s = sin(a.ph * 1.3)
		T_[11] = -0.75 - s * 0.25
		T_[12] = -0.25
		T_[13] = -0.75 + s * 0.35
		T_[2] += 0.15
	end
	if T(a.act) then
		local S_ = POSE[a.act](a.u)
		T_ = if v > 2
				and not Js.includes({ [0] = "slide", "dive", "down", "sideL", "sideR", "layup" }, a.act)
				and not T(a.stay)
			then Js.map(S_, function(q, i)
				return if (i or NAN) > 13 and not Js.includes({ [0] = "kick" }, a.act) then T_[i] else q
			end)
			else S_
	end
	k = 1 - math.exp(-(if T(a.act) then 22 else 13) * dt)
	for i = 0, 21 do
		a.j[i] += (T_[i] - a.j[i]) * k
	end
end
M.live = live
function drawCrew(A, S_, max)
	if S_ == nil then
		S_ = PT
	end
	if max == nil then
		max = NMAX
	end
	local n
	n = 0
	for _, a in OF(A) do
		if T(a.hide) or n >= (max or NAN) then
			continue
		end
		local j = a.j
		local put = function(m, i, M_, c)
			m:setMatrixAt(i, M_)
			m:setColorAt(i, cc:set(c))
		end
		local sk = SKIN[math.fmod(if a.id ~= nil then a.id else n, 5)]
		local hr = HAIR[math.fmod((if a.id ~= nil then a.id else n) * 3, 5)]
		local g = j[6]
		local lay = abs(j[7])
		T4(M0, O.x + a.x, FLOOR + a.y + (if lay > 0.3 then 0.15 else 0), O.z + a.z, g, a.yaw, j[7])
		if T(a.mat) then
			M0:copy(a.mat)
		end
		M1:multiplyMatrices(M0, T4(M5, 0, j[0], j[1]))
		M2:multiplyMatrices(M1, T4(M5, 0, 0, 0, j[2], j[3]))
		put(S_.torso, n, M2, a.shirt)
		put(S_.hips, n, M2, a.short)
		put(S_.badge, n, M2, if a.trim ~= nil then a.trim else PAL.white)
		M3:multiplyMatrices(M2, T4(M5, 0, 0.62, 0, j[4], j[5]))
		put(S_.head, n, M3, sk)
		put(S_.hair, n, if a.hat == 2 then nil_ else M3, hr)
		put(S_.hat, n, if a.hat == 1 then M3 else nil_, if a.cap ~= nil then a.cap else a.shirt)
		put(S_.dome, n, if a.hat == 2 then M3 else nil_, if a.cap ~= nil then a.cap else a.shirt)
		for _, i in OF({ [0] = 0, 1 }) do
			local s = if T(i) then -1 else 1
			local q = 8 + i * 3
			local l = 14 + i * 4
			M3:multiplyMatrices(M2, T4(M5, 0.26 * s, 0.5, 0, j[q], 0, j[q + 1]))
			put(S_.arm, n * 2 + i, M3, a.shirt)
			M4:multiplyMatrices(M3, T4(M5, 0, -0.27, 0, j[q + 2]))
			put(S_.fore, n * 2 + i, M4, sk)
			a.hand[i]:set(0, -0.3, 0.03):applyMatrix4(M4)
			if T(i) then
				if a.hm == nil then
					a.hm = mt()
				end
				a.hm:copy(M4)
			end
			M3:multiplyMatrices(M1, T4(M5, 0.1 * s, -0.02, 0, j[l], 0, j[l + 1]))
			put(S_.thigh, n * 2 + i, M3, a.short)
			M4:multiplyMatrices(M3, T4(M5, 0, -0.42, 0, j[l + 2]))
			put(S_.shin, n * 2 + i, M4, if a.sock ~= nil then a.sock else sk)
			if T(a.feet) then
				a.feet[i]:multiplyMatrices(M4, T4(M5, 0, -0.42, 0, j[l + 3]))
			end
		end
		n += 1
	end
	for _, k in OF(Js.Object.keys(S_)) do
		local m = S_[k]
		m.count = if Js.includes({ [0] = "arm", "fore", "thigh", "shin" }, k) then n * 2 else n
		m.instanceMatrix.needsUpdate = true
		if T(m.instanceColor) then
			m.instanceColor.needsUpdate = true
		end
	end
end
M.drawCrew = drawCrew
function drawYou(a)
	P:set(O.x + a.x, FLOOR + a.y, O.z + a.z)
	G.yaw = a.yaw
	rider.position:copy(P)
	if abs(a.j[7]) > 0.3 then
		rider.position.y += 0.15
	end
	rider.rotation:set(0, a.yaw, 0)
	fig.raw(a.j)
	rider:updateMatrixWorld(true)
	for _, i in OF({ [0] = 0, 1 }) do
		a.hand[i]:set(0, -0.3, 0.03):applyMatrix4(fig.arm[i].e.matrixWorld)
	end
end
M.drawYou = drawYou
function showBall(k, x, y, z, grow)
	if grow == nil then
		grow = 0.0052
	end
	local m, d
	for _, n in OF(Js.Object.keys(balls)) do
		balls[n].visible = n == k
	end
	if not T(k) then
		return nil
	end
	m = balls[k]
	d = eye:distanceTo(pp:set(x, y, z))
	m.position:set(x, y, z)
	m.scale:setScalar(math.max(m.r, d * grow))
	return m
end
M.showBall = showBall
function fly(b, dt, _2)
	if _2 == nil then
		_2 = {}
	end
	local r = _2.r
	if r == nil then
		r = 0.11
	end
	local e = _2.e
	if e == nil then
		e = 0.6
	end
	local mu = _2.mu
	if mu == nil then
		mu = 2.2
	end
	local drag = _2.drag
	if drag == nil then
		drag = 0.012
	end
	local wind = _2.wind
	if wind == nil then
		wind = 1
	end
	local grip = _2.grip
	if grip == nil then
		grip = 0.82
	end
	do
		if b.y > r + 0.01 or (b.vy or NAN) > 0.3 then
			windAt(O.x + b.x, FLOOR + b.y, O.z + b.z, air)
			local wx = b.vx - air.x * wind
			local wz = b.vz - air.z * wind
			local v = hyp(wx, b.vy, wz)
			b.vx -= wx * v * drag * dt
			b.vy -= (9.8 + b.vy * v * drag) * dt
			b.vz -= wz * v * drag * dt
			do
				if T(b.sx) then
					local q = b.sx * dt
					local h
					do
						local _3 = hyp(b.vx, b.vz)
						h = if T(_3) then _3 else 1
					end
					b.vx += -b.vz / h * q
					b.vz += b.vx / h * q
					b.sx *= 1 - 0.35 * dt
				end
			end
		end
	end
	b.x += b.vx * dt
	b.y += b.vy * dt
	b.z += b.vz * dt
	if b.y <= (r or NAN) then
		b.y = r
		if (b.vy or NAN) < -0.9 then
			b.hit = -b.vy
			b.vy *= -e
			b.vx *= grip
			b.vz *= grip
			b.sx = 0
			b.n = (if b.n ~= nil then b.n else 0) + 1
		else
			b.vy = 0
		end
		if b.vy == 0 then
			local v = hyp(b.vx, b.vz)
			local f = mu * dt
			if v <= f then
				b.vz = 0
				b.vx = 0
			else
				b.vx -= b.vx / v * f
				b.vz -= b.vz / v * f
			end
		end
	end
end
M.fly = fly
function lob(b, tx, ty, tz, T_)
	b.vx = (tx - b.x) / T_
	b.vz = (tz - b.z) / T_
	b.vy = (ty - b.y + 4.9 * T_ * T_) / T_
	b.sx = 0
	b.n = 0
	return b
end
M.lob = lob
function begin(id, kind, field, back)
	if G.mode == "sport" then
		finish()
	end
	wear(nil)
	Js.Object.assign(SP, { on = true, skill = id, kind = kind, cur = GAMES[id], rows = {}, meter = nil, tags = {}, view = nil, cam = nil, sta = 100, num = "", unit = "", sub = "" })
	bench = back
	O.x = field[0]
	O.z = field[1]
	G.mode = "sport"
	G.ground = true
	G.cam.free = 0
	G.cam.pitch = 0.2
	G.target = nil
	fig.helmet.visible = false
	I.hit = {}
end
M.begin = begin
function finish(jump)
	if jump == nil then
		jump = true
	end
	if not T(SP.on) then
		return
	end
	SP.on = false
	do
		if SP.cur ~= nil then
			if SP.cur.stop ~= nil then
				SP.cur.stop()
			end
		end
	end
	SP.cam = nil
	SP.view = nil
	SP.wind = nil
	SP.meter = nil
	SP.tags = {}
	showBall(nil)
	drawCrew({})
	rider.rotation:set(0, 0, 0)
	fig.g.rotation.z = 0
	fig.helmet.visible = false
	wear(nil)
	if T(jump) and T(bench) then
		teleport(Js.unpack(bench))
	end
end
M.finish = finish
function result(title, text, _4)
	if _4 == nil then
		_4 = {}
	end
	local money = _4.money
	if money == nil then
		money = 0
	end
	local xp = _4.xp
	if xp == nil then
		xp = 0
	end
	local win = _4.win
	if win == nil then
		win = true
	end
	local again = _4.again
	if again == nil then
		again = nil
	end
	local id, kind
	if T(money) then
		G.pay(money)
	end
	if T(xp) then
		gain(SP.skill, xp)
	end
	G.dirty = true
	G.sfx(if T(win) then "win" else "chime")
	id = SP.skill
	kind = SP.kind
	finish()
	do
		if G.onResult ~= nil then
			G.onResult({ id = id, kind = kind, title = title, text = S(text) .. (if T(money) then " You win $" .. S(money) .. "." else "") })
		end
	end
end
M.result = result
function stamina(dt, use, k)
	if k == nil then
		k = 1
	end
	SP.sta = clamp(SP.sta + (if T(use) then -13 * k else 8) * dt, 0, 100)
	if (SP.sta or NAN) <= 0 then
		SP.puffed = true
	end
	if (SP.sta or NAN) > 25 then
		SP.puffed = false
	end
	local _5 = if T(use) then not T(SP.puffed) else use
	return if T(_5) then (SP.sta or NAN) > 0 else _5
end
M.stamina = stamina
sin = Js.Math.sin
cos = Js.Math.cos
abs = Js.Math.abs
hyp = Js.Math.hypot
R = Js.Math.random
V3 = THREE.Vector3
P = G.p
I = G.inp
do
	PARK = W_world.PARK
	BASE = W_world.BASE
	addBox = W_world.addBox
	heightAt = W_world.heightAt
end
FLOOR = BASE
M.sin = sin
M.cos = cos
M.abs = abs
M.hyp = hyp
M.R = R
M.V3 = V3
M.P = P
M.I = I
M.PARK = PARK
M.BASE = BASE
M.addBox = addBox
M.heightAt = heightAt
M.FLOOR = FLOOR
lv = function(e, n, h)
	local _6 = ({ Easy = e, Hard = h })[level()]
	return if _6 ~= nil then _6 else n
end
M.lv = lv
run = function(a, ph)
	local s = sin(ph)
	local c = cos(ph)
	return {
		[0] = 0.92 - abs(s) * a * 0.06,
		0,
		0.06 + a * 0.2,
		s * a * 0.12,
		-a * 0.12,
		0,
		0,
		0,
		s * a * 0.95,
		0.12,
		-0.3 - a * 1.05,
		-s * a * 0.95,
		-0.12,
		-0.3 - a * 1.05,
		-s * a * 1.05,
		0.02,
		0.12 + math.max(0, c) * a * 1.7,
		a * 0.15,
		s * a * 1.05,
		-0.02,
		0.12 + math.max(0, -c) * a * 1.7,
		a * 0.15,
	}
end
mix = function(A, B, k)
	return Js.map(A, function(v, i)
		return lerp(v, B[i], k)
	end)
end
keys = function(u, ...)
	local f = Js.pack(...)
	for i = 0, LEN(f) - 1 - 1 do
		if (u or NAN) <= (f[i + 1][0] or NAN) then
			local k = clamp((u - f[i][0]) / (f[i + 1][0] - f[i][0]))
			return mix(f[i][1], f[i + 1][1], k * k * (3 - 2 * k))
		end
	end
	return Js.at(f, -1)[1]
end
J = function(y, bz, bx, tw, hx, hy, gx, gz, l0, l1, l2, r0, r1, r2, a, b, c, d, e, f, g, h)
	return { [0] = y, bz, bx, tw, hx, hy, gx, gz, l0, l1, l2, r0, r1, r2, a, b, c, d, e, f, g, h }
end
N = run(0, 0)
READY = J(0.82, 0, 0.4, 0, -0.25, 0, 0, 0, -0.55, 0.4, -0.8, -0.55, -0.4, -0.8, -0.5, 0.16, 0.85, -0.35, -0.5, -0.16, 0.85, -0.35)
WIDE = J(0.76, 0, 0.4, 0, -0.3, 0, 0, 0, -0.5, 1.25, -0.3, -0.5, -1.25, -0.3, -0.6, 0.3, 1, -0.4, -0.6, -0.3, 1, -0.4)
UP = J(0.95, 0, 0, 0, -0.45, 0, 0, 0, -2.9, 0.12, -0.12, -2.9, -0.12, -0.12, -0.1, 0.05, 0.35, 0.3, 0.25, -0.05, 0.6, 0.4)
BAT = J(0.84, 0, 0.28, -0.55, -0.05, 0.95, 0, 0, -1.35, -0.75, -0.75, -1.05, 0.15, -1.75, -0.35, 0.24, 0.5, -0.15, -0.35, -0.24, 0.5, -0.15)
SQUAT = J(0.42, 0, 0.35, 0, -0.25, 0, 0, 0, -1.2, 0.1, -0.5, -1.25, -0.1, -0.4, -1.75, 0.5, 2.3, -0.5, -1.75, -0.5, 2.3, -0.5)
QB = J(0.9, 0, 0.06, -0.35, 0, 0.3, 0, 0, -1, -0.35, -1.65, -1, 0.3, -1.7, -0.25, 0.12, 0.3, 0, -0.05, -0.12, 0.3, 0)
POSE = {
	ready = function()
		return READY
	end,
	wide = function()
		return WIDE
	end,
	up = function()
		return UP
	end,
	bat = function()
		return BAT
	end,
	squat = function()
		return SQUAT
	end,
	qb = function()
		return QB
	end,
	hold = function()
		return J(0.88, 0, 0.12, -0.1, -0.1, 0, 0, 0, -0.95, -0.3, -0.95, -0.95, 0.3, -0.95, -0.25, 0.1, 0.4, -0.1, -0.25, -0.1, 0.4, -0.1)
	end,
	kick = function(u)
		return keys(
			u,
			{ [0] = 0, N },
			{ [0] = 0.3, J(0.88, 0, 0.1, 0.35, 0, 0, 0, 0, -1.1, 0.7, -0.3, 0.8, -0.5, -0.3, -0.25, 0.05, 0.35, 0, 1, -0.08, 1.35, 0.4) },
			{ [0] = 0.55, J(0.92, 0, 0.2, -0.35, 0, 0, 0, 0, 0.7, 0.5, -0.2, -1.1, -0.6, -0.3, 0.1, 0.05, 0.1, 0, -1.15, -0.02, 0.12, 0.5) },
			{ [0] = 1, N }
		)
	end,
	throw = function(u)
		return keys(
			u,
			{ [0] = 0, QB },
			{ [0] = 0.35, J(0.92, 0, -0.05, -0.75, 0, 0.7, 0, 0, -1.35, 0.15, -0.3, -1.1, -1.35, -1.75, -0.4, 0.08, 0.3, 0, 0.3, -0.1, 0.35, 0.2) },
			{ [0] = 0.6, J(0.92, 0, 0.25, 0.6, 0, -0.4, 0, 0, 0.2, 0.3, -0.8, -2.4, 0.05, -0.15, -0.55, 0.06, 0.5, 0, 0.5, -0.08, 0.4, 0.5) },
			{ [0] = 1, J(0.92, 0, 0.35, 0.7, -0.2, -0.5, 0, 0, 0.3, 0.3, -0.8, -0.7, 0.35, -0.3, -0.4, 0.06, 0.4, 0, 0.45, -0.08, 0.5, 0.5) }
		)
	end,
	pitch = function(u)
		return keys(
			u,
			{ [0] = 0, J(0.92, 0, 0.05, -0.6, 0, 0.5, 0, 0, -1.1, -0.4, -1.5, -1.1, 0.4, -1.5, 0, 0.08, 0.1, 0, 0, -0.08, 0.1, 0) },
			{ [0] = 0.38, J(0.94, 0, -0.12, -1, 0, 0.9, 0, 0, -1.2, -0.4, -1.5, -1.2, 0.4, -1.5, -1.8, 0.1, 1.7, 0.2, 0.05, -0.06, 0.15, 0) },
			{ [0] = 0.62, J(0.82, 0, 0.1, -0.8, 0, 0.7, 0, 0, -1.6, 0.5, -0.2, -0.9, -1.6, -1.3, -0.95, 0.1, 0.35, 0.2, 0.75, -0.1, 0.5, 0.6) },
			{ [0] = 0.78, J(0.76, 0, 0.5, 0.6, -0.3, -0.4, 0, 0, 0.3, 0.4, -0.9, -2.5, 0, -0.1, -0.9, 0.08, 0.75, -0.2, 0.9, -0.1, 0.4, 0.8) },
			{ [0] = 1, J(0.78, 0, 0.8, 0.8, -0.6, -0.5, 0, 0, 0.3, 0.5, -0.9, -0.6, 0.5, -0.2, -0.8, 0.08, 0.8, -0.2, 0.5, -0.1, 0.9, 0.7) }
		)
	end,
	swing = function(u)
		return keys(
			u,
			{ [0] = 0, BAT },
			{ [0] = 0.42, J(0.84, 0, 0.25, 0.55, -0.05, 0.2, 0, 0, -1.45, -0.25, -0.12, -1.45, 0.55, -0.2, -0.45, 0.25, 0.5, -0.1, 0.1, -0.25, 0.55, 0.3) },
			{ [0] = 1, J(0.86, 0, 0.15, 1.5, 0, -0.7, 0, 0, -1.75, 0.7, -1, -1.6, 1.15, -1.1, -0.4, 0.25, 0.45, -0.1, 0.2, -0.25, 0.6, 0.45) }
		)
	end,
	shoot = function(u)
		return keys(
			u,
			{ [0] = 0, J(0.76, 0, 0.3, 0, -0.4, 0, 0, 0, -1.1, 0.05, -1.6, -1.1, -0.1, -1.7, -0.75, 0.1, 1.25, -0.5, -0.75, -0.1, 1.25, -0.5) },
			{ [0] = 0.6, J(0.92, 0, 0, 0, -0.35, 0, 0, 0, -2.2, 0.12, -1.35, -2.2, -0.08, -1.5, -0.1, 0.06, 0.3, 0.35, -0.1, -0.06, 0.3, 0.35) },
			{ [0] = 0.8, J(0.95, 0, -0.04, 0, -0.35, 0, 0, 0, -2.5, 0.3, -0.5, -2.95, -0.05, -0.08, 0.05, 0.05, 0.2, 0.6, 0.05, -0.05, 0.2, 0.6) },
			{ [0] = 1, J(0.93, 0, 0, 0, -0.35, 0, 0, 0, -2.2, 0.35, -0.5, -2.85, -0.05, -0.1, 0, 0.05, 0.2, 0.3, 0, -0.05, 0.2, 0.3) }
		)
	end,
	layup = function(u)
		return keys(
			u,
			{ [0] = 0, N },
			{ [0] = 0.45, J(0.95, 0, 0, 0, -0.45, 0, 0, 0, -1.5, 0.3, -0.6, -2.7, -0.05, -0.6, 0.25, 0.05, 0.3, 0.5, -1.4, -0.05, 1.6, 0.2) },
			{ [0] = 1, J(0.95, 0, 0.05, 0, -0.4, 0, 0, 0, -0.8, 0.4, -0.5, -2.9, 0.05, -0.05, 0.2, 0.05, 0.4, 0.5, -0.9, -0.05, 1.2, 0.2) }
		)
	end,
	disc = function(u)
		return keys(
			u,
			{ [0] = 0, J(0.88, 0, 0.1, 0.15, 0, 0, 0, 0, -0.3, 0.3, -0.5, -0.9, 0.3, -1.1, -0.2, 0.12, 0.35, 0, -0.2, -0.12, 0.35, 0) },
			{ [0] = 0.5, J(0.85, 0, 0.15, 1.05, 0, -0.8, 0, 0, 0.2, 0.5, -0.6, -1.35, 1.05, -0.9, -0.35, 0.12, 0.5, 0, 0.1, -0.12, 0.4, 0) },
			{ [0] = 0.72, J(0.88, 0, 0.12, -0.35, 0, 0.2, 0, 0, 0.3, 0.6, -0.4, -1.5, -0.75, -0.05, 0.1, 0.12, 0.35, 0, -0.45, -0.12, 0.4, 0) },
			{ [0] = 1, J(0.9, 0, 0.08, -0.8, 0, 0.6, 0, 0, 0.3, 0.5, -0.4, -1.3, -1.5, -0.15, 0.1, 0.1, 0.3, 0.2, -0.4, -0.1, 0.35, 0) }
		)
	end,
	bow = function(u)
		return keys(
			u,
			{ [0] = 0, J(0.93, 0, 0.02, -0.3, 0.06, 1.15, 0, 0, -0.15, 0.55, -0.25, -0.75, 0.3, -1.05, -0.05, 0.16, 0.08, 0, -0.05, -0.16, 0.08, 0) },
			{ [0] = 0.3, J(0.93, 0, 0, -0.35, 0, 1.25, 0, 0, -0.1, 1.5, -0.06, -1.45, 0.75, -0.35, -0.05, 0.17, 0.08, 0, -0.05, -0.17, 0.08, 0) },
			{ [0] = 0.9, J(0.93, 0, -0.03, -0.4, 0, 1.3, 0, 0, -0.05, 1.52, -0.03, -0.58, -1.62, -2.4, -0.05, 0.18, 0.08, 0, -0.05, -0.18, 0.08, 0) },
			{ [0] = 1, J(0.93, 0, -0.03, -0.45, 0, 1.3, 0, 0, -0.05, 1.5, -0.03, -0.35, -1.75, -1.1, -0.05, 0.18, 0.08, 0, -0.05, -0.18, 0.08, 0) }
		)
	end,
	slide = function(u)
		return keys(
			u,
			{ [0] = 0, N },
			{ [0] = 0.25, J(0.3, 0, -0.5, 0, 0.4, 0, -0.45, 0, 0.6, 0.7, -0.5, 0.5, -0.8, -0.4, -1.7, 0.1, 0.15, 0.3, -1.1, -0.2, 1.7, 0) },
			{ [0] = 0.8, J(0.3, 0, -0.5, 0, 0.4, 0, -0.45, 0, 0.6, 0.7, -0.5, 0.5, -0.8, -0.4, -1.7, 0.1, 0.15, 0.3, -1.1, -0.2, 1.7, 0) },
			{ [0] = 1, N }
		)
	end,
	dive = function(u)
		return keys(
			u,
			{ [0] = 0, N },
			{ [0] = 0.3, J(0.6, 0, 0, 0, -0.5, 0, 1.25, 0, -2.9, 0.15, -0.05, -2.9, -0.15, -0.05, 0.15, 0.1, 0.2, 0.6, 0.15, -0.1, 0.35, 0.6) },
			{ [0] = 1, J(0.5, 0, 0, 0, -0.5, 0, 1.42, 0, -2.9, 0.15, -0.05, -2.9, -0.15, -0.05, 0.1, 0.1, 0.2, 0.6, 0.1, -0.1, 0.3, 0.6) }
		)
	end,
	sideL = function()
		return J(0.7, 0, 0, 0, 0, 0, 0, 1.25, -0.4, 2.7, -0.1, -0.4, -2.6, -0.1, -0.2, 0.1, 0.4, 0.3, 0.2, -0.35, 0.5, 0.3)
	end,
	sideR = function()
		return J(0.7, 0, 0, 0, 0, 0, 0, -1.25, -0.4, 2.6, -0.1, -0.4, -2.7, -0.1, 0.2, 0.35, 0.5, 0.3, -0.2, -0.1, 0.4, 0.3)
	end,
	down = function()
		return J(0.2, 0, 0, 0, -0.4, 0.6, 1.5, 0, -2.2, 0.7, -0.8, -2, -0.8, -0.9, 0.1, 0.25, 0.3, 0.6, 0, -0.25, 0.6, 0.6)
	end,
	cheer = function(u)
		local s = sin(u * 26)
		return J(0.95 + s * 0.03, 0, -0.05, 0, -0.2, 0, 0, 0, -2.8, 0.35 + s * 0.15, -0.2, -2.8, -0.35 - s * 0.15, -0.2, 0, 0.08, 0.15, 0, 0, -0.08, 0.15, 0)
	end,
	sad = function()
		return J(0.88, 0, 0.35, 0, 0.45, 0, 0, 0, -0.2, 0.3, -1.2, -0.2, -0.3, -1.2, -0.2, 0.1, 0.4, 0, -0.2, -0.1, 0.4, 0)
	end,
}
ath = function(o)
	return Js.Object.assign({}, {
		x = 0,
		y = 0,
		z = 0,
		vx = 0,
		vz = 0,
		vy = 0,
		yaw = 0,
		ph = R() * 6,
		act = "",
		u = 0,
		dur = 1,
		stay = false,
		st = "",
		look = nil,
		j = Js.cat(N),
		hand = { [0] = V3.new(), V3.new() },
		team = 0,
	}, o)
end
M.ath = ath
act = function(a, name, dur, stay)
	if dur == nil then
		dur = 0.5
	end
	if stay == nil then
		stay = false
	end
	a.act = name
	a.u = 0
	a.dur = dur
	a.stay = stay
end
M.act = act
NMAX = 16
part = function(n, b)
	local m = THREE.InstancedMesh.new(b:build(), mat, n)
	m.castShadow = true
	m.frustumCulled = false
	m.count = 0
	scene:add(m)
	return m
end
wh = 0xffffff
bl = function()
	return Builder.new()
end
people = function(NMAX)
	return {
		torso = part(NMAX, bl():box(wh, 0, 0.33, 0, 0.42, 0.46, 0.26)),
		hips = part(NMAX, bl():box(wh, 0, 0.03, 0, 0.36, 0.2, 0.24)),
		badge = part(NMAX, bl():box(wh, 0, 0.36, -0.135, 0.2, 0.22, 0.01):box(wh, 0, 0.4, 0.135, 0.12, 0.1, 0.01)),
		head = part(
			NMAX,
			bl():cyl(wh, 0, 0, 0, 0.07, 0.12):ball(wh, 0, 0.17, 0, 0.155, 0.175, 0.16, 2):box(PAL.ink, -0.055, 0.17, 0.145, 0.025, 0.045, 0.02):box(PAL.ink, 0.055, 0.17, 0.145, 0.025, 0.045, 0.02)
		),
		hair = part(NMAX, bl():ball(wh, 0, 0.21, -0.03, 0.17, 0.16, 0.165, 2)),
		hat = part(NMAX, bl():ball(wh, 0, 0.245, -0.015, 0.185, 0.15, 0.185, 2):box(wh, 0, 0.25, 0.2, 0.22, 0.025, 0.16)),
		dome = part(
			NMAX,
			bl()
				:ball(wh, 0, 0.21, -0.015, 0.215, 0.2, 0.225, 2)
				:rod(0xcfd3dc, -0.13, 0.1, 0.17, 0.13, 0.1, 0.17, 0.016)
				:rod(0xcfd3dc, -0.13, 0.16, 0.19, 0.13, 0.16, 0.19, 0.016)
				:rod(0xcfd3dc, -0.17, 0.16, 0.08, -0.13, 0.1, 0.17, 0.016)
				:rod(0xcfd3dc, 0.17, 0.16, 0.08, 0.13, 0.1, 0.17, 0.016)
		),
		arm = part(NMAX * 2, bl():cyl(wh, 0, -0.13, 0, 0.065, 0.28, 0, 0, 0, 8)),
		fore = part(NMAX * 2, bl():cyl(wh, 0, -0.11, 0, 0.05, 0.24, 0, 0, 0, 8):ball(wh, 0, -0.25, 0, 0.065)),
		thigh = part(NMAX * 2, bl():cyl(wh, 0, -0.2, 0, 0.085, 0.44, 0, 0, 0, 8)),
		shin = part(NMAX * 2, bl():cyl(wh, 0, -0.18, 0, 0.07, 0.4, 0, 0, 0, 8):box(PAL.ink, 0, -0.43, 0.05, 0.13, 0.11, 0.28)),
	}
end
PT = people(NMAX)
mt = function()
	return THREE.Matrix4.new()
end
M0 = mt()
M1 = mt()
M2 = mt()
M3 = mt()
M4 = mt()
M5 = mt()
eu = THREE.Euler.new(0, 0, 0, "YXZ")
qq = THREE.Quaternion.new()
pp = V3.new()
one = V3.new(1, 1, 1)
nil_ = mt():makeScale(0, 0, 0)
cc = THREE.Color.new()
SKIN = { [0] = 0xf0b48c, 0xc98a5e, 0x8d5a3c, 0xe8c09a, 0x6b4430 }
HAIR = { [0] = 0x2b1d1a, 0x4a2c2a, 0x8a5a2c, 0x1a1418, 0xb98a4a }
T4 = function(o, x, y, z, rx, ry, rz)
	if rx == nil then
		rx = 0
	end
	if ry == nil then
		ry = 0
	end
	if rz == nil then
		rz = 0
	end
	return o:compose(pp:set(x, y, z), qq:setFromEuler(eu:set(rx, ry, rz)), one)
end
O = { x = 0, z = 0 }
M.O = O
crowd = function(max)
	local set = people(max)
	return function(A)
		return drawCrew(A, set, max)
	end
end
M.crowd = crowd
BM = Js.ordered({
	soccer = {
		[0] = 0.15,
		function()
			local b = bl():ball(0xffffff, 0, 0, 0, 1, 1, 1, 2)
			for _, v in OF({
				[0] = { [0] = 0, 1, 0 },
				{ [0] = 0, -1, 0 },
				{ [0] = 0.89, 0.45, 0 },
				{ [0] = -0.89, 0.45, 0 },
				{ [0] = 0.28, 0.45, 0.85 },
				{ [0] = 0.28, 0.45, -0.85 },
				{ [0] = -0.72, -0.45, 0.53 },
				{ [0] = -0.72, -0.45, -0.53 },
				{ [0] = 0.72, -0.45, 0.53 },
				{ [0] = 0.72, -0.45, -0.53 },
				{ [0] = 0, -0.45, 0.89 },
			}) do
				b:ball(PAL.ink, v[0] * 0.74, v[1] * 0.74, v[2] * 0.74, 0.36, 0.36, 0.36, 1)
			end
			return b
		end,
	},
	hoops = {
		[0] = 0.13,
		function()
			return bl():ball(0xe8833a, 0, 0, 0, 1, 1, 1, 2):cyl(PAL.ink, 0, 0, 0, 1.012, 0.07, 0, 0, 0, 20):cyl(PAL.ink, 0, 0, 0, 1.012, 0.07, math.pi / 2, 0, 0, 20)
		end,
	},
	field = {
		[0] = 0.13,
		function()
			return bl()
				:ball(0x9a5630, 0, 0, 0, 0.72, 0.72, 1.25, 2)
				:cyl(PAL.white, 0, 0, 0.72, 0.56, 0.08, math.pi / 2, 0, 0, 14)
				:cyl(PAL.white, 0, 0, -0.72, 0.56, 0.08, math.pi / 2, 0, 0, 14)
				:box(PAL.white, 0, 0.7, 0, 0.08, 0.08, 0.7)
		end,
	},
	ball = {
		[0] = 0.06,
		function()
			return bl():ball(0xffffff, 0, 0, 0, 1, 1, 1, 2)
		end,
	},
	disc = {
		[0] = 0.17,
		function()
			return bl():cyl(PAL.coral, 0, 0, 0, 1, 0.16, 0, 0, 0, 22, 0.84):cyl(PAL.white, 0, 0.07, 0, 0.5, 0.05, 0, 0, 0, 18)
		end,
	},
}, "soccer hoops field ball disc")
balls = {}
M.balls = balls
for _, k in OF(Js.Object.keys(BM)) do
	local m = BM[k][1]():mesh()
	m.visible = false
	scene:add(m)
	balls[k] = m
	m.r = BM[k][0]
end
eye = V3.new()
M.eye = eye
air = {}
spin = function(m, b, dt)
	local v = hyp(b.vx, b.vz)
	if v > 0.05 then
		pp:set(b.vz / v, 0, -b.vx / v)
		qq:setFromAxisAngle(pp, v * dt / math.max(0.09, m.r))
		m.quaternion:premultiply(qq)
	end
end
M.spin = spin
inField = function()
	local x = clamp(I.x, -1, 1)
	local y = clamp(I.y, -1, 1)
	local m = hyp(x, y)
	local q = if m > 1 then 1 / m else 1
	local f = G.cam.yaw
	return { x = (sin(f) * y - cos(f) * x) * q, z = (cos(f) * y + sin(f) * x) * q, m = math.min(1, m) }
end
M.inField = inField
SP = Js.ordered(
	{ on = false, cur = nil, skill = "", name = "", num = "", unit = "", sub = "", rows = {}, meter = nil, tags = {}, view = nil, cam = nil, btn = nil, sta = 100 },
	"on cur skill name num unit sub rows meter tags view cam btn sta"
)
M.SP = SP
LIGHT:add("sport")
GAMES = {}
M.GAMES = GAMES
bench = nil
MODES.sport = function(dt)
	if not T(SP.cur) then
		return finish()
	end
	do
		if T(I.hit.use) then
			local bye
			do
				local _7
				do
					if SP.cur.bye ~= nil then
						_7 = SP.cur.bye()
					end
				end
				bye = _7
			end
			finish()
			return G.say(if bye ~= nil then bye else "Game over. Nothing saved for that one.")
		end
	end
	G.cam.free = 0
	SP.wind = nil
	SP.cur.step(dt)
	if T(SP.on) then
		SP.t = (if SP.t ~= nil then SP.t else 0) + dt
	end
end
watch = function(x, y, z, yaw, d, h, pit, k, q, dt, fov)
	if k == nil then
		k = 4
	end
	if q == nil then
		q = 5
	end
	if dt == nil then
		dt = 0.016
	end
	local v
	do
		if SP.view == nil then
			SP.view = { x = O.x + x, y = FLOOR + y, z = O.z + z, yaw = yaw }
		end
		v = SP.view
	end
	v.x = damp(v.x, O.x + x, q, dt)
	v.y = damp(v.y, FLOOR + y, q, dt)
	v.z = damp(v.z, O.z + z, q, dt)
	v.yaw = yaw
	v.d = d
	v.h = h
	v.pit = pit
	v.k = k
	v.fov = fov
end
M.watch = watch
G.onTeleport = (function(was)
	return function()
		was()
		if T(SP.on) then
			finish(false)
		end
	end
end)(G.onTeleport)
SOC = { L = 32, W = 21, G = 3, H = 2.2 }
FB = { Y = 0.9144, G = 27.43, E = 36.58, W = 18.5, P = 2.82, B = 3.05 }
HP = { x = 12.42, y = 3.05, r = 0.23, arc = 6.75, L = 14, W = 7.5 }
BB = { B = 22, mound = 14, fence = 70 }
M.SOC = SOC
M.FB = FB
M.HP = HP
M.BB = BB
M.G = G
M.THREE = THREE
M.Builder = Builder
M.PAL = PAL
M.mat = mat
M.matS = matS
M.scene = scene
M.rider = rider
M.fig = fig
M.wear = wear
M.puff = puff
M.spots = spots
M.MODES = MODES
M.LIGHT = LIGHT
M.save = save
M.teleport = teleport
M.sign = sign
M.clamp = clamp
M.lerp = lerp
M.sstep = sstep
M.damp = damp
M.dampAngle = dampAngle
M.wrap = wrap
M.gain = gain
M.has = has
M.K = K
M.level = level
M.windAt = windAt
M.W = W_world
return M
