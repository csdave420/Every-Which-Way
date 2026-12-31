--!nocheck
-- Comet Park
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, NAN, OF, LEN, S = Js.T, Js.NAN, Js.OF, Js.LEN, Js.S
local W_sport = require(Web.Games.Sport)
local W_play = require(Web.Player)
local W_sky = require(Web.Games.Sky)
local W_jobs = require(Web.Jobs)
local PAL, G, SP, sin, cos, Builder, scene, R = W_sport.PAL, W_sport.G, W_sport.SP, W_sport.sin, W_sport.cos, W_sport.Builder, W_sport.scene, W_sport.R
local V3, save, P, THREE, abs, clamp, hyp, damp = W_sport.V3, W_sport.save, W_sport.P, W_sport.THREE, W_sport.abs, W_sport.clamp, W_sport.hyp, W_sport.damp
local gain, sign, I, finish, matS, lerp, wrap, rider = W_sport.gain, W_sport.sign, W_sport.I, W_sport.finish, W_sport.matS, W_sport.lerp, W_sport.wrap, W_sport.rider
local K, W, mat, lv, people, sstep, dampAngle, has = W_sport.K, W_sport.W, W_sport.mat, W_sport.lv, W_play.people, W_sport.sstep, W_sport.dampAngle, W_sport.has
local fig, spots, drawCrew, GAMES, begin, extra, J = W_sport.fig, W_sport.spots, W_sport.drawCrew, W_sport.GAMES, W_sport.begin, W_sky.extra, W_jobs.J
local M = {}
local Y0, S_, TR, Z, WH, DT, addBox, you, CA, CP, h0, DG
local KINDS, LEN_, N, at, ringCar, TG, sOf, brass, FL, FUN, SIT, doll
local DS, track, PT, M_, inst, g, play, fee, ease, v0, v1, sit
local LB, UP, here, h1, CARS, booth, NODE, ride, m1, q0, nil_, KV
local wheel, seat, spin, col, p, curve, roll, h2, HUE, pod, herd, MINE
local bum, bumD, addRamp, win, UPSIT, RIDE, m0, LA, place3, camOn, THRILL, hands
local podD, podAt, dropD, horse, herdD, horseAt, REACH, lineUp, bumpers, NEXT, note, staff
local FAIRJOBS, STAND, v2, eu, slope, force, SHELL, BAR, OUT, dropStep, BINS, EDGE
local guests, stroll, TUNE, tune, tix, one, fairTick
function sit(Mat, x, y, z, yaw)
	if yaw == nil then
		yaw = 0
	end
	rider.position:set(x, y, z):applyMatrix4(Mat)
	m0:extractRotation(Mat)
	q0:setFromRotationMatrix(m0)
	if T(yaw) then
		q0:multiply(THREE.Quaternion.new():setFromAxisAngle(v0:set(0, 1, 0), yaw))
	end
	rider.quaternion:copy(q0)
	fig.raw(you.j)
	P:copy(rider.position)
end
M.sit = sit
function roll(c, dt, stop)
	if stop == nil then
		stop = true
	end
	local s
	s = c.s
	if s >= (Z.brake or NAN) or s < Z.stop - 0.01 or stop == "hand" then
		local left = math.fmod(Z.stop - s + LEN_, LEN_)
		if stop == true then
			local want = math.max(0.25, math.min(8, math.sqrt(2 * 1.6 * left)))
			c.v = if (c.v or NAN) > want then math.max(want, c.v - 9 * dt) else math.min(want, c.v + 2 * dt)
			if left < c.v * dt + 0.03 then
				c.s = Z.stop
				c.v = 0
				return true
			end
		else
			c.v = math.max(0, c.v - (0.25 + c.brake * 3.4) * dt)
		end
	elseif s < (Z.lift or NAN) then
		c.v = damp(c.v, 8, 0.9, dt)
	elseif s < (Z.top or NAN) then
		c.v = if (c.v or NAN) > 5.6 then math.max(5.6, c.v - 9 * dt) else math.min(5.6, c.v + 5 * dt)
	else
		c.v = math.max(3.5, c.v + (-g * slope(s - 4) - 0.1 - 0.0011 * c.v * c.v) * dt)
	end
	c.s = math.fmod(c.s + c.v * dt, LEN_)
	return false
end
M.roll = roll
function track(s, o)
	local f, i, u, a, b
	f = math.fmod(math.fmod(s, LEN_) + LEN_, LEN_) / DS
	i = math.floor(f)
	u = f - i
	a = at(i)
	b = at(i + 1)
	o.p:copy(PT[a]):lerp(PT[b], u)
	o.t:copy(TG[a]):lerp(TG[b], u):normalize()
	o.u:copy(UP[a]):lerp(UP[b], u)
	o.u:addScaledVector(o.t, -o.u:dot(o.t)):normalize()
	o.r:crossVectors(o.u, o.t)
	return o
end
M.track = track
function dropStep(dt)
	local d
	d = DT
	if d.st == "up" then
		d.v = damp(d.v, 5.4, 2, dt)
		d.y += d.v * dt
		if d.y >= (d.h or NAN) then
			d.y = d.h
			d.v = 0
			d.st = "top"
			d.t = 1.2 + R() * 2.6
		end
	elseif d.st == "top" then
		d.t -= dt
		if d.t <= 0 then
			d.st = "drop"
			if hyp(P.x - d.x, P.z - d.z) < 90 then
				G.sfx("scream")
			end
		end
	elseif d.st == "drop" then
		d.v -= g * dt
		d.y += d.v * dt
		if d.y < 15 then
			d.st = "slow"
		end
	elseif d.st == "slow" then
		local want = -math.sqrt(math.max(0.4, 2 * 21 * math.max(0, d.y - 1.2)))
		d.v = math.max(d.v + 32 * dt, want)
		if (d.v or NAN) > -0.8 then
			d.v = -0.8
		end
		d.y += d.v * dt
		if d.y <= 0 then
			d.y = 0
			d.v = 0
			d.st = "wait"
			d.t = 7
			return true
		end
	else
		d.t -= dt
		if d.t <= 0 then
			d.st = "up"
		end
	end
	return false
end
function bumpers(dt, on, yours)
	local me, top
	me = FL[0]
	top = 6.2
	for _, c in OF(FL) do
		local gx = 0
		local st = 0
		if T(yours) and c == me then
			local y = clamp(I.y, -1, 1)
			local x = clamp(I.x, -1, 1)
			gx = (if y > 0.1 then y else if y < -0.1 then y * 0.7 else if abs(x) > 0.3 then 0.5 else 0) * K("fair", "bump", 1.18)
			st = -x * (if gx < 0 then -1 else 1)
		elseif T(on) then
			c.t -= dt
			if c.t < 0 then
				c.t = 1.5 + R() * 2.5
				c.aim = if T(yours) and R() < lv(0.3, 0.42, 0.6) then me else FL[math.floor(R() * 8)]
				if c.aim == c then
					c.aim = FL[math.fmod(c.i + 3, 8)]
				end
				c.back = if (c.stuck or NAN) > 0.5 then 0.8 else 0
			end
			local a = math.atan2(if T(c.aim) then c.aim.x - c.x else DG.x - c.x, if T(c.aim) then c.aim.z - c.z else DG.z - c.z)
			local e = wrap(a - c.yaw)
			st = clamp(e * 1.6, -1, 1)
			gx = if (c.back or NAN) > 0 then -0.8 else 0.82
			c.back = math.max(0, (if c.back ~= nil then c.back else 0) - dt)
			if gx < 0 then
				st = -st
			end
		end
		local sp = hyp(c.vx, c.vz)
		local f = { [0] = sin(c.yaw), cos(c.yaw) }
		local fw = c.vx * f[0] + c.vz * f[1]
		c.stuck = if T(on) and sp < 0.6 then (if c.stuck ~= nil then c.stuck else 0) + dt else 0
		if (c.stuck or NAN) > 0.7 and c ~= me then
			c.back = 0.9
			c.stuck = 0
		end
		c.turn = damp(c.turn, st * 2.5 * clamp(abs(fw) / 2 + 0.35), 8, dt)
		c.yaw += c.turn * dt
		local side = 1 - math.exp(-3.4 * dt)
		local sx = c.vx - f[0] * fw
		local sz = c.vz - f[1] * fw
		c.vx -= sx * side
		c.vz -= sz * side
		local F = gx * 7.5 - fw * 7.5 / top
		c.vx += f[0] * F * dt
		c.vz += f[1] * F * dt
		c.x += c.vx * dt
		c.z += c.vz * dt
		c.hit = math.max(0, c.hit - dt)
		local lx = DG.hx - 0.75
		local lz = DG.hz - 0.75
		if abs(c.x - DG.x) > lx then
			local s = math.sign(c.x - DG.x)
			c.x = DG.x + s * lx
			if c.vx * s > 0 then
				if c.vx * s > 2 and c == me and T(yours) then
					G.sfx("bump")
					G.shake = 0.12
				end
				c.vx *= -0.55
			end
		end
		if abs(c.z - DG.z) > lz then
			local s = math.sign(c.z - DG.z)
			c.z = DG.z + s * lz
			if c.vz * s > 0 then
				if c.vz * s > 2 and c == me and T(yours) then
					G.sfx("bump")
					G.shake = 0.12
				end
				c.vz *= -0.55
			end
		end
	end
	for i = 0, 7 do
		for k = i + 1, 8 - 1e-6 do
			local a = FL[i]
			local b = FL[k]
			local dx = b.x - a.x
			local dz = b.z - a.z
			local d = hyp(dx, dz)
			if d > 1.8 or d < 0.01 then
				continue
			end
			local nx = dx / d
			local nz = dz / d
			local o = (1.8 - d) / 2
			a.x -= nx * o
			a.z -= nz * o
			b.x += nx * o
			b.z += nz * o
			local rv = (a.vx - b.vx) * nx + (a.vz - b.vz) * nz
			if rv > 0 then
				local j = rv * 0.92
				a.vx -= nx * j
				a.vz -= nz * j
				b.vx += nx * j
				b.vz += nz * j
				if rv > 1.6 then
					local you1 = if T(yours) then i == 0 else yours
					if T(you1) and not ((b.hit or NAN) > 0) then
						b.hit = 1
						local front = sin(a.yaw) * nx + cos(a.yaw) * nz
						local took = -(sin(b.yaw) * nx + cos(b.yaw) * nz)
						local mine = (a.vx + nx * j) * nx + (a.vz + nz * j) * nz
						if front > 0.55 and mine > 1.4 then
							S_.pts += if rv > 4.5 then 3 else if took < 0.2 then 2 else 1
							S_.n += 1
							G.sfx("bump")
							gain("fair", 0.7)
							G.shake = 0.18
							if rv > 4.5 then
								G.say("Big hit! 3 points.")
							end
						else
							S_.took += 1
							G.sfx("kick")
							G.shake = 0.22
						end
					end
				end
			end
		end
	end
	Js.forEach(FL, function(c, i)
		bum:setMatrixAt(i, M_(c.x, Y0 + 0.2, c.z, c.yaw))
		bumD:setMatrixAt(i, if T(yours) and not T(i) then nil_ else m1)
	end)
	bumD.instanceMatrix.needsUpdate = true
	bum.instanceMatrix.needsUpdate = true
end
function stroll(dt)
	do
		for _, o in OF(guests) do
			if T(o.held) then
				continue
			end
			if (o.wait or NAN) > 0 then
				o.wait -= dt
				o.y = Y0
				continue
			end
			local x, z
			do
				local _1 = NODE[o.to]
				x = _1[0]
				z = _1[1]
			end
			local tx = x + o.ox
			local tz = z + o.oz
			local dx = tx - o.x
			local dz = tz - o.z
			local d = hyp(dx, dz)
			if d < 0.5 then
				local L = NEXT[o.to]
				local k = if LEN(L) > 1
					then Js.filter(L, function(n)
						return n ~= o.at
					end)
					else L
				o.at = o.to
				o.to = k[math.floor(R() * LEN(k))]
				o.wait = if R() < 0.45 then 2 + R() * 7 else 0
				if T(o.wait) then
					o.yaw += (R() - 0.5) * 2.4
				end
				continue
			end
			o.yaw = dampAngle(o.yaw, math.atan2(dx, dz), 5, dt)
			local me = if hyp(P.x - o.x, P.z - o.z) < 1.2 then 0.2 else 1
			o.x += sin(o.yaw) * o.v * me * dt
			o.z += cos(o.yaw) * o.v * me * dt
			o.y = Y0 + abs(sin(G.t * o.v * 5 + o.i)) * 0.05
		end
	end
end
function fairTick(dt)
	local d, riding
	d = hyp(P.x - 908, P.z - 110)
	if d > 900 or G.mode == "title" then
		return
	end
	if TR.by == "" and TR.st == "wait" then
		for _, c in OF(CARS) do
			c.open = damp(c.open, if (TR.t or NAN) > 2 then 1 else 0, 5, dt)
		end
		TR.t -= dt
		if TR.t <= 0 then
			TR.st = "go"
			TR.v = 1
		end
	elseif TR.by == "" and TR.st == "go" then
		local was = TR.s
		if T(roll(TR, dt)) then
			TR.st = "wait"
			TR.t = 9
		end
		if d < 120 and (TR.s or NAN) > (Z.top or NAN) and was <= (Z.top or NAN) then
			Js.setTimeout(function()
				return G.sfx("scream")
			end, 900)
		end
	end
	if TR.by ~= "you" then
		place3()
	end
	WH.a += 0.105 * dt
	CA.a += CA.w * dt * (if T(SP.on) and SP.kind == "horse" and T(S_["end"]) then 0.7 else 1)
	dropStep(dt)
	riding = if T(SP.on) and SP.skill == "fair" then SP.kind else ""
	if riding ~= "bumper" then
		if d < 260 then
			bumpers(dt, true, false)
		end
	end
	stroll(dt)
	if not T(save.stat.welcome) and d < 95 and G.mode == "foot" and not T(SP.on) then
		save.stat.welcome = 1
		G.dirty = true
		G.big("Welcome to Comet Park", "Work a shift at the crew hut and every ride is free.")
		G.sfx("chime")
	end
	CA.ding -= dt
	if CA.ding < 0 then
		tune()
	end
end
M.fairTick = fairTick
function tune()
	CA.ding = 0.26
	if hyp(P.x - CA.x, P.z - CA.z) > 34 then
		return
	end
	do
		if G.note ~= nil then
			note = math.fmod(note + 1, 32)
			G.note(523 * 2 ^ (TUNE[note] / 12), 0.05 * clamp(1.2 - hyp(P.x - CA.x, P.z - CA.z) / 34))
		end
	end
end
do
	FUN = W.FUN
	addBox = W.addBox
	addRamp = W.addRamp
end
Y0 = FUN.y
g = 9.81
KINDS = {}
S_ = {}
M.KINDS = KINDS
M.S = S_
GAMES.fair = {
	S = S_,
	step = function(dt)
		SP.rows = {}
		SP.meter = nil
		SP.tags = {}
		KINDS[SP.kind].step(dt)
	end,
	pads = function(add)
		do
			local _2 = KINDS[SP.kind].pads
			if _2 ~= nil then
				_2(add)
			end
		end
	end,
	stop = function()
		do
			local _3 = KINDS[SP.kind].stop
			if _3 ~= nil then
				_3()
			end
		end
		SP.cam = nil
		rider.visible = true
		drawCrew({})
	end,
	bye = function()
		local _4
		do
			local _5 = KINDS[SP.kind].bye
			if _5 ~= nil then
				_4 = _5()
			end
		end
		return if _4 ~= nil then _4 else "Off you get, then."
	end,
}
play = function(kind, name, back, set)
	if set == nil then
		set = {}
	end
	for _, k in OF(Js.Object.keys(S_)) do
		S_[k] = nil
	end
	begin("fair", kind, { [0] = 0, 0 }, back)
	Js.Object.assign(SP, { name = name })
	Js.Object.assign(S_, { t = 0 }, set)
end
M.play = play
staff = function()
	return Js.some(FAIRJOBS, function(k)
		return save.jobs[k]
	end)
end
FAIRJOBS = {}
M.staff = staff
M.FAIRJOBS = FAIRJOBS
fee = function(n)
	if T(staff()) or T(G.party) then
		return true
	end
	if (save.money or NAN) < (n or NAN) then
		G.say("That’s $" .. S(n) .. ", and you have $" .. S(save.money) .. ". Staff ride free: try a job at the crew hut.")
		G.sfx("bad")
		return false
	end
	G.pay(-n)
	return true
end
M.fee = fee
tix = function()
	return (if save.stat.tix ~= nil then save.stat.tix else 0) - (if save.stat.tixUsed ~= nil then save.stat.tixUsed else 0)
end
win = function(n)
	n += if has("fair", "lucky") and (n or NAN) > 0 then 1 else 0
	if (n or NAN) > 0 then
		save.stat.tix = (if save.stat.tix ~= nil then save.stat.tix else 0) + n
		G.dirty = true
	end
	return n
end
M.tix = tix
M.win = win
SIT = { [0] = 0.5, 0, 0.02, 0, 0, 0, 0, 0, -1.15, 0.02, -0.45, -1.15, -0.02, -0.45, -1.5, 0.1, 1.4, 0, -1.5, -0.1, 1.4, 0 }
UPSIT = { [0] = 0.5, 0, -0.04, 0, -0.15, 0, 0, 0, -2.85, 0.25, -0.1, -2.85, -0.25, -0.1, -1.5, 0.1, 1.4, 0, -1.5, -0.1, 1.4, 0 }
STAND = { [0] = 0.92, 0, 0.03, 0, 0, 0, 0, 0, 0, 0.1, -0.25, 0, -0.1, -0.25, 0, 0.04, 0.05, 0, 0, -0.04, 0.05, 0 }
RIDE = { [0] = 0.72, 0, 0.1, 0, 0, 0, 0, 0, -1.2, 0.04, -0.5, -1.2, -0.04, -0.5, -1.05, 0.42, 1.3, 0.1, -1.05, -0.42, 1.3, 0.1 }
M.SIT = SIT
M.UPSIT = UPSIT
M.STAND = STAND
M.RIDE = RIDE
you = { j = Js.cat(STAND) }
M.you = you
ease = function(a, Q, dt, k)
	if k == nil then
		k = 9
	end
	local e = 1 - math.exp(-k * dt)
	for i = 0, 21 do
		a.j[i] += (Q[i] - a.j[i]) * e
	end
end
M.ease = ease
m0 = THREE.Matrix4.new()
m1 = THREE.Matrix4.new()
q0 = THREE.Quaternion.new()
v0 = V3.new()
v1 = V3.new()
v2 = V3.new()
one = V3.new(1, 1, 1)
nil_ = THREE.Matrix4.new():makeScale(0, 0, 0)
eu = THREE.Euler.new(0, 0, 0, "YXZ")
col = THREE.Color.new()
M_ = function(x, y, z, yaw, pit, roll, s)
	if yaw == nil then
		yaw = 0
	end
	if pit == nil then
		pit = 0
	end
	if roll == nil then
		roll = 0
	end
	if s == nil then
		s = 1
	end
	return m1:compose(v1:set(x, y, z), q0:setFromEuler(eu:set(pit, yaw, roll)), v2:set(s, s, s))
end
M.M = M_
doll = function(b, c, x, y, z, up)
	b:box(c, x, y + 0.32, z, 0.34, 0.5, 0.24)
		:ball(({ [0] = PAL.skin, 0x8d5a3c, 0xc98a5e })[math.fmod(math.floor(abs(x * 7 + z * 3 + y * 5)), 3)], x, y + 0.78, z, 0.15, 0.17, 0.15)
		:ball(({ [0] = PAL.plum, 0x2b1d1a, 0x8a5a2c })[math.fmod(math.floor(abs(x * 5 + z * 2)), 3)], x, y + 0.85, z - 0.03, 0.16, 0.13, 0.16)
		:box(0x35507e, x, y + 0.06, z + 0.22, 0.32, 0.16, 0.5)
	for _, s in OF({ [0] = -1, 1 }) do
		if T(up) then
			b:rod(c, x + s * 0.2, y + 0.5, z, x + s * 0.26, y + 1.15, z + 0.04, 0.055, 5)
		else
			b:rod(c, x + s * 0.2, y + 0.5, z, x + s * 0.15, y + 0.32, z + 0.4, 0.055, 5)
		end
	end
	return b
end
M.doll = doll
CP = {}
p = function(x, y, z)
	return Js.push(CP, V3.new(x, Y0 + y, z))
end
LA = 0
LB = 0
for _, a in OF({
	[0] = { [0] = 874, 1.6, 80 },
	{ [0] = 888, 1.6, 80 },
	{ [0] = 902, 1.6, 80 },
	{ [0] = 911, 1.6, 77 },
	{ [0] = 917, 1.6, 70 },
	{ [0] = 918.5, 1.6, 62 },
	{ [0] = 915, 1.6, 53.5 },
	{ [0] = 907, 1.6, 48.6 },
	{ [0] = 897, 1.6, 48 },
	{ [0] = 884, 1.6, 48 },
	{ [0] = 871, 1.6, 48 },
	{ [0] = 861, 1.6, 46.3 },
	{ [0] = 856, 1.7, 41 },
	{ [0] = 861, 1.9, 35.7 },
	{ [0] = 869, 3, 34 },
	{ [0] = 881, 9.4, 34 },
	{ [0] = 897, 18.4, 34 },
	{ [0] = 913, 27.4, 34 },
	{ [0] = 924.5, 33.6, 34 },
	{ [0] = 932, 36, 34 },
	{ [0] = 938.5, 34.6, 34 },
	{ [0] = 943.8, 28.2, 34 },
	{ [0] = 948.4, 19.8, 34 },
	{ [0] = 953.2, 12, 34.1 },
	{ [0] = 959.2, 6, 34.7 },
	{ [0] = 966.2, 3.9, 36.5 },
	{ [0] = 972.8, 5.2, 40.6 },
	{ [0] = 977, 8.4, 47 },
	{ [0] = 977.4, 11.6, 54 },
	{ [0] = 973, 12.6, 60.2 },
	{ [0] = 966, 10.2, 63.6 },
	{ [0] = 958.5, 5.6, 64.5 },
	{ [0] = 952, 2.9, 64.5 },
}) do
	p(Js.unpack(a))
end
do
	local x = 946
	local y = 2.6
	LA = LEN(CP)
	local n = 160
	for i = 0, n do
		local a = i / n * math.pi * 2
		local r = lerp(15, 6.6, (1 - cos(a)) / 2)
		if math.fmod(i, 10) == 0 then
			p(x, y, lerp(64.5, 60.5, sstep(0.12, 0.88, i / n)))
		end
		x -= r * cos(a) * math.pi * 2 / n
		y += r * sin(a) * math.pi * 2 / n
	end
	LB = LEN(CP) - 1
end
for _, a in OF({
	[0] = { [0] = 926, 3.6, 60.5 },
	{ [0] = 919.4, 6.4, 60.5 },
	{ [0] = 912.6, 8.6, 60.5 },
	{ [0] = 905.4, 8.7, 60.5 },
	{ [0] = 898.4, 6.7, 60.5 },
	{ [0] = 891.4, 4.8, 60.5 },
	{ [0] = 884, 5.1, 60.5 },
	{ [0] = 876.8, 7.4, 60.5 },
	{ [0] = 869.6, 9.1, 60.8 },
	{ [0] = 862.6, 9.2, 62.6 },
	{ [0] = 857, 8.2, 67 },
	{ [0] = 855.2, 6.6, 72.2 },
	{ [0] = 858, 4.3, 77.4 },
	{ [0] = 864, 2.5, 79.7 },
}) do
	p(Js.unpack(a))
end
curve = THREE.CatmullRomCurve3.new(CP, true, "centripetal")
curve.arcLengthDivisions = 5000
LEN_ = curve:getLength()
M.LEN = LEN_
N = math.floor(LEN_ / 0.5 + 0.5)
DS = LEN_ / N
PT = Js.slice(curve:getSpacedPoints(N), 0, N)
TG = {}
KV = {}
UP = {}
at = function(i)
	return math.fmod(math.fmod(i, N) + N, N)
end
for i = 0, N - 1e-6 do
	Js.push(TG, V3.new():subVectors(PT[at(i + 1)], PT[at(i - 1)]):normalize())
end
for i = 0, N - 1e-6 do
	Js.push(KV, V3.new():subVectors(TG[at(i + 2)], TG[at(i - 2)]):divideScalar(4 * DS))
end
sOf = function(v)
	local b = 0
	local d = 1000000000
	for i = 0, N - 1e-6 do
		local e = PT[i]:distanceToSquared(v)
		if e < d then
			d = e
			b = i
		end
	end
	return b * DS
end
Z = {
	stop = sOf(V3.new(898, Y0 + 1.6, 80)),
	lift = sOf(CP[14]),
	top = sOf(CP[19]),
	low = sOf(CP[25]),
	loop0 = sOf(CP[LA]),
	loop1 = sOf(CP[LB]),
	hill0 = sOf(CP[LB + 2]),
	hill1 = sOf(CP[LB + 7]),
	end0 = sOf(CP[LB + 8]),
	brake = sOf(CP[LEN(CP) - 3]),
}
M.Z = Z
TR = Js.ordered({ s = Z.stop, v = 0, st = "wait", t = 6, brake = 0, by = "" }, "s v st t brake by")
M.TR = TR
slope = function(s)
	return TG[at(math.floor(s / DS + 0.5))].y
end
do
	local c = Js.ordered({ s = Z.stop, v = 0, brake = 0 }, "s v brake")
	local V = Js.fill(Js.Float32Array.new(N), 6)
	do
		for i = 0, 39999 do
			if T(roll(c, 1 / 60)) then
				break
			end
			do
				local _6 = at(math.floor(c.s / DS + 0.5))
				V[_6] = c.v
			end
		end
	end
	for i = 1, N - 1e-6 do
		if V[i] == 6 then
			V[i] = V[i - 1]
		end
	end
	local U = Js.map(PT, function(_, i)
		local s = i * DS
		local a = KV[i]:clone():multiplyScalar(V[i] ^ 2)
		if not (s > Z.loop0 - 1 and s < Z.loop1 + 1) then
			a.y = 0
		end
		a.y += g
		return a:addScaledVector(TG[i], -a:dot(TG[i])):normalize()
	end)
	for k = 0, 2 do
		U = Js.map(U, function(_, i)
			local a = V3.new()
			for j = -5, 5 do
				a:add(U[at(i + j)])
			end
			return a:addScaledVector(TG[i], -a:dot(TG[i])):normalize()
		end)
	end
	Js.push(UP, Js.unpack(U))
end
here = function()
	return { p = V3.new(), t = V3.new(), u = V3.new(), r = V3.new() }
end
M.here = here
h0 = here()
h1 = here()
h2 = here()
force = function(s, v)
	local q = 0
	for j = -4, 4 do
		local i = at(math.floor(s / DS + 0.5) + j)
		q += (KV[i]:dot(UP[i]) * v * v + g * UP[i].y) / g
	end
	return q / 9
end
M.force = force
do
	local b = Builder.new()
	local c1 = PAL.cream
	local c2 = PAL.coral
	local A = here()
	local B = here()
	local rail = function(o, x, y)
		return { [0] = o.p.x + o.r.x * x + o.u.x * y, o.p.y + o.r.y * x + o.u.y * y, o.p.z + o.r.z * x + o.u.z * y }
	end
	local s = 0
	while s < LEN_ do
		local i = at(math.floor(s / DS + 0.5))
		local k = KV[i]:length()
		local st = math.min(LEN_ - s, clamp(0.42 / math.max(k, 0.02) ^ 0.55, 1.1, 3.4))
		track(s, A)
		track(s + st, B)
		for _, x in OF({ [0] = -0.45, 0.45 }) do
			b:rod(Js.unpack(Js.cat({ [0] = c1 }, rail(A, x, -0.1), rail(B, x, -0.1), { [0] = 0.09, 5 })))
		end
		b:rod(Js.unpack(Js.cat({ [0] = c2 }, rail(A, 0, -0.48), rail(B, 0, -0.48), { [0] = 0.16, 6 })))
		b:rod(Js.unpack(Js.cat({ [0] = c2 }, rail(A, -0.45, -0.12), rail(A, 0, -0.48), { [0] = 0.05, 4 })))
			:rod(Js.unpack(Js.cat({ [0] = c2 }, rail(A, 0.45, -0.12), rail(A, 0, -0.48), { [0] = 0.05, 4 })))
		s += st
	end
	local low = function(x, z, y)
		return Js.some(PT, function(q)
			return abs(q.x - x) < 1.9 and abs(q.z - z) < 1.9 and q.y < y - 1.6
		end)
	end
	for s = 3, LEN_ - 1e-6, 7.5 do
		track(s, A)
		if s > Z.loop0 - 1 and s < Z.loop1 + 2 and A.p.y > Y0 + 5 then
			continue
		end
		local y = A.p.y - 0.55
		if y - Y0 < 0.6 or T(low(A.p.x, A.p.z, A.p.y)) then
			continue
		end
		local side = if A.r.y > 0.25 then -1 else if A.r.y < -0.25 then 1 else 0
		local x = A.p.x + A.r.x * side * 1.5
		local z = A.p.z + A.r.z * side * 1.5
		b:cyl(PAL.teal, x, (Y0 + y) / 2, z, 0.2, y - Y0, 0, 0, 0, 8):cyl(PAL.cream, x, Y0 + 0.1, z, 0.5, 0.3, 0, 0, 0, 8)
		if side ~= 0 then
			b:rod(PAL.teal, x, y, z, A.p.x, A.p.y - 0.5, A.p.z, 0.16, 6)
		end
		if y - Y0 > 14 then
			for _, e in OF({ [0] = -1, 1 }) do
				b:rod(PAL.teal, x, y - 1, z, x, Y0, z + e * (y - Y0) * 0.16, 0.13, 6)
			end
		end
		addBox(x, z, 0.22, 0.22, Y0 - 1, y)
	end
	do
		track((Z.loop0 + Z.loop1) / 2, A)
		for _, e in OF({ [0] = -1, 1 }) do
			b:rod(PAL.teal, A.p.x, A.p.y + 0.5, A.p.z + e * 0.3, A.p.x + e * 1.5, Y0, A.p.z + e * 9, 0.24, 8)
		end
	end
	local a = CP[14]
	local e = CP[18]
	local L = e.x - a.x
	local H = e.y - a.y
	addRamp((a.x + e.x) / 2, a.z - 1.75, math.pi / 2, L, 1.5, H, 1, a.y - 0.35)
	addBox(e.x + 4.2, a.z - 1.75, 4.2, 0.75, e.y - 0.7, e.y - 0.35)
	do
		local w = 7.4
		local q = a.y - 0.35 - Y0
		local t = math.atan2(q, w)
		addRamp(a.x - w / 2, a.z - 1.75, math.pi / 2, w, 1.5, q, 1, Y0)
		b:box(PAL.steel, a.x - w / 2, Y0 + q / 2 - 0.05, a.z - 1.75, hyp(w, q), 0.1, 1.5, 0, 0, t)
			:rod(PAL.dark, a.x - 0.2, Y0, a.z - 1.1, a.x - 0.2, Y0 + q, a.z - 1.1, 0.07, 5)
			:rod(PAL.dark, a.x - 0.2, Y0, a.z - 2.4, a.x - 0.2, Y0 + q, a.z - 2.4, 0.07, 5)
	end
	for i = 0, 63 do
		local u = (i + 0.5) / 64
		b:box(if math.fmod(i, 2) ~= 0 then PAL.steel else 0x9aa2b5, a.x + L * u, a.y - 0.4 + H * u, a.z - 1.75, L / 64 * 0.92, 0.08, 1.5, 0, 0, 0)
	end
	b:box(PAL.steel, e.x + 4.2, e.y - 0.42, a.z - 1.75, 8.4, 0.12, 1.5)
	for _, z in OF({ [0] = -2.45 }) do
		b:rod(PAL.mustard, a.x, a.y + 0.65, a.z + z, e.x, e.y + 0.65, a.z + z, 0.05, 5):rod(PAL.mustard, e.x, e.y + 0.65, a.z + z, e.x + 8.4, e.y + 0.65, a.z + z, 0.05, 5)
		for i = 0, 16 do
			b:rod(PAL.mustard, a.x + L * i / 16, a.y - 0.4 + H * i / 16, a.z + z, a.x + L * i / 16, a.y + 0.65 + H * i / 16, a.z + z, 0.035, 4)
		end
		addBox(e.x + 4.2, a.z + z, 4.2, 0.05, e.y - 0.4, e.y + 0.7)
	end
	b:box(PAL.cream, 886, Y0 + 0.7, 83.2, 34, 1.4, 4.4):box(PAL.mustard, 886, Y0 + 1.41, 81.15, 34, 0.03, 0.3):box(PAL.cream, 886, Y0 + 0.7, 77.4, 34, 1.4, 2.4)
	addBox(886, 83.2, 17, 2.2, Y0 - 1, Y0 + 1.4)
	addBox(886, 77.4, 17, 1.2, Y0 - 1, Y0 + 1.4)
	for _, i in OF({ [0] = 0, 1, 2 }) do
		b:box(PAL.pave, 888, Y0 + 1.05 - i * 0.35, 85.8 + i * 0.7, 6, 0.7 - 0, 0.7)
		addBox(888, 85.8 + i * 0.7, 3, 0.35, Y0 - 1, Y0 + 1.4 - i * 0.35)
	end
	b:prism(PAL.coral, { [0] = { [0] = -6.2, 0 }, { [0] = 0, 2 }, { [0] = 6.2, 0 } }, 36, 886, Y0 + 5.6, 80.4)
	for _, x in OF({ [0] = 870, 881, 891, 902 }) do
		for _, z in OF({ [0] = 76.6, 85 }) do
			b:box(PAL.white, x, Y0 + 3.5, z, 0.3, 4.4, 0.3)
		end
	end
	b:box(PAL.blue, 905.4, Y0 + 2.3, 83.6, 2.2, 2, 2):box(PAL.glass, 904.25, Y0 + 2.7, 83.6, 0.06, 1, 1.6)
	local sg = sign("THE COMET", 12, 2.6, "#1f4fa3", "map")
	sg.position:set(886, Y0 + 7.4, 86.9)
	scene:add(sg, b:mesh(matS, "map"))
end
SHELL = function(i)
	local b = Builder.new():box(PAL.coral, 0, 0.22, 0, 1.24, 0.3, 2.3):box(PAL.mustard, 0, 0.39, 0, 1.28, 0.07, 2.34):box(PAL.dark, 0, 0.05, 0, 0.9, 0.16, 2)
	for _, s in OF({ [0] = -1, 1 }) do
		b:box(PAL.coral, s * 0.59, 0.56, -0.1, 0.08, 0.42, 2)
			:cyl(PAL.ink, s * 0.5, -0.04, 0.75, 0.13, 0.12, 0, 0, math.pi / 2, 8)
			:cyl(PAL.ink, s * 0.5, -0.04, -0.75, 0.13, 0.12, 0, 0, math.pi / 2, 8)
			:box(PAL.blue, s * 0.3, 0.66, -0.7, 0.46, 0.5, 0.1)
	end
	if i == 0 then
		b:ball(PAL.coral, 0, 0.34, 1.35, 0.6, 0.36, 0.7, 2):ball(PAL.cream, 0, 0.44, 1.62, 0.3, 0.2, 0.5, 2):cone(PAL.mustard, 0, 0.42, 2.1, 0.1, 0.5, 6, math.pi / 2, 0, 0)
	end
	return b:mesh()
end
BAR = function()
	local m = Builder.new()
	for _, s in OF({ [0] = -1, 1 }) do
		m:rod(PAL.steel, s * 0.3, 0, 0, s * 0.3, 0.18, 0.52, 0.035, 5):rod(PAL.mustard, s * 0.52, 0.18, 0.52, s * 0.1, 0.18, 0.52, 0.05, 6)
	end
	return m:mesh()
end
CARS = Js.map({ [0] = 0, 1, 2, 3 }, function(i)
	local f = THREE.Group.new()
	local body = SHELL(i)
	local bar = BAR()
	local left = doll(Builder.new(), ({ [0] = PAL.teal, PAL.plum, PAL.mustard, PAL.blue })[i], 0.3, 0.3, -0.42, math.fmod(i, 2)):mesh()
	local right = doll(Builder.new(), ({ [0] = PAL.cream, PAL.red, PAL.teal, PAL.pale })[i], -0.3, 0.3, -0.42, math.fmod(i, 2)):mesh()
	bar.position:set(0, 0.52, -0.42)
	f:add(body, bar, left, right)
	f.matrixAutoUpdate = false
	scene:add(f)
	return { f = f, bar = bar, left = left, right = right, open = 0 }
end)
M.CARS = CARS
place3 = function()
	return Js.forEach(CARS, function(c, i)
		track(TR.s - i * 2.62, h0)
		c.f.matrix:makeBasis(h0.r, h0.u, h0.t):setPosition(h0.p)
		c.f.matrixWorldNeedsUpdate = true
		c.bar.rotation.x = -c.open * 1.5
	end)
end
M.place3 = place3
camOn = function(o, back, up, side, ahead, dt, fov, k, s)
	if k == nil then
		k = 9
	end
	if s == nil then
		s = nil
	end
	if T(SP.cam) and not T(SP.cam.dir) then
		SP.cam = nil
	end
	local V
	do
		if SP.cam == nil then
			SP.cam = { eye = V3.new(), look = V3.new(), up = V3.new(0, 1, 0), dir = V3.new(0, 0, 1), fov = 62, el = 0, yaw = 0, fresh = true }
		end
		V = SP.cam
	end
	if s ~= nil then
		track(s - back, h1)
		v0:copy(h1.p):addScaledVector(h1.u, up):addScaledVector(h1.r, side)
		track(s + ahead, h2)
	else
		v0:copy(o.p):addScaledVector(o.t, -back):addScaledVector(o.u, up):addScaledVector(o.r, side)
	end
	if T(V.fresh) then
		V.eye:copy(v0)
	else
		V.eye:lerp(v0, 1 - math.exp(-k * 3 * dt))
	end
	if s ~= nil then
		v1:copy(h2.p):addScaledVector(h2.u, 0.9):sub(V.eye):normalize()
	else
		v1:copy(o.p):addScaledVector(o.t, ahead):addScaledVector(o.u, 1):sub(V.eye):normalize()
	end
	local U = if s ~= nil then h1.u else o.u
	if T(V.fresh) then
		V.dir:copy(v1)
		V.up:copy(U)
	else
		V.dir:lerp(v1, 1 - math.exp(-k * dt)):normalize()
		V.up:lerp(U, 1 - math.exp(-k * dt)):normalize()
	end
	V.fresh = false
	V.fov = damp(V.fov, fov, 3, dt)
	V.look:copy(o.p)
	V.hide = false
	return V
end
M.camOn = camOn
THRILL = {
	[0] = {
		[0] = "The drop",
		function()
			return Z.top + 5
		end,
		function()
			return Z.low
		end,
	},
	{
		[0] = "The loop",
		function()
			return Z.loop0
		end,
		function()
			return Z.loop1
		end,
	},
	{
		[0] = "The hill",
		function()
			return Z.hill0
		end,
		function()
			return Z.hill1
		end,
	},
	{
		[0] = "The last turn",
		function()
			return Z.end0 + 6
		end,
		function()
			return Z.brake
		end,
	},
}
OUT = { [0] = 896, 88.6, 0, Y0 }
hands = function(dt, G1)
	local long = K("fair", "stomach", 2)
	local on = if T(I.b.now) then not T(S_.weak) else I.b.now
	S_.arm = clamp(S_.arm + (if T(on) then -dt / (3.1 * long) * (1 + math.max(0, G1 - 2) * 0.35) else dt / 3))
	if (S_.arm or NAN) <= 0 then
		S_.weak = true
	end
	if (S_.arm or NAN) > 0.35 then
		S_.weak = false
	end
	S_.up = on
	ease(you, if T(on) then UPSIT else SIT, dt, 8)
	SP.meter = { v = S_.arm, zone = { [0] = 0, 0 } }
	return on
end
KINDS.comet = {
	start = function()
		if not T(fee(4)) then
			return
		end
		play("comet", "The Comet", OUT, { arm = 1, ev = -1, got = 0, eyes = false, on = 0, off = 0, top = 0 })
		Js.Object.assign(TR, { s = Z.stop, v = 0, st = "load", t = 0, by = "you" })
		you.j = Js.cat(SIT)
		G.say("Bar down, arms in. Hold Hands up when it counts, but your arms get tired.")
	end,
	step = function(dt)
		S_.t += dt
		local c = CARS[0]
		local G1 = force(TR.s - 1, TR.v)
		if T(I.hit.eyes) then
			S_.eyes = not T(S_.eyes)
			SP.cam = nil
			G.sfx("tick")
		end
		for _, q in OF(CARS) do
			q.open = damp(q.open, if (S_.t or NAN) < 0.9 then 1 else 0, 7, dt)
		end
		if TR.st == "load" and (S_.t or NAN) > 2 then
			TR.st = "go"
			TR.v = 1
			G.sfx("whoosh")
		end
		if T(I.hit.skip) and TR.st == "go" and (TR.s or NAN) > (Z.stop or NAN) and (TR.s or NAN) < Z.lift + 40 then
			TR.s = Z.lift + 40
			TR.v = 5.6
		end
		if TR.st == "go" then
			local was = TR.s
			local done = roll(TR, dt)
			if (TR.s or NAN) > (Z.lift or NAN) and (TR.s or NAN) < (Z.top or NAN) and math.floor(TR.s / 1.2) ~= math.floor(was / 1.2) then
				G.sfx("clank")
			end
			S_.top = math.max(S_.top, TR.v)
			S_.g = math.max(if S_.g ~= nil then S_.g else 0, G1)
			local up = hands(dt, G1)
			local e = Js.findIndex(THRILL, function(q)
				return (TR.s or NAN) > q[1]() and (TR.s or NAN) < q[2]()
			end)
			if e ~= S_.ev then
				if (S_.ev or NAN) >= 0 and (S_.on or NAN) > (S_.on + S_.off) * 0.7 then
					S_.got += 1
					gain("fair", 3, { [0] = S(THRILL[S_.ev][0]) .. ", hands up" })
					G.sfx("chime")
				end
				if e >= 0 then
					S_.off = 0
					S_.on = 0
					if e < 2 then
						G.sfx("scream")
					end
				end
				S_.ev = e
			end
			if e >= 0 then
				if T(up) then
					S_.on += dt
				else
					S_.off += dt
				end
			end
			G.shake = math.max(G.shake, clamp(TR.v / 26) * 0.05)
			if T(done) then
				return KINDS.comet.over()
			end
		else
			ease(you, SIT, dt)
		end
		place3()
		c.right.visible = false
		sit(c.f.matrix, -0.3, -0.13, -0.42)
		track(TR.s, h0)
		if T(S_.eyes) then
			local V = camOn(h0, 0.5, 1.28, -0.3, 9, dt, 82, 14)
			V.eye:copy(h0.p):addScaledVector(h0.t, -0.3):addScaledVector(h0.u, 1.25):addScaledVector(h0.r, -0.3)
			V.hide = true
		else
			camOn(h0, 4.6, 2.75, 0, 6, dt, 62 + TR.v * 0.5, 12, TR.s)
		end
		SP.num = math.floor(TR.v * 3.6 + 0.5)
		SP.unit = "km/h"
		SP.sub = if TR.st == "load"
			then "Bars down"
			else if (TR.s or NAN) < (Z.lift or NAN)
				then "Leaving the station"
				else if (TR.s or NAN) < (Z.top or NAN) then S(math.floor(h0.p.y - Y0 + 0.5)) .. " m up" else Js.toFixed(G1, 1) .. " g"
		if T(S_.got) then
			Js.push(SP.rows, "Hands up: " .. S(S_.got) .. " of 4")
		end
	end,
	over = function()
		local n = S_.got
		local fast = math.floor(S_.top * 3.6 + 0.5)
		local G1 = S_.g
		save.stat.comet = (if save.stat.comet ~= nil then save.stat.comet else 0) + 1
		gain("fair", 4)
		finish()
		G.big(if n == 4 then "Hands up all the way!" else "What a ride!", S(fast) .. " km/h, " .. Js.toFixed(G1, 1) .. " g" .. (if T(n) then ", hands up for " .. S(n) .. " of 4" else "") .. ".")
		G.sfx("win")
	end,
	pads = function(add)
		if TR.st == "go" then
			add("now", "Hands up", "Space", "main big" .. (if T(S_.up) then " lit" else ""))
			if (TR.s or NAN) < Z.lift + 34 then
				add("skip", "Skip ahead", "KeyE")
			end
		end
		add("eyes", if T(S_.eyes) then "Outside view" else "Your eyes", "KeyV")
	end,
	stop = function()
		CARS[0].right.visible = true
		Js.Object.assign(TR, { st = if TR.s == Z.stop then "wait" else "go", t = 8, by = "" })
	end,
}
WH = { x = 862, y = Y0 + 20.6, z = 164, r = 17.4, a = 0, n = 12 }
wheel = THREE.Group.new()
do
	local b = Builder.new()
	local r, n
	do
		r = WH.r
		n = WH.n
	end
	for _, z in OF({ [0] = -1.5, 1.5 }) do
		for i = 0, 23 do
			local a = i / 24 * 6.283
			local e = (i + 1) / 24 * 6.283
			b:rod(PAL.white, cos(a) * r, sin(a) * r, z, cos(e) * r, sin(e) * r, z, 0.14, 6):rod(PAL.pale, cos(a) * r * 0.55, sin(a) * r * 0.55, z, cos(e) * r * 0.55, sin(e) * r * 0.55, z, 0.09, 5)
			if math.fmod(i, 2) == 0 then
				b:rod(PAL.white, 0, 0, z * 0.7, cos(a) * r, sin(a) * r, z, 0.09, 5)
			end
			b:ball(if math.fmod(i, 2) ~= 0 then PAL.mustard else PAL.coral, cos(a) * r, sin(a) * r, z * 1.12, 0.22)
		end
	end
	for i = 0, n - 1e-6 do
		local a = i / n * 6.283
		b:rod(PAL.dark, cos(a) * r, sin(a) * r, -1.5, cos(a) * r, sin(a) * r, 1.5, 0.08, 6)
	end
	b:cyl(PAL.coral, 0, 0, 0, 1.5, 4, math.pi / 2, 0, 0, 16):cyl(PAL.mustard, 0, 0, 2.05, 0.9, 0.2, math.pi / 2, 0, 0, 14)
	wheel:add(b:mesh())
	wheel.position:set(WH.x, WH.y, WH.z)
	scene:add(wheel)
	local f = Builder.new()
	for _, z in OF({ [0] = -2.7, 2.7 }) do
		for _, s in OF({ [0] = -1, 1 }) do
			f:rod(PAL.blue, WH.x, WH.y, WH.z + z, WH.x + s * 8.4, Y0, WH.z + z * 1.5, 0.34, 8)
		end
	end
	f:box(PAL.cream, WH.x, Y0 + 0.3, WH.z - 3.6, 9, 0.6, 3):box(PAL.cream, WH.x, Y0 + 0.2, WH.z, 20, 0.4, 5)
	addBox(WH.x, WH.z - 3.6, 4.5, 1.5, Y0 - 1, Y0 + 0.6)
	addBox(WH.x, WH.z, 10, 2.5, Y0 - 1, Y0 + 0.4)
	scene:add(f:mesh())
end
inst = function(b, n)
	local m = THREE.InstancedMesh.new(b:build(), mat, n)
	m.castShadow = true
	m.frustumCulled = false
	scene:add(m)
	return m
end
HUE = { [0] = PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.plum, PAL.cream }
pod = inst(
	Builder.new()
		:box(0xffffff, 0, -1.95, 0, 1.9, 0.12, 1.7)
		:box(0xffffff, 0, -1.55, 0.82, 1.9, 0.7, 0.08)
		:box(0xffffff, 0, -1.55, -0.82, 1.9, 0.7, 0.08)
		:box(0xffffff, 0.92, -1.55, 0, 0.08, 0.7, 1.7)
		:box(0xffffff, -0.92, -1.55, 0, 0.08, 0.7, 1.7)
		:cone(0xffffff, 0, -0.12, 0, 1.4, 0.55, 8)
		:box(PAL.wood, 0, -1.62, -0.5, 1.6, 0.1, 0.5)
		:rod(PAL.dark, 0.85, -1.3, 0.75, 0.85, -0.35, 0.75, 0.04, 4)
		:rod(PAL.dark, -0.85, -1.3, 0.75, -0.85, -0.35, 0.75, 0.04, 4)
		:rod(PAL.dark, 0.85, -1.3, -0.75, 0.85, -0.35, -0.75, 0.04, 4)
		:rod(PAL.dark, -0.85, -1.3, -0.75, -0.85, -0.35, -0.75, 0.04, 4),
	12
)
podD = inst(doll(doll(Builder.new(), PAL.teal, 0.4, -1.6, -0.45), PAL.red, -0.4, -1.6, -0.45, true), 12)
for i = 0, 11 do
	pod:setColorAt(i, col:set(HUE[math.fmod(i, 6)]))
end
seat = -1
podAt = function(i)
	local a = WH.a + i / 12 * 6.283
	return { [0] = WH.x + cos(a) * WH.r, WH.y + sin(a) * WH.r, WH.z }
end
KINDS.wheel = {
	start = function()
		if not T(fee(3)) then
			return
		end
		local b = 0
		local m = 9
		for i = 0, 11 do
			local e = abs(wrap(WH.a + i / 12 * 6.283 + math.pi / 2))
			if e < m then
				m = e
				b = i
			end
		end
		WH.a -= wrap(WH.a + b / 12 * 6.283 + math.pi / 2)
		seat = b
		play("wheel", "Big wheel", { [0] = 862, 157, math.pi, Y0 })
		you.j = Js.cat(SIT)
		G.cam.yaw = math.pi
		G.say("One turn, 38 m to the top. Drag to look around.")
	end,
	step = function(dt)
		S_.t += dt
		local x, y, z
		do
			local _7 = podAt(seat)
			x = _7[0]
			y = _7[1]
			z = _7[2]
		end
		ease(you, if math.fmod(S_.t, 11) > 8 then UPSIT else SIT, dt, 5)
		sit(M_(x, y, z, math.pi), 0.4, -2.05, -0.45)
		SP.view = { x = x, y = y - 1.2, z = z, yaw = math.pi, d = 5.4, h = 0.9, pit = 0, k = 0, fov = 66 }
		local h = y - 2 - Y0
		SP.num = math.max(0, math.floor(h + 0.5))
		SP.unit = "m up"
		SP.sub = "Drag to look around"
		if not T(S_.top) and h > 35.6 then
			S_.top = 1
			gain("fair", 4, { [0] = "Top of the wheel" })
			G.sfx("chime")
		end
		if (S_.t or NAN) > 6.283 / 0.105 then
			gain("fair", 2)
			finish()
			G.say("Mind the step.")
		end
	end,
	pads = function() end,
	stop = function()
		seat = -1
	end,
}
DT = Js.ordered({ x = 958, z = 163, h = 46, y = 0, v = 0, st = "wait", t = 3 }, "x z h y v st t")
ringCar = THREE.Group.new()
dropD = {}
do
	local b = Builder.new()
	local x, z
	do
		x = DT.x
		z = DT.z
	end
	for _, s in OF({ [0] = -1, 1 }) do
		for _, t in OF({ [0] = -1, 1 }) do
			b:box(PAL.blue, x + s * 0.8, Y0 + 26, z + t * 0.8, 0.3, 52, 0.3)
		end
	end
	for h = 1, 51 - 1e-6, 3.4 do
		local s = if math.fmod(math.floor(h / 3.4 + 0.5), 2) ~= 0 then 1 else -1
		for _, _8 in OF({ [0] = { [0] = 1, 0 }, { [0] = -1, 0 }, { [0] = 0, 1 }, { [0] = 0, -1 } }) do
			local p = _8[0]
			local q = _8[1]
			b:rod(
				PAL.pale,
				x + (if T(p) then p * 0.8 else s * 0.8),
				Y0 + h,
				z + (if T(q) then q * 0.8 else s * 0.8),
				x + (if T(p) then p * 0.8 else -s * 0.8),
				Y0 + h + 3.4,
				z + (if T(q) then q * 0.8 else -s * 0.8),
				0.07,
				4
			)
		end
	end
	b:cyl(PAL.coral, x, Y0 + 52.6, z, 2, 1.4, 0, 0, 0, 12):cone(PAL.mustard, x, Y0 + 55, z, 2, 3.4, 12):cyl(PAL.cream, x, Y0 + 0.25, z, 5.4, 0.5, 0, 0, 0, 20)
	W.addCyl(x, z, 5.4, Y0 - 1, Y0 + 0.5)
	addBox(x, z, 1, 1, Y0, Y0 + 53)
	scene:add(b:mesh())
	local c = Builder.new()
	for i = 0, 11 do
		local a = i / 12 * 6.283
		local e = (i + 1) / 12 * 6.283
		c:rod(PAL.coral, cos(a) * 1.75, 0.5, sin(a) * 1.75, cos(e) * 1.75, 0.5, sin(e) * 1.75, 0.22, 6):rod(PAL.mustard, cos(a) * 1.75, 1.6, sin(a) * 1.75, cos(e) * 1.75, 1.6, sin(e) * 1.75, 0.12, 5)
	end
	for i = 0, 7 do
		local a = i / 8 * 6.283
		c:box(PAL.dark, sin(a) * 2.2, 0.42, cos(a) * 2.2, 0.5, 0.12, 0.5, 0, a, 0):box(PAL.dark, sin(a) * 1.98, 1, cos(a) * 1.98, 0.5, 1.1, 0.1, 0, a, 0)
		if i ~= 0 then
			local d = doll(Builder.new(), HUE[math.fmod(i, 6)], 0, 0, 0, math.fmod(i, 3) == 0):mesh()
			d.position:set(sin(a) * 2.24, 0.5, cos(a) * 2.24)
			d.rotation.y = a
			ringCar:add(d)
		else
			local d = doll(Builder.new(), PAL.teal, 0, 0, 0, true):mesh()
			d.position:set(0, 0.5, 2.24)
			ringCar:add(d)
			Js.push(dropD, d)
		end
	end
	ringCar:add(c:mesh())
	ringCar.position:set(x, Y0, z)
	ringCar.rotation.y = -math.pi * 0.75
	scene:add(ringCar)
end
KINDS.drop = {
	start = function()
		if not T(fee(4)) then
			return
		end
		play("drop", "Star Drop", { [0] = 953, 150, math.pi, Y0 }, { arm = 1, on = 0, off = 0, got = 0 })
		Js.Object.assign(DT, { y = 0, v = 0, st = "wait", t = 1.6 })
		you.j = Js.cat(SIT)
		G.cam.yaw = ringCar.rotation.y + math.pi - 0.7
		G.say("46 m up, then straight down. You won’t know when.")
	end,
	step = function(dt)
		S_.t += dt
		local done = if T(S_.go) then DT.st == "wait" else S_.go
		if DT.st ~= "wait" then
			S_.go = true
		end
		local G1 = if DT.st == "drop" then 0 else if DT.st == "slow" then 3 else 1
		local up = hands(dt, G1)
		if DT.st == "drop" then
			if T(up) then
				S_.on += dt
			else
				S_.off += dt
			end
			S_.v = math.max(if S_.v ~= nil then S_.v else 0, -DT.v)
			G.shake = math.max(G.shake, 0.05)
		elseif DT.st == "slow" and not T(S_.said) then
			S_.said = 1
			if (S_.on or NAN) > S_.off * 2 then
				S_.got = 1
				gain("fair", 4, { [0] = "The drop, hands up" })
				G.sfx("chime")
			end
		end
		ringCar:updateMatrixWorld(true)
		sit(ringCar.matrixWorld, 0, 0, 2.24)
		local a = ringCar.rotation.y
		S_.pit = damp(if S_.pit ~= nil then S_.pit else 0.1, 0.1 + clamp(DT.y / 46) * 0.72, 1.6, dt)
		SP.view = { x = P.x, y = P.y, z = P.z, yaw = a + math.pi - 0.7, d = 6.4, h = 0.9, pit = S_.pit, k = 3, fov = 64 + clamp(-DT.v / 25) * 14 }
		SP.num = math.floor(DT.y + 0.5)
		SP.unit = "m up"
		SP.sub = if DT.st == "top" then "Any moment now…" else if DT.st == "drop" then S(math.floor(-DT.v * 3.6 + 0.5)) .. " km/h" else if DT.st == "slow" then "Magnetic brakes" else "Hold on"
		if T(done) then
			local v = math.floor((if S_.v ~= nil then S_.v else 0) * 3.6 + 0.5)
			local n = S_.got
			gain("fair", 3)
			finish()
			G.big(if T(n) then "Hands up, all the way down!" else "Still in one piece?", S(v) .. " km/h, straight down.")
			G.sfx("win")
		end
	end,
	pads = function(add)
		add("now", "Hands up", "Space", "main big" .. (if T(S_.up) then " lit" else ""))
	end,
	stop = function()
		DT.st = if DT.y > 0 then "slow" else "wait"
		DT.t = 5
	end,
}
CA = { x = 905, z = 113, r = 5, a = 0, w = 0.62, ding = 0 }
spin = THREE.Group.new()
do
	local b = Builder.new()
	local c = Builder.new()
	local x, z
	do
		x = CA.x
		z = CA.z
	end
	c:cyl(PAL.cream, x, Y0 + 0.2, z, 7, 0.4, 0, 0, 0, 28)
	W.addCyl(x, z, 7, Y0 - 1, Y0 + 0.4)
	addBox(x, z, 1.5, 1.5, Y0, Y0 + 5)
	b:cyl(PAL.wood, 0, 0.5, 0, 6.5, 0.22, 0, 0, 0, 28):cyl(PAL.coral, 0, 2.6, 0, 1.5, 4.2, 0, 0, 0, 12)
	for i = 0, 11 do
		local a = i / 12 * 6.283
		b:box(PAL.glass, sin(a) * 1.5, 2.6, cos(a) * 1.5, 0.6, 2.2, 0.06, 0, a, 0):box(PAL.mustard, sin(a) * 1.52, 3.9, cos(a) * 1.52, 0.72, 0.14, 0.06, 0, a, 0):rod(
			PAL.mustard,
			sin(a) * (if math.fmod(i, 2) ~= 0 then 3.6 else 5.4),
			0.6,
			cos(a) * (if math.fmod(i, 2) ~= 0 then 3.6 else 5.4),
			sin(a) * (if math.fmod(i, 2) ~= 0 then 3.6 else 5.4),
			4.6,
			cos(a) * (if math.fmod(i, 2) ~= 0 then 3.6 else 5.4),
			0.05,
			6
		)
	end
	local n = 16
	for i = 0, n - 1e-6 do
		local a = i / n * 6.283
		local e = (i + 1) / n * 6.283
		local k = if math.fmod(i, 2) ~= 0 then PAL.coral else PAL.cream
		local A = { [0] = sin(a) * 7, 4.7, cos(a) * 7 }
		local E = { [0] = sin(e) * 7, 4.7, cos(e) * 7 }
		local T_ = { [0] = 0, 7.4, 0 }
		local a1 = { [0] = A[0], 4.1, A[2] }
		local e1 = { [0] = E[0], 4.1, E[2] }
		b:tri(A, E, T_, k)
			:tri(E, A, { [0] = 0, 4.72, 0 }, PAL.cream)
			:quad(a1, e1, E, A, if math.fmod(i, 2) ~= 0 then PAL.mustard else PAL.blue)
			:quad(e1, a1, A, E, PAL.cream)
			:ball(PAL.mustard, A[0], 4.1, A[2], 0.14)
	end
	b:ball(PAL.mustard, 0, 7.6, 0, 0.35)
	spin:add(b:mesh())
	spin.position:set(x, Y0, z)
	scene:add(spin)
	c:rod(PAL.dark, x - 8.1, Y0, z + 1.6, x - 8.1, Y0 + 2.6, z + 1.6, 0.08)
		:rod(PAL.dark, x - 8.1, Y0 + 2.6, z + 1.6, x - 6.9, Y0 + 2.5, z + 1.6, 0.06)
		:box(PAL.blue, x - 6.8, Y0 + 2.5, z + 1.6, 0.5, 0.3, 0.3)
	scene:add(c:mesh())
end
brass = THREE.Mesh.new(THREE.TorusGeometry.new(0.13, 0.035, 6, 14), mat:clone())
brass.material.vertexColors = false
brass.position:set(CA.x - 6.4, Y0 + 2.42, CA.z + 1.6)
scene:add(brass)
horse = Builder.new()
	:ball(0xffffff, 0, 1, 0, 0.24, 0.27, 0.55, 2)
	:ball(0xffffff, 0, 1.02, 0.42, 0.22, 0.25, 0.28, 2)
	:rod(0xffffff, 0, 1.1, 0.5, 0, 1.6, 0.78, 0.13, 7)
	:rod(0xffffff, 0, 1.62, 0.74, 0, 1.44, 1.08, 0.1, 7)
	:cone(0xffffff, 0.06, 1.78, 0.74, 0.04, 0.14, 5)
	:cone(0xffffff, -0.06, 1.78, 0.74, 0.04, 0.14, 5)
	:box(PAL.red, 0, 1.24, -0.02, 0.36, 0.1, 0.5)
	:box(PAL.mustard, 0, 1.17, -0.02, 0.5, 0.05, 0.56)
	:rod(PAL.plum, 0, 1.2, 0.42, 0, 1.75, 0.66, 0.06, 5)
	:rod(PAL.plum, 0, 1.15, -0.5, 0, 0.75, -0.75, 0.06, 5)
for _, _9 in OF({ [0] = { [0] = 1, 1, 0.3 }, { [0] = -1, 1, -0.1 }, { [0] = 1, -1, 0.2 }, { [0] = -1, -1, -0.25 } }) do
	local s = _9[0]
	local f = _9[1]
	local k = _9[2]
	horse
		:rod(0xffffff, s * 0.13, 0.9, f * 0.36, s * 0.13, 0.5, f * 0.36 + k, 0.06, 5)
		:rod(0xffffff, s * 0.13, 0.5, f * 0.36 + k, s * 0.13, 0.16, f * 0.36 + k * 0.2, 0.045, 5)
		:box(PAL.ink, s * 0.13, 0.12, f * 0.36 + k * 0.2, 0.09, 0.08, 0.12)
end
herd = inst(horse, 12)
herdD = inst(doll(Builder.new(), PAL.teal, 0, 1.05, -0.05), 12)
for i = 0, 11 do
	herd:setColorAt(i, col:set(({ [0] = 0xffffff, 0xf2d8b0, 0xb98a5a, 0x6b4a3a, 0xf6b8b0, 0xbfe0ea })[math.fmod(i * 5, 6)]))
end
MINE = 2
horseAt = function(i)
	local a = CA.a + i / 12 * 6.283
	local r = if math.fmod(i, 2) ~= 0 then 3.6 else 5.4
	return { [0] = CA.x + sin(a) * r, Y0 + 0.55 + (0.5 + 0.5 * sin(CA.a * 4.2 + i * 1.9)) * 0.5, CA.z + cos(a) * r, a + math.pi / 2, a }
end
REACH = math.atan2(-6.4, 1.6)
KINDS.horse = {
	start = function()
		if not T(fee(2)) then
			return
		end
		play("horse", "Carousel", { [0] = 905, 121.5, math.pi, Y0 }, { n = 0, got = 0, brass = 0, gold = 1 + math.floor(R() * 5), miss = 0, left = 5 })
		CA.a = REACH - MINE / 12 * 6.283 - 4.2
		you.j = Js.cat(RIDE)
		G.cam.yaw = 0
		G.say("Lean out and grab a ring each time you pass the post. One of the five is brass.")
	end,
	step = function(dt)
		S_.t += dt
		local x, y, z, yaw, a
		do
			local _10 = horseAt(MINE)
			x = _10[0]
			y = _10[1]
			z = _10[2]
			yaw = _10[3]
			a = _10[4]
		end
		local off = wrap(a - REACH)
		local t = -off / CA.w
		if off < -0.9 and S_.fresh ~= S_.n then
			S_.fresh = S_.n
			S_.tried = false
			S_.ringed = false
		end
		S_.grab = math.max(0, (if S_.grab ~= nil then S_.grab else 0) - dt)
		if T(I.hit.now) and not T(S_.tried) and off > -1 then
			S_.tried = true
			S_.grab = 0.5
			local ok = abs(t) < 0.13 * K("fair", "ring", 1.6) * lv(1.4, 1, 0.75)
			if ok then
				S_.got += 1
				S_.ringed = true
				local b = S_.n + 1 == S_.gold
				if b then
					S_.brass = 1
					G.big("The brass ring!", "That’s the one everybody wants.")
					G.sfx("win")
					gain("fair", 6, { [0] = "Brass ring" })
				else
					G.sfx("coin")
					gain("fair", 1.5, { [0] = "Iron ring" })
				end
			else
				G.sfx("tick")
				G.say(if t > 0 then "Too early." else "Too late.")
			end
		end
		if S_.was ~= nil and (S_.was or NAN) < 0 and off >= 0 and off < 1 then
			S_.pass = true
		end
		if T(S_.pass) and off > 0.35 then
			S_.pass = false
			S_.n += 1
			if (S_.n or NAN) >= 5 then
				S_["end"] = 1.6
			end
		end
		S_.was = off
		do
			local _11 = T(S_["end"])
			if _11 then
				S_["end"] -= dt
				_11 = S_["end"] <= 0
			end
			if _11 then
				local n = S_.got
				local w = win(n + S_.brass * 5)
				save.stat.brass = (if save.stat.brass ~= nil then save.stat.brass else 0) + S_.brass
				local b = S_.brass
				finish()
				G.big(
					if T(b) then "You got the brass ring!" else if T(n) then S(n) .. " " .. (if n == 1 then "ring" else "rings") else "No rings this time",
					if T(w) then S(w) .. " prize " .. (if w == 1 then "ticket" else "tickets") .. " for the prize booth." else "Tap Grab just as the post reaches you."
				)
				return
			end
		end
		ease(you, RIDE, dt)
		if (S_.grab or NAN) > 0 then
			you.j[11] = damp(you.j[11], -1.5, 30, dt)
			you.j[12] = damp(you.j[12], -1.25, 30, dt)
			you.j[13] = damp(you.j[13], -0.1, 30, dt)
		end
		sit(M_(x, y, z, yaw), 0, 0.38, -0.05)
		brass.material.color:set(if S_.n + 1 == S_.gold then 0xf7bd3f else 0x8d93a3)
		brass.visible = not T(S_.ringed)
		SP.view = { x = x, y = y + 1, z = z, yaw = yaw + 0.55, d = 3.7, h = 0.8, pit = 0.02, k = 5, fov = 62 }
		if off > -1 and off < 0.3 then
			SP.meter = { v = clamp(1 + off / 1), zone = { [0] = 0.9, 1.1 } }
		end
		SP.num = S(math.min(5, S_.n + 1)) .. "/5"
		SP.unit = "rings"
		SP.sub = if S_.n + 1 == S_.gold and off > -2.4 then "It’s the brass one!" else "Tap Grab at the post"
		if T(S_.got) then
			Js.push(SP.rows, "Caught " .. S(S_.got))
		end
	end,
	pads = function(add)
		add("now", "Grab", "Space", "main big")
	end,
	stop = function()
		brass.visible = true
		brass.material.color:set(0xf7bd3f)
	end,
}
brass.material.color:set(0xf7bd3f)
DG = { x = 915, z = 166, hx = 14, hz = 9.4 }
do
	local b = Builder.new()
	local x, z, hx, hz
	do
		x = DG.x
		z = DG.z
		hx = DG.hx
		hz = DG.hz
	end
	b:box(0x4a5273, x, Y0 + 0.1, z, hx * 2 + 1.6, 0.2, hz * 2 + 1.6)
	addBox(x, z, hx + 0.8, hz + 0.8, Y0 - 1, Y0 + 0.2)
	for _, _12 in OF({
		[0] = { [0] = 0, hz + 0.55, hx * 2 + 1.6, 0.5 },
		{ [0] = hx + 0.55, 0, 0.5, hz * 2 + 1.6 },
		{ [0] = -hx - 0.55, 0, 0.5, hz * 2 + 1.6 },
		{ [0] = -hx * 0.62, -hz - 0.55, hx * 0.76 + 0.8, 0.5 },
		{ [0] = hx * 0.62, -hz - 0.55, hx * 0.76 + 0.8, 0.5 },
	}) do
		local a = _12[0]
		local c = _12[1]
		local w = _12[2]
		local d = _12[3]
		b:box(PAL.ink, x + a, Y0 + 0.45, z + c, w, 0.5, d):box(PAL.coral, x + a, Y0 + 0.74, z + c, w, 0.1, d)
		addBox(x + a, z + c, w / 2, d / 2, Y0, Y0 + 0.8)
	end
	for _, s in OF({ [0] = -1, 0, 1 }) do
		for _, t in OF({ [0] = -1, 1 }) do
			b:box(PAL.white, x + s * (hx + 0.5), Y0 + 2.4, z + t * (hz + 0.5), 0.3, 4.4, 0.3)
		end
	end
	b:box(PAL.teal, x, Y0 + 4.8, z, hx * 2 + 3, 0.4, hz * 2 + 3):box(PAL.cream, x, Y0 + 5.1, z, hx * 2 + 1.4, 0.3, hz * 2 + 1.4)
	for i = 0, 13 do
		b:ball(if math.fmod(i, 2) ~= 0 then PAL.mustard else PAL.coral, x - hx - 1 + i * (hx * 2 + 2) / 13, Y0 + 4.8, z - hz - 1.55, 0.2)
	end
	scene:add(b:mesh(matS, "map"))
	local s = sign("BUMPER CARS", 11, 2.1, "#e0563f", "map")
	s.position:set(x, Y0 + 6.3, z - hz - 1.4)
	s.rotation.y = math.pi
	scene:add(s)
end
bum = inst(
	Builder.new()
		:cyl(PAL.ink, 0, 0.32, 0, 0.92, 0.24, 0, 0, 0, 16)
		:cyl(0xffffff, 0, 0.55, 0, 0.76, 0.34, 0, 0, 0, 14)
		:ball(0xffffff, 0, 0.58, 0.45, 0.5, 0.3, 0.5, 2)
		:box(PAL.dark, 0, 0.8, -0.42, 0.7, 0.55, 0.14)
		:rod(PAL.steel, 0, 0.8, -0.6, 0, 4.4, -0.72, 0.03, 5)
		:cyl(PAL.dark, 0, 0.92, 0.28, 0.17, 0.04, 0.9, 0, 0, 10),
	8
)
bumD = inst(doll(Builder.new(), PAL.teal, 0, 0.45, -0.16), 8)
FL = Js.Array.from({ length = 8 }, function(_, i)
	return { x = 0, z = 0, yaw = 0, v = 0, vx = 0, vz = 0, i = i, t = R() * 4, hit = 0, turn = 0 }
end)
lineUp = function()
	return Js.forEach(FL, function(c, i)
		return Js.Object.assign(c, { x = DG.x - 10.5 + math.fmod(i, 4) * 7, z = DG.z + (if (i or NAN) < 4 then -5 else 5), yaw = if (i or NAN) < 4 then 0 else math.pi, vx = 0, vz = 0, hit = 0 })
	end)
end
lineUp()
for i = 0, 7 do
	bum:setColorAt(i, col:set(({ [0] = PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.plum, PAL.red, 0x8fd17a, PAL.cream })[i]))
end
KINDS.bumper = {
	start = function()
		if not T(fee(3)) then
			return
		end
		play("bumper", "Bumper cars", { [0] = 915, 151.5, 0, Y0 }, { pts = 0, n = 0, took = 0, left = 60, cd = 3 })
		lineUp()
		you.j = Js.cat(SIT)
		G.cam.yaw = 0
		G.say("Hit them with your front bumper. Side and back hits are worth 2, big ones 3.")
	end,
	step = function(dt)
		S_.t += dt
		if (S_.cd or NAN) > 0 then
			local c = math.ceil(S_.cd)
			S_.cd -= dt
			if math.ceil(S_.cd) ~= c then
				G.sfx(if (S_.cd or NAN) > 0 then "tick2" else "whistle")
			end
		else
			S_.left -= dt
		end
		bumpers(dt, (S_.cd or NAN) <= 0, (S_.cd or NAN) <= 0)
		if (S_.cd or NAN) > 0 then
			bumD:setMatrixAt(0, nil_)
		end
		local c = FL[0]
		ease(you, SIT, dt)
		you.j[3] = c.turn * 0.1
		sit(M_(c.x, Y0 + 0.2, c.z, c.yaw), 0, 0.08, -0.12)
		G.yaw = c.yaw
		SP.view = { x = c.x, y = Y0 + 0.2, z = c.z, yaw = c.yaw, d = 6.4, h = 1.7, pit = 0.16, k = 3, fov = 66 }
		SP.num = if (S_.cd or NAN) > 0 then math.ceil(S_.cd) else S_.pts
		SP.unit = if (S_.cd or NAN) > 0 then "" else if S_.pts == 1 then "point" else "points"
		SP.sub = S(math.max(0, math.ceil(S_.left))) .. " s left"
		if T(S_.took) then
			Js.push(SP.rows, "Hit " .. S(S_.took) .. " " .. (if S_.took == 1 then "time" else "times"))
		end
		if (S_.left or NAN) <= 0 then
			local n = S_.pts
			local best = n > (if save.best.bumper ~= nil then save.best.bumper else 0)
			local w = win(if n >= 24 then 4 else if n >= 16 then 3 else if n >= 9 then 2 else if n >= 4 then 1 else 0)
			save.best.bumper = math.max(n, if save.best.bumper ~= nil then save.best.bumper else 0)
			do
				if G.scored ~= nil then
					G.scored("bumper", n)
				end
			end
			gain("fair", 3 + n * 0.3)
			finish()
			G.big(
				S(n) .. " " .. (if n == 1 then "point" else "points"),
				(if best and T(n) then "Your best yet! " else "") .. (if T(w) then S(w) .. " prize " .. (if w == 1 then "ticket" else "tickets") .. "." else "Back up and take a run at them.")
			)
			G.sfx(if T(w) then "win" else "chime")
		end
	end,
	pads = function() end,
	stop = function() end,
}
BINS = {
	[0] = { [0] = 850, 119.6 },
	{ [0] = 872, 106.4 },
	{ [0] = 897, 98 },
	{ [0] = 922, 106.6 },
	{ [0] = 944, 119.6 },
	{ [0] = 974, 106.4 },
	{ [0] = 887, 126 },
	{ [0] = 902, 143.6 },
	{ [0] = 934, 141.6 },
	{ [0] = 870, 143.4 },
	{ [0] = 951, 144 },
}
M.BINS = BINS
booth = function(b, x, z, w, c1, title, bg, yaw)
	if yaw == nil then
		yaw = math.pi
	end
	local s = if T(yaw) then -1 else 1
	b:box(PAL.cream, x, Y0 + 0.55, z + s * 1.5, w, 1.1, 0.5):box(c1, x, Y0 + 1.13, z + s * 1.5, w + 0.2, 0.08, 0.7):box(c1, x, Y0 + 1.7, z - s * 1.6, w, 3.4, 0.16)
	for _, e in OF({ [0] = -1, 1 }) do
		b:box(PAL.white, x + e * w / 2, Y0 + 1.75, z + s * 1.6, 0.16, 3.5, 0.16):box(c1, x + e * w / 2, Y0 + 1.2, z, 0.12, 2.4, 3.2)
	end
	local n = math.floor(w / 0.9 + 0.5)
	for i = 0, n - 1e-6 do
		b:box(if math.fmod(i, 2) ~= 0 then PAL.cream else c1, x - w / 2 + (i + 0.5) * w / n, Y0 + 3.55, z + s * 0.3, w / n, 0.1, 4.4, s * 0.16, 0, 0)
	end
	addBox(x, z + s * 1.5, w / 2, 0.3, Y0 - 1, Y0 + 1.15)
	addBox(x, z - s * 1.6, w / 2, 0.12, Y0 - 1, Y0 + 3.4)
	for _, e in OF({ [0] = -1, 1 }) do
		addBox(x + e * w / 2, z, 0.1, 1.7, Y0 - 1, Y0 + 2.4)
	end
	local g1 = sign(title, math.min(w, 5.6), 1, bg, "map")
	g1.position:set(x, Y0 + 4.2, z + s * 2.4)
	g1.rotation.y = yaw
	scene:add(g1)
end
M.booth = booth
do
	local b = Builder.new()
	local T0 = { [0] = FUN.x0 + 2, 113 }
	for _, s in OF({ [0] = -1, 1 }) do
		b:box(PAL.coral, T0[0], Y0 + 3.4, T0[1] + s * 7.4, 2.2, 6.8, 2.2):cone(PAL.mustard, T0[0], Y0 + 8.2, T0[1] + s * 7.4, 1.8, 2.8, 8):ball(PAL.cream, T0[0], Y0 + 9.8, T0[1] + s * 7.4, 0.3)
		addBox(T0[0], T0[1] + s * 7.4, 1.1, 1.1, Y0 - 1, Y0 + 7)
		b:box(PAL.blue, FUN.x1 - 2, Y0 + 2.4, 113 + s * 6.6, 1.2, 4.8, 1.2)
		addBox(FUN.x1 - 2, 113 + s * 6.6, 0.6, 0.6, Y0 - 1, Y0 + 5)
	end
	b:box(PAL.blue, T0[0], Y0 + 6, T0[1], 0.8, 1.8, 12.8):box(PAL.blue, FUN.x1 - 2, Y0 + 5, 113, 0.6, 1.2, 12.4)
	for _, _13 in OF({ [0] = { [0] = T0[0] - 0.5, -math.pi / 2 }, { [0] = FUN.x1 - 1.6, math.pi / 2 } }) do
		local x = _13[0]
		local r = _13[1]
		local s = sign("COMET PARK", 11, if r < 0 then 1.7 else 1.1, "#1f4fa3", "#f7d774", "map")
		s.position:set(x, Y0 + (if r < 0 then 6 else 5), 113)
		s.rotation.y = r
		scene:add(s)
	end
	local fence = function(x0, z0, x1, z1)
		local L = hyp(x1 - x0, z1 - z0)
		local n = math.floor(L / 3 + 0.5)
		local al = abs(x1 - x0) > abs(z1 - z0)
		b:box(PAL.white, (x0 + x1) / 2, Y0 + 1, (z0 + z1) / 2, if al then L else 0.08, 0.1, if al then 0.08 else L)
			:box(PAL.white, (x0 + x1) / 2, Y0 + 0.5, (z0 + z1) / 2, if al then L else 0.08, 0.1, if al then 0.08 else L)
		for i = 0, n do
			b:box(if math.fmod(i, 4) ~= 0 then PAL.white else PAL.coral, lerp(x0, x1, i / n), Y0 + 0.6, lerp(z0, z1, i / n), 0.14, 1.2, 0.14)
		end
		addBox((x0 + x1) / 2, (z0 + z1) / 2, if al then L / 2 else 0.1, if al then 0.1 else L / 2, Y0 - 1, Y0 + 1.1)
	end
	local x0, z0, x1, z1
	do
		x0 = FUN.x0
		z0 = FUN.z0
		x1 = FUN.x1
		z1 = FUN.z1
	end
	fence(x0, z0, x1, z0)
	fence(x0, z1, x1, z1)
	fence(x0, z0, x0, 104.5)
	fence(x0, 121.5, x0, z1)
	fence(x1, z0, x1, 106)
	fence(x1, 120, x1, z1)
	booth(b, 844, 124, 5, PAL.blue, "TICKETS", "#1f4fa3")
	booth(b, 936, 99, 7, PAL.red, "SNACK BAR", "#d93a30", 0)
	booth(b, 927, 131, 6, PAL.plum, "PRIZES", "#7c4c7d")
	booth(b, 893, 131, 6, PAL.teal, "KNOCK ’EM DOWN", "#36a398")
	booth(b, 910, 131, 6, PAL.mustard, "WHACK-A-MOLE", "#c98a12")
	b:box(0x9a6238, 953, Y0 + 1.6, 97, 7, 3.2, 5)
		:prism(PAL.teal, { [0] = { [0] = -3.2, 0 }, { [0] = 0, 1.8 }, { [0] = 3.2, 0 } }, 8, 953, Y0 + 3.2, 97)
		:box(PAL.dark, 953, Y0 + 1.1, 99.55, 1.2, 2.2, 0.1)
		:box(PAL.glass, 950.8, Y0 + 1.8, 99.55, 1.3, 1, 0.1)
		:box(PAL.glass, 955.2, Y0 + 1.8, 99.55, 1.3, 1, 0.1)
	addBox(953, 97, 3.5, 2.5, Y0 - 1, Y0 + 4.6)
	do
		local s = sign("CREW HUT", 4.4, 1, "#36a398", "map")
		s.position:set(953, Y0 + 2.95, 99.72)
		scene:add(s)
	end
	for _, _14 in OF({
		[0] = { [0] = 852, 107.6, 0 },
		{ [0] = 866, 107.6, 0 },
		{ [0] = 925, 119, math.pi },
		{ [0] = 968, 119, math.pi },
		{ [0] = 884, 143, math.pi },
		{ [0] = 946, 143.5, math.pi },
		{ [0] = 874, 119, math.pi },
		{ [0] = 968, 107.6, 0 },
	}) do
		local x = _14[0]
		local z = _14[1]
		local a = _14[2]
		local s = if T(a) then -1 else 1
		b:box(PAL.wood, x, Y0 + 0.48, z, 2.2, 0.1, 0.6)
			:box(PAL.wood, x, Y0 + 0.9, z - s * 0.3, 2.2, 0.4, 0.08)
			:box(PAL.dark, x - 0.9, Y0 + 0.24, z, 0.1, 0.48, 0.5)
			:box(PAL.dark, x + 0.9, Y0 + 0.24, z, 0.1, 0.48, 0.5)
	end
	for _, _15 in OF(BINS) do
		local x = _15[0]
		local z = _15[1]
		b:cyl(if PAL.green ~= nil then PAL.green else 0x4d9a57, x, Y0 + 0.5, z, 0.34, 1, 0, 0, 0, 10):cyl(PAL.dark, x, Y0 + 1.03, z, 0.37, 0.1, 0, 0, 0, 10)
	end
	for i = 0, 16 do
		for _, z in OF({ [0] = 105.6, 120.6 }) do
			local x = 842 + i * 8.6
			if abs(x - 905) < 19 or x > FUN.x1 - 4 or z < 110 and x > 868 and x < 908 or z < 110 and x > 922 and x < 965 then
				continue
			end
			b:rod(PAL.dark, x, Y0, z, x, Y0 + 4.4, z, 0.07, 6):ball(PAL.cream, x, Y0 + 4.6, z, 0.32, 0.32, 0.32, 1)
			local c = HUE[math.fmod(i, 6)]
			b:tri({ [0] = x, Y0 + 4.1, z }, { [0] = x + 1.1, Y0 + 3.8, z }, { [0] = x, Y0 + 3.4, z }, c):tri({ [0] = x, Y0 + 4.1, z }, { [0] = x, Y0 + 3.4, z }, { [0] = x + 1.1, Y0 + 3.8, z }, c)
		end
	end
	for _, _16 in OF({
		[0] = { [0] = "BIG WHEEL", 862, Y0 + 3.4, 158.6, 5, math.pi, "#e0563f" },
		{ [0] = "STAR DROP", 953.6, Y0 + 3.2, 155, 5, math.pi, "#7c4c7d" },
		{ [0] = "CAROUSEL", 905, Y0 + 3.6, 121, 4.6, 0, "#e0563f" },
	}) do
		local t = _16[0]
		local x = _16[1]
		local y = _16[2]
		local z = _16[3]
		local w1 = _16[4]
		local r = _16[5]
		local bg = _16[6]
		local s = sign(t, w1, 1.1, bg, "map")
		s.position:set(x, y, z)
		s.rotation.y = r
		scene:add(s)
		for _, e in OF({ [0] = -1, 1 }) do
			b:rod(PAL.dark, x + e * w1 * 0.45 * cos(r), Y0, z, x + e * w1 * 0.45 * cos(r), y, z, 0.06, 5)
		end
	end
	do
		local q = Builder.new()
		local f = function(x0, z0, x1, z1, y)
			if y == nil then
				y = 0
			end
			return q:box(0xe3d8c6, (x0 + x1) / 2, Y0 - 0.06 + y, (z0 + z1) / 2, x1 - x0, 0.2, z1 - z0)
		end
		f(811, 107, 1022, 119)
		f(872, 88, 904, 107)
		f(872, 119, 948, 141.4)
		f(852, 141.4, 972, 152)
		f(926, 92, 962, 107)
		q:cyl(0xf0dcae, 905, Y0 - 0.05, 113, 12, 0.24, 0, 0, 0, 32):cyl(0xe3d8c6, 862, Y0 - 0.06, 160, 15, 0.2, 0, 0, 0, 28):cyl(0xe3d8c6, 958, Y0 - 0.06, 162, 14, 0.2, 0, 0, 0, 28)
		for i = 0, 21 do
			local x = 816 + i * 9.6
			if abs(x - 905) > 13 then
				q:box(0xd2c4ae, x, Y0 - 0.05, 113, 0.16, 0.2, 12)
			end
		end
		local o = q:mesh(matS, false, true, "map")
		scene:add(o)
	end
	scene:add(b:mesh(matS, "map"))
end
NODE = {
	[0] = { [0] = 838, 113 },
	{ [0] = 860, 111 },
	{ [0] = 880, 115 },
	{ [0] = 886, 100 },
	{ [0] = 888, 90 },
	{ [0] = 893, 122 },
	{ [0] = 905, 124 },
	{ [0] = 918, 122 },
	{ [0] = 930, 111 },
	{ [0] = 940, 104 },
	{ [0] = 953, 103 },
	{ [0] = 962, 113 },
	{ [0] = 980, 113 },
	{ [0] = 893, 127 },
	{ [0] = 910, 127 },
	{ [0] = 927, 127 },
	{ [0] = 880, 138 },
	{ [0] = 862, 150 },
	{ [0] = 880, 146 },
	{ [0] = 915, 147 },
	{ [0] = 940, 146 },
	{ [0] = 953, 149 },
	{ [0] = 866, 118 },
}
EDGE = {
	[0] = { [0] = 0, 1 },
	{ [0] = 1, 2 },
	{ [0] = 1, 22 },
	{ [0] = 22, 2 },
	{ [0] = 2, 3 },
	{ [0] = 3, 4 },
	{ [0] = 2, 5 },
	{ [0] = 5, 6 },
	{ [0] = 6, 7 },
	{ [0] = 7, 8 },
	{ [0] = 8, 9 },
	{ [0] = 9, 10 },
	{ [0] = 10, 11 },
	{ [0] = 8, 11 },
	{ [0] = 11, 12 },
	{ [0] = 5, 13 },
	{ [0] = 6, 14 },
	{ [0] = 7, 15 },
	{ [0] = 13, 14 },
	{ [0] = 14, 15 },
	{ [0] = 13, 16 },
	{ [0] = 16, 18 },
	{ [0] = 16, 17 },
	{ [0] = 17, 18 },
	{ [0] = 18, 19 },
	{ [0] = 19, 20 },
	{ [0] = 20, 21 },
	{ [0] = 15, 20 },
}
NEXT = Js.map(NODE, function(_, i)
	return Js.map(
		Js.filter(EDGE, function(e)
			return Js.includes(e, i)
		end),
		function(e)
			return if e[0] == i then e[1] else e[0]
		end
	)
end)
guests = Js.Array.from({ length = 20 }, function(_, i)
	local n = math.floor(R() * LEN(NODE))
	local o = {
		st = -1,
		x = NODE[n][0] + (R() - 0.5) * 3,
		z = NODE[n][1] + (R() - 0.5) * 3,
		y = Y0,
		yaw = R() * 6,
		show = 1,
		at = n,
		to = NEXT[n][0],
		wait = R() * 9,
		v = 0.9 + R() * 0.6,
		ox = (R() - 0.5) * 3.4,
		oz = (R() - 0.5) * 3.4,
		i = i,
	}
	Js.push(people, o)
	return o
end)
M.guests = guests
for _, _17 in OF({
	[0] = { [0] = 844, 124.6, math.pi },
	{ [0] = 936, 98.4, 0 },
	{ [0] = 927, 131.6, math.pi },
	{ [0] = 905.4, 86.3, -2.4 },
	{ [0] = 866, 157.4, math.pi },
	{ [0] = 948, 153, math.pi },
	{ [0] = 903, 154, math.pi },
	{ [0] = 898.5, 121.4, 0.3 },
	{ [0] = 951.2, 100.6, 0.2 },
}) do
	local x = _17[0]
	local z = _17[1]
	local yaw = _17[2]
	Js.push(people, { st = -1, x = x, z = z, y = Y0, yaw = yaw, show = 1 })
end
note = 0
TUNE = { [0] = 0, 4, 7, 4, 0, 4, 7, 4, 2, 5, 9, 5, 2, 5, 9, 5, 4, 7, 12, 7, 4, 7, 12, 7, 5, 9, 11, 9, 7, 4, 2, 0 }
Js.push(extra, function()
	if hyp(P.x - 908, P.z - 110) > 1100 and G.mode ~= "title" then
		return
	end
	wheel.rotation.z = WH.a
	do
		for i = 0, 11 do
			local x, y, z
			do
				local _18 = podAt(i)
				x = _18[0]
				y = _18[1]
				z = _18[2]
			end
			pod:setMatrixAt(i, M_(x, y, z, math.pi, 0, sin(G.t * 0.9 + i * 2) * 0.035))
			podD:setMatrixAt(i, if i == seat or math.fmod(i, 5) == 4 then nil_ else m1)
		end
	end
	podD.instanceMatrix.needsUpdate = true
	pod.instanceMatrix.needsUpdate = true
	spin.rotation.y = CA.a
	local on = if T(SP.on) then SP.kind == "horse" else SP.on
	do
		for i = 0, 11 do
			local x, y, z, yaw
			do
				local _19 = horseAt(i)
				x = _19[0]
				y = _19[1]
				z = _19[2]
				yaw = _19[3]
			end
			herd:setMatrixAt(i, M_(x, y, z, yaw))
			herdD:setMatrixAt(i, if T(on) and i == MINE or math.fmod(i, 3) == 1 then nil_ else m1)
		end
	end
	herdD.instanceMatrix.needsUpdate = true
	herd.instanceMatrix.needsUpdate = true
	brass.rotation.y = 0
	ringCar.position.y = Y0 + DT.y
	dropD[0].visible = not (T(SP.on) and SP.kind == "drop")
end)
ride = function(x, z, r, label, k)
	return Js.push(spots, {
		x = x,
		z = z,
		y = Y0,
		r = r,
		label = label,
		on = function()
			return not T(SP.on) and not T(G.testing) and not T(J.on)
		end,
		go = function()
			return KINDS[k].start()
		end,
	})
end
ride(888, 88.6, 4, "Ride the Comet", "comet")
ride(862, 157, 4.4, "Ride the big wheel", "wheel")
ride(953, 151.6, 4.4, "Ride the Star Drop", "drop")
ride(905, 121.8, 3.4, "Ride the carousel", "horse")
ride(915, 153, 4.6, "Drive a bumper car", "bumper")
return M
