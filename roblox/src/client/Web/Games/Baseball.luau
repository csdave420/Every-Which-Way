--!nocheck
-- Baseball
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, OF, LEN, NAN, S = Js.T, Js.OF, Js.LEN, Js.NAN, Js.S
local W_sport = require(Web.Games.Sport)
local hyp, G, R, lv, THREE, SP, clamp, go = W_sport.hyp, W_sport.G, W_sport.R, W_sport.lv, W_sport.THREE, W_sport.SP, W_sport.clamp, W_sport.go
local I, lerp, abs, O, damp, K, PAL, act = W_sport.I, W_sport.lerp, W_sport.abs, W_sport.O, W_sport.damp, W_sport.K, W_sport.PAL, W_sport.act
local FLOOR, save, gain, has, sin, cos, watch, PARK = W_sport.FLOOR, W_sport.save, W_sport.gain, W_sport.has, W_sport.sin, W_sport.cos, W_sport.watch, W_sport.PARK
local ath, fly, begin, result, scene, Builder, live, drawCrew = W_sport.ath, W_sport.fly, W_sport.begin, W_sport.result, W_sport.scene, W_sport.Builder, W_sport.live, W_sport.drawCrew
local drawYou, showBall, inField, GAMES, BB, fig = W_sport.drawYou, W_sport.showBall, W_sport.inField, W_sport.GAMES, W_sport.BB, W_sport.fig
local M = {}
local S_, Z, BP, batting, frame, bat, q, frame2, cur, mark, MD, PITCH
local nextUp, spd, tv, FE, step, again, aimR, spot, pz, deg, half, say
local finishPlay, setBat, mb, tor, lock, SIDE, r, BACK, TH, SPOT, NAMES, setUp
local windup, where, inZone, V, out, homer, foul, gameEnd, loc, hold, US, ballGame
local derby, release, yourSwing, plan, crack, inPlay, call, turnOver, derbyEnd
function ballGame()
	begin("baseball", "game", PARK.ball, BACK)
	Js.Object.assign(S_, { kind = "game", runs = { [0] = 0, 0 }, inn = 1, side = 0, outs = 0, by = { [0] = {}, {} }, hits = 0, hr = 0 })
	half()
	G.say("Watch the ring close on the ball. Lean the stick to aim the bat, and tap Swing as it arrives.")
end
M.ballGame = ballGame
function derby()
	begin("baseball", "derby", PARK.ball, BACK)
	Js.Object.assign(S_, { kind = "derby", left = 10, hr = 0, far = 0, side = 0, runs = { [0] = 0, 0 } })
	half()
	G.say("Ten swings. Get the bat just under the ball and time it to clear the fence.")
end
M.derby = derby
function half()
	local you, T_
	S_.outs = 0
	S_.run = {}
	S_.half0 = S_.runs[S_.side]
	you = S_.side == 1
	T_ = if you then US else TH
	S_.F = Js.map(SPOT, function(_1, i)
		local x = _1[0]
		local z = _1[1]
		return ath(
			Js.Object.assign(
				{},
				{ id = i + 3, x = x, z = z, home = { [0] = x, z }, pos = i, team = if you then 0 else 1 },
				T_,
				{ look = -math.pi / 2, yaw = -math.pi / 2, st = if i == 1 then "squat" else if T(i) then "ready" else "" }
			)
		)
	end)
	S_.F[1].yaw = math.pi / 2
	S_.F[1].look = S_.F[1].yaw
	S_.you = ath({ id = 0 })
	if you then
		S_.F[0] = Js.Object.assign(S_.you, { pos = 0, home = SPOT[0], x = MD, z = 0, look = -math.pi / 2, yaw = -math.pi / 2, team = 0 })
	end
	if S_.kind == "derby" then
		S_.F = { [0] = S_.F[0], S_.F[1] }
	end
	S_.last = {}
	nextUp()
end
function nextUp()
	S_.strikes = 0
	S_.balls = 0
	S_.bat = if T(S_.side) then ath(Js.Object.assign({}, { id = 5 + math.floor(R() * 9) }, TH, { hat = 2 })) else S_.you
	Js.Object.assign(S_.bat, { x = 0.1, z = -0.95, y = 0, vx = 0, vz = 0, act = "", look = 0.15, yaw = 0.15, st = "bat" })
	setUp()
end
function setUp()
	S_.st = "set"
	S_.t = if T(S_.side) then 0 else 0.7 + R() * 0.5
	S_.sw = nil
	S_.hitk = nil
	S_.pm = 0
	S_.go = false
	S_.cur = { z = 0, y = 0.85 }
	if S_.aim == nil then
		S_.aim = { z = 0, y = 0.85 }
	end
	S_.b = Js.ordered({ x = MD, y = 1.1, z = 0.2, vx = 0, vy = 0, vz = 0 }, "x y z vx vy vz")
	for _, f in OF(S_.F) do
		f.act = ""
		f.look = if f.pos == 1 then math.pi / 2 else -math.pi / 2
		f.st = if f.pos == 1 then "squat" else if T(f.pos) then "ready" else ""
	end
	for _, w in OF(S_.run) do
		w.to = w.at
		w.a.st = "ready"
	end
end
function windup(type_, z, y)
	S_.st = "wind"
	S_.t = 0
	S_.p = { type = type_, z = z, y = y }
	act(S_.F[0], "pitch", 0.95)
end
function release()
	local P, k
	P = PITCH[S_.p.type]
	k = if S_.kind == "derby" then 1.18 else 1
	S_.st = "pitch"
	S_.t = 0
	S_.T = P[1] * k * (if T(S_.side) then 1 / K("baseball", "heat", 1.12) else lv(1.32, 1.08, 0.88))
	S_.from = { x = MD - 1.3, y = 1.75, z = 0.3 }
	if T(S_.side) then
		plan()
	end
	G.sfx("whoosh")
end
function yourSwing()
	local w, rad, dt, dy, dz, d, Q, v, th, ph
	w = 0.118 * K("baseball", "contact", 1.3) * lv(1.45, 1, 0.74)
	rad = 0.3 * K("baseball", "contact", 1.25) * lv(1.3, 1, 0.85)
	dt = S_.sw.at + 0.16 - S_.T
	dy = S_.p.y - S_.cur.y
	dz = S_.p.z - S_.cur.z
	d = hyp(dy, dz)
	if abs(dt) > w or d > rad then
		S_.why = if abs(dt) > w then if dt > 0 then "Late" else "Early" else if S_.cur.y < S_.p.y then "Under it" else "Over it"
		return nil
	end
	Q = clamp(1 - abs(dt) / w * 0.55 - math.max(0, d - 0.05) / rad * 0.42)
	v = (17.5 + 21 * Q + R() * 1.6) * K("baseball", "power", 1.12) * (if S_.kind == "derby" then 1.07 else lv(1.02, 1, 0.94))
	th = 15 + clamp(dy / rad, -1, 1) * 40 + (R() - 0.5) * 8
	ph = dt / w * 44 + dz * 30 + (R() - 0.5) * 8
	return { v = v, th = th, ph = ph, Q = Q }
end
function plan()
	local p, P, edge, zone, same, sw, pc
	p = S_.p
	P = PITCH[p.type]
	edge = clamp(math.max(abs(p.z) / Z.w, abs(p.y - 0.84) / 0.34))
	zone = inZone(p)
	same = LEN(Js.filter(Js.slice(S_.last, -2), function(t)
		return t == p.type
	end))
	sw = R() < (if T(zone) then 0.6 + S_.strikes * 0.12 else clamp(0.42 - (if edge > 1 then 0.1 else 0) - math.max(0, hyp(p.z, p.y - 0.84) - 0.45) * 1.2 + S_.strikes * 0.08, 0, 0.6))
	Js.push(S_.last, p.type)
	S_.hitk = nil
	S_.will = sw
	if not sw then
		return
	end
	pc = lv(0.62, 0.75, 0.86) + same * 0.09 - (if T(zone) then edge * edge * 0.22 else 0.34) - P[4] * 1.1 - (if has("baseball", "heat") and p.type == "fast" then 0.08 else 0)
	if R() < pc then
		local Q = R() ^ lv(1.3, 1, 0.85) * (1 - edge * 0.3)
		S_.hitk = { v = 16.5 + 20.5 * Q + lv(-1.5, 0, 1.5), th = 13 + (R() - 0.5) * 64, ph = (R() - 0.5) * (if R() < 0.28 then 150 else 84), Q = Q }
	end
end
function crack(h)
	local b, th, ph, c, path, best, sp, cov, u
	b = S_.b
	th = h.th * deg
	ph = h.ph * deg
	Js.Object.assign(b, where(1), { vx = cos(ph) * cos(th) * h.v, vz = sin(ph) * cos(th) * h.v, vy = sin(th) * h.v, n = 0, sx = 0 })
	b.x = 0.5
	b.y = math.max(0.3, b.y)
	S_.h = h
	G.sfx("bat")
	G.shake = if (h.Q or NAN) > 0.7 then 0.08 else 0
	S_.t = 0
	S_.foul = abs(h.ph) > 45
	S_.st = "play"
	S_.over = false
	S_.held = nil
	S_.thr = nil
	S_.outsNow = 0
	S_.pend = 0
	S_.fo = false
	S_.dist = 0
	if S_.kind == "derby" then
		S_.left -= 1
		S_.path = {}
		return
	end
	c = Js.Object.assign({}, b)
	do
		S_.path = {}
		path = S_.path
	end
	do
		local t = 0
		while t < 7 do
			step(c, 1 / 30)
			Js.push(path, { [0] = t, c.x, c.y, c.z, c.n })
			if T(c.out) then
				break
			end
			t += 1 / 30
		end
	end
	S_.chase = nil
	best = 1000000000
	sp = if T(S_.side) then 4.7 * K("baseball", "glove", 1.13) else lv(3.9, 4.5, 5.2)
	if not T(c.out) or T(S_.foul) then
		for _, f in OF(S_.F) do
			for _, p in OF(path) do
				if (p[2] or NAN) > 2.3 or T(S_.foul) and (T(p[4]) or hyp(p[1], p[3]) > 60) then
					continue
				end
				if hyp(p[1] - f.x, p[3] - f.z) / sp + (if (f.pos or NAN) < 2 then 0.95 else if (f.pos or NAN) > 5 then 0.75 else 0.55) <= (p[0] or NAN) then
					if (p[0] or NAN) < best then
						best = p[0]
						S_.chase = f
						S_.meet = { t = p[0], x = p[1], z = p[3], fly = not T(p[4]) }
					end
					break
				end
			end
		end
	end
	S_.sp = sp
	if not T(S_.chase) and not T(S_.foul) then
		local p = Js.at(path, -1)
		S_.chase = Js.sort(Js.cat(S_.F), function(a, e)
			return hyp(a.x - p[1], a.z - p[3]) - hyp(e.x - p[1], e.z - p[3])
		end)[0]
		S_.meet = { t = 7, x = p[1], z = p[3], fly = false }
	end
	for _, f in OF(S_.F) do
		f.look = nil
		f.st = ""
		f.cover = -1
	end
	cov = function(k, ...)
		local L = Js.pack(...)
		local f = Js.find(
			Js.map(L, function(i)
				return S_.F[i]
			end),
			function(f)
				local _2 = if T(f) then f ~= S_.chase else f
				return if T(_2) then (f.cover or NAN) < 0 else _2
			end
		)
		if f ~= nil then
			f.cover = k
		end
	end
	cov(1, 2, 0, 3)
	cov(2, if (h.ph or NAN) > 0 then 4 else 3, 3, 4)
	cov(3, 5, 4)
	cov(4, 1, 0)
	u = { a = S_.bat, at = 0, to = 1, n = 0, bat = true, go = true }
	S_.bat.look = nil
	S_.bat.st = ""
	Js.push(S_.run, u)
	do
		for _, w in OF(S_.run) do
			do
				if w ~= u then
					local forced = Js.every(
						Js.Array.from({ length = w.at - 1 }, function(_, i)
							return i + 1
						end),
						function(k)
							return Js.some(S_.run, function(o)
								return o.at == k and o ~= u
							end)
						end
					)
					w.a.st = ""
					do
						local _7 = not T(S_.meet and S_.meet.fly)
						if _7 then
							local _6 = forced
							if not _6 then
								local _3 = S_.meet and S_.meet.x
								local _5 = if _3 ~= nil then _3 else 0
								local _4 = S_.meet and S_.meet.z
								_6 = hyp(_5, if _4 ~= nil then _4 else 0) > 30
							end
							_7 = _6
						end
						w.go = _7
					end
					w.forced = forced
					w.to = if T(w.go) then w.at + 1 else w.at
				end
			end
		end
	end
	u.forced = true
end
function step(b, dt)
	local x0, z0, d
	x0 = b.x
	z0 = b.z
	fly(b, dt, { r = r, e = 0.46, mu = 3.6, drag = 0.0046, wind = 0.5, grip = 0.72 })
	d = hyp(b.x, b.z)
	if d > FE and hyp(x0, z0) <= FE and abs(math.atan2(b.z, b.x)) < 47 * deg then
		if b.y > 2.4 and not T(b.n) then
			b.out = true
		elseif b.y <= 2.4 then
			local nx = b.x / d
			local nz = b.z / d
			local v = b.vx * nx + b.vz * nz
			b.x = nx * (FE - 0.1)
			b.z = nz * (FE - 0.1)
			b.vx -= 1.4 * v * nx
			b.vz -= 1.4 * v * nz
		end
	end
end
function out(w, why, force)
	S_.run = Js.filter(S_.run, function(o)
		return o ~= w
	end)
	S_.outsNow += 1
	S_.fo = force
	w.a.look = nil
	S_.gone = Js.cat(if S_.gone ~= nil then S_.gone else {}, { [0] = w.a })
	S_.msg = { [0] = why, if T(batting()) then "" else "Nice fielding.", not T(batting()) }
	if not T(batting()) then
		gain("baseball", 1.5)
	end
	G.sfx("glove")
end
function inPlay(dt)
	local b, m
	b = S_.b
	m = S_.meet
	S_.t += dt
	do
		for _, f in OF(S_.F) do
			do
				if f == S_.chase and not T(S_.held) then
					local t = clamp(S_.t / math.max(0.1, m.t))
					go(f, if (S_.t or NAN) > (m.t or NAN) then b.x else m.x, if (S_.t or NAN) > (m.t or NAN) then b.z else m.z, S_.sp, dt, 6, 0.05)
					if T(m.fly) and m.t - S_.t < 0.5 and not T(f.act) then
						act(f, "up", 0.6)
					end
				else
					do
						if (f.cover or NAN) > 0 then
							local x, z
							do
								local _8 = BP[f.cover]
								x = _8[0]
								z = _8[1]
							end
							go(f, x + (if f.cover == 4 then -0.4 else 0), z, 5.8, dt, 6, 0.15)
							if hyp(f.vx, f.vz) < 0.6 then
								f.look = math.atan2(b.x - f.x, b.z - f.z)
							else
								f.look = nil
							end
						else
							go(f, lerp(f.x, b.x, 0.03), lerp(f.z, b.z, 0.03), 2, dt)
						end
					end
				end
			end
		end
	end
	do
		if not T(S_.held) and not T(S_.thr) then
			local x0 = hyp(b.x, b.z)
			for i = 0, 1 do
				step(b, dt / 2)
			end
			if not T(b.n) then
				S_.dist = hyp(b.x, b.z)
			end
			if T(b.out) then
				return homer()
			end
			if T(S_.foul) and (T(b.n) or b.y < 0.1) then
				return foul()
			end
			local f = S_.chase
			if T(f) and hyp(f.x - b.x, f.z - b.z) < 1.05 and b.y < 2.55 then
				S_.held = f
				S_.ht = 0.5
				G.sfx("glove")
				if not T(b.n) then
					local w = Js.find(S_.run, function(o)
						return o.bat
					end)
					if w ~= nil then
						out(w, if (S_.dist or NAN) > 30 then "Caught in the outfield" else "Caught", false)
					end
					for _, o in OF(S_.run) do
						o.go = false
						o.to = o.at
					end
					if T(S_.foul) then
						S_.foul = false
					end
				end
			end
		else
			do
				if T(S_.held) then
					local f = S_.held
					local h = f.hand[1]
					b.x = damp(b.x, h.x - O.x, 30, dt)
					b.z = damp(b.z, h.z - O.z, 30, dt)
					b.y = damp(b.y, h.y - FLOOR, 30, dt)
					b.vz = 0
					b.vy = 0
					b.vx = b.vy
					go(f, f.x, f.z, 0, dt, 5)
					S_.ht -= dt
					do
						if (S_.ht or NAN) <= 0 then
							local pickd = nil
							local bs = -99
							do
								for _, w in OF(S_.run) do
									do
										if T(w.go) then
											local x, z
											do
												local _9 = BP[w.to]
												x = _9[0]
												z = _9[1]
											end
											local arr = hyp(x - w.a.x, z - w.a.z) / spd(w)
											local tt = 0.3 + hyp(x - f.x, z - f.z) / tv()
											local s = arr - tt
											if s > 0.02 or LEN(Js.filter(S_.run, function(o)
												return o.go
											end)) == 1 then
												local v = w.to * 0.4 + math.min(s, 1)
												if v > bs then
													bs = v
													pickd = w
												end
											end
										end
									end
								end
							end
							do
								if T(pickd) then
									local k = pickd.to
									local c = Js.find(S_.F, function(o)
										return o.cover == k and o ~= f
									end)
									local x, z
									do
										local _10 = BP[k]
										x = _10[0]
										z = _10[1]
									end
									if hyp(x - f.x, z - f.z) < 3 then
										go(f, x, z, S_.sp, dt, 9)
									end
									if c ~= nil or hyp(x - f.x, z - f.z) < 1 then
										local d = hyp(x - f.x, z - f.z)
										S_.thr = { k = k, t = 0, T = math.max(0.16, d / tv()), x0 = b.x, y0 = 1.7, z0 = b.z, x = x, z = z, c = if c ~= nil then c else f }
										S_.held = nil
										act(f, "throw", 0.45)
										f.u = 0.5
										f.look = math.atan2(x - f.x, z - f.z)
									end
								elseif not Js.some(S_.run, function(w)
									return w.go
								end) then
									return finishPlay()
								else
									S_.ht = 0.1
								end
							end
						end
					end
				else
					local t = S_.thr
					t.t += dt
					local k = clamp(t.t / t.T)
					b.x = lerp(t.x0, t.x, k)
					b.z = lerp(t.z0, t.z, k)
					b.y = lerp(t.y0, 1.1, k) + sin(k * math.pi) * t.T * t.T * 1.1
					do
						if k >= 1 then
							local w = Js.find(S_.run, function(o)
								return if T(o.go) then o.to == t.k else o.go
							end)
							do
								if w ~= nil then
									local x, z
									do
										local _11 = BP[t.k]
										x = _11[0]
										z = _11[1]
									end
									local d = hyp(x - w.a.x, z - w.a.z)
									do
										if d > 0.55 then
											do
												local _12 = NAMES[t.k - 1]
												out(w, "Out at " .. S(if _12 ~= nil then _12 else "home"), w.forced)
											end
										end
									end
								end
							end
							S_.held = t.c
							S_.ht = 0.45
							S_.thr = nil
							G.sfx("glove")
						end
					end
				end
			end
		end
	end
	do
		for _, w in OF(Js.cat(S_.run)) do
			do
				if not T(w.go) then
					local x, z
					do
						local _13 = BP[w.at]
						x = _13[0]
						z = _13[1]
					end
					go(w.a, x, z, V, dt, 7, 0.1)
					continue
				end
			end
			local x, z
			do
				local _14 = BP[w.to]
				x = _14[0]
				z = _14[1]
			end
			go(w.a, x, z, spd(w), dt, 9, 0)
			local n
			do
				local _15 = hyp(w.a.vx, w.a.vz)
				n = if T(_15) then _15 else 1
			end
			if hyp(x - w.a.x, z - w.a.z) > 0.5 then
				w.a.vx *= spd(w) / math.max(n, 3)
				w.a.vz *= spd(w) / math.max(n, 3)
			end
			if hyp(x - w.a.x, z - w.a.z) < 0.45 then
				w.at = w.to
				w.n += 1
				w.forced = false
				if w.at == 4 then
					S_.pend += 1
					S_.run = Js.filter(S_.run, function(o)
						return o ~= w
					end)
					S_.gone = Js.cat(if S_.gone ~= nil then S_.gone else {}, { [0] = w.a })
					G.sfx("chime")
					continue
				end
				local nx = BP[w.at + 1]
				local free = not Js.some(S_.run, function(o)
					return o ~= w and (o.at == w.at + 1 and not T(o.go))
				end)
				local tr = SIDE / spd(w)
				local tb = if T(S_.held)
					then S_.ht + 0.45 + hyp(nx[0] - S_.held.x, nx[1] - S_.held.z) / tv()
					else if T(S_.thr) then S_.thr.T - S_.thr.t + 0.5 + hyp(nx[0] - S_.thr.x, nx[1] - S_.thr.z) / tv() else math.max(0, m.t - S_.t) + 0.85 + hyp(nx[0] - m.x, nx[1] - m.z) / tv()
				if free and tr < tb + (if T(S_.go) and T(batting()) then 0.5 else -0.2) then
					w.to = w.at + 1
				else
					w.go = false
					w.to = w.at
				end
			end
		end
	end
	if S_.outs + S_.outsNow >= 3 and not T(S_.thr) then
		return finishPlay()
	end
	if (S_.t or NAN) > 16 then
		return finishPlay()
	end
end
function finishPlay()
	local w, third, bases, o
	w = Js.find(S_.run, function(o)
		return o.bat
	end)
	local n = if w ~= nil then w.at else 0
	third = S_.outs + S_.outsNow >= 3
	if third and T(S_.fo) then
		S_.pend = 0
	end
	S_.runs[S_.side] += S_.pend
	S_.outs += S_.outsNow
	for _, o in OF(S_.run) do
		o.bat = false
		o.go = false
	end
	do
		local _16 = w and w.at
		bases = if _16 ~= nil then _16 else 4
	end
	if not T(S_.outsNow) and (w ~= nil or T(S_.pend)) then
		local nm = if bases == 1 then "Single" else if bases == 2 then "Double" else if bases == 3 then "Triple" else "Around to score"
		S_.msg = { [0] = nm, if T(S_.pend) then S(S_.pend) .. " " .. (if S_.pend == 1 then "run scores" else "runs score") else "", batting() }
		if T(batting()) then
			S_.hits += 1
			gain("baseball", ({ [0] = 0, 3, 5, 7, 9 })[bases] + S_.pend * 2)
		end
	elseif (S_.outsNow or NAN) > 1 then
		S_.msg = { [0] = if S_.outsNow == 2 then "Double play" else "Triple play", "", not T(batting()) }
	elseif T(S_.pend) and T(S_.msg) then
		S_.msg[1] = S(S_.pend) .. " " .. (if S_.pend == 1 then "run scores" else "runs score")
	end
	o = if S_.msg ~= nil then S_.msg else { [0] = "Play over", "", true }
	say(Js.unpack(o))
	S_.msg = nil
	S_.st = "dead"
	S_.t = 1.9
	S_.next = nextUp
end
function homer()
	local c, d
	c = Js.Object.assign({}, S_.b)
	do
		local i = 0
		while i < 400 and c.y > 0.1 do
			fly(c, 1 / 60, { r = r, drag = 0.0046, wind = 0.5 })
			i += 1
		end
	end
	d = math.floor(hyp(c.x, c.z) + 0.5)
	S_.hr += 1
	if T(batting()) then
		gain("baseball", if S_.kind == "derby" then 5 else 12)
		if d > (if save.best.homer ~= nil then save.best.homer else 0) then
			save.best.homer = d
		end
		save.stat.homers = (if save.stat.homers ~= nil then save.stat.homers else 0) + 1
	end
	S_.far = math.max(if S_.far ~= nil then S_.far else 0, d)
	if S_.kind == "game" then
		local n = LEN(S_.run)
		S_.runs[S_.side] += n
		for _, w in OF(S_.run) do
			S_.gone = Js.cat(if S_.gone ~= nil then S_.gone else {}, { [0] = w.a })
		end
		S_.run = {}
		G.big("Home run!", S(d) .. " m. " .. (if n == 4 then "Grand slam!" else if n == 1 then "One run" else S(n) .. " runs"))
	else
		G.big("Home run!", S(d) .. " m")
	end
	G.sfx(if T(batting()) then "crowd" else "bad")
	S_.st = "dead"
	S_.t = 3
	S_.roll = true
	S_.next = if S_.kind == "derby" then again else nextUp
	if S_.bat == S_.you then
		act(S_.bat, "cheer", 2.4)
	end
end
function setBat()
	Js.Object.assign(S_.bat, { x = 0.1, z = -0.95, vx = 0, vz = 0, act = "", look = 0.15, st = "bat" })
	setUp()
end
function foul()
	if S_.kind == "game" then
		S_.strikes = math.min(2, S_.strikes + 1)
		S_.run = Js.filter(S_.run, function(o)
			return not T(o.bat)
		end)
		for _, o in OF(S_.run) do
			o.go = false
			o.to = o.at
		end
	end
	G.say("Foul ball.")
	S_.st = "dead"
	S_.t = 1.1
	S_.roll = true
	S_.next = if S_.kind == "derby" then again else setBat
end
function call(good, swung)
	if S_.kind == "derby" then
		if T(swung) then
			S_.left -= 1
		end
		G.say(if T(swung) then S(S_.why) .. ". " .. S(S_.left) .. " " .. (if S_.left == 1 then "swing" else "swings") .. " left." else "Let that one go. Wait for yours.")
		S_.st = "dead"
		S_.t = 0.8
		S_.next = again
		return
	end
	S_.st = "dead"
	S_.t = 1
	S_.next = setBat
	if T(good) then
		S_.strikes += 1
		if (S_.strikes or NAN) >= 3 then
			S_.outs += 1
			say(if T(S_.side) then "You strike them out" else "Struck out", "", not not T(S_.side))
			if T(S_.side) then
				gain("baseball", 4)
			end
			S_.gone = { [0] = S_.bat }
			S_.next = nextUp
			S_.t = 1.7
		else
			G.say(if T(swung) then if T(S_.side) then "Swing and a miss." else S(S_.why) .. ". Strike " .. S(S_.strikes) .. "." else "Strike " .. S(S_.strikes) .. ".")
			if T(S_.side) then
				gain("baseball", 0.6)
			end
		end
	else
		S_.balls += 1
		if (S_.balls or NAN) >= 4 then
			say("Walk", "", not T(S_.side))
			local k = 1
			while Js.some(S_.run, function(o)
				return o.at == k
			end) do
				k += 1
			end
			for _, w in OF(S_.run) do
				if (w.at or NAN) < k then
					w.at += 1
					w.to = w.at
				end
			end
			if k >= 4 then
				local w = Js.find(S_.run, function(o)
					return (o.at or NAN) >= 4
				end)
				if w ~= nil then
					S_.run = Js.filter(S_.run, function(o)
						return o ~= w
					end)
					S_.runs[S_.side] += 1
				end
			end
			Js.push(S_.run, { a = S_.bat, at = 1, to = 1, n = 1 })
			S_.bat.look = nil
			S_.bat.st = ""
			S_.next = nextUp
			S_.t = 1.8
		else
			G.say("Ball " .. S(S_.balls) .. ".")
		end
	end
	G.sfx("glove")
end
function turnOver()
	Js.push(S_.by[S_.side], S_.runs[S_.side] - S_.half0)
	if S_.side == 1 or S_.inn == 3 and S_.side == 0 and false then
		if (S_.inn or NAN) >= 3 and S_.runs[0] ~= S_.runs[1] or (S_.inn or NAN) >= 5 then
			return gameEnd()
		end
		S_.inn += 1
		S_.side = 0
	else
		S_.side = 1
		if (S_.inn or NAN) >= 3 and (S_.runs[1] or NAN) > (S_.runs[0] or NAN) then
			return gameEnd()
		end
	end
	G.big(if T(S_.side) then "You pitch" else "You bat", "Inning " .. S(S_.inn) .. ". " .. S(S_.runs[0]) .. " to " .. S(S_.runs[1]))
	if T(S_.side) and not T(S_.told) then
		S_.told = 1
		G.say("Aim with the stick, pick a pitch, then tap again in the green.")
	end
	S_.gone = {}
	half()
	S_.t = 1.6
end
function gameEnd()
	local a, b, w
	do
		local _17 = S_.runs
		a = _17[0]
		b = _17[1]
	end
	w = a > b
	result(
		if w then "You win" else if a == b then "A tie" else "You lose",
		S(a) .. " to " .. S(b) .. " after " .. S(S_.inn) .. " innings." .. (if T(S_.hr) and w then "" else ""),
		{ money = if w then 70 else if a == b then 25 else 0, xp = if w then 26 else 10, win = w }
	)
end
function derbyEnd()
	local n, was
	do
		if G.scored ~= nil then
			G.scored("derby", S_.hr)
		end
	end
	n = S_.hr
	was = if save.best.derby ~= nil then save.best.derby else 0
	if n > was then
		save.best.derby = n
	end
	result(
		S(n) .. " home " .. (if n == 1 then "run" else "runs"),
		(if T(S_.far) then "The longest went " .. S(S_.far) .. " m." else "Aim just under the ball to lift it.") .. (if n > was and T(was) then " That’s your best." else ""),
		{ money = if n >= 7 then 80 else if n >= 4 then 45 else if n >= 2 then 20 else 0, xp = 8, win = n > 1 }
	)
end
function lock()
	local e, a, n
	e = if abs(S_.pm - 0.8) < pz() then 0 else (abs(S_.pm - 0.8) - pz()) * 1.6 + 0.06
	a = R() * 6.28
	n = if has("baseball", "control") then 0.02 else 0.05
	windup(S_.pt, S_.aim.z + cos(a) * (e + R() * n), clamp(S_.aim.y + sin(a) * (e + R() * n), 0.1, 1.7))
	S_.pm = 0
end
do
	SIDE = BB.B
	MD = BB.mound
	FE = BB.fence
end
q = SIDE * Js.Math.SQRT1_2
r = 0.06
BACK = { [0] = PARK.ball[0] - 7, PARK.ball[1] - 9, 0.8 }
US = { shirt = PAL.coral, short = PAL.white, sock = PAL.coral, cap = PAL.mustard, hat = 1 }
TH = { shirt = 0x3c9d8f, short = 0xe8e4da, sock = 0x3c9d8f, cap = 0x24685f, hat = 1 }
BP = { [0] = { [0] = 0, 0 }, { [0] = q, q }, { [0] = q * 2, 0 }, { [0] = q, -q }, { [0] = 0, 0 } }
SPOT = { [0] = { [0] = MD, 0 }, { [0] = -1.7, 0 }, { [0] = 17.5, 14.5 }, { [0] = 25, 8 }, { [0] = 25, -8 }, { [0] = 17.5, -14.5 }, { [0] = 47, -27 }, { [0] = 55, 0 }, { [0] = 47, 27 } }
Z = { w = 0.27, lo = 0.5, hi = 1.18 }
deg = math.pi / 180
NAMES = { [0] = "1st", "2nd", "3rd" }
PITCH = Js.ordered({
	fast = { [0] = "Fastball", 0.9, 0, 0, 0.05 },
	curve = { [0] = "Curve", 1.16, 0.5, 0.22, 0.14 },
	change = { [0] = "Change-up", 1.3, 0.1, 0, 0.1 },
	slider = { [0] = "Slider", 1, 0.12, -0.5, 0.16 },
}, "fast curve change slider")
S_ = Js.ordered({ A = {}, F = {}, run = {}, b = {}, st = "" }, "A F run b st")
where = function(k)
	local P = PITCH[S_.p.type]
	local f = S_.from
	return { x = lerp(f.x, 0.25, k), y = lerp(f.y, S_.p.y, k) + math.sin(math.min(k, 1) * math.pi) * (P[2] + 0.12), z = lerp(f.z, S_.p.z, k) + P[3] * k * (1 - k) * 2.2 }
end
inZone = function(p)
	return abs(p.z) < Z.w + 0.03 and p.y > Z.lo - 0.03 and p.y < Z.hi + 0.03
end
V = 6.35
spd = function(w)
	return V * (if w.a.team == 0 or w.a == S_.you then K("baseball", "legs", 1.1) else lv(0.92, 1, 1.06))
end
say = function(a, b, good)
	if b == nil then
		b = ""
	end
	if good == nil then
		good = true
	end
	G.big(a, b)
	G.sfx(if T(good) then "chime" else "bad")
end
batting = function()
	return S_.side == 0
end
tv = function()
	return if T(S_.side) then 25 * K("baseball", "throw", 1.2) else lv(22, 25, 28)
end
again = function()
	return if (S_.left or NAN) > 0 then setBat() else derbyEnd()
end
mb = function(c, o)
	if o == nil then
		o = 1
	end
	return THREE.MeshBasicMaterial.new({ color = c, transparent = (o or NAN) < 1, opacity = o, depthTest = false })
end
frame = THREE.Group.new()
frame2 = THREE.Group.new()
for _, _18 in OF({ [0] = { [0] = frame, 0.012 }, { [0] = frame2, 0.034 } }) do
	local g = _18[0]
	local k = _18[1]
	for _, _19 in OF({ [0] = { [0] = -Z.w, 0.84, k, Z.hi - Z.lo + k }, { [0] = Z.w, 0.84, k, Z.hi - Z.lo + k }, { [0] = 0, Z.lo, Z.w * 2, k }, { [0] = 0, Z.hi, Z.w * 2, k } }) do
		local x = _19[0]
		local y = _19[1]
		local w = _19[2]
		local h = _19[3]
		local m = THREE.Mesh.new(THREE.BoxGeometry.new(0.01, h, w), mb(0xffffff, 0.75))
		m.position:set(0, y, x)
		g:add(m)
	end
end
tor = function(R0, t, c)
	return THREE.Mesh.new(THREE.TorusGeometry.new(R0, t, 8, 30):rotateY(math.pi / 2), mb(c))
end
cur = tor(0.12, 0.016, 0xf6c445)
aimR = tor(0.13, 0.036, 0xf6c445)
mark = tor(0.1, 0.012, 0xff6a4d)
spot = THREE.Mesh.new(THREE.SphereGeometry.new(0.03, 10, 8), mb(0xff6a4d))
for _, m in OF({ [0] = frame, frame2, cur, aimR, mark, spot }) do
	m.visible = false
	m.renderOrder = 9
	scene:add(m)
end
for _, c in OF(Js.cat(frame.children, frame2.children)) do
	c.renderOrder = 9
end
bat = Builder.new()
	:cyl(0xd9a55f, 0, 0.42, 0, 0.034, 0.5, 0, 0, 0, 10, 0.8)
	:cyl(0xc48b45, 0, 0.1, 0, 0.019, 0.34, 0, 0, 0, 8)
	:cyl(PAL.ink, 0, -0.06, 0, 0.021, 0.16, 0, 0, 0, 8)
	:ball(0xd9a55f, 0, 0.67, 0, 0.029, 0.03, 0.029)
	:ball(PAL.ink, 0, -0.15, 0, 0.03, 0.016, 0.03)
	:mesh()
bat.visible = false
bat.matrixAutoUpdate = false
scene:add(bat)
loc = THREE.Matrix4.new():compose(THREE.Vector3.new(0.02, -0.3, 0.04), THREE.Quaternion.new():setFromEuler(THREE.Euler.new(1.25, 0, 0.35)), THREE.Vector3.new(1, 1, 1))
GAMES.baseball = {
	step = function(dt)
		local b = S_.b
		local f = inField()
		local y = S_.you
		SP.meter = nil
		SP.tags = {}
		if S_.st ~= "play" then
			S_.t += if S_.st == "set" or S_.st == "dead" then -dt else dt
		end
		if not T(S_.side) then
			local c = S_.cur
			c.z = damp(c.z, clamp(I.x, -1, 1) * 0.34, 16, dt)
			c.y = damp(c.y, 0.84 + clamp(I.y, -1, 1) * 0.42, 16, dt)
		end
		do
			if S_.st == "set" then
				hold(b, S_.F[0], dt)
				if not T(S_.side) then
					if (S_.t or NAN) <= 0 then
						local types = if S_.kind == "derby"
							then { [0] = "fast" }
							else lv({ [0] = "fast", "fast", "change" }, { [0] = "fast", "fast", "curve", "change" }, { [0] = "fast", "curve", "change", "slider" })
						local good = S_.kind == "derby" or R() < (if (S_.balls or NAN) > 2 then 0.8 else 0.62)
						local z = if good then (R() - 0.5) * 2 * Z.w * 0.9 else (if R() < 0.5 then -1 else 1) * (Z.w + 0.08 + R() * 0.22)
						local yy = if good then lerp(Z.lo + 0.05, Z.hi - 0.05, R()) else 0.84 + (R() - 0.5) * 1.1
						windup(types[math.floor(R() * LEN(types))], if S_.kind == "derby" then z * 0.6 else z, if S_.kind == "derby" then lerp(0.68, 1, R()) else clamp(yy, 0.25, 1.5))
					end
				else
					local a = S_.aim
					a.z = clamp(a.z - I.x * 0.9 * dt, -0.55, 0.55)
					a.y = clamp(a.y + I.y * 0.9 * dt, 0.3, 1.4)
					for _, k in OF(Js.Object.keys(PITCH)) do
						if T(I.hit["p_" .. S(k)]) and (S_.t or NAN) <= 0 then
							if not T(S_.pm) then
								S_.pm = 0.001
								S_.pt = k
							else
								lock()
							end
							I.hit["p_" .. S(k)] = false
						end
					end
					if T(S_.pm) then
						S_.pm += dt / 0.85
						if T(I.hit.now) then
							lock()
						end
						if (S_.pm or NAN) > 1.15 then
							lock()
						end
						SP.meter = { v = math.min(S_.pm, 1.18), zone = { [0] = 0.8 - pz(), 0.8 + pz() } }
					end
				end
			else
				do
					if S_.st == "wind" then
						hold(b, S_.F[0], dt)
						if not T(S_.side) and T(I.hit.swing) then
							G.say("Too soon.")
						end
						if (S_.t or NAN) >= 0.68 then
							release()
						end
					else
						do
							if S_.st == "pitch" then
								local k = S_.t / S_.T
								Js.Object.assign(b, where(k))
								if not T(S_.side) and T(I.hit.swing) and not T(S_.sw) then
									S_.sw = { at = S_.t }
									act(S_.bat, "swing", 0.42)
									G.sfx("whoosh")
								end
								if T(S_.side) and T(S_.will) and not T(S_.sw) and (S_.t or NAN) > S_.T - 0.17 then
									S_.sw = { at = S_.t }
									act(S_.bat, "swing", 0.42)
								end
								if k >= 1 and not T(S_.done) then
									S_.done = true
									local h = if T(S_.side) then S_.hitk else if T(S_.sw) then yourSwing() else nil
									if T(h) then
										S_.done = false
										crack(h)
									end
								elseif k >= 1 and not T(S_.side) and not T(S_.sw) and T(I.hit.swing) then
									S_.why = "Late"
									S_.sw = { at = S_.t }
								end
								if T(S_.done) and k >= 1 + 0.13 then
									S_.done = false
									call(not not T(S_.sw) or inZone(S_.p), not not T(S_.sw))
								end
							else
								do
									if S_.st == "play" then
										if S_.kind == "derby" then
											S_.t += dt
											for i = 0, 1 do
												step(b, dt / 2)
											end
											if not T(b.n) then
												S_.dist = hyp(b.x, b.z)
											end
											if T(S_.foul) and (T(b.n) or (S_.t or NAN) > 2.5) then
												foul()
											elseif T(b.out) then
												homer()
											elseif (S_.t or NAN) > 1 and (b.n or NAN) > 1 or (S_.t or NAN) > 7 then
												local d = math.floor(S_.dist + 0.5)
												G.say(S(d) .. " m" .. (if (S_.h.th or NAN) > 48 then ". Popped up." else if (S_.h.th or NAN) < 8 then ". Hit it lower to lift it." else "."))
												gain("baseball", 1)
												S_.st = "dead"
												S_.t = 0.7
												S_.roll = true
												S_.next = again
											end
										else
											if T(I.hit.go) then
												S_.go = true
												G.say("Runners, go!")
											end
											inPlay(dt)
										end
									else
										do
											if S_.st == "dead" then
												if T(S_.roll) then
													for i = 0, 1 do
														step(b, dt / 2)
													end
												end
												for _, o in OF(S_.F) do
													go(o, o.x, o.z, 0, dt, 4)
												end
												do
													for _, w in OF(S_.run) do
														local x, z
														do
															local _20 = BP[w.at]
															x = _20[0]
															z = _20[1]
														end
														go(w.a, x, z, 5, dt, 7, 0.1)
													end
												end
												if (S_.t or NAN) <= 0 then
													S_.roll = false
													S_.gone = {}
													if S_.kind == "game" and ((S_.outs or NAN) >= 3 or S_.runs[S_.side] - S_.half0 >= 5) then
														if (S_.outs or NAN) < 3 then
															G.say("Five runs is the most in one inning.")
														end
														turnOver()
													else
														S_.next()
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end
		if not T(SP.on) then
			return
		end
		if Js.includes({ [0] = "set", "wind" }, S_.st) then
			for _, o in OF(S_.F) do
				if hyp(o.x - o.home[0], o.z - o.home[1]) > 0.2 then
					go(Js.unpack(Js.cat({ [0] = o }, o.home, { [0] = 7, dt, 6, 0.1 })))
					o.look = if hyp(o.vx, o.vz) > 1 then nil else if o.pos == 1 then math.pi / 2 else -math.pi / 2
				else
					o.vz = 0
					o.vx = 0
				end
			end
		end
		do
			for _, w in OF(S_.run) do
				do
					if S_.st ~= "play" and S_.st ~= "dead" then
						local x, z
						do
							local _21 = BP[w.at]
							x = _21[0]
							z = _21[1]
						end
						go(w.a, x, z, 5, dt, 7, 0.1)
						w.a.look = -math.pi / 2
					end
				end
			end
		end
		local all = Js.Set.new(Js.cat(
			S_.F,
			Js.map(S_.run, function(w)
				return w.a
			end),
			{ [0] = S_.bat },
			if S_.gone ~= nil then S_.gone else {}
		))
		for _, a in OF(all) do
			live(a, dt)
			if Js.includes(if S_.gone ~= nil then S_.gone else {}, a) and S_.st ~= "play" then
				go(a, -9, if a.z < 0 then -9 else 9, 4, dt)
			end
		end
		all:delete(y)
		do
			local _23 = T(S_.bat) and not Js.some(S_.run, function(w)
				return w.a == S_.bat
			end)
			if _23 then
				local _22
				do
					if S_.gone ~= nil then
						_22 = Js.includes(S_.gone, S_.bat)
					end
				end
				_23 = T(_22)
			end
			if _23 then
				all:delete(S_.bat)
			end
		end
		local see = Js.includes({ [0] = "set", "wind", "pitch" }, S_.st)
		drawCrew(Js.cat(all))
		drawYou(y)
		showBall("ball", O.x + b.x, FLOOR + b.y, O.z + b.z, if T(S_.side) and see then 0.0016 else if S_.st == "pitch" then 0.0085 else 0.0065)
		local at = S_.bat
		local bh = Js.includes({ [0] = "set", "wind", "pitch" }, S_.st) or at.act == "swing"
		bat.visible = bh
		if bh then
			if at == y then
				bat.matrix:multiplyMatrices(fig.arm[1].e.matrixWorld, loc)
			elseif T(at.hm) then
				bat.matrix:multiplyMatrices(at.hm, loc)
			end
		end
		local px = O.x + 0.25
		local tell = if has("baseball", "eye") then lv(0, 0.05, 0.28) else lv(0.05, 0.32, 0.55)
		local k = S_.t / (if T(S_.T) then S_.T else 1)
		frame.visible = see and not T(S_.side)
		frame2.visible = see and not not T(S_.side)
		frame.position:set(px, FLOOR, O.z)
		frame2.position:copy(frame.position)
		cur.visible = see and not T(S_.side)
		aimR.visible = S_.st == "set" and not not T(S_.side)
		local c = if T(S_.side) then S_.aim else S_.cur
		cur.position:set(px, FLOOR + c.y, O.z + c.z)
		aimR.position:copy(cur.position)
		cur.scale:setScalar(if T(S_.side) then 1 else K("baseball", "contact", 1.25))
		local mk = not T(S_.side) and S_.st == "pitch" and k > tell and k <= 1.02
		spot.visible = mk
		mark.visible = mk
		if mk then
			mark.position:set(px, FLOOR + S_.p.y, O.z + S_.p.z)
			spot.position:copy(mark.position)
			mark.scale:setScalar(0.35 + (1 - k) * 4.2)
		end
		if S_.st == "play" or S_.st == "dead" and T(S_.roll) then
			local d = hyp(b.x, b.z)
			local yaw = math.atan2(math.max(b.x, 4), b.z * 0.9)
			watch(clamp(b.x * 0.72, 2, 60), math.max(1, b.y * 0.55), b.z * 0.72, yaw, 13 + d * 0.1, 1.5, 0.14, 3.2, 3.6, dt)
		elseif S_.st == "dead" and S_.kind == "game" and S_.ht ~= nil and T(S_.held) then
			watch(q * 0.8, 1, 0, math.pi / 2, 24, 2, 0.3, 3, 3, dt)
		elseif T(S_.side) then
			watch(MD, 0.75, -0.85, -math.pi / 2 + 0.055, 26, 0.42, -0.13, 6, 7, dt, 8.8)
		else
			watch(0.25, 0.55, 0.12, math.pi / 2, 2.95, 0.5, -0.14, 6, 8, dt, 46)
		end
		if see then
			S_.held = nil
		end
		S_.F[1].hide = not T(S_.side) and see
		if S_.kind == "derby" then
			SP.name = "Home run derby"
			SP.num = S(S_.hr)
			SP.unit = "home runs"
			SP.rows = { [0] = S(S_.left) .. " " .. (if S_.left == 1 then "swing" else "swings") .. " left" }
			if T(S_.far) then
				Js.push(SP.rows, "Longest " .. S(S_.far) .. " m")
			end
		else
			SP.name = if T(S_.side) then "Pitching" else "Batting"
			SP.num = S(S_.runs[0]) .. "–" .. S(S_.runs[1])
			local on = Js.map(
				Js.filter({ [0] = 1, 2, 3 }, function(k)
					return Js.some(S_.run, function(w)
						return w.at == k
					end)
				end),
				function(k)
					return NAMES[k - 1]
				end
			)
			SP.rows = {
				[0] = "Inning " .. S(S_.inn) .. ", " .. S(math.min(3, S_.outs)) .. " out",
				S(S_.balls) .. " " .. (if S_.balls == 1 then "ball" else "balls") .. ", " .. S(S_.strikes) .. " " .. (if S_.strikes == 1 then "strike" else "strikes"),
			}
			if LEN(on) ~= 0 then
				Js.push(SP.rows, "Runners on " .. Js.join(on, " and "))
			end
			if T(S_.side) and T(S_.pm) then
				Js.push(SP.rows, PITCH[S_.pt][0])
			end
		end
	end,
	pads = function(add)
		if T(S_.side) then
			if S_.st == "set" then
				if T(S_.pm) then
					add("now", "Now", "Space", "stop big")
				else
					add("p_fast", "Fastball", "Space", "main")
					add("p_curve", "Curve", "KeyQ")
					add("p_change", "Change", "KeyE")
					if has("baseball", "slider") then
						add("p_slider", "Slider", "KeyR")
					end
				end
			end
			return
		end
		if S_.st == "play" and S_.kind == "game" then
			add("go", if T(S_.go) then "Going!" else "Extra base", "Space", "main")
			return
		end
		add("swing", "Swing", "Space", "main big")
	end,
	stop = function()
		for _, m in OF({ [0] = frame, frame2, cur, aimR, mark, spot, bat }) do
			m.visible = false
		end
	end,
	S = S_,
}
pz = function()
	return (if has("baseball", "control") then 0.13 else 0.085) * lv(1.5, 1, 0.7)
end
hold = function(b, f, dt)
	local h = f.hand[1]
	b.x = damp(b.x, h.x - O.x, 40, dt)
	b.y = damp(b.y, h.y - FLOOR, 40, dt)
	b.z = damp(b.z, h.z - O.z, 40, dt)
end
Js.on[ballGame].kind = "game"
Js.on[derby].kind = "derby"
return M
