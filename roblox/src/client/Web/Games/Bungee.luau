--!nocheck
-- Bungee jumping
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local NAN, T, LEN, OF, S = Js.NAN, Js.T, Js.LEN, Js.OF, Js.S
local W_sport = require(Web.Games.Sport)
local W_play = require(Web.Player)
local W_sky = require(Web.Games.Sky)
local W_water = require(Web.Games.Water)
local W_jobs = require(Web.Jobs)
local W_tests = require(Web.Tests)
local PAL, G, sin, cos, SP, P, PIER, V3 = W_sport.PAL, W_sport.G, W_sport.sin, W_sport.cos, W_sport.SP, W_sport.P, W_water.PIER, W_sport.V3
local clamp, I, abs, R, save, lerp, damp, K = W_sport.clamp, W_sport.I, W_sport.abs, W_sport.R, W_sport.save, W_sport.lerp, W_sport.damp, W_sport.K
local scene, TEST, Builder, fig, THREE, W, rider, O = W_sport.scene, W_tests.T, W_sport.Builder, W_sport.fig, W_sport.THREE, W_sport.W, W_sport.rider, W_sport.O
local finish, wrap, gain, has, lv, hyp, ath, act = W_sport.finish, W_sport.wrap, W_sport.gain, W_sport.has, W_sport.lv, W_sport.hyp, W_sport.ath, W_sport.act
local sign, sstep, begin, mat, dampAngle, windAt, spots, puff = W_sport.sign, W_sport.sstep, W_sport.begin, W_sport.mat, W_sport.dampAngle, W_sport.windAt, W_sport.spots, W_sport.puff
local live, drawCrew, GAMES, eye, people, BAG, stow, extra = W_sport.live, W_sport.drawCrew, W_sport.GAMES, W_sport.eye, W_play.people, W_sky.BAG, W_sky.stow, W_sky.extra
local JOBS, J, shift = W_jobs.JOBS, W_jobs.J, W_jobs.shift
local M = {}
local S_, T_, SEA, SITES, B, exam, addBox, GORGE, raft, cordM, master, rel
local NC, BASE, g, bells, CR, air, pts, TIP, f0, foot, me, ringY
local site, rope, up, ease, HANG, w, leap, fall, G1, guess, depth, POSE
local e1, ring, open, heightAt, groundAt, CORDS, deepest, cuffs, body, q4, Y, cord
local weigh, LINES, start, tips, near, look, fly, home, crewDraw, WISH, CHECKS, bunch
local check, nextUp, own, cls, you, them, m4, s1, caught, water, closeness, score
local over, lower, count, hud, NAMES, crewShift, crew, rate, span, fit, jump, RECORD
function leap(q, pw, dir)
	if dir == nil then
		dir = 0
	end
	local k, fx, fz, o, t1
	k = K("bungee", "spring", 1.4)
	do
		local _1 = f0(q)
		fx = _1[0]
		fz = _1[1]
	end
	o = (1.2 + 1.7 * pw) * k
	t1 = math.sqrt(2 * q.L / g) + 0.3
	q.v:set(fx * o, (0.7 + 1.6 * pw) * k, fz * o)
	q.spin = if (dir or NAN) < -0.3 then -math.pi / t1 * 1.02 else math.pi / t1 * (if (dir or NAN) > 0.3 then 1.75 else 0.95)
	q.from = q.th
	q.t = 0
	q.g = 0
end
M.leap = leap
function fall(q, dt, pose, sx, sy, ghost)
	if pose == nil then
		pose = 0
	end
	if sx == nil then
		sx = 0
	end
	if sy == nil then
		sy = 0
	end
	local s, C, v, fx, fz, S_, D, d, x, out, cd, dr
	s = q.s
	C = q.C
	v = q.v
	do
		local _2 = f0(q)
		fx = _2[0]
		fz = _2[1]
	end
	q.t += dt
	S_ = sin(q.th)
	D = cos(q.th)
	up:set(S_ * fx, D, S_ * fz)
	rel:set(s.ax - C.x + up.x * HANG, s.ay - C.y + up.y * HANG, s.az - C.z + up.z * HANG)
	d = rel:length()
	rel:divideScalar(if d ~= 0 then d else 1)
	q.d = d
	x = (d - q.L) / q.L
	out = -v:dot(rel)
	q.T = if x > 0 then q.EA * x * lerp(0.74, 1, clamp(out / 1.6 + 0.5)) / q.kg else 0
	q.g = math.max(if q.g ~= nil then q.g else 0, q.T / g)
	cd = ({ [0] = 0.0033, 0.0033 - 0.0014 * K("bungee", "brake", 1.8), 0.0033 + 0.0019 * K("bungee", "brake", 1.8) })[if pose == 1 then 1 else if pose == -1 then 2 else 0]
	if T(ghost) then
		air:copy(v)
	else
		windAt(C.x, C.y, C.z, w)
		air:set(v.x - w.x * 0.6, v.y, v.z - w.z * 0.6)
	end
	dr = cd * air:length()
	v.x += (rel.x * q.T - air.x * dr) * dt
	v.y += (rel.y * q.T - g - air.y * dr) * dt
	v.z += (rel.z * q.T - air.z * dr) * dt
	if T(s.water) then
		local u = clamp((SEA - C.y + 0.95) / 1.9)
		if u > 0 then
			local k = 1 / (1 + (0.9 + 0.16 * v:length()) * u * dt)
			v:multiplyScalar(k)
			v.y += u * g * dt
		end
	end
	if (q.T or NAN) > 0 then
		local k = math.exp(-0.45 * dt)
		v.x *= k
		v.z *= k
	end
	C:addScaledVector(v, dt)
	if not T(ghost) and (q.t or NAN) > 0.4 and not T(s.water) and T(W.inside(C.x, C.y, C.z)) then
		C.x -= v.x * dt
		C.z -= v.z * dt
		v.x *= -0.4
		v.z *= -0.4
		G.sfx("bump")
	end
	if (q.T or NAN) > 0.4 then
		local h = rel.x * fx + rel.z * fz
		local a = math.atan2(-h, -rel.y)
		local k = math.min(q.T / g, 1.6)
		q.spin -= sin(wrap(q.th - a)) * 13 * k * dt
		q.spin *= math.exp(-2.6 * k * dt)
		q.tw *= math.exp(-1.1 * k * dt)
		q.w = q.spin
	else
		q.spin += sy * 2.7 * dt
		q.spin *= math.exp(-0.05 * dt)
		q.tw = damp(q.tw, -sx * 5, 2.2, dt)
		local e = wrap(math.pi - q.th)
		if not T(sy) and pose ~= 1 and abs(e) < 1.1 and abs(q.spin) < 3.2 then
			q.spin = damp(q.spin, e * 2, lv(2.4, 1.6, 0.7), dt)
		end
		q.w = q.spin / (if pose == 1 then 0.36 / K("bungee", "tuck", 1.35) else if pose == -1 then 1.2 else 1)
	end
	q.th += q.w * dt
	q.yaw += q.tw * dt
	q.turn += q.tw * dt
	if (q.T or NAN) > 0 and C.y < (q.low or NAN) then
		q.low = C.y
	end
	return q
end
M.fall = fall
function deepest(q, pose)
	if pose == nil then
		pose = 0
	end
	local a
	a = Js.Object.assign(G1, Js.Object.assign({}, q, { C = G1.C:copy(q.C), v = G1.v:copy(q.v) }))
	a.low = 1000000000
	for i = 0, 899 do
		local was = a.C.y
		fall(a, 1 / 60, pose, 0, 0, true)
		if (a.T or NAN) > 0 and a.C.y > was then
			break
		end
	end
	return a.C.y - TIP
end
M.deepest = deepest
function fit(s, c, kg, y)
	local a, b
	do
		local _3 = { [0] = 1, s.y - s.floor }
		a = _3[0]
		b = _3[1]
	end
	for i = 0, 12 do
		local m = (a + b) / 2
		if guess(s, m, c, kg) > (y or NAN) then
			a = m
		else
			b = m
		end
	end
	return math.floor((a + b) * 2 + 0.5) / 4
end
M.fit = fit
function body(q)
	local fx, fz, S_, D
	do
		local _4 = f0(q)
		fx = _4[0]
		fz = _4[1]
	end
	S_ = sin(q.th)
	D = cos(q.th)
	return { [0] = q.C.x - S_ * fx * 0.98, q.C.y - D * 0.98, q.C.z - S_ * fz * 0.98 }
end
function you(q)
	local x, y, z
	do
		local _5 = body(q)
		x = _5[0]
		y = _5[1]
		z = _5[2]
	end
	P:copy(q.C)
	G.yaw = q.yaw
	rider.position:set(x, y, z)
	rider.rotation:set(q.th, q.yaw, 0)
	fig.raw(me.j)
end
function cord(q)
	local s, fx, fz, S_, D, dx, dy, dz, d, L, b, wd
	local r, line, from, thin
	s = q.s
	do
		local _6 = f0(q)
		fx = _6[0]
		fz = _6[1]
	end
	S_ = sin(q.th)
	D = cos(q.th)
	foot:set(q.C.x - S_ * fx * 0.84, q.C.y - D * 0.84, q.C.z - S_ * fz * 0.84)
	dx = foot.x - s.ax
	dy = s.ay - foot.y
	dz = foot.z - s.az
	d = hyp(dx, dy, dz)
	L = math.max(q.L, d)
	b = clamp((L + dy) / 2, 0, L)
	wd = math.min(1.5, L - b, b) + 0.001
	r = math.min(0.5, (L - b) * 0.4)
	line = sstep(0.72, 1, d / q.L)
	for i = 0, NC do
		local u = i / NC * L
		local m = lerp(sstep(b - wd, b + wd, u), i / NC, line)
		local e = u - b
		local soft = if r > 0.02 then r * Js.Math.log(1 + math.exp(2 * e / r)) else math.max(0, 2 * e)
		local y = lerp(s.ay - u + soft, s.ay - dy * i / NC, line)
		pts[i]:set(s.ax + dx * m, math.max(y, if T(s.water) then SEA - 3 else -99), s.az + dz * m)
	end
	pts[NC]:copy(foot)
	do
		local _7 = B.view and B.view.eye
		from = if _7 ~= nil then _7 else eye
	end
	thin = math.max(0.6, math.sqrt(q.L / L))
	for i = 0, NC - 1e-6 do
		e1:subVectors(pts[i + 1], pts[i])
		local l = e1:length()
		q4:setFromUnitVectors(Y, if l > 0.0001 then e1:divideScalar(l) else Y)
		local rad = math.max(0.05 * thin, math.min(60, from:distanceTo(pts[i])) * 0.0021)
		cordM:setMatrixAt(i, m4:compose(pts[i], q4, s1:set(rad, l * 1.03, rad)))
	end
	cordM.instanceMatrix.needsUpdate = true
end
function jump(s, L, again)
	local c, warm
	c = cls(weigh())
	warm = 1 + (R() - 0.5) * lv(0.004, 0.03, 0.06) * K("bungee", "sense", 0.3)
	begin("bungee", "jump", { [0] = 0, 0 }, s.back)
	B.site = s
	B.L[s.id] = L
	Js.Object.assign(SP, { name = s.name })
	Js.Object.assign(S_, {
		kind = "jump",
		st = "ready",
		q = rope(s, L, c, weigh(), warm),
		t = 0,
		cd = 5.4,
		beep = 6,
		pw = 0,
		held = false,
		flips = 0,
		twists = 0,
		clean = 0,
		hits = 0,
		time = "",
		n = 0,
		ph = 0,
		got = false,
		best = "",
		miss = 0,
		lows = 0,
		bottom = false,
		wet = false,
		rung = false,
		rough = false,
		calm = 0,
	})
	start(s)
	G.say(LINES[math.floor(R() * LEN(LINES))])
end
M.jump = jump
function start(s)
	local side
	P:set(s.x, s.y, s.z)
	me.j = Js.cat(POSE.edge)
	G.cam.yaw = s.yaw
	G.cam.pitch = 0.2
	G.cam.free = 0
	B.view = nil
	for _, m in OF(cuffs) do
		m.visible = S_.kind == "jump"
	end
	cordM.visible = true
	fig.helmet.visible = false
	fig.pack.visible = false
	side = { [0] = cos(s.yaw), -sin(s.yaw) }
	Js.Object.assign(master, { x = s.x + side[0] * 1.15 - s.f[0] * 0.5, z = s.z + side[1] * 1.15 - s.f[1] * 0.5, y = s.y - BASE, look = s.yaw - 1.2, yaw = s.yaw - 1.2, act = "", st = "ready" })
	if T(s.raft) then
		raft.position:set(s.raft[0], SEA, s.raft[1])
		raft.rotation.y = 0.5
	end
	raft.visible = not not T(s.raft)
end
function caught(q)
	local turned, first, off, n, tw, who
	turned = q.th - q.from
	first = S_.n == 0
	off = abs(wrap(q.th - math.pi))
	n = math.max(0, math.floor((abs(turned) - (if first then math.pi else 0)) / 6.283 + 0.5))
	tw = math.floor(abs(q.turn) / math.pi + 0.25)
	who = S_.kind == "jump"
	if not who then
		return
	end
	if off > K("bungee", "late", 1.75, 1.35) then
		if n ~= 0 or first then
			G.say("The cord caught you sideways. Finish your turn before it goes tight.")
		end
		G.shake = 0.35
		S_.rough = true
		G.sfx("bump")
	else
		if n ~= 0 then
			S_.flips += n
			gain("bungee", 4 * n, { [0] = (if n == 1 then "Flip" else S(n) .. " flips") })
			G.sfx("chime")
		end
		if tw ~= 0 then
			S_.twists += tw
		end
		if first and off < 0.7 then
			S_.clean = 1
		end
	end
end
function water(q, dt)
	local y, wet
	y = tips(q)
	wet = if T(q.s.water) then y < SEA else q.s.water
	if T(wet) and not T(S_.wet) then
		G.sfx("splash")
		for i = 0, 2 do
			puff(q.C.x, SEA, q.C.z, 9 + 6 * Js.num(q.C.y - 0.9 < SEA), 5, 0.5, 0xd8f4f5)
		end
	end
	S_.wet = wet
	if not T(q.s.water) and not T(S_.rung) and q.s.id == "sky" and abs(y - q.s.goal) < 0.75 and hyp(q.C.x - bells.position.x, q.C.z - bells.position.z) < 5.8 then
		S_.rung = true
		ringY = 1
		G.sfx("chime")
		Js.setTimeout(function()
			return G.sfx("chime")
		end, 160)
	end
end
function score(q)
	local y, s, a, style, nerve
	y = q.low - TIP
	s = q.s
	a = closeness(s, y)
	style = math.min(28, S_.flips * 11 + S_.twists * (if has("bungee", "twist") then 4 else 2)) + S_.clean * 6 - (if T(S_.rough) then 6 else 0)
	do
		local _8 = ({ ["On the count"] = 12, Close = 6 })[S_.time]
		nerve = if _8 ~= nil then _8 else 0
	end
	return { n = math.floor(clamp(a + style + nerve, 0, 100) + 0.5), y = y, a = a }
end
function over()
	local q, s, r, k, best, wet, rang, L, test, tip, t
	q = S_.q
	s = q.s
	r = score(q)
	k = "bung_" .. S(s.id)
	best = (r.n or NAN) > (if save.best[k] ~= nil then save.best[k] else 0)
	wet = if T(s.water) then r.y < SEA + 0.05 else s.water
	rang = not T(s.water) and S_.rung
	save.best[k] = math.max(if save.best[k] ~= nil then save.best[k] else 0, r.n)
	save.stat.bungee = (if save.stat.bungee ~= nil then save.stat.bungee else 0) + 1
	if T(wet) then
		save.stat.touch = (if save.stat.touch ~= nil then save.stat.touch else 0) + 1
	end
	save.best.bungDrop = math.max(if save.best.bungDrop ~= nil then save.best.bungDrop else 0, math.floor(s.y - r.y + 0.5))
	gain("bungee", 5 + r.n * 0.13, { [0] = S(s.name) .. " jump" })
	G.dirty = true
	L = {
		[0] = if T(wet) then if r.y < SEA - 0.75 then "You dunked your head" else "You touched the water" else if T(rang) then "You rang the bell" else "Your fingertips stopped " .. S(depth(s, r.y)),
	}
	if T(S_.flips) then
		Js.push(L, if S_.flips == 1 then "one flip" else S(S_.flips) .. " flips")
	end
	if T(S_.twists) then
		Js.push(L, S(S_.twists) .. " half " .. (if S_.twists == 1 then "twist" else "twists"))
	end
	if S_.time == "On the count" then
		Js.push(L, "right on the count")
	end
	Js.push(L, Js.toFixed(q.g, 1) .. " g at the bottom")
	test = TEST.on == "bungee"
	if test then
		finish()
		G.sfx("chime")
		if (r.a or NAN) >= 45 then
			do
				if G.onDo ~= nil then
					G.onDo("jump")
				end
			end
		else
			S_.retry = true
			do
				if G.onHit ~= nil then
					G.onHit(3, "cord")
				end
			end
		end
		return
	end
	tip = if has("bungee", "bold") and (r.n or NAN) > 70 then math.floor((r.n - 60) * 0.5 + 0.5) else 0
	if tip ~= 0 then
		G.pay(tip)
	end
	do
		if G.scored ~= nil then
			G.scored("bung_" .. S(s.id), r.n)
		end
	end
	t = Js.join(L, ", ") .. "." .. (if tip ~= 0 then " The crowd tips you $" .. S(tip) .. "." else "")
	G.sfx(if best then "win" else "chime")
	finish()
	do
		if G.onJumped ~= nil then
			G.onJumped({ s = s, title = S(r.n) .. " points", text = t, best = best, L = B.L[s.id] })
		end
	end
end
function look(q, dt)
	local V, s, C, fx, fz, ready, off, tilt, u, fast, az, el
	local D, c, d, hy
	do
		if B.view == nil then
			B.view = { eye = V3.new(), look = V3.new(), up = V3.new(0, 1, 0), fov = 62, el = 0, yaw = 0 }
		end
		V = B.view
	end
	s = q.s
	C = q.C
	do
		local _9 = f0(q)
		fx = _9[0]
		fz = _9[1]
	end
	if T(B.eyes) and S_.kind == "jump" then
		local k = clamp((1 - cos(q.th)) / 2)
		local a = lerp(-0.55, 1.2, k)
		local H = { [0] = sin(q.th) * fx, cos(q.th), sin(q.th) * fz }
		local F = { [0] = cos(q.th) * fx, -sin(q.th), cos(q.th) * fz }
		local c = cos(a)
		local n = sin(a)
		if V.dir == nil then
			V.dir = V3.new()
		end
		V.dir:set(F[0] * c + H[0] * n, F[1] * c + H[1] * n, F[2] * c + H[2] * n)
		V.up:set(H[0] * c - F[0] * n, H[1] * c - F[1] * n, H[2] * c - F[2] * n)
		V.eye:set(C.x + H[0] * 0.72, C.y + H[1] * 0.72, C.z + H[2] * 0.72)
		V.fov = 86
		V.hide = true
		V.look:copy(C)
		V.was = true
		return
	end
	V.dir = nil
	V.up:set(0, 1, 0)
	V.hide = false
	ready = S_.st == "ready"
	off = G.cam.yaw - s.yaw
	tilt = G.cam.pitch - 0.2
	u = if ready then 0 else clamp((s.y - C.y) / (s.y - s.floor))
	fast = S_.st == "air" and (q.T or NAN) < 1 and S_.n == 0
	az = s.yaw + off + (if ready then 0.45 else if fast then lerp(0.55, 1.05, u) else 2.55)
	el = clamp((if ready then 0.95 else if fast then lerp(1.02, 0.5, u * u) else -0.16) + tilt, -0.5, 1.45)
	D = (if ready then 4.6 else lerp(5.2, 6.6, u)) * G.cam.zoom
	V.az = if V.az == nil or T(V.was) then az else dampAngle(V.az, az, if fast or ready then 2.6 else 1.3, dt)
	V.e = if V.e == nil or T(V.was) then el else damp(V.e, el, 2.6, dt)
	V.D = if V.D == nil or T(V.was) then D else damp(V.D, D, 2.6, dt)
	V.was = false
	c = cos(V.e)
	d = V.D
	for i = 1, 8 do
		local t = V.D * i / 8
		if T(W.inside(C.x - sin(V.az) * c * t, C.y + sin(V.e) * t + 0.4, C.z - cos(V.az) * c * t)) then
			d = math.max(1.6, t - V.D / 8)
			break
		end
	end
	V.eye:set(C.x - sin(V.az) * c * d, C.y + sin(V.e) * d + 0.3, C.z - cos(V.az) * c * d)
	V.eye.y = math.max(V.eye.y, SEA + 0.5, heightAt(V.eye.x, V.eye.z) + 0.6)
	V.yaw = V.az
	hy = hyp(C.x - V.eye.x, C.z - V.eye.z)
	V.el = math.atan2(C.y - V.eye.y, hy)
	V.fov = damp(V.fov, 60 + clamp(q.v:length() * 0.55, 0, 16), 3, dt)
	V.look:copy(C)
end
function fly(q, dt, pose, sx, sy, a)
	local slack, was
	slack = (q.T or NAN) <= 0
	fall(q, dt, pose, sx, sy)
	water(q, dt)
	was = q.tight
	if (q.T or NAN) > 0.6 and not T(was) and slack == false then
		q.tight = true
		caught(q)
		q.turn = 0
		G.sfx("creak")
	end
	if (q.T or NAN) <= 0 and T(was) then
		q.tight = false
		q.from = q.th
		q.turn = 0
		S_.n += 1
	end
	if (q.T or NAN) > 0.4 and q.v.y > 0 and (S_.vy or NAN) <= 0 then
		S_.lows += 1
		S_.bottom = true
	end
	S_.vy = q.v.y
	ease(
		a,
		if pose == 1
			then "tuck"
			else if pose == -1
				then "spread"
				else if T(q.tight) or S_.n == 0 and (q.d or NAN) > q.L * 0.8 then if (S_.n or NAN) > 1 then "limp" else "reach" else if (S_.n or NAN) > 0 then "swan" else "swan",
		dt,
		if pose == 1 then 14 else 8
	)
	S_.calm = if T(q.tight) and q.v:length() < 2.2 and abs(q.T - g) < 2.4 then (if S_.calm ~= nil then S_.calm else 0) + dt else 0
	if q.v.y < -9 and not T(q.tight) then
		G.shake = math.max(G.shake, 0.02 + clamp(-q.v.y / 40) * 0.05)
	end
end
function lower(q, dt, a)
	local fl, left
	fl = if q.s.id == "own" then nil else if T(q.s.water) then SEA + 0.55 else BASE + 0.9
	fall(q, dt, 0, 0, 0)
	q.v.x *= 1 - 0.8 * dt
	q.v.z *= 1 - 0.8 * dt
	ease(a, "limp", dt, 4)
	if T(q.s.raft) then
		raft.position.x = damp(raft.position.x, q.C.x, 1.4, dt)
		raft.position.z = damp(raft.position.z, q.C.z, 1.4, dt)
	end
	if fl == nil then
		q.L = math.max(3, q.L - 9 * dt)
		return (S_.t or NAN) > 2.2
	end
	left = q.C.y - TIP - fl
	q.L += clamp(left * 1.1, 1.2, 15) * dt
	return left < 0.35 or (S_.t or NAN) > 14
end
function hud(q)
	local s, y
	s = q.s
	y = math.max(0, tips(q) - s.floor)
	if S_.st == "ready" then
		SP.num = count(S_.cd)
		SP.unit = ""
		SP.sub = if (S_.cd or NAN) > 5 then "Hold Jump to crouch, let go on “Go”" else "Jump on “Go”"
	else
		SP.num = math.floor(y + 0.5)
		SP.unit = "m " .. (if T(s.water) then "to the water" else "to the ground")
		SP.sub = if S_.st == "low"
			then "Coming down"
			else if S_.n == 0 and not T(q.tight)
				then S(math.floor(q.v:length() * 3.6 + 0.5)) .. " km/h"
				else (if T(S_.lows) then "Bounce " .. S(S_.lows) else Js.toFixed(math.max(0, q.T / g), 1) .. " g")
	end
	if T(S_.flips) then
		Js.push(SP.rows, if S_.flips == 1 then "One flip" else S(S_.flips) .. " flips")
	end
end
function crewDraw(dt, more)
	if more == nil then
		more = {}
	end
	local y
	master.vz = 0
	master.vx = 0
	y = master.y
	master.y = 0
	live(master, dt)
	master.y = y
	O.z = 0
	O.x = 0
	drawCrew(Js.cat({ [0] = master }, more))
end
function check(p, c, L, fixed)
	local n, lo, hi, y
	do
		local _10 = CORDS[c]
		n = _10[0]
		lo = _10[1]
		hi = _10[2]
	end
	if (p.bad or NAN) >= 0 and not T(fixed:has(p.bad)) then
		return "Stop. " .. S(CHECKS[p.bad][0]) .. ": " .. S(CHECKS[p.bad][2]) .. ". Fix it before anyone jumps."
	end
	if (p.kg or NAN) < lo then
		return "That cord is too strong for " .. S(p.kg) .. " kg. It would stop them too hard."
	end
	if (p.kg or NAN) > hi then
		return "That cord is too weak for " .. S(p.kg) .. " kg. It would stretch too far."
	end
	y = guess(SITES.gorge, L, c, p.kg)
	if y < SEA - 2.4 then
		return "Too long. " .. S(p.name) .. " would go " .. Js.toFixed(SEA - y, 1) .. " m under."
	end
	return nil
end
M.check = check
function crewShift()
	begin("bungee", "crew", { [0] = 0, 0 }, SITES.gorge.back)
	Js.Object.assign(SP, { name = "Jump master" })
	Js.Object.assign(S_, { kind = "crew", list = bunch(4), i = 0, stars = {}, strikes = 0, st = "card", q = nil })
	start(SITES.gorge)
	cordM.visible = false
	rider.visible = false
	nextUp()
end
M.crewShift = crewShift
function nextUp()
	local p
	p = S_.list[S_.i]
	if not T(p) then
		local q = Js.reduce(S_.stars, function(a, b)
			return a + b
		end, 0) / (LEN(S_.stars) * 5)
		local k = S_.strikes
		finish()
		return shift(
			"jumpm",
			clamp(q - k * 0.08),
			math.floor(q * q * 14 + 0.5),
			S(LEN(S_.stars))
				.. " jumpers looked after, "
				.. Js.toFixed(q * 5, 1)
				.. " stars out of 5"
				.. (if T(k) then ", " .. S(k) .. " safety " .. (if k == 1 then "stop" else "stops") else "")
				.. "."
		)
	end
	S_.st = "card"
	S_.a = ath({ id = p.id, shirt = p.shirt, short = 0x35507e, sock = PAL.mustard })
	S_.q = rope(SITES.gorge, 18, 1, p.kg)
	S_.a.j = Js.cat(POSE.edge)
	do
		if G.onRigUp ~= nil then
			G.onRigUp(p, SITES.gorge, function(c, L, fixed)
				local no = check(p, c, L, fixed)
				if T(no) then
					S_.strikes += 1
					G.sfx("bad")
					return no
				end
				S_.q = rope(SITES.gorge, L, c, p.kg, 1 + (R() - 0.5) * 0.012)
				Js.Object.assign(S_, { st = "stand", t = 0, n = 0, lows = 0, vy = 0, bottom = false, calm = 0, wet = false, told = false })
				cordM.visible = true
				return nil
			end, "Jumper " .. S(S_.i + 1) .. " of " .. S(LEN(S_.list)))
		end
	end
end
function crew(dt)
	local p, q, a, Q
	p = S_.list[S_.i]
	q = S_.q
	a = S_.a
	if not T(p) then
		return
	end
	S_.t += dt
	SP.num = S(S_.i + 1) .. "/" .. S(LEN(S_.list))
	SP.unit = "jumpers"
	SP.sub = S(p.name) .. ": “" .. S(WISH[p.wish][0]) .. "”"
	SP.rows = {}
	if S_.st == "stand" then
		ease(a, if (S_.t or NAN) > 1.6 then "crouch" else "edge", dt, 8)
		q.C:set(q.s.x, q.s.y + 0.98, q.s.z)
		if (S_.t or NAN) > 2.1 then
			leap(q, 0.6)
			S_.st = "air"
			S_.t = 0
			G.sfx("whoosh")
			act(master, "cheer", 1.6)
		end
	elseif S_.st == "air" then
		fly(q, dt, 0, 0, 0, a)
		if T(S_.bottom) and not T(S_.told) then
			S_.told = true
			rate(p, q)
		end
		if (S_.lows or NAN) >= 2 or (S_.t or NAN) > 16 or T(I.hit.now) and T(S_.told) then
			S_.told = false
			S_.i += 1
			nextUp()
			if not T(SP.on) then
				return
			end
		end
	end
	if not T(SP.on) then
		return
	end
	Q = S_.q
	them(S_.a, Q)
	P:copy(Q.C)
	rider.visible = false
	if S_.st ~= "card" then
		cord(Q)
	end
	crewDraw(dt, { [0] = S_.a })
	look(Q, dt)
	if T(B.view) then
		B.view.hide = true
	end
end
function rate(p, q)
	local d, s
	d = q.low - TIP - SEA
	s = if p.wish == "touch"
		then if d < -1.1 then 3 else if d < 0.4 then 5 else if d < 1.5 then 4 else if d < 3.5 then 3 else if d < 7 then 2 else 1
		else if p.wish == "dunk"
			then if d < -0.6 and d > -2 then 5 else if d <= -2 then 3 else if d < 0.2 then 4 else if d < 2 then 2 else 1
			else if d < 0 then 2 else if d < 5 then 5 else if d < 9 then 4 else 3
	Js.push(S_.stars, s)
	G.big(
		Js.rep("★", s) .. Js.rep("☆", 5 - s),
		S(p.name)
			.. ": “"
			.. S(
				if s == 5
					then ({ [0] = "Perfect! Exactly what I asked for.", "Again! Again!", "That was unreal!" })[math.floor(R() * 3)]
					else if d < 0 and p.wish == "dry" then "I said dry!" else if s >= 4 then "So close! Loved it." else "I wanted to get closer."
			)
			.. "”"
	)
	G.sfx(if s >= 4 then "win" else "chime")
end
do
	SEA = W.SEA
	BASE = W.BASE
	heightAt = W.heightAt
	groundAt = W.groundAt
	addBox = W.addBox
	GORGE = W.GORGE
end
g = 9.81
HANG = 0.88
TIP = 1.35
w = {}
site = function(o)
	local f = { [0] = sin(o.yaw), cos(o.yaw) }
	local out = if o.out ~= nil then o.out else 0.5
	return Js.Object.assign({}, { ax = o.x + f[0] * out, ay = o.y - 0.15, az = o.z + f[1] * out, h = math.floor(o.y - o.floor + 0.5), f = f }, o)
end
T_ = W.TOWER
CR = { x = PIER.x - 28, z = PIER.z1 - 6, top = SEA + 72, y = SEA + 60 }
SITES = {
	gorge = site({
		id = "gorge",
		name = "Gorge Bridge",
		x = GORGE.x,
		y = GORGE.y,
		z = GORGE.z + 5.3,
		yaw = 0,
		floor = SEA,
		water = true,
		goal = SEA - 0.3,
		min = SEA - 1.5,
		text = "As high as the Kawarau Bridge in New Zealand, where commercial bungee jumping took off in 1988.",
		on = "the river",
		back = { [0] = GORGE.x, GORGE.z + 1, 0, GORGE.y },
		raft = { [0] = GORGE.x - 9, GORGE.z + 26 },
	}),
	crane = site({
		id = "crane",
		name = "Harbour Crane",
		x = CR.x,
		y = CR.y,
		z = CR.z + 23.3,
		yaw = 0,
		floor = SEA,
		water = true,
		goal = SEA - 0.3,
		min = SEA - 1.5,
		text = "A cage on a crane, out over the sea. Fairs and festivals often do it this way.",
		on = "the sea",
		back = { [0] = PIER.x - 6, PIER.z1 - 5, -math.pi / 2, PIER.y },
		raft = { [0] = CR.x + 9, CR.z + 30 },
	}),
	sky = site({
		id = "sky",
		name = "Skyline",
		x = T_.x - 22.2,
		y = T_.top,
		z = T_.z,
		yaw = -math.pi / 2,
		out = 3.4,
		floor = BASE,
		water = false,
		goal = BASE + 11,
		min = BASE + 6,
		text = "Off the tallest building on the island. The Macau Tower jump in China is 233 m, nearly twice as high.",
		on = "the bell ring",
		back = { [0] = T_.x - 9, T_.z, -math.pi / 2, T_.top },
	}),
}
M.SITES = SITES
own = function()
	local best = nil
	for i = 0, 23 do
		local a = G.yaw + i / 24 * 6.283
		local s = sin(a)
		local c = cos(a)
		for _, d in OF({ [0] = 1.2, 2, 3 }) do
			local x = P.x + s * d
			local z = P.z + c * d
			local q = groundAt(x, z, P.y + 0.6)
			if q > P.y - 3 then
				continue
			end
			local clear = true
			local fl = -1000000000
			for r = d, 11 - 1e-6, 2 do
				for _, o in OF({ [0] = -1, 0, 1 }) do
					local X = P.x + s * r + c * o * r * 0.35
					local Z = P.z + c * r - s * o * r * 0.35
					local y = math.max(groundAt(X, Z, P.y + 0.6), SEA)
					if r > d + 1.9 and y > P.y - 25 then
						clear = false
					end
					if r > d + 1.9 then
						fl = math.max(fl, y)
					end
				end
			end
			if not clear then
				break
			end
			local h = P.y - fl
			if not T(best) or h > best.h + 1 then
				best = { h = h, a = a, x = P.x + s * (d - 0.5), z = P.z + c * (d - 0.5), fl = fl }
			end
			break
		end
	end
	if not T(best) then
		return nil
	end
	local wet = (best.fl or NAN) < SEA + 0.1
	return site({
		id = "own",
		name = "Your own rig",
		x = best.x,
		y = P.y,
		z = best.z,
		yaw = best.a,
		out = 2.6,
		floor = best.fl,
		water = wet,
		goal = best.fl + (if wet then -0.3 else 8),
		min = best.fl + (if wet then -1.5 else 4),
		on = if wet then "the water" else "the mark, 8 m up",
		text = "Hooked on where you’re standing. Check it twice.",
		back = { [0] = P.x, P.z, G.yaw, P.y },
	})
end
M.own = own
CORDS = { [0] = { [0] = "Light", 45, 65, 55 }, { [0] = "Medium", 65, 85, 75 }, { [0] = "Heavy", 85, 110, 97 } }
M.CORDS = CORDS
rope = function(s, L, c, kg, warm)
	if warm == nil then
		warm = 1
	end
	return {
		s = s,
		L = L,
		EA = 3.05 * g * CORDS[c][3] / warm,
		kg = kg,
		C = V3.new(s.x, s.y + 0.98, s.z),
		v = V3.new(),
		th = 0,
		spin = 0,
		yaw = s.yaw,
		tw = 0,
		turn = 0,
		tight = false,
		T = 0,
		low = 1000000000,
		t = 0,
	}
end
M.rope = rope
f0 = function(q)
	return { [0] = sin(q.yaw), cos(q.yaw) }
end
up = V3.new()
rel = V3.new()
air = V3.new()
G1 = Js.ordered({ C = V3.new(), v = V3.new() }, "C v")
guess = function(s, L, c, kg)
	local q = rope(s, L, c, kg)
	q.th = 0
	leap(q, 0.6)
	return deepest(q)
end
M.guess = guess
span = function(s)
	local h = s.y - s.floor
	return { [0] = math.max(4, math.floor(h * 0.3)), math.ceil(h * 0.56) }
end
M.span = span
depth = function(s, y)
	local d = y - (if T(s.water) then SEA else s.goal)
	return if T(s.water)
		then if d > 0.05 then Js.toFixed(d, 1) .. " m above the water" else Js.toFixed(-d, 1) .. " m into the water"
		else if abs(d) < 0.3
			then "level with " .. (if s.id == "own" then "the mark" else "the ring")
			else Js.toFixed(abs(d), 1) .. " m " .. (if d > 0 then "above" else "below") .. " " .. (if s.id == "own" then "the mark" else "the ring")
end
M.depth = depth
cls = function(kg)
	return if (kg or NAN) < 65 then 0 else if (kg or NAN) < 85 then 1 else 2
end
M.cls = cls
POSE = {
	edge = { [0] = 0.92, 0, 0.02, 0, 0.3, 0, 0, 0, 0, 1.3, -0.08, 0, -1.3, -0.08, 0, 0.05, 0.05, 0, 0, -0.05, 0.05, 0 },
	crouch = { [0] = 0.6, 0, 0.6, 0, -0.3, 0, 0, 0, 0.75, 0.35, -0.15, 0.75, -0.35, -0.15, -1.15, 0.1, 1.8, -0.6, -1.15, -0.1, 1.8, -0.6 },
	swan = { [0] = 0.92, 0, -0.14, 0, -0.35, 0, 0, 0, -0.2, 1.5, -0.08, -0.2, -1.5, -0.08, 0.08, 0.04, 0.05, 0.6, 0.08, -0.04, 0.05, 0.6 },
	tuck = { [0] = 0.92, 0, 0.95, 0, 0.5, 0, 0, 0, -1.25, 0.1, -1.35, -1.25, -0.1, -1.35, -2.15, 0.08, 2.3, 0, -2.15, -0.08, 2.3, 0 },
	spread = { [0] = 0.92, 0, -0.25, 0, -0.5, 0, 0, 0, -0.5, 1.7, -0.3, -0.5, -1.7, -0.3, 0.15, 0.2, 0.35, 0.5, 0.15, -0.2, 0.35, 0.5 },
	reach = { [0] = 0.92, 0, -0.04, 0, -0.45, 0, 0, 0, -3, 0.14, -0.05, -3, -0.14, -0.05, 0.02, 0.03, 0.05, 0.5, 0.02, -0.03, 0.05, 0.5 },
	limp = { [0] = 0.92, 0, 0.02, 0, -0.2, 0, 0, 0, -2.8, 0.3, -0.35, -2.75, -0.32, -0.3, 0, 0.03, 0.12, 0.4, 0, -0.03, 0.16, 0.4 },
}
ease = function(a, name, dt, k)
	if k == nil then
		k = 9
	end
	local Q = POSE[name]
	local e = 1 - math.exp(-k * dt)
	for i = 0, 21 do
		a.j[i] += (Q[i] - a.j[i]) * e
	end
end
cuffs = Js.map(fig.leg, function(l)
	local m = Builder.new():cyl(PAL.mustard, 0, -0.31, 0, 0.098, 0.15, 0, 0, 0, 10):cyl(PAL.red, 0, -0.31, 0, 0.103, 0.04, 0, 0, 0, 10):mesh()
	m.visible = false
	l.k:add(m)
	return m
end)
them = function(a, q)
	local x, y, z
	do
		local _11 = body(q)
		x = _11[0]
		y = _11[1]
		z = _11[2]
	end
	a.x = x
	a.z = z
	a.y = y - BASE
	a.yaw = q.yaw
	a.j[6] = q.th
	O.z = 0
	O.x = 0
end
NC = 34
cordM = THREE.InstancedMesh.new(Builder.new():cyl(0xffffff, 0, 0.5, 0, 1, 1, 0, 0, 0, 7):build(), mat, NC)
cordM.frustumCulled = false
cordM.visible = false
cordM.castShadow = true
scene:add(cordM)
do
	local c = THREE.Color.new()
	for i = 0, NC - 1e-6 do
		cordM:setColorAt(i, c:set(if math.fmod(i, 2) ~= 0 then 0xfff3d6 else PAL.coral))
	end
end
pts = Js.Array.from({ length = NC + 1 }, function()
	return V3.new()
end)
m4 = THREE.Matrix4.new()
q4 = THREE.Quaternion.new()
Y = V3.new(0, 1, 0)
e1 = V3.new()
s1 = V3.new()
foot = V3.new()
B = Js.ordered({ view = nil, eyes = false, site = nil, L = {}, kg = 0 }, "view eyes site L kg")
M.B = B
me = ath({ id = 0 })
master = ath({ id = 3, shirt = PAL.ink, short = 0x3a3350, hat = 1, cap = PAL.mustard, trim = PAL.mustard })
S_ = { st = "" }
ringY = 0
weigh = function()
	if not T(B.kg) then
		B.kg = 70 + math.floor(R() * 11 + 0.5)
	end
	return B.kg
end
M.weigh = weigh
LINES = { [0] = "Toes over the edge. Look at the horizon.", "Big breath. You’ve got this.", "Arms out, and lean into it.", "Don’t look down. Well, maybe a little." }
tips = function(q)
	return q.C.y - lerp(0.5, TIP, clamp(-cos(q.th)))
end
near = function(d)
	return if (d or NAN) <= 0.5 then 60 else math.max(0, 60 - (d - 0.5) * 5)
end
closeness = function(s, y)
	return if T(s.water) then if (y or NAN) < s.min - 0.4 then 25 else if (y or NAN) < SEA + 0.05 then 60 else near(y - SEA) else if (y or NAN) < (s.min or NAN) then 25 else near(abs(y - s.goal))
end
M.closeness = closeness
count = function(cd)
	return if (cd or NAN) > 5 then "" else if (cd or NAN) > 0 then math.ceil(cd) else "Go"
end
GAMES.bungee = {
	S = S_,
	bye = function()
		return if S_.kind == "crew"
			then "You left your shift early, so there’s no pay."
			else if S_.st == "ready" then "Not today, then. The bridge isn’t going anywhere." else "They winched you back up."
	end,
	step = function(dt)
		if S_.kind == "crew" then
			return crew(dt)
		end
		local q = S_.q
		local s = q.s
		S_.t += dt
		SP.rows = {}
		SP.meter = nil
		if T(I.hit.eyes) then
			B.eyes = not T(B.eyes)
			G.sfx("tick")
		end
		if S_.st == "ready" then
			S_.cd -= dt
			local c = math.ceil(S_.cd)
			if c < (S_.beep or NAN) then
				S_.beep = c
				if c <= 5 and c > 0 then
					G.sfx("tick2")
				end
				if c == 0 then
					G.sfx("whistle")
				end
				if c == 1 then
					act(master, "cheer", 0.1)
				end
			end
			if (S_.cd or NAN) < -1.8 then
				S_.miss += 1
				S_.cd = 3.6
				S_.beep = 4
				G.say(if (S_.miss or NAN) > 2 then "There’s no rush. Jump whenever you’re ready." else "Take your time. We’ll count again.")
			end
			if T(I.b.now) then
				S_.held = true
				S_.pw = math.min(1, S_.pw + dt / 0.55)
			end
			local go = if T(S_.held) then not T(I.b.now) else S_.held
			ease(me, if T(S_.held) then "crouch" else "edge", dt, 10)
			q.C:set(s.x, s.y + 0.98 - (if T(S_.held) then 0 else 0), s.z)
			q.th = damp(q.th, if T(S_.held) then 0.12 else 0, 8, dt)
			q.yaw = s.yaw
			if T(go) then
				local e = abs(S_.cd)
				local k = K("bungee", "cool", 1.8)
				local y = I.y
				S_.time = if e < 0.3 * k then "On the count" else if e < 0.75 * k then "Close" else ""
				if T(S_.miss) and S_.time == "On the count" then
					S_.time = "Close"
				end
				leap(q, S_.pw, y)
				S_.st = "air"
				S_.t = 0
				G.sfx("whoosh")
				act(master, "cheer", 1.6)
				if S_.time == "On the count" then
					gain("bungee", 2, { [0] = "On the count" })
				end
			end
		elseif S_.st == "air" then
			fly(q, dt, if T(I.b.tuck) then 1 else if T(I.b.spread) then -1 else 0, clamp(I.x, -1, 1), clamp(I.y, -1, 1), me)
			if S_.n == 0 and not T(S_.bottom) and has("bungee", "gauge") then
				S_.ph -= dt
				if S_.ph <= 0 then
					S_.ph = 0.1
					S_.see = deepest(q, if T(I.b.tuck) then 1 else if T(I.b.spread) then -1 else 0)
				end
				Js.push(SP.rows, "Lowest point: " .. S(depth(s, S_.see)))
			end
			if (S_.lows or NAN) >= 2 and T(I.hit.out) or (S_.lows or NAN) >= 6 or (S_.calm or NAN) > 0.8 or (S_.t or NAN) > 45 then
				S_.st = "low"
				S_.t = 0
			end
		elseif S_.st == "low" then
			if T(lower(q, dt, me)) or T(I.hit.out) and (S_.t or NAN) > 0.4 then
				return over()
			end
		end
		if not T(SP.on) then
			return
		end
		you(q)
		cord(q)
		hud(q)
		crewDraw(dt)
		look(q, dt)
	end,
	pads = function(add)
		if S_.kind == "crew" then
			if S_.st == "air" or S_.st == "low" then
				add("now", "Skip", "Space", "main")
			end
			return
		end
		if S_.st == "ready" then
			add("now", if T(S_.held) then "Let go" else "Jump", "Space", "main big")
		end
		if S_.st == "air" then
			if not T(S_.q.tight) or T(S_.n) then
				add("tuck", "Tuck", "Space", "main big")
			end
			if (S_.lows or NAN) < 2 then
				add("spread", "Spread", "KeyE")
			else
				add("out", "Come down", "KeyE")
			end
		end
		if S_.st == "low" then
			add("out", "Skip", "Space", "main")
		end
		add("eyes", if T(B.eyes) then "Outside view" else "Your eyes", "KeyV")
	end,
	stop = function()
		B.view = nil
		cordM.visible = false
		raft.visible = true
		home()
		for _, m in OF(cuffs) do
			m.visible = false
		end
		fig.pack.visible = true
		B.kg = 0
		S_.st = ""
	end,
}
G.leaveShift = function()
	if T(SP.on) then
		finish()
	end
end
home = function()
	local r = SITES.gorge.raft
	raft.position:set(r[0], SEA, r[1])
	raft.rotation.y = 0.5
end
NAMES = {
	[0] = { [0] = "Priya", 58 },
	{ [0] = "Tom", 79 },
	{ [0] = "Mei", 51 },
	{ [0] = "Andre", 94 },
	{ [0] = "Sofia", 63 },
	{ [0] = "Lars", 101 },
	{ [0] = "Kofi", 86 },
	{ [0] = "Ana", 55 },
	{ [0] = "Ben", 72 },
	{ [0] = "Ruth", 68 },
	{ [0] = "Omar", 89 },
	{ [0] = "Yuki", 47 },
	{ [0] = "Dev", 77 },
	{ [0] = "Grace", 61 },
	{ [0] = "Hugo", 106 },
	{ [0] = "Zara", 66 },
}
WISH = { touch = { [0] = "I want to touch the water.", SEA - 0.3 }, dry = { [0] = "Keep me dry, please. Just above the water.", SEA + 2.5 }, dunk = { [0] = "Dunk my head right in!", SEA - 0.95 } }
M.WISH = WISH
CHECKS = {
	[0] = { [0] = "Ankle straps", "tight", "one is loose" },
	{ [0] = "Backup harness", "clipped on", "not clipped on" },
	{ [0] = "Carabiner", "locked", "gate open" },
	{ [0] = "Cord", "tied to the bridge", "not tied on" },
}
M.CHECKS = CHECKS
bunch = function(n)
	local L = Js.slice(
		Js.sort(Js.slice(NAMES), function()
			return R() - 0.5
		end),
		0,
		n
	)
	local W0 = Js.sort({ [0] = "touch", "dry", "dunk" }, function()
		return R() - 0.5
	end)
	return Js.map(L, function(_12, i)
		local name = _12[0]
		local kg = _12[1]
		return {
			name = name,
			kg = kg + math.floor(R() * 5) - 2,
			wish = W0[math.fmod(i, 3)],
			bad = if R() < 0.6 then math.floor(R() * 4) else -1,
			id = math.floor(R() * 5),
			shirt = ({ [0] = PAL.coral, PAL.teal, PAL.blue, PAL.mustard, PAL.plum })[math.fmod(i, 5)],
		}
	end)
end
JOBS.jumpm = { name = "Jump master", icon = "bungee", need = "bungee", skill = "bungee", base = 62, text = "Pick the cord, set its length and check the straps for four jumpers.", run = crewShift }
exam = nil
G.bungeeTest = function(dt, key)
	if key == "rig" then
		if TEST.did == "rig" then
			return
		end
		if not T(exam) or exam["for"] ~= TEST.L or (exam.i or NAN) < 0 then
			exam = { ["for"] = TEST.L, i = 0, L = bunch(3) }
		end
		local p = exam.L[exam.i]
		if T(exam.open) then
			return
		end
		exam.open = true
		local next_ = function()
			exam.open = false
			do
				exam.i += 1
				local _13 = exam.i
				if _13 >= 3 then
					exam.i = -1
					G.onDo("rig")
				end
			end
		end
		do
			if G.onRigUp ~= nil then
				G.onRigUp(p, SITES.gorge, function(c, L, fixed)
					local no = check(p, c, L, fixed)
					if not T(no) then
						local y = guess(SITES.gorge, L, c, p.kg)
						local want = WISH[p.wish][1]
						if abs(y - want) > lv(4, 3, 2.2) then
							no = S(p.name) .. " would end up " .. S(depth(SITES.gorge, y)) .. ". That isn’t what they asked for."
						end
					end
					if T(no) then
						TEST.cool = 0
						G.onHit(3, "rig")
						if not T(TEST.on) then
							exam = nil
							return ""
						end
						return no
					end
					next_()
					return nil
				end, "Jumper " .. S(exam.i + 1) .. " of 3")
			end
		end
	elseif key == "jump" and not T(SP.on) then
		exam = nil
		do
			if G.onBungee ~= nil then
				G.onBungee(SITES.gorge)
			end
		end
	end
end
G.bungeeStart = function()
	exam = nil
end
ring = Builder.new()
do
	local b = Builder.new()
	local x, y, z, a, e
	do
		x = GORGE.x
		y = GORGE.y
		z = GORGE.z
		a = GORGE.a
		e = GORGE.b
	end
	local len = e - a
	local mid = (a + e) / 2
	addBox(mid, z, len / 2, 2, y - 0.6, y)
	for i = 0, len / 1.4 - 1e-6 do
		b:box(if math.fmod(i, 2) ~= 0 then 0xb98050 else 0xc99160, a + 0.7 + i * 1.4, y - 0.1, z, 1.32, 0.2, 4)
	end
	for _, s in OF({ [0] = -1, 1 }) do
		b:box(PAL.dark, mid, y - 0.38, z + s * 1.7, len, 0.36, 0.3)
		for _, _14 in OF(if s > 0 then { [0] = { [0] = a, x - 1.7 }, { [0] = x + 1.7, e } } else { [0] = { [0] = a, e } }) do
			local p = _14[0]
			local q = _14[1]
			b:box(PAL.white, (p + q) / 2, y + 1.05, z + s * 1.95, q - p, 0.09, 0.09):box(PAL.white, (p + q) / 2, y + 0.55, z + s * 1.95, q - p, 0.06, 0.06)
			addBox((p + q) / 2, z + s * 1.95, (q - p) / 2, 0.08, y, y + 1.1)
		end
		local N = 22
		local sag = function(u)
			return y + 2.9 + 7.9 * (2 * u - 1) ^ 2
		end
		for i = 0, N - 1e-6 do
			local u = i / N
			local v = (i + 1) / N
			b:rod(PAL.steel, a + 2 + (len - 4) * u, sag(u), z + s * 1.95, a + 2 + (len - 4) * v, sag(v), z + s * 1.95, 0.11, 6)
			if i ~= 0 then
				b:rod(PAL.steel, a + 2 + (len - 4) * u, y, z + s * 1.95, a + 2 + (len - 4) * u, sag(u), z + s * 1.95, 0.035, 4)
			end
		end
	end
	for _, _15 in OF({ [0] = { [0] = a + 2, -1 }, { [0] = e - 2, 1 } }) do
		local X = _15[0]
		local d = _15[1]
		for _, s in OF({ [0] = -1, 1 }) do
			b:box(PAL.pale, X, y + 2, z + s * 2.75, 2.2, 19, 1.3):box(0xd9cfc0, X, y + 11.2, z + s * 2.75, 2.7, 0.7, 1.8)
			addBox(X, z + s * 2.75, 1.1, 0.65, y - 8, y + 11.5)
			b:rod(PAL.steel, X, y + 10.8, z + s * 1.95, X + d * 21, heightAt(X + d * 21, z + s * 3) + 0.2, z + s * 3, 0.11, 6)
		end
		b:box(PAL.pale, X, y + 9.6, z, 1.7, 1.5, 6.6)
		for i = 0, 3 do
			b:box(PAL.pale, X + d * (1.5 + i * 1.2), y - 1.1, z, 2.5, 2, 4.4)
		end
		addBox(X + d * 3, z, 4, 2.2, y - 6, y - 0.02)
	end
	b:box(0xc99160, x, y - 0.1, z + 3.75, 3.4, 0.2, 3.6):box(PAL.dark, x, y - 0.35, z + 3.5, 3, 0.3, 3)
	addBox(x, z + 3.75, 1.7, 1.8, y - 0.5, y)
	for _, s in OF({ [0] = -1, 1 }) do
		b:box(PAL.mustard, x + s * 1.65, y + 1, z + 3.6, 0.09, 0.09, 3.2)
		for _, d in OF({ [0] = 2.1, 3.6, 5.1 }) do
			b:box(PAL.mustard, x + s * 1.65, y + 0.5, z + d, 0.09, 1, 0.09)
		end
		addBox(x + s * 1.68, z + 3.6, 0.06, 1.6, y, y + 1.05)
	end
	b:cyl(PAL.steel, x, y - 0.55, z + 5.4, 0.16, 0.5, math.pi / 2, 0, 0, 10)
	local sg = sign("GORGE BUNGEE", 7, 1.5, "#e0563f", "map")
	sg.position:set(x, y + 3.1, z - 2.2)
	scene:add(sg)
	for _, s in OF({ [0] = -3.3, 3.3 }) do
		b:rod(PAL.dark, x + s, y, z - 2.05, x + s, y + 3.8, z - 2.05, 0.07)
	end
	local X, Z, top, Cy
	do
		X = CR.x
		Z = CR.z
		top = CR.top
		Cy = CR.y
	end
	local py = PIER.y
	b:box(PAL.white, X, py - 1.1, Z, 9, 2.2, 9):box(PAL.dark, X, py - 0.02, Z, 8.6, 0.06, 8.6)
	addBox(X, Z, 4.5, 4.5, py - 4, py)
	b:box(0xc99160, (X + 4.5 + PIER.x - 14) / 2, py - 0.1, Z + 1, PIER.x - 14 - X - 4.5 + 0.4, 0.2, 2.2)
	addBox((X + 4.5 + PIER.x - 14) / 2, Z + 1, (PIER.x - 14 - X - 4.5) / 2 + 0.3, 1.1, py - 0.4, py)
	for _, s in OF({ [0] = -1, 1 }) do
		for _, t in OF({ [0] = -1, 1 }) do
			b:box(PAL.mustard, X + s * 0.9, (py + top) / 2, Z + t * 0.9, 0.26, top - py, 0.26)
			b:cyl(PAL.steel, X + s * 4, py - 6, Z + t * 4, 0.3, 12, 0, 0, 0, 8)
		end
	end
	do
		local h = py + 1
		local i = 0
		while h < top - 2 do
			local s = if math.fmod(i, 2) ~= 0 then 1 else -1
			for _, _16 in OF({ [0] = { [0] = 1, 0 }, { [0] = -1, 0 }, { [0] = 0, 1 }, { [0] = 0, -1 } }) do
				local p = _16[0]
				local q = _16[1]
				b:rod(
					PAL.mustard,
					X + (if T(p) then p * 0.9 else s * 0.9),
					h,
					Z + (if T(q) then q * 0.9 else s * 0.9),
					X + (if T(p) then p * 0.9 else -s * 0.9),
					h + 3,
					Z + (if T(q) then q * 0.9 else -s * 0.9),
					0.08,
					4
				)
			end
			h += 3
			i += 1
		end
	end
	addBox(X, Z, 1.05, 1.05, py - 1, top)
	b:box(PAL.white, X, top + 1.1, Z + 1.7, 1.9, 2.1, 2)
		:box(PAL.glass, X, top + 1.4, Z + 2.72, 1.6, 1, 0.08)
		:box(PAL.mustard, X, top + 0.1, Z + 8, 1.5, 0.3, 34)
		:box(PAL.dark, X, top - 1, Z - 7, 2, 2.4, 3)
	addBox(X, Z + 8, 0.75, 17, top - 0.1, top + 0.25)
	for i = 0, 14 do
		b:rod(PAL.mustard, X, top + 2.6, Z + 2 + i * 1.5, X + (if math.fmod(i, 2) ~= 0 then 0.7 else -0.7), top + 0.2, Z + 2.8 + i * 1.5, 0.06, 4)
	end
	b:rod(PAL.mustard, X, top + 2.6, Z + 2, X, top + 2.6, Z + 24.4, 0.1, 6)
		:rod(PAL.steel, X, top + 6, Z, X, top + 2.6, Z + 17, 0.05, 4)
		:rod(PAL.steel, X, top + 6, Z, X, top + 0.4, Z - 8, 0.05, 4)
		:rod(PAL.mustard, X, top, Z, X, top + 6, Z, 0.16, 6)
	local cz = Z + 22
	b:box(PAL.coral, X, Cy - 0.1, cz, 2.8, 0.2, 2.8)
	addBox(X, cz, 1.4, 1.4, Cy - 0.3, Cy)
	for _, s in OF({ [0] = -1, 1 }) do
		b:box(PAL.coral, X + s * 1.36, Cy + 1, cz, 0.08, 0.1, 2.8):box(PAL.coral, X + s * 1.36, Cy + 0.5, cz, 0.06, 0.08, 2.8)
		addBox(X + s * 1.38, cz, 0.05, 1.4, Cy, Cy + 1.05)
		for _, t in OF({ [0] = -1, 1 }) do
			b:rod(PAL.coral, X + s * 1.36, Cy, cz + t * 1.36, X + s * 1.36, Cy + 1.05, cz + t * 1.36, 0.06, 5):rod(PAL.dark, X + s * 1.36, Cy + 1, cz + t * 1.36, X, Cy + 6, cz, 0.03, 4)
		end
	end
	b:box(PAL.coral, X, Cy + 1, cz - 1.36, 2.8, 0.1, 0.08):rod(PAL.dark, X, Cy + 6, cz, X, top, cz, 0.045, 5)
	local cs = sign("CRANE BUNGEE", 5.4, 1.2, "#e0563f", "map")
	cs.position:set(PIER.x - 11.5, py + 2.6, Z - 0.4)
	cs.rotation.y = math.pi / 2 - 0.4
	scene:add(cs)
	local tx = T_.x - 17.6
	b:box(PAL.coral, tx, T_.top - 0.1, T_.z, 9.4, 0.3, 2.6):box(PAL.dark, tx, T_.top - 0.42, T_.z, 9.4, 0.36, 0.4)
	addBox(tx, T_.z, 4.7, 1.3, T_.top - 0.5, T_.top + 0.05)
	for _, s in OF({ [0] = -1, 1 }) do
		b:rod(PAL.dark, T_.x - 13, T_.top - 5, T_.z + s, T_.x - 20, T_.top - 0.3, T_.z + s, 0.13, 6):box(PAL.white, tx + 0.8, T_.top + 1.05, T_.z + s * 1.25, 7.8, 0.08, 0.08)
		for i = 0, 3 do
			b:box(PAL.white, tx - 3 + i * 2.5, T_.top + 0.5, T_.z + s * 1.25, 0.07, 1.1, 0.07)
		end
		addBox(tx + 0.8, T_.z + s * 1.27, 3.9, 0.05, T_.top, T_.top + 1.1)
	end
	b:box(PAL.dark, T_.x - 23.5, T_.top - 0.4, T_.z, 5, 0.16, 0.16)
	local rx = SITES.sky.ax - 6.5
	local ry = SITES.sky.goal
	local n = 20
	for i = 0, n - 1e-6 do
		local A = i / n * 6.283
		local E = (i + 1) / n * 6.283
		ring:rod(if math.fmod(i, 2) ~= 0 then PAL.coral else PAL.white, cos(A) * 4.6, 0, sin(A) * 4.6, cos(E) * 4.6, 0, sin(E) * 4.6, 0.09, 6)
		if math.fmod(i, 4) == 2 then
			ring:cone(PAL.mustard, cos(A) * 4.6, -0.42, sin(A) * 4.6, 0.24, 0.42, 8):ball(PAL.dark, cos(A) * 4.6, -0.62, sin(A) * 4.6, 0.08)
		end
	end
	for i = 0, 3 do
		local A = i / 4 * 6.283 + 0.785
		b:rod(PAL.white, rx + cos(A) * 5.6, BASE, T_.z + sin(A) * 5.6, rx + cos(A) * 4.6, ry, T_.z + sin(A) * 4.6, 0.11, 6)
	end
	for i = 0, 2 do
		b:cyl(({ [0] = PAL.coral, PAL.cream, PAL.teal })[i], rx, BASE + 0.32 - i * 0.04 + i * 0.1, T_.z, 4.6 - i * 1.4, 0.5, 0, 0, 0, 24)
	end
	scene:add(b:mesh())
	local r = Builder.new()
	for i = 0, 15 do
		local A = i / 16 * 6.283
		local E = (i + 1) / 16 * 6.283
		r:rod(if math.fmod(i, 4) < 2 then PAL.mustard else PAL.coral, cos(A) * 1.5, 0.25, sin(A) * 2.1, cos(E) * 1.5, 0.25, sin(E) * 2.1, 0.32, 8)
	end
	raft = r:box(PAL.dark, 0, 0.12, 0, 2.6, 0.12, 3.8):mesh()
	scene:add(raft)
	home()
end
bells = ring:mesh()
bells.position:set(SITES.sky.ax - 6.5, SITES.sky.goal, T_.z)
scene:add(bells)
Js.push(extra, function(dt)
	ringY = math.max(0, ringY - dt * 0.5)
	bells.rotation.x = sin(G.t * 19) * 0.05 * ringY
	bells.rotation.z = cos(G.t * 23) * 0.05 * ringY
	raft.position.y = SEA + sin(G.t * 1.3) * 0.05
end)
for _, _17 in OF({ [0] = { [0] = "gorge", GORGE.x - 1.1, GORGE.z + 2.6, 0.6 }, { [0] = "crane", PIER.x - 12, PIER.z1 - 7, 0.9 }, { [0] = "sky", T_.x - 11, T_.z + 1.6, -1.2 } }) do
	local k = _17[0]
	local x = _17[1]
	local z = _17[2]
	local yaw = _17[3]
	Js.push(people, { st = -1, x = x, z = z, y = if k == "crane" then PIER.y else SITES[k].y, yaw = yaw, show = 1, near = k })
end
open = function(k, x, z, y, r)
	return Js.push(spots, {
		x = x,
		z = z,
		y = y,
		r = r,
		label = "Bungee jump, " .. S(SITES[k].h) .. " m",
		on = function()
			return not T(SP.on) and not T(G.testing) and not T(J.on)
		end,
		go = function()
			local _18
			do
				if G.onBungee ~= nil then
					_18 = G.onBungee(SITES[k])
				end
			end
			return _18
		end,
	})
end
open("gorge", GORGE.x, GORGE.z + 2.4, GORGE.y, 3.4)
open("crane", PIER.x - 11, PIER.z1 - 6, PIER.y, 3.4)
open("sky", T_.x - 11.5, T_.z, T_.top, 3.2)
BAG.bungee = {
	name = "Bungee rig",
	verb = "Hook on",
	need = "bungee",
	tip = "",
	start = function()
		stow()
		local s = own()
		if not T(s) then
			return G.say("Stand at the edge of something at least 25 m high, with a clear drop below.")
		end
		do
			if G.onBungee ~= nil then
				G.onBungee(s)
			end
		end
	end,
}
RECORD = function(s)
	local n = s.stat.bungee
	return if T(n)
		then S(n) .. " " .. (if n == 1 then "jump" else "jumps") .. (if T(s.stat.touch) then ", " .. S(s.stat.touch) .. " water " .. (if s.stat.touch == 1 then "touch" else "touches") else "")
		else ""
end
M.RECORD = RECORD
return M
