--!nocheck
-- Basketball
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, NAN, OF, S = Js.T, Js.NAN, Js.OF, Js.S
local W_sport = require(Web.Games.Sport)
local G, R, hyp, HP, damp, lv, SP, I = W_sport.G, W_sport.R, W_sport.hyp, W_sport.HP, W_sport.damp, W_sport.lv, W_sport.SP, W_sport.I
local has, O, sin, abs, PAL, cos, go, save = W_sport.has, W_sport.O, W_sport.sin, W_sport.abs, W_sport.PAL, W_sport.cos, W_sport.go, W_sport.save
local gain, act, FLOOR, clamp, drive, PARK, ath, Builder = W_sport.gain, W_sport.act, W_sport.FLOOR, W_sport.clamp, W_sport.drive, W_sport.PARK, W_sport.ath, W_sport.Builder
local lerp, K, live, begin, result, watch, scene, matS = W_sport.lerp, W_sport.K, W_sport.live, W_sport.begin, W_sport.result, W_sport.watch, W_sport.scene, W_sport.matS
local apart, drawCrew, drawYou, showBall, fly, lob, spin, inField = W_sport.apart, W_sport.drawCrew, W_sport.drawYou, W_sport.showBall, W_sport.fly, W_sport.lob, W_sport.spin, W_sport.inField
local GAMES, stamina = W_sport.GAMES, W_sport.stamina
local M = {}
local S_, hx, r, dH, hy, MID, rack, MED, toH, check, shootUp, racks
local rr, TOPX, release, hoop, spare, BACK, green, RK, spot, done, hoopsGame, one
local player, rival, end_, ANG, threes, contest
function hoopsGame()
	begin("hoops", "one", PARK.hoops, BACK)
	Js.Object.assign(S_, { kind = "one", A = { [0] = ath({ id = 0 }), ath({ id = 2, team = 1, shirt = PAL.plum, short = PAL.white, sock = PAL.white }) }, score = { [0] = 0, 0 } })
	G.cam.yaw = math.pi / 2
	check(0)
	G.say("Hold Shoot to jump, and let go in the green. Drive to the hoop for a layup.")
end
M.hoopsGame = hoopsGame
function check(i)
	local a, d
	S_.st = "check"
	S_.t = 1.2
	S_.own = i
	S_.sh = nil
	S_.clear = true
	a = S_.A[i]
	d = S_.A[1 - i]
	Js.Object.assign(a, { x = TOPX, z = 0, vx = 0, vz = 0, y = 0, vy = 0, act = "", look = math.pi / 2, stun = 0 })
	Js.Object.assign(d, { x = TOPX + 1.9, z = 0, vx = 0, vz = 0, y = 0, vy = 0, act = "", look = -math.pi / 2, stun = 0 })
	S_.b = Js.ordered({ x = a.x, y = 1, z = 0, vx = 0, vy = 0, vz = 0 }, "x y z vx vy vz")
	S_.ai = { t = 0.6, tx = TOPX, tz = 0 }
	S_.scored = false
end
function shootUp(i, how)
	local a, T_
	a = S_.A[i]
	T_ = if how == "layup" then 0.5 else if how == "dunk" then 0.62 else if T(i) then 0.72 else 0.78 / K("hoops", "quick", 1.25)
	S_.sh = { i = i, how = how, t = 0, T = T_, d = dH(a) }
	act(a, if how == "shoot" then "shoot" else "layup", T_ * 1.15, how == "shoot")
	if how == "layup" then
		a.vy = 3.6
	end
	do
		if how == "dunk" then
			local n
			do
				local _1 = dH(a)
				n = if T(_1) then _1 else 1
			end
			local t = 0.5
			a.vx = (hx - 0.35 - a.x) / t
			a.vz = -a.z / t
			a.vy = 6.4
		end
	end
	G.sfx("hop")
end
function release(err, i, how)
	local a, b, d, z, o, gap, T_, s, m, off, side, n
	local ux, uz
	a = S_.A[i]
	b = S_.b
	d = dH(a)
	z = a.z
	o = S_.A[1 - i]
	gap = if T(o) then hyp(o.x - a.x, o.z - a.z) else 9
	S_.sh = nil
	S_.own = -1
	S_.last = i
	S_.val = if d > (HP.arc or NAN) then 2 else 1
	S_.scored = false
	S_.rim = 0
	a.cool = 0.45
	b.x = a.x + sin(a.yaw) * 0.22
	b.z = a.z + cos(a.yaw) * 0.22
	b.y = 2.35 + a.y
	if how == "dunk" then
		Js.Object.assign(b, { x = hx, z = 0, y = hy + 0.16, vx = 0, vz = 0, vy = -4.5 })
		G.sfx("dunk")
		G.shake = 0.12
		return
	end
	if T(o) and i == 0 and gap < 1.35 and o.y > 0.3 and R() < lv(0.1, 0.2, 0.42) * (if how == "layup" then 0.7 else 1) then
		b.vx = -4 - R() * 3
		b.vz = (R() - 0.5) * 6
		b.vy = 1.5
		G.sfx("knock")
		return G.say("Blocked.")
	end
	if i == 1 and gap < 1.55 and o.y > 0.28 then
		b.vx = -4 - R() * 3
		b.vz = (R() - 0.5) * 6
		b.vy = 1
		G.sfx("knock")
		gain("hoops", 4)
		return G.say("You block it!")
	end
	T_ = if how == "layup" then 0.52 else 0.66 + d * 0.082
	do
		local _2 = math.sign(err)
		s = if _2 ~= 0 then _2 else 1
	end
	m = abs(err)
	off = if m < 0.001 then (R() - 0.5) * 0.07 else s * (0.16 + m * 1.3) * (0.6 + d * 0.07)
	side = (R() - 0.5) * (if m < 0.001 then 0.06 else 0.1 + m * 0.8)
	n = if T(d) then d else 1
	ux = (hx - a.x) / n
	uz = -z / n
	lob(b, hx + ux * off - uz * side, hy + 0.02, uz * off + ux * side, T_)
	b.vy += 0.02
	G.sfx("putt")
end
function hoop(dt)
	local b, y0, X, dx, dz, D, qx, qz, ex, ey, ez, e
	b = S_.b
	y0 = b.y
	fly(b, dt, { r = r, e = 0.72, mu = 1.1, drag = 0, wind = 0 })
	if T(b.hit) then
		if (b.hit or NAN) > 1 then
			G.sfx("bounce")
		end
		b.hit = 0
	end
	X = hx + 0.4
	if b.x + r > X and b.x - r < X + 0.12 and abs(b.z) < 0.92 and b.y > 2.85 and b.y < 4.02 and (b.vx or NAN) > 0 then
		b.x = X - r
		b.vx *= -0.62
		b.vy *= 0.92
		G.sfx("knock")
		S_.rim = 1
	end
	dx = b.x - hx
	dz = b.z
	do
		local _3 = hyp(dx, dz)
		D = if T(_3) then _3 else 0.0001
	end
	qx = hx + dx / D * rr
	qz = dz / D * rr
	ex = b.x - qx
	ey = b.y - hy
	ez = b.z - qz
	e = hyp(ex, ey, ez)
	if e < r + 0.018 and e > 0.0001 then
		local nx = ex / e
		local ny = ey / e
		local nz = ez / e
		local v = b.vx * nx + b.vy * ny + b.vz * nz
		b.x = qx + nx * (r + 0.019)
		b.y = hy + ny * (r + 0.019)
		b.z = qz + nz * (r + 0.019)
		if v < 0 then
			b.vx -= 1.55 * v * nx
			b.vy -= 1.55 * v * ny
			b.vz -= 1.55 * v * nz
			if v < -0.7 then
				G.sfx("rim")
			end
			S_.rim = 1
		end
	end
	if y0 > hy and b.y <= hy and D < rr - 0.02 and not T(S_.scored) then
		S_.scored = true
		b.vx *= 0.25
		b.vz *= 0.25
		b.vy = math.max(b.vy, -3.2)
		return true
	end
	if T(S_.scored) and b.y > 2.4 and b.y < hy then
		b.x = damp(b.x, hx, 14, dt)
		b.z = damp(b.z, 0, 14, dt)
	end
	return false
end
function one(dt)
	local a, o, b
	do
		local _4 = S_.A
		a = _4[0]
		o = _4[1]
	end
	b = S_.b
	S_.t -= dt
	for _, q in OF(S_.A) do
		q.cool = math.max(0, (if q.cool ~= nil then q.cool else 0) - dt)
		q.stun = math.max(0, (if q.stun ~= nil then q.stun else 0) - dt)
		q.dribble = false
	end
	if S_.st == "check" then
		o.vz = 0
		o.vx = 0
		a.vz = o.vx
		a.vx = a.vz
		if (S_.t or NAN) <= 0 then
			S_.st = "play"
			o.look = nil
			a.look = nil
			G.sfx("tick2")
		end
	elseif S_.st == "made" then
		go(a, a.x, a.z, 0, dt)
		go(o, o.x, o.z, 0, dt)
		for i = 0, 3 do
			hoop(dt / 4)
		end
		if (S_.t or NAN) <= 0 then
			if (S_.score[0] or NAN) >= 11 or (S_.score[1] or NAN) >= 11 then
				return end_()
			end
			check(1 - S_.last)
		end
	else
		player(a, o, dt)
		rival(o, a, dt)
		local sh = S_.sh
		if T(sh) then
			local q = S_.A[sh.i]
			sh.t += dt
			q.look = toH(q)
			if sh.how == "shoot" then
				if (sh.t or NAN) > sh.T * 0.42 and not T(sh.up) then
					sh.up = 1
					q.vy = 3.05
				end
				q.vx *= 1 - 6 * dt
				q.vz *= 1 - 6 * dt
			end
			local near = hyp(a.x - o.x, a.z - o.z)
			if sh.i == 0 and sh.how == "shoot" then
				local v = sh.t / sh.T
				local w = green(sh.d, near)
				SP.meter = { v = v, zone = { [0] = MID - w / 2, MID + w / 2 } }
				if not T(I.b.shoot) or v >= 1.18 then
					local e = v - MID
					release(if abs(e) < w / 2 then 0 else e - math.sign(e) * w / 2, 0, "shoot")
				end
			elseif (sh.t or NAN) > sh.T * (if sh.how == "shoot" then 0.74 else 0.62) then
				local con = if near < 1.6 then (1.6 - near) * 0.5 + (if (if T(sh.i) then a else o).y > 0.2 then 0.12 else 0) else 0
				local sf = has("hoops", "finish")
				local e = 0
				if sh.how == "layup" then
					local p = (if T(sh.i) then lv(0.5, 0.6, 0.8) else if sf then 0.97 else 0.86) - con * (if T(sh.i) then 0.7 else if sf then 0.25 else 0.55)
					e = if R() < p then 0 else (if R() < 0.5 then -1 else 1) * (0.12 + R() * 0.2)
				elseif sh.how == "shoot" then
					local p = lv(0.24, 0.31, 0.45) + (if (sh.d or NAN) < 5 then 0.1 else 0) - con * 0.75
					e = if R() < p then 0 else (if R() < 0.5 then -1 else 1) * (0.05 + R() * 0.28)
				end
				release(e, sh.i, sh.how)
			end
		end
		if (S_.own or NAN) >= 0 then
			local q = S_.A[S_.own]
			b.vy = 0
			b.vz = 0
			b.vx = b.vz
			if T(S_.sh) then
				local h = q.hand[1]
				b.x = damp(b.x, h.x - O.x, 30, dt)
				b.y = damp(b.y, h.y - FLOOR + 0.1, 30, dt)
				b.z = damp(b.z, h.z - O.z, 30, dt)
			else
				q.dribble = true
				local v = hyp(q.vx, q.vz)
				local s = abs(sin(q.ph * 0.9 + 1))
				local rx = -cos(q.yaw) * 0.34 + sin(q.yaw) * (0.3 + v * 0.03)
				local rz = sin(q.yaw) * 0.34 + cos(q.yaw) * (0.3 + v * 0.03)
				b.x = damp(b.x, q.x + rx, 24, dt)
				b.z = damp(b.z, q.z + rz, 24, dt)
				b.y = r + s * 0.78
				if s < 0.12 and not T(S_.pat) then
					S_.pat = 1
					G.sfx("pat")
				end
				if s > 0.4 then
					S_.pat = 0
				end
			end
			if not T(S_.clear) and dH(q) > HP.arc + 0.1 then
				S_.clear = true
				if not T(S_.own) then
					G.say("Cleared. Go!")
				end
			end
			if abs(q.z) > HP.W + 0.1 or q.x > HP.L + 0.1 then
				G.say("Out of bounds.")
				G.sfx("whistle")
				return check(1 - S_.own)
			end
		else
			for i = 0, 3 do
				if T(hoop(dt / 4)) then
					S_.score[S_.last] += S_.val
					S_.st = "made"
					S_.t = 1.7
					local me = S_.last == 0
					G.big(if me then if T(S_.rim) then "It drops!" else "Swish!" else "They score", S(S_.score[0]) .. " to " .. S(S_.score[1]))
					G.sfx(if me then "swish" else "bad")
					if me then
						gain("hoops", if S_.val == 2 then 6 else 4)
					end
					return
				end
			end
			for _, i in OF(if R() < 0.5 then { [0] = 0, 1 } else { [0] = 1, 0 }) do
				local q = S_.A[i]
				if (q.cool or NAN) > 0 or (q.stun or NAN) > 0 then
					continue
				end
				if hyp(q.x - b.x, q.z - b.z) < 0.95 and b.y < 2.25 + q.y and b.y > q.y - 0.1 then
					local flip = i ~= S_.last
					S_.own = i
					S_.sh = nil
					q.cool = 0.2
					if flip then
						S_.clear = false
					end
					S_.ai.t = 0.3
					if i == 0 then
						gain("hoops", 1.5)
						if flip then
							G.say("Your ball. Take it back past the arc.")
						end
					end
					G.sfx("knock")
					break
				end
			end
			if abs(b.z) > HP.W + 0.6 or b.x > HP.L + 0.9 or b.x < -3 then
				G.say("Out of bounds.")
				G.sfx("whistle")
				return check(1 - S_.last)
			end
		end
	end
	apart(S_.A, 0.72)
	for _, q in OF(S_.A) do
		q.x = clamp(q.x, -2.5, HP.L + 0.6)
		q.z = clamp(q.z, -HP.W - 0.6, HP.W + 0.6)
		live(q, dt)
	end
end
function player(a, o, dt)
	local f, mine, sh, s, v
	f = inField()
	mine = S_.own == 0
	sh = (S_.sh and S_.sh.i) == 0
	if (a.stun or NAN) > 0 then
		return go(a, a.x, a.z, 0, dt, 6)
	end
	if sh then
		return
	end
	s = stamina(dt, if T(I.b.sprint) then (f.m or NAN) > 0.3 else I.b.sprint, if has("hoops", "engine") then 0.5 else 1)
	v = (if T(s) then 6.7 else 5.1) * (if mine then 0.93 else 1)
	if a.y <= 0 then
		drive(a, f.x, f.z, v, dt, 9)
	end
	a.look = if mine then if (f.m or NAN) > 0.3 then nil else toH(a) else math.atan2(o.x - a.x, o.z - a.z)
	a.st = if mine then "" else if S_.own == 1 then "wide" else ""
	a.cr = (if a.cr ~= nil then a.cr else 0) - dt
	if not T(I.b.shoot) then
		S_.used = false
	end
	do
		if mine then
			do
				if T(I.hit.shoot) or T(I.b.shoot) and not T(S_.used) then
					S_.used = true
					if not T(S_.clear) then
						I.b.shoot = false
						G.say("Take it back past the arc first.")
						G.sfx("bad")
					else
						local d = dH(a)
						shootUp(0, if has("hoops", "dunk") and T(s) and d < 3.4 and d > 0.5 then "dunk" else if d < 2.7 and ((f.m or NAN) > 0.3 or d < 1.6) then "layup" else "shoot")
					end
				else
					do
						if T(I.hit.cross) and has("hoops", "cross") and (a.cr or NAN) < -1.1 then
							a.cr = 0.3
							local n
							do
								local _5 = math.sign(f.z)
								n = if _5 ~= 0 then _5 else if R() < 0.5 then -1 else 1
							end
							a.vz += n * 6.5
							a.vx += f.x * 2
							G.sfx("whoosh")
							if hyp(o.x - a.x, o.z - a.z) < 2.3 then
								o.stun = lv(0.85, 0.6, 0.4)
								gain("hoops", 1.5)
							end
						end
					end
				end
			end
		else
			if T(I.hit.jump) and a.y <= 0 then
				a.vy = 4.1 * K("hoops", "hops", 1.14)
				act(a, "up", 0.7)
				G.sfx("hop")
			end
			if T(I.hit.steal) and S_.own == 1 and not ((a.cool or NAN) > 0) then
				local d = hyp(o.x - a.x, o.z - a.z)
				act(a, "layup", 0.3)
				a.cool = 0.6
				if d < 1.55 and not T(S_.sh) and R() < (if has("hoops", "hands") then 0.5 else 0.3) * lv(1.3, 1, 0.75) then
					S_.own = 0
					S_.clear = false
					o.stun = 0.6
					o.cool = 0.6
					gain("hoops", 3.5)
					G.say("Stolen! Take it back past the arc.")
					G.sfx("chime")
				elseif d < 2.4 then
					a.stun = 0.35
				end
			end
		end
	end
end
function rival(o, a, dt)
	local b, sp, A, T_
	b = S_.b
	sp = lv(4.3, 4.75, 5.5)
	A = S_.ai
	A.t -= dt
	if (o.stun or NAN) > 0 then
		return go(o, o.x, o.z, 0, dt, 6)
	end
	if (S_.sh and S_.sh.i) == 1 then
		return
	end
	o.st = ""
	do
		if S_.own == 1 then
			local d = dH(o)
			local gap = hyp(a.x - o.x, a.z - o.z)
			local between = (a.x - o.x) * (hx - o.x) + (a.z - o.z) * -o.z > 0
			o.look = nil
			do
				if not T(S_.clear) then
					A.tx = hx - 7.4
					A.tz = o.z * 0.8
					if d > (HP.arc or NAN) then
						A.t = 0.2
					end
					local _7 = A.tx - o.x
					local _6 = hyp(A.tx - o.x, A.tz - o.z)
					local _10 = _7 / (if T(_6) then _6 else 1)
					local _9 = A.tz - o.z
					local _8 = hyp(A.tx - o.x, A.tz - o.z)
					return drive(o, _10, _9 / (if T(_8) then _8 else 1), sp, dt, 7)
				end
			end
			if d < 2.3 and o.y <= 0 then
				return shootUp(1, "layup")
			end
			if (A.t or NAN) <= 0 then
				A.t = lv(0.8, 0.65, 0.42) + R() * 0.3
				if d < 7.4 and gap > (if d < 5 then 1.25 else 1.7) and R() < 0.55 then
					return shootUp(1, "shoot")
				end
				if R() < 0.62 then
					local s = if a.z > o.z then -1 else 1
					A.tx = hx - 1
					A.tz = s * 1.6
					A.go = 1
				else
					A.tx = hx - 3 - R() * 4.5
					A.tz = (R() - 0.5) * 8
					A.go = 0.8
				end
			end
			local n
			do
				local _11 = hyp(A.tx - o.x, A.tz - o.z)
				n = if T(_11) then _11 else 1
			end
			local ux = (A.tx - o.x) / n
			local uz = (A.tz - o.z) / n
			do
				if gap < 1.7 and between then
					local s
					do
						local _12 = A.tz - o.z
						s = if (if _12 ~= 0 then _12 else 1) > 0 then 1 else -1
					end
					uz += s * 0.9
					ux *= 0.6
				end
			end
			local m
			do
				local _13 = hyp(ux, uz)
				m = if T(_13) then _13 else 1
			end
			if n < 0.5 then
				return drive(o, 0, 0, 0, dt, 7)
			end
			return drive(o, ux / m, uz / m, sp * (if A.go ~= nil then A.go else 1), dt, 6)
		end
	end
	do
		if S_.own == 0 then
			o.look = math.atan2(a.x - o.x, a.z - o.z)
			o.st = "wide"
			local k = lv(3.6, 4.6, 8)
			A.gx = damp(if A.gx ~= nil then A.gx else a.x, a.x + a.vx * 0.12, k, dt)
			A.gz = damp(if A.gz ~= nil then A.gz else a.z, a.z + a.vz * 0.12, k, dt)
			local d
			do
				local _14 = hyp(hx - A.gx, A.gz)
				d = if T(_14) then _14 else 1
			end
			local gapx = math.min(1.25, d * 0.5)
			go(o, A.gx + (hx - A.gx) / d * gapx, A.gz - A.gz / d * gapx, sp, dt, 8, 0.05)
			local g = hyp(a.x - o.x, a.z - o.z)
			if T(S_.sh) and not T(S_.sh.saw) and (S_.sh.t or NAN) > lv(0.44, 0.36, 0.24) then
				S_.sh.saw = 1
				if g < 2.1 and R() < 0.85 then
					o.vy = 4
					act(o, "up", 0.7)
				end
			end
			if not T(S_.sh) and g < 0.95 and hyp(a.vx, a.vz) < 2.5 and R() < lv(0.15, 0.3, 0.7) * dt then
				S_.own = 1
				S_.clear = false
				a.stun = 0.45
				a.cool = 0.5
				G.say("They poked it away.")
				G.sfx("bad")
			end
			return
		end
	end
	o.look = nil
	T_ = clamp((b.vy + math.sqrt(math.max(0, b.vy * b.vy + 19.6 * math.max(0, b.y - 1.6)))) / 9.8, 0, 1.4)
	go(o, if T(S_.rim) or S_.last == 1 or (b.vy or NAN) < 0 then b.x + b.vx * T_ else o.x, if T(S_.rim) or S_.last == 1 or (b.vy or NAN) < 0 then b.z + b.vz * T_ else o.z, sp, dt, 7, 0.1)
	if hyp(o.x - b.x, o.z - b.z) < 1.1 and b.y > 2.4 and b.y < 3.1 and o.y <= 0 and (b.vy or NAN) < 0 and R() < lv(0.3, 0.6, 0.9) * dt * 9 then
		o.vy = 3.9
		act(o, "up", 0.6)
	end
end
function end_()
	local a, b, w
	do
		local _15 = S_.score
		a = _15[0]
		b = _15[1]
	end
	w = a > b
	result(if w then "You win" else "You lose", S(a) .. " to " .. S(b) .. ".", { money = if w then 50 else 0, xp = if w then 20 else 8, win = w })
end
function threes()
	begin("hoops", "threes", PARK.hoops, BACK)
	Js.Object.assign(S_, { kind = "threes", A = { [0] = ath({ id = 0 }) }, pts = 0, n = 0, left = 70, made = 0, cd = 2.6, last = 9, air = {} })
	spot(0)
	G.say("Hold Shoot and let go in the green. Gold balls count double.")
end
M.threes = threes
function spot(k)
	local q, a
	q = racks[k]
	a = S_.A[0]
	S_.k = k
	Js.Object.assign(a, { x = q.x, z = q.z, vx = 0, vz = 0, y = 0, vy = 0, act = "" })
	a.yaw = toH(a)
	a.look = a.yaw
	S_.own = 0
	S_.sh = nil
	S_.wait = 0.25
	G.cam.yaw = a.yaw
end
function contest(dt)
	local a, b
	a = S_.A[0]
	b = S_.b
	if (S_.cd or NAN) > 0 then
		S_.cd -= dt
		local n = math.ceil(S_.cd / 0.85)
		if n ~= S_.last then
			S_.last = n
			G.big(if n > 0 then S(n) else "Go", if n > 0 then "Five racks, five balls each, 70 seconds" else "")
			G.sfx(if n > 0 then "tick2" else "whistle")
		end
	else
		S_.left -= dt
	end
	a.look = toH(a)
	a.st = "hold"
	S_.wait -= dt
	if S_.own == 0 then
		local h = a.hand[1]
		if T(S_.sh) then
			local sh = S_.sh
			sh.t += dt
			if (sh.t or NAN) > sh.T * 0.42 and not T(sh.up) then
				sh.up = 1
				a.vy = 3.05
			end
			local v = sh.t / sh.T
			local w = green(sh.d, 9)
			SP.meter = { v = v, zone = { [0] = MID - w / 2, MID + w / 2 } }
			if not T(I.b.shoot) or v >= 1.18 then
				local e = v - MID
				local money = math.fmod(S_.n, 5) == 4
				release(if abs(e) < w / 2 then 0 else e - math.sign(e) * w / 2, 0, "shoot")
				Js.push(S_.air, Js.Object.assign({}, S_.b, { money = money, sc = false, t = 0 }))
				S_.n += 1
				S_.wait = 0.5
			end
		elseif T(I.hit.shoot) and (S_.cd or NAN) <= 0 and (S_.wait or NAN) <= 0 and (S_.left or NAN) > 0 then
			shootUp(0, "shoot")
		end
		b.x = damp(if b.x ~= nil then b.x else a.x, h.x - O.x, 40, dt)
		b.y = damp(if b.y ~= nil then b.y else 1, h.y - FLOOR + 0.08, 40, dt)
		b.z = damp(if b.z ~= nil then b.z else a.z, h.z - O.z, 40, dt)
	elseif (S_.wait or NAN) <= 0 then
		if (S_.n or NAN) >= 25 or (S_.left or NAN) <= 0 then
			if not Js.some(S_.air, function(q)
				return (q.t or NAN) < 2
			end) then
				return done()
			end
		elseif math.fmod(S_.n, 5) == 0 and S_.n / 5 ~= S_.k then
			spot(S_.n / 5)
		else
			S_.own = 0
			a.act = ""
			S_.wait = 0.08
		end
	end
	if (S_.left or NAN) <= 0 and S_.own == 0 and not T(S_.sh) and not Js.some(S_.air, function(q)
		return (q.t or NAN) < 2
	end) then
		return done()
	end
	for _, q in OF(S_.air) do
		q.t += dt
		local keep = S_.b
		local sc = S_.scored
		S_.b = q
		S_.scored = q.sc
		for i = 0, 3 do
			if T(hoop(dt / 4)) then
				S_.pts += if T(q.money) then 2 else 1
				S_.made += 1
				G.sfx("swish")
				gain("hoops", if T(q.money) then 2.4 else 1.4)
				G.say(if T(q.money) then "Two points!" else "Good.")
			end
		end
		q.sc = S_.scored
		S_.b = keep
		S_.scored = sc
	end
	S_.air = Js.filter(S_.air, function(q)
		return (q.t or NAN) < 3
	end)
	live(a, dt)
end
function done()
	local p, i, was, had, won, pay
	do
		if G.scored ~= nil then
			G.scored("threes", S_.pts)
		end
	end
	p = S_.pts
	i = Js.findIndex(MED, function(m)
		return p >= (m[0] or NAN)
	end)
	was = if save.best.threes ~= nil then save.best.threes else 0
	had = 3 - (if save.best.threesM ~= nil then save.best.threesM else 0)
	won = if i < 0 then 9 else i
	pay = 0
	if won < had then
		for j = had - 1, won, -1 do
			pay += MED[j][2]
		end
		save.best.threesM = 3 - won
	end
	if p > was then
		save.best.threes = p
	end
	result(
		S(p) .. " points" .. (if i < 0 then "" else ": " .. Js.toLowerCase(MED[i][1])),
		S(S_.made)
			.. " of 25 went in."
			.. (if p > was and T(was) then " That’s your best." else if i ~= 0 then " " .. S(MED[if i < 0 then 2 else i - 1][1]) .. " needs " .. S(MED[if i < 0 then 2 else i - 1][0]) .. "." else ""),
		{ money = pay, xp = 14, win = i >= 0 }
	)
end
hx = HP.x
hy = HP.y
rr = HP.r
r = 0.125
BACK = { [0] = PARK.hoops[0] + 2, PARK.hoops[1] + 9, math.pi }
TOPX = hx - 7.6
S_ = Js.ordered({ A = {}, b = {} }, "A b")
dH = function(a)
	return hyp(hx - a.x, a.z)
end
toH = function(a)
	return math.atan2(hx - a.x, -a.z)
end
green = function(d, open)
	return (if has("hoops", "form") then 0.185 else 0.13) * lv(1.45, 1, 0.72) * (1 - clamp((d - 4.5) / 7) * (if has("hoops", "range") then 0.15 else 0.45)) * (if (open or NAN) > 1.6 then 1 else 0.75)
end
MID = 0.74
M.green = green
M.MID = MID
ANG = { [0] = -1.42, -0.76, 0, 0.76, 1.42 }
RK = 7.05
racks = Js.map(ANG, function(t)
	return { x = hx - cos(t) * RK, z = sin(t) * RK }
end)
MED = { [0] = { [0] = 20, "Gold", 100 }, { [0] = 14, "Silver", 60 }, { [0] = 9, "Bronze", 30 } }
racks[4].x = math.min(racks[0].x, hx - 0.6)
racks[0].x = racks[4].x
rack = (function()
	local B = Builder.new():rod(PAL.steel, -0.75, 0.7, 0, 0.75, 0.7, 0, 0.03):rod(PAL.steel, -0.75, 0, 0, -0.75, 0.8, 0, 0.03):rod(PAL.steel, 0.75, 0, 0, 0.75, 0.8, 0, 0.03)
	return B:mesh(matS)
end)()
rack.visible = false
scene:add(rack)
spare = {}
for i = 0, 4 do
	local m = Builder.new():ball(if i == 4 then 0xf6d365 else 0xe8833a, 0, 0, 0, 0.125, 0.125, 0.125, 2):mesh()
	m.visible = false
	scene:add(m)
	Js.push(spare, m)
end
GAMES.hoops = {
	step = function(dt)
		SP.meter = nil
		if S_.kind == "one" then
			one(dt)
		else
			contest(dt)
		end
		if not T(SP.on) then
			return
		end
		local a = S_.A[0]
		local b = S_.b
		do
			if S_.kind == "threes" and S_.own ~= 0 then
				do
					local _16 = Js.at(S_.air, -1)
					b = if _16 ~= nil then _16 else b
				end
			end
		end
		local m = showBall("hoops", O.x + b.x, FLOOR + b.y, O.z + b.z)
		spin(m, b, dt)
		drawCrew(Js.slice(S_.A, 1))
		drawYou(a)
		if S_.kind == "one" then
			local o = S_.A[1]
			watch(lerp(a.x, o.x, 0.35) - 0.4, 0.9, lerp(a.z, o.z, 0.35), math.pi / 2, 8.4, 0.4, 0.26, 5, 5, dt)
			SP.name = "One on one"
			SP.num = S(S_.score[0]) .. "–" .. S(S_.score[1])
			SP.rows = {
				[0] = "First to 11",
				if S_.own == 0 then if T(S_.clear) then if dH(a) > (HP.arc or NAN) then "Shot worth 2" else "Shot worth 1" else "Take it back" else if S_.own == 1 then "Defend" else "Loose ball",
			}
		else
			rack.visible = true
			local y = a.yaw
			local sx = O.x + a.x - cos(y) * 1.05
			local sz = O.z + a.z + sin(y) * 1.05
			rack.position:set(sx, FLOOR, sz)
			rack.rotation.y = y + math.pi / 2
			local left = 5 - (S_.n - S_.k * 5) - (if S_.own == 0 then 1 else 0)
			Js.forEach(spare, function(q, i)
				q.visible = (i or NAN) >= 5 - left
				q.position:set(sx + sin(y) * (0.55 - i * 0.28), FLOOR + 0.84, sz + cos(y) * (0.55 - i * 0.28))
			end)
			watch(a.x, 1.1, a.z, a.yaw, 4.6, 0.75, -0.08, 7, 9, dt)
			SP.name = "Three-point contest"
			SP.num = S(S_.pts)
			SP.unit = "points"
			SP.rows = { [0] = S(math.max(0, math.ceil(S_.left))) .. " s left", "Ball " .. S(math.min(25, S_.n + 1)) .. " of 25" }
			if T(save.best.threes) then
				Js.push(SP.rows, "Best " .. S(save.best.threes))
			end
		end
	end,
	pads = function(add)
		if S_.kind == "threes" then
			return add("shoot", "Shoot", "Space", "main")
		end
		if S_.own == 0 then
			local s = S_.A[0]
			local d = dH(s)
			add("shoot", if d < 2.7 then "Layup" else "Shoot", "Space", "main")
			if has("hoops", "cross") then
				add("cross", "Cross", "KeyE", "main")
			end
		else
			add("jump", if S_.own == 1 then "Block" else "Jump", "Space", "main")
			if S_.own == 1 then
				add("steal", "Steal", "KeyE", "main")
			end
		end
		add("sprint", "Sprint", "KeyQ")
	end,
	stop = function()
		rack.visible = false
		Js.forEach(spare, function(q)
			q.visible = false
		end)
	end,
	S = S_,
}
Js.on[hoopsGame].kind = "one"
Js.on[threes].kind = "threes"
return M
