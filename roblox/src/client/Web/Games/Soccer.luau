--!nocheck
-- Soccer
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local OF, T, NAN, LEN, S = Js.OF, Js.T, Js.NAN, Js.LEN, Js.S
local W_sport = require(Web.Games.Sport)
local G, R, hyp, clamp, abs, lv, has, go = W_sport.G, W_sport.R, W_sport.hyp, W_sport.clamp, W_sport.abs, W_sport.lv, W_sport.has, W_sport.go
local I, PAL, act, SP, gain, O, damp, sin = W_sport.I, W_sport.PAL, W_sport.act, W_sport.SP, W_sport.gain, W_sport.O, W_sport.damp, W_sport.sin
local lerp, cos, FLOOR, PARK, save, K, fly, watch = W_sport.lerp, W_sport.cos, W_sport.FLOOR, W_sport.PARK, W_sport.save, W_sport.K, W_sport.fly, W_sport.watch
local THREE, drive, live, lob, inField, begin, result, ath = W_sport.THREE, W_sport.drive, W_sport.live, W_sport.lob, W_sport.inField, W_sport.begin, W_sport.result, W_sport.ath
local apart, drawCrew, drawYou, showBall, spin, GAMES, stamina, SOC = W_sport.apart, W_sport.drawCrew, W_sport.drawYou, W_sport.showBall, W_sport.spin, W_sport.GAMES, W_sport.stamina, W_sport.SOC
local scene = W_sport.scene
local M = {}
local S_, L, mk, HW, PX, GW, r, take, goals, GH, ring, pass
local kickoff, near, best, restart, KIT, BACK, spd, strike, open, shoot, brain, you
local turn, leap, soccerMatch, HOME, keeper, resume, steals, match, goal, full, soccerPens, pens
local tally, over, B
function soccerMatch()
	begin("soccer", "match", PARK.soccer, BACK)
	Js.Object.assign(S_, {
		kind = "match",
		A = {
			[0] = mk(0, 0, "fwd"),
			mk(1, 0, "keep", { shirt = PAL.mustard, short = PAL.ink }),
			mk(2, 0, "back"),
			mk(3, 0, "mid"),
			mk(4, 1, "keep", { shirt = PAL.plum, short = PAL.ink }),
			mk(5, 1, "back"),
			mk(6, 1, "mid"),
			mk(7, 1, "fwd"),
		},
		score = { [0] = 0, 0 },
		clock = 0,
		half = 1,
		mine = 0,
	})
	G.yaw = math.pi / 2
	G.cam.yaw = math.pi / 2
	kickoff(0)
	G.say("You wear the arrow. Push the stick to run, hold Shoot for power.")
end
M.soccerMatch = soccerMatch
function kickoff(team)
	S_.st = "kick"
	S_.t = 1.6
	S_.own = -1
	S_.pow = 0
	do
		for _, a in OF(S_.A) do
			local d = if T(a.team) then -1 else 1
			local x, z
			do
				local _1 = HOME[a.role]
				x = _1[0]
				z = _1[1]
			end
			Js.Object.assign(a, { x = x * d, z = z * d, vx = 0, vz = 0, act = "", yaw = d * math.pi / 2, cool = 0, t = 0, stun = 0, look = nil })
			if a.role == "fwd" and a.team ~= team then
				a.x = -6 * d
			end
		end
	end
	S_.b = Js.ordered({ x = 0, y = r, z = 0, vx = 0, vy = 0, vz = 0 }, "x y z vx vy vz")
	S_.first = if T(team) then 7 else 0
end
function take(i)
	local a
	if S_.own == i then
		return
	end
	S_.own = i
	S_.last = i
	S_.shotBy = -1
	a = S_.A[i]
	a.t = 0.35 + R() * 0.3
	S_.b.sx = 0
	if i == 0 or (S_.A[S_.pass] and S_.A[S_.pass].team) == a.team then
		if S_.pass == 0 and T(i) and a.team == 0 then
			S_.assist = i
		end
		if S_.pass == 0 and a.team == 0 and T(i) then
			gain("soccer", 1.2)
		end
	end
	S_.pass = -1
	G.sfx("putt")
end
function strike(i, vx, vy, vz, sx)
	if sx == nil then
		sx = 0
	end
	local a
	a = S_.A[i]
	S_.own = -1
	S_.last = i
	a.cool = 0.4
	act(a, "kick", 0.5)
	a.u = 0.42
	Js.Object.assign(S_.b, { vx = vx, vy = vy, vz = vz, sx = sx, y = math.max(S_.b.y, r + 0.02), n = 0 })
	G.sfx("boot")
end
function pass(i, k)
	local q, b, d0, v, t, e, an
	local a = S_.A[i]
	q = S_.A[k]
	b = S_.b
	if not T(q) then
		return
	end
	d0 = hyp(q.x - b.x, q.z - b.z)
	v = clamp(5.5 + d0 * 0.55, 7, 17) * (if T(i) then 1 else K("soccer", "pass", 1.15))
	t = d0 / v * 1.15
	e = if T(i) then lv(0.05, 0.04, 0.03) else if has("soccer", "pass") then 0.015 else 0.05
	an = math.atan2(q.x + q.vx * t * 0.8 - b.x, q.z + q.vz * t * 0.8 - b.z) + (R() - 0.5) * 2 * e
	strike(i, sin(an) * v, if d0 > 17 then 3.4 else 0.2, cos(an) * v)
	S_.pass = i
	S_.to = k
end
function best(i, wx, wz)
	if wx == nil then
		wx = 0
	end
	if wz == nil then
		wz = 0
	end
	local a, d, m, w
	a = S_.A[i]
	d = if T(a.team) then -1 else 1
	m = -99
	w = -1
	Js.forEach(S_.A, function(q, k)
		if k == i or q.team ~= a.team then
			return
		end
		local dx = q.x - a.x
		local dz = q.z - a.z
		local l
		do
			local _2 = hyp(dx, dz)
			l = if T(_2) then _2 else 1
		end
		local s = math.min(open(a, k), 4) + dx * d * 0.07 - abs(l - 12) * 0.05 + (if T(wx) or T(wz) then (dx * wx + dz * wz) / l * 7 else 0) - (if q.role == "keep" then 2.5 else 0)
		if s > m then
			m = s
			w = k
		end
	end)
	return w
end
function shoot(i, p, aimZ, sx)
	if sx == nil then
		sx = 0
	end
	local a, b, d, gx, D, v, sg, tz, t, ty, an, q
	a = S_.A[i]
	b = S_.b
	d = if T(a.team) then -1 else 1
	gx = L * d
	D = hyp(gx - b.x, b.z)
	v = 13 + p * 13 * (if T(i) then 1 else K("soccer", "power", 1.15))
	sg = (0.25 + p * 0.55 + D * 0.035 + (if (near(i, 1 - a.team)[0] or NAN) < 1.6 then 0.5 else 0))
		* (if T(i) then lv(1.5, 1.15, 0.85) else (if has("soccer", "finish") then 0.55 else 1) * lv(0.7, 1, 1.2))
	tz = aimZ + (R() - 0.5) * 2 * sg
	t = D / v
	ty = clamp(0.25 + p * 1.75 + (R() - 0.5) * sg * 0.9, 0.15, 4)
	an = math.atan2(gx - b.x, tz - b.z)
	q = sx * v * 0.42
	strike(i, sin(an) * v, (ty - b.y + 4.9 * t * t) / t, cos(an) * v, q)
	if T(sx) then
		local lat = 0.5 * q * t * t * 0.85
		local h = hyp(S_.b.vx, S_.b.vz)
		S_.b.vx += -(-S_.b.vz / h) * lat / t
		S_.b.vz += -(S_.b.vx / h) * lat / t
	end
	S_.shotBy = i
	S_.shot = 0
	for _, k in OF({ [0] = 1, 4 }) do
		local q = S_.A[k]
		if T(q) and q.team ~= a.team then
			q.dive = 0
			q.react = lv(0.34, 0.26, 0.18) + R() * 0.1
			q.saves = R() < (if k == 4 then lv(0.6, 0.78, 0.9) else 0.8)
		end
	end
	if i == 0 then
		S_.tries = (if S_.tries ~= nil then S_.tries else 0) + 1
	end
end
function brain(i, dt)
	local a, d, b, sp, mine, fast, lead, bx, bz, rank, o, f
	a = S_.A[i]
	d = if T(a.team) then -1 else 1
	b = S_.b
	sp = if T(a.team) then lv(4.7, 5.35, 6) else 5.5
	mine = if (S_.own or NAN) >= 0 then S_.A[S_.own].team == a.team else false
	a.look = nil
	if (a.stun or NAN) > 0 then
		a.stun -= dt
		return go(a, a.x, a.z, 0, dt)
	end
	if a.role == "keep" then
		return keeper(i, a, d, dt)
	end
	do
		if S_.own == i then
			local p, e
			do
				local _3 = near(i, 1 - a.team)
				p = _3[0]
				e = _3[1]
			end
			local D = hyp(L * d - a.x, a.z)
			a.t -= dt
			if (a.t or NAN) <= 0 then
				a.t = lv(0.45, 0.32, 0.22)
				if D < 17 and abs(a.z) < 13 and (p > 1.1 or R() < 0.5) and R() < (if D < 9 then 0.8 else 0.32) then
					return shoot(i, 0.35 + R() * 0.5, (if R() < 0.5 then -1 else 1) * lerp(1, 2.5, R()))
				end
				local w = best(i)
				if w >= 0 and (if p < 2.1 then R() < 0.8 else R() < 0.12) and open(a, w) > 1.1 then
					return pass(i, w)
				end
			end
			local tx = L * d - a.x
			local tz = -a.z * 0.6
			local l = hyp(tx, tz)
			tx /= l
			tz /= l
			do
				if p < 3.6 then
					local q = S_.A[e]
					local ax = a.x - q.x
					local az = a.z - q.z
					local m
					do
						local _4 = hyp(ax, az)
						m = if T(_4) then _4 else 1
					end
					local k = (3.6 - p) / 3.6
					tx += ax / m * k * 0.9
					do
						local _6 = tz
						local _5 = az / m
						tz = _6 + ((if _5 ~= 0 then _5 else 0.5) * k * 1.4)
					end
				end
			end
			l = hyp(tx, tz)
			return drive(a, tx / l, tz / l, sp * 0.86, dt, 5)
		end
	end
	fast = spd()
	lead = clamp(hyp(b.x - a.x, b.z - a.z) / 9, 0, 0.9)
	bx = b.x + b.vx * lead
	bz = b.z + b.vz * lead
	rank = Js.sort(
		Js.map(S_.A, function(q, k)
			return {
				[0] = k,
				if q.role == "keep"
						or q.team ~= a.team
						or k == 0 and (S_.own or NAN) < 0 and hyp(q.x - b.x, q.z - b.z) > 7
					then 99
					else hyp(q.x - bx, q.z - bz) + (if k == S_.to and (S_.own or NAN) < 0 and fast > 3 then -6 else 0),
			}
		end),
		function(x, y)
			return x[1] - y[1]
		end
	)[0][0]
	if not mine and rank == i then
		local tight = (S_.own or NAN) >= 0
		go(a, if tight then b.x + d * -0.2 else bx, if tight then b.z else bz, sp, dt, 7, 0.05)
		return
	end
	o = if (S_.own or NAN) >= 0 then S_.A[S_.own] else b
	f = if mine
		then ({
			back = { [0] = o.x * 0.45 - 11 * d, -o.z * 0.35 },
			mid = { [0] = clamp(o.x + 5 * d, -24, 24), if o.z > 0 then -8 else 9 },
			fwd = { [0] = clamp(o.x + 11 * d, -26, 26), o.z * 0.3 + (if o.z > 0 then -5 else 5) },
		})[a.role]
		else ({ back = { [0] = clamp(b.x * 0.5 - 13 * d, -L + 5, L - 5), b.z * 0.55 }, mid = { [0] = b.x * 0.6 - 7 * d, b.z * 0.5 + 5 }, fwd = { [0] = b.x * 0.5 - 1 * d, b.z * 0.4 - 5 } })[a.role]
	go(a, f[0] + sin(S_.clock * 0.7 + i * 2) * 1.6, clamp(f[1] + cos(S_.clock * 0.5 + i) * 1.6, -HW + 1, HW - 1), sp * 0.82, dt, 4)
	if hyp(a.vx, a.vz) < 1 then
		a.look = math.atan2(b.x - a.x, b.z - a.z)
	end
end
function keeper(i, a, d, dt)
	local b, gx, D, loose, out
	b = S_.b
	gx = -L * d
	if T(a.dive) then
		a.vx *= 0.9
		a.vz = damp(a.vz, 0, 2, dt)
		a.up = (if a.up ~= nil then a.up else 0) - dt
		if a.up < 0 then
			a.dive = 0
			a.act = ""
		end
		return
	end
	if S_.own == i then
		a.t -= dt
		a.vz = 0
		a.vx = 0
		a.look = d * math.pi / 2
		if (a.t or NAN) < -0.7 then
			local w = best(i)
			pass(i, if w < 0 then i + 1 else w)
		end
		return
	end
	if (S_.shotBy or NAN) >= 0 and S_.A[S_.shotBy].team ~= a.team and b.vx * d < -3 then
		a.react -= dt
		local t = (gx + 0.8 * d - b.x) / b.vx
		local tz = b.z + b.vz * t
		local ty = b.y + b.vy * t - 4.9 * t * t
		a.look = math.atan2(b.x - a.x, b.z - a.z)
		if (a.react or NAN) > 0 then
			return go(a, a.x, a.z, 0, dt)
		end
		local need = tz - a.z
		if abs(need) > 0.7 and t < 0.5 then
			if abs(tz) < GW + 0.5 and T(a.saves) then
				a.dive = 1
				a.up = 0.9
				local s = math.sign(need) * d
				act(a, if s > 0 then "sideL" else "sideR", 0.3, true)
				a.vz = clamp(need / math.max(t, 0.12), -6.2, 6.2)
				a.vx = 0
				if ty > 1.2 then
					a.vy = 3.4
				end
			end
			return
		end
		return go(a, gx + 0.9 * d, clamp(tz, -GW, GW), 4.2, dt, 9)
	end
	D = hyp(b.x - gx, b.z)
	loose = (S_.own or NAN) < 0 and D < 8 and spd() < 9
	if loose then
		return go(a, b.x, b.z, 5.2, dt, 8, 0.05)
	end
	out = clamp((16 - D) * 0.22, 0, 2.6)
	go(a, gx + (0.9 + out) * d, clamp(b.z / (D + 1) * (2.6 + out), -2.4, 2.4), 3.6, dt, 7)
	a.look = math.atan2(b.x - a.x, b.z - a.z)
	a.st = if D < 18 then "wide" else "ready"
end
function restart(team, x, z, why)
	S_.st = "out"
	S_.t = 1.1
	S_.own = -1
	Js.Object.assign(S_.b, { vx = 0, vy = 0, vz = 0, sx = 0 })
	S_.re = { team = team, x = x, z = z, why = why }
	G.say(why)
	G.sfx("whistle")
end
function resume()
	local q, w, m, a
	q = S_.re
	w = -1
	m = 1000000000
	Js.forEach(S_.A, function(a, i)
		if a.team ~= q.team or (a.role == "keep") ~= (q.why == "Goal kick.") then
			return
		end
		local d = hyp(a.x - q.x, a.z - q.z) - (if i == 0 then 8 else 0)
		if d < m then
			m = d
			w = i
		end
	end)
	a = S_.A[w]
	a.x = q.x
	a.z = q.z
	a.vz = 0
	a.vx = 0
	S_.b.x = q.x
	S_.b.z = q.z
	S_.b.y = r
	do
		for _, e in OF(S_.A) do
			do
				if e.team ~= q.team and e.role ~= "keep" then
					local dx = e.x - q.x
					local dz = e.z - q.z
					local d
					do
						local _7 = hyp(dx, dz)
						d = if T(_7) then _7 else 1
					end
					if d < 5 then
						e.x = q.x + dx / d * 5
						e.z = clamp(q.z + dz / d * 5, -HW, HW)
					end
				end
			end
		end
	end
	S_.st = "play"
	take(w)
	a.t = 0.8
end
function steals(dt)
	local o
	if (S_.own or NAN) < 0 then
		return
	end
	o = S_.A[S_.own]
	if o.role == "keep" then
		return
	end
	for i = 0, LEN(S_.A) - 1 do
		local a = S_.A[i]
		if a.team == o.team or a.role == "keep" or (a.stun or NAN) > 0 or (a.cool or NAN) > 0 then
			continue
		end
		local d = hyp(a.x - S_.b.x, a.z - S_.b.z)
		if d > 0.85 then
			continue
		end
		local k = (if S_.own == 0 then lv(0.45, 0.85, 1.35) * (if has("soccer", "touch") then 0.55 else 1) * (if (S_.step or NAN) > 0 then 0 else 1) else if i == 0 then 0.7 else lv(1.1, 0.9, 0.7))
			* dt
		if R() < k then
			o.stun = 0.45
			o.cool = 0.7
			act(a, "kick", 0.4)
			if i == 0 then
				gain("soccer", 1.5)
				G.say("Won it.")
			elseif S_.own == 0 then
				G.say("Lost the ball.")
			end
			S_.pow = 0
			return take(i)
		end
	end
end
function you(dt)
	local a, b, f, mine, vol
	a = S_.A[0]
	b = S_.b
	f = inField()
	mine = S_.own == 0
	if (a.stun or NAN) > 0 then
		a.stun -= dt
		return go(a, a.x, a.z, 0, dt)
	end
	if a.act == "slide" then
		a.vx *= 1 - 1.6 * dt
		a.vz *= 1 - 1.6 * dt
	else
		local s = stamina(dt, if T(I.b.sprint) then (f.m or NAN) > 0.3 else I.b.sprint, if has("soccer", "engine") then 0.5 else 1)
		local v = (if T(s) then 7.1 else 5.5) * (if mine then 0.9 else 1) * (if (S_.pow or NAN) > 0 then 0.7 else 1)
		drive(a, f.x, f.z, v, dt, if (S_.step or NAN) > 0 then 14 else 8)
		a.look = nil
	end
	S_.step = (if S_.step ~= nil then S_.step else 0) - dt
	vol = has("soccer", "volley") and not mine and (S_.own or NAN) < 0 and hyp(b.x - a.x, b.z - a.z) < 1.5 and b.y < 2.3
	do
		if mine or vol or (S_.pow or NAN) > 0 then
			do
				if T(I.b.shoot) or (S_.pow or NAN) > 0 then
					if T(I.b.shoot) then
						S_.pow = math.min(1, (if T(S_.pow) then S_.pow else 0) + dt / 0.85)
					end
					do
						if not T(I.b.shoot) and (S_.pow or NAN) > 0 then
							local p = S_.pow
							S_.pow = 0
							do
								if mine or vol then
									local side = clamp(f.z, -1, 1)
									local cv = if has("soccer", "curl") then side else 0
									do
										local _8 = side * 2.55
										shoot(0, p, if _8 ~= 0 then _8 else (R() - 0.5) * 2, -cv * 0.8)
									end
									if vol then
										gain("soccer", 2)
									end
								end
							end
						end
					end
				end
			end
			if mine and T(I.hit.pass) then
				S_.pow = 0
				local w = best(0, if (f.m or NAN) > 0.25 then f.x else 1, if (f.m or NAN) > 0.25 then f.z else 0)
				if w >= 0 then
					pass(0, w)
				end
			end
			do
				if mine and T(I.hit.step) and has("soccer", "step") and (S_.step or NAN) < -1.2 then
					S_.step = 0.5
					local d, e
					do
						local _9 = near(0, 1)
						d = _9[0]
						e = _9[1]
					end
					a.vx += f.x * 4
					a.vz += f.z * 4
					G.sfx("whoosh")
					if d < 2.6 then
						S_.A[e].stun = 0.75
						gain("soccer", 2)
					end
				end
			end
		end
	end
	do
		if not mine then
			do
				if T(I.hit.tackle) and a.act ~= "slide" then
					local sl = has("soccer", "slide")
					local o = if (S_.own or NAN) >= 0 then S_.A[S_.own] else nil
					local d = hyp(b.x - a.x, b.z - a.z)
					local reach = if sl then 2.7 else 1.35
					act(a, if sl then "slide" else "kick", if sl then 0.75 else 0.4)
					local n
					do
						local _10 = hyp(b.x - a.x, b.z - a.z)
						n = if T(_10) then _10 else 1
					end
					if sl then
						a.vx = (b.x - a.x) / n * 8
						a.vz = (b.z - a.z) / n * 8
					end
					if T(o) and T(o.team) and o.role ~= "keep" and d < reach and R() < lv(0.9, 0.72, 0.55) then
						o.stun = 0.8
						o.cool = 0.8
						gain("soccer", 3)
						G.say("Clean tackle.")
						take(0)
						S_.own = -1
						Js.Object.assign(S_.b, { vx = a.vx * 0.7, vz = a.vz * 0.7 })
					elseif d < 5 then
						a.stun = if sl then 0.5 else 0.28
					end
				end
			end
			if T(I.hit.call) and (S_.own or NAN) > 0 and S_.A[S_.own].team == 0 then
				pass(S_.own, 0)
			end
		end
	end
end
function match(dt)
	local A, b
	A = S_.A
	b = S_.b
	S_.t -= dt
	for _, a in OF(A) do
		a.cool = math.max(0, (if a.cool ~= nil then a.cool else 0) - dt)
	end
	if S_.st == "kick" then
		for _, a in OF(A) do
			a.vz = 0
			a.vx = 0
			a.look = if T(a.team) then -math.pi / 2 else math.pi / 2
		end
		if (S_.t or NAN) <= 0 then
			S_.st = "play"
			take(S_.first)
			G.sfx("whistle")
		end
	elseif S_.st == "goal" then
		for _, a in OF(A) do
			if a.team == S_.by and a.role ~= "keep" then
				go(a, S_.A[S_.last].x, S_.A[S_.last].z, 4, dt)
				if not T(a.act) then
					act(a, "cheer", 2.4)
				end
			else
				a.st = "sad"
				go(a, a.x, a.z, 0, dt)
			end
		end
		fly(b, dt, { r = r })
		b.x = clamp(b.x, -L - 1.3, L + 1.3)
		b.vx *= 0.9
		b.vz *= 0.94
		if (S_.t or NAN) <= 0 then
			for _, a in OF(A) do
				a.st = ""
			end
			kickoff(1 - S_.by)
		end
	elseif S_.st == "out" then
		for i = 1, LEN(A) - 1 do
			brain(i, dt)
		end
		you(dt)
		if (S_.t or NAN) <= 0 then
			resume()
		end
	elseif S_.st == "play" then
		S_.clock += dt
		you(dt)
		for i = 1, LEN(A) - 1 do
			brain(i, dt)
		end
		steals(dt)
		if (S_.own or NAN) >= 0 then
			local a = A[S_.own]
			local v = hyp(a.vx, a.vz)
			local k = 0.5 + (if S_.own == 0 and has("soccer", "touch") then 0.06 else 0.16) * (1 + sin(a.ph)) * clamp(v / 5)
			b.x = damp(b.x, a.x + sin(a.yaw) * k, 22, dt)
			b.z = damp(b.z, a.z + cos(a.yaw) * k, 22, dt)
			b.y = damp(b.y, if a.role == "keep" then 1.05 else r, 14, dt)
			b.vx = a.vx
			b.vz = a.vz
			b.vy = 0
			if a.role == "keep" then
				a.st = "hold"
			end
		else
			local x0 = b.x
			for q = 0, 1 do
				fly(b, dt / 2, { r = r, mu = 2.4, e = 0.55 })
			end
			S_.shot = (if S_.shot ~= nil then S_.shot else 0) + dt
			if (S_.shot or NAN) > 2.2 then
				S_.shotBy = -1
			end
			for i = 0, LEN(A) - 1 do
				local a = A[i]
				local kp = a.role == "keep" and abs(a.x) > L - 8 and abs(a.z) < 9
				if (a.cool or NAN) > 0 or (a.stun or NAN) > 0 then
					continue
				end
				local D = hyp(a.x - b.x, a.z - b.z)
				local rel = hyp(b.vx - a.vx, b.vy, b.vz - a.vz)
				if kp and b.y < (if T(a.dive) then 2.3 else 2.4) and D < (if T(a.dive) then 1.25 else 0.75) and a.saves ~= false then
					local hot = (S_.shotBy or NAN) >= 0
					if hot and S_.shotBy == 0 then
						G.say("Saved.")
						gain("soccer", 3)
					end
					if rel > 15 and R() < 0.45 then
						b.vx = -b.vx * 0.25
						b.vz += (R() - 0.5) * 9
						b.vy = 2.5
						a.cool = 0.5
						G.sfx("knock")
						S_.shotBy = -1
					else
						take(i)
						a.t = 0.6
					end
					break
				end
				if b.y < 1.25 and D < (if i == 0 then 0.85 else 0.7) and not ((S_.pow or NAN) > 0 and i == 0 and has("soccer", "volley")) then
					if rel < 15 then
						take(i)
					else
						b.vx *= 0.3
						b.vz *= 0.3
						a.cool = 0.3
					end
					break
				end
			end
			local X = L * math.sign(b.x)
			if abs(b.x) > L and abs(x0) <= L + 0.3 then
				local post = abs(abs(b.z) - GW) < 0.15 and b.y < GH + 0.1
				local bar = abs(b.y - GH) < 0.13 and abs(b.z) < GW
				if post or bar then
					b.x = X - math.sign(X) * 0.2
					b.vx *= -0.55
					if bar then
						b.vy = -abs(b.vy) * 0.4
					end
					G.sfx("post")
					G.say(if bar then "Off the crossbar." else "Off the post.")
				elseif abs(b.z) < GW and b.y < GH then
					return goal(if b.x > 0 then 0 else 1)
				else
					local own = A[S_.last].team == (if b.x > 0 then 1 else 0)
					if own then
						restart(if b.x > 0 then 0 else 1, X - math.sign(X) * 0.6, math.sign(b.z) * (HW - 0.6), "Corner.")
					else
						restart(if b.x > 0 then 1 else 0, X - math.sign(X) * 5, clamp(b.z, -4, 4), "Goal kick.")
					end
				end
			elseif abs(b.z) > HW + 0.1 then
				restart(1 - A[S_.last].team, clamp(b.x, -L + 1, L - 1), math.sign(b.z) * (HW - 0.3), "Kick-in.")
			end
		end
		if S_.half == 1 and (S_.clock or NAN) > 90 and (S_.own or NAN) >= 0 then
			S_.half = 2
			G.big("Half time", S(S_.score[0]) .. " to " .. S(S_.score[1]))
			kickoff(1)
		end
		if (S_.clock or NAN) > 180 and ((S_.own or NAN) >= 0 or (S_.clock or NAN) > 186) then
			return full()
		end
	end
	apart(A, 0.75)
	for _, a in OF(A) do
		a.x = clamp(a.x, -L - 1, L + 1)
		a.z = clamp(a.z, -HW - 1, HW + 1)
		live(a, dt)
		if a.role == "keep" and S_.own ~= Js.indexOf(A, a) and a.st == "hold" then
			a.st = ""
		end
	end
end
function goal(t)
	local me
	S_.score[t] += 1
	S_.by = t
	S_.st = "goal"
	S_.t = 3
	S_.own = -1
	me = S_.last == 0 and t == 0
	if me then
		S_.mine += 1
		gain("soccer", 12)
		save.stat.goals = (if save.stat.goals ~= nil then save.stat.goals else 0) + 1
	elseif t == 0 then
		gain("soccer", if S_.assist == S_.last then 7 else 3)
	end
	S_.assist = -1
	G.big(if T(t) then "They score" else if me then "Goal!" else "Goal for your team", S(S_.score[0]) .. " to " .. S(S_.score[1]))
	G.sfx(if T(t) then "bad" else "crowd")
end
function full()
	local a, b, w
	do
		local _11 = S_.score
		a = _11[0]
		b = _11[1]
	end
	w = a > b
	if w then
		save.stat.wins = (if save.stat.wins ~= nil then save.stat.wins else 0) + 1
	end
	result(
		if w then "You win" else if a == b then "A draw" else "Full time",
		S(a) .. " to " .. S(b) .. "." .. (if T(S_.mine) then " You scored " .. (if S_.mine == 1 then "once" else if S_.mine == 2 then "twice" else S(S_.mine) .. " times") .. "." else ""),
		{ money = if w then 60 + S_.mine * 5 else if a == b then 25 else 0, xp = if w then 24 else if a == b then 14 else 9, win = w }
	)
end
function soccerPens()
	begin("soccer", "pens", PARK.soccer, BACK)
	Js.Object.assign(S_, { kind = "pens", A = { [0] = mk(0, 0, "fwd"), mk(4, 1, "keep", { shirt = PAL.plum, short = PAL.ink }) }, pk = { [0] = {}, {} }, aim = { [0] = 0, 1 } })
	G.cam.yaw = math.pi / 2
	turn(0)
	G.say("Move the ring with the stick, hold Shoot for power, let go to kick.")
end
M.soccerPens = soccerPens
function turn(t)
	local a, k, me, it
	do
		local _12 = S_.A
		a = _12[0]
		k = _12[1]
	end
	S_.turn = t
	S_.st = "aim"
	S_.t = if T(t) then 1.5 + R() * 1.1 else 0
	S_.pow = 0
	S_.b = Js.ordered({ x = PX, y = r, z = 0, vx = 0, vy = 0, vz = 0 }, "x y z vx vy vz")
	S_.own = -1
	S_.saved = false
	for _, q in OF(S_.A) do
		Js.Object.assign(q, { act = "", vx = 0, vz = 0, vy = 0, y = 0, dive = 0, st = "" })
	end
	me = if T(t) then { x = L - 0.35, z = 0, look = -math.pi / 2, st = "wide" } else { x = PX - 1.5, z = -0.7, look = math.pi / 2, st = "" }
	it = if T(t)
		then Js.Object.assign({}, { x = PX - 1.5, z = -0.7, look = math.pi / 2, st = "" }, KIT[1])
		else { x = L - 0.35, z = 0, look = -math.pi / 2, st = "wide", shirt = PAL.plum, short = PAL.ink }
	Js.Object.assign(a, me)
	a.yaw = a.look
	Js.Object.assign(k, it)
	k.yaw = k.look
	if T(t) then
		S_.tz = (if R() < 0.5 then -1 else 1) * lerp(0.9, 2.7, R())
		S_.ty = 0.2 + R() * R() * 1.9
		G.say("Your turn in goal. Lean the stick, then tap Dive.")
	end
end
function pens(dt)
	local a, k, b, t, f, wx
	do
		local _13 = S_.A
		a = _13[0]
		k = _13[1]
	end
	b = S_.b
	t = S_.turn
	S_.t -= dt
	f = inField()
	do
		if S_.st == "aim" and not T(t) then
			S_.aim[0] = clamp(S_.aim[0] + I.x * 4.2 * dt, -3.5, 3.5)
			S_.aim[1] = clamp(S_.aim[1] + I.y * 2.6 * dt, 0.25, 2.7)
			if T(I.b.shoot) then
				S_.pow = math.min(1, S_.pow + dt / 0.9)
			elseif (S_.pow or NAN) > 0 then
				S_.st = "run"
				S_.t = 0.32
				go(a, PX - 0.35, -0.2, 5, dt)
				act(a, "kick", 0.55)
			end
		else
			do
				if S_.st == "run" and not T(t) then
					go(a, PX - 0.3, -0.2, 5.5, dt, 14)
					if (S_.t or NAN) <= 0 then
						local p = S_.pow
						local v = 14 + p * 13 * K("soccer", "power", 1.12)
						local e = (0.12 + math.max(0, p - 0.55) * 2.1) * (if has("soccer", "finish") then 0.55 else 1) * lv(0.6, 1, 1.35)
						local tz = S_.aim[0] + (R() - 0.5) * 2 * e
						local ty = math.max(0.12, S_.aim[1] + (R() - 0.4) * e * 1.3)
						local T_ = hyp(L - PX, tz) / v
						Js.Object.assign(b, lob(b, L, ty, tz, T_))
						if has("soccer", "curl") then
							b.sx = 0
						end
						G.sfx("boot")
						S_.st = "fly"
						S_.t = 1.6
						local guess = if R() < lv(0.35, 0.5, 0.62) then math.sign(if T(tz) then tz else 1) else if R() < 0.25 then 0 else -math.sign(if T(tz) then tz else 1)
						S_.g = { s = guess, reach = lv(2, 2.35, 2.6), up = R() * 0.5 + 0.7 }
					end
				else
					do
						if S_.st == "aim" and T(t) then
							a.vz = damp(a.vz, f.z * 2.2, 8, dt)
							a.z = clamp(a.z, -2, 2)
							k.look = math.pi / 2 + (if has("soccer", "touch") or T(lv(1, 0, 0)) then -S_.tz * 0.11 else 0)
							if (S_.t or NAN) <= 0.35 and not T(k.act) then
								act(k, "kick", 0.6)
								go(k, PX - 0.3, -0.2, 5, dt)
							end
							if (S_.t or NAN) < 0.35 then
								go(k, PX - 0.3, -0.2, 5.5, dt, 14)
							end
							if (S_.t or NAN) <= 0 then
								local T_ = lv(0.95, 0.74, 0.6)
								lob(b, L, S_.ty, S_.tz, T_)
								if R() < 0.1 then
									b.vz *= 1.5
								end
								G.sfx("boot")
								S_.st = "fly"
								S_.t = 1.6
							end
							if T(I.hit.dive) then
								leap(a, f)
							end
						else
							do
								if S_.st == "fly" then
									if T(t) then
										if T(I.hit.dive) and not T(a.dive) then
											leap(a, f)
										end
									else
										if T(S_.g.s) and not T(k.dive) and (S_.t or NAN) < 1.6 - lv(0.16, 0.1, 0.05) then
											k.dive = 1
											act(k, if (S_.g.s or NAN) > 0 then "sideR" else "sideL", 0.3, true)
											k.vz = S_.g.s * 5.4 * S_.g.reach / 2.3
											k.vy = if (S_.g.up or NAN) > 0.95 then 3 else 0.6
										end
										k.vz *= 1 - 1.8 * dt
										go(a, a.x, a.z, 0, dt)
									end
									local gk = if T(t) then a else k
									if T(t) then
										if T(a.dive) then
											a.vz *= 1 - 1.8 * dt
										else
											a.vz = damp(a.vz, f.z * 2.2, 8, dt)
										end
									end
									local x0 = b.x
									do
										for q = 0, 2 do
											fly(b, dt / 3, { r = r })
											do
												if not T(S_.saved) and not T(S_.done) and abs(b.x - gk.x) < 0.45 and b.y < gk.y + (if T(gk.dive) then 1.35 else 2.25) and b.y > gk.y - 0.3 then
													local s
													do
														local _14 = math.sign(gk.vz)
														s = if _14 ~= 0 then _14 else 1
													end
													local z0 = gk.z
													local lo = if T(gk.dive) then math.min(z0 - 0.3 * s, z0 + 1.75 * s) else z0 - 0.6
													local hi = if T(gk.dive) then math.max(z0 - 0.3 * s, z0 + 1.75 * s) else z0 + 0.6
													if b.z > lo and b.z < hi then
														S_.saved = true
														b.vx *= -0.3
														b.vz *= 0.4
														b.vy = 1.5
														G.sfx("knock")
													end
												end
											end
											if not T(S_.done) and b.x >= L and x0 <= L then
												S_.done = 1
												local inn = abs(b.z) < GW - 0.05 and b.y < GH - 0.05
												if not inn and abs(abs(b.z) - GW) < 0.17 and b.y < GH + 0.1 then
													b.vx *= -0.5
													G.sfx("post")
												end
												S_["in"] = inn
											end
										end
									end
									if T(S_.done) and T(S_["in"]) then
										b.x = math.min(b.x, L + 1.3)
										if b.x >= L + 1.3 then
											b.vz = 0
											b.vx = 0
										end
									end
									if (T(S_.saved) or T(S_.done) or (S_.t or NAN) < 0) and not T(S_.told) then
										S_.told = 1
										local ok = not not T(S_["in"]) and not T(S_.saved)
										Js.push(S_.pk[t], ok)
										G.big(if ok then if T(t) then "They score" else "Goal!" else if T(S_.saved) then if T(t) then "You save it!" else "Saved" else "Missed", tally())
										G.sfx(if ok == not T(t) then "crowd" else "bad")
										if ok and not T(t) then
											gain("soccer", 4)
										end
										if not ok and T(t) and T(S_.saved) then
											gain("soccer", 6)
										end
										if ok then
											act(if T(t) then k else a, "cheer", 2, true)
										end
										S_.t = 1.9
									end
									do
										if T(S_.told) and (S_.t or NAN) <= 0 then
											S_["in"] = 0
											S_.done = 0
											S_.told = S_.done
											local _15 = over()
											return if T(_15) then _15 else turn(1 - t)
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
	for _, q in OF(S_.A) do
		live(q, dt)
	end
	wx = O.x + L
	ring.visible = S_.st == "aim" and not T(t)
	ring.position:set(wx, FLOOR + S_.aim[1], O.z + S_.aim[0])
end
function over()
	local m, n, a, b, lm, ln, done, w
	do
		local _16 = S_.pk
		m = _16[0]
		n = _16[1]
	end
	a = goals(0)
	b = goals(1)
	lm = 5 - LEN(m)
	ln = 5 - LEN(n)
	done = if LEN(m) <= 5 and LEN(n) <= 5 then a > b + math.max(0, ln) or b > a + math.max(0, lm) or LEN(m) == 5 and LEN(n) == 5 and a ~= b else LEN(m) == LEN(n) and a ~= b
	if not done then
		return false
	end
	w = a > b
	result(if w then "You win the shootout" else "They win the shootout", S(a) .. " to " .. S(b) .. " on penalties.", { money = if w then 40 else 0, xp = if w then 14 else 6, win = w })
	return true
end
do
	L = SOC.L
	HW = SOC.W
	GW = SOC.G
	GH = SOC.H
end
r = 0.11
KIT = { [0] = { shirt = PAL.coral, short = 0x35507e, sock = PAL.white }, { shirt = 0x3c9d8f, short = PAL.white, sock = 0x3c9d8f } }
BACK = { [0] = PARK.soccer[0] - 14, PARK.soccer[1] - 25, 0 }
S_ = Js.ordered({ A = {}, b = {}, own = -1 }, "A b own")
B = function()
	return S_.b
end
spd = function()
	return hyp(S_.b.vx, S_.b.vz)
end
mk = function(i, team, role, extra)
	return ath(Js.Object.assign({}, { id = i, team = team, role = role }, KIT[team], extra))
end
HOME = { keep = { [0] = -L + 1.4, 0 }, back = { [0] = -15, 0 }, mid = { [0] = -7, 7 }, fwd = { [0] = -1.2, -0.6 } }
near = function(i, team)
	local m = 1000000000
	local w = -1
	Js.forEach(S_.A, function(q, k)
		if k ~= i and q.team == team then
			local d = hyp(q.x - S_.A[i].x, q.z - S_.A[i].z)
			if d < m then
				m = d
				w = k
			end
		end
	end)
	return { [0] = m, w }
end
open = function(a, k)
	local q = S_.A[k]
	local m = 99
	do
		for _, e in OF(S_.A) do
			do
				if e.team ~= q.team then
					local dx = q.x - a.x
					local dz = q.z - a.z
					local l
					do
						local _17 = dx * dx + dz * dz
						l = if _17 ~= 0 then _17 else 1
					end
					local t = clamp(((e.x - a.x) * dx + (e.z - a.z) * dz) / l, 0, 1)
					m = math.min(m, hyp(e.x - a.x - dx * t, e.z - a.z - dz * t) + (1 - t) * 1.5)
				end
			end
		end
	end
	return m
end
PX = L - 8
ring = THREE.Mesh.new(THREE.TorusGeometry.new(0.32, 0.05, 8, 28):rotateY(math.pi / 2), THREE.MeshBasicMaterial.new({ color = 0xfff3b0 }))
ring.visible = false
scene:add(ring)
leap = function(a, f)
	local s
	do
		local _18 = math.sign(f.z)
		s = if _18 ~= 0 then _18 else 0
	end
	if not (s ~= 0) then
		a.vy = 4
		act(a, "up", 0.6)
		return
	end
	a.dive = 1
	act(a, if s > 0 then "sideL" else "sideR", 0.3, true)
	a.vz = s * 5.8
	a.vy = if I.y > 0.3 then 3.4 else 0.8
end
goals = function(t)
	return LEN(Js.filter(S_.pk[t], Js.Boolean))
end
tally = function()
	return S(goals(0)) .. " to " .. S(goals(1))
end
GAMES.soccer = {
	step = function(dt)
		if S_.kind == "match" then
			match(dt)
		else
			pens(dt)
		end
		if not T(SP.on) then
			return
		end
		local a = S_.A[0]
		local b = S_.b
		local m = showBall("soccer", O.x + b.x, FLOOR + b.y, O.z + b.z)
		spin(m, b, dt)
		drawCrew(Js.slice(S_.A, 1))
		drawYou(a)
		if S_.kind == "match" then
			local k = if S_.own == 0 then 0.15 else 0.4
			watch(lerp(a.x, b.x, k) + 3, 0.5, lerp(a.z, b.z, k), math.pi / 2, 14.5, 0.5, 0.24, 4, 5, dt)
			G.target = if hyp(b.x - a.x, b.z - a.z) > 12 then { x = O.x + b.x, z = O.z + b.z, y = FLOOR } else nil
			SP.name = "Soccer"
			SP.num = S(S_.score[0]) .. "–" .. S(S_.score[1])
			SP.sub = ""
			local mn = math.min(90, math.floor(S_.clock / 2))
			SP.rows = {
				[0] = "Minute " .. S(mn),
				if S_.own == 0
					then "You have the ball"
					else if (S_.own or NAN) > 0 and S_.A[S_.own].team == 0 then "Your team has the ball" else if (S_.own or NAN) > 0 then "They have the ball" else "Loose ball",
			}
			SP.tags = if T(G.target) then {} else { [0] = { x = O.x + a.x, y = FLOOR + 2.15, z = O.z + a.z, t = "▼" } }
		else
			if T(S_.turn) then
				watch(L - 0.4, 0, a.z * 0.4, -math.pi / 2, 4.6, 1.5, 0.02, 6, 6, dt)
			else
				watch(PX - 0.4, 0, 0, math.pi / 2, 5.4, 1.1, -0.05, 6, 6, dt)
			end
			SP.name = "Penalties"
			SP.num = S(goals(0)) .. "–" .. S(goals(1))
			local dots = function(t)
				return Js.join(
					Js.Array.from({ length = math.max(5, LEN(S_.pk[t])) }, function(_, i)
						return if S_.pk[t][i] == nil then "○" else if T(S_.pk[t][i]) then "●" else "×"
					end),
					" "
				)
			end
			SP.rows = { [0] = "You " .. S(dots(0)), "Them " .. S(dots(1)) }
			SP.tags = {}
		end
		SP.meter = if (S_.pow or NAN) > 0 then { v = S_.pow, pin = nil } else nil
	end,
	pads = function(add)
		if S_.kind == "pens" then
			if T(S_.turn) then
				add("dive", "Dive", "Space", "main")
			else
				add("shoot", "Shoot", "Space", "main")
			end
			return
		end
		if S_.own == 0 or (S_.pow or NAN) > 0 then
			add("shoot", "Shoot", "Space", "main")
			add("pass", "Pass", "KeyE", "main")
			add("sprint", "Sprint", "KeyQ")
			if has("soccer", "step") then
				add("step", "Step-over", "KeyR")
			end
		else
			local v = has("soccer", "volley") and (S_.own or NAN) < 0 and hyp(S_.b.x - S_.A[0].x, S_.b.z - S_.A[0].z) < 2.5
			if v then
				add("shoot", "Volley", "Space", "main")
			else
				add("tackle", "Tackle", "Space", "main")
			end
			if (S_.own or NAN) > 0 and S_.A[S_.own].team == 0 then
				add("call", "Call for it", "KeyE", "main")
			end
			add("sprint", "Sprint", "KeyQ")
		end
	end,
	stop = function()
		ring.visible = false
	end,
	S = S_,
}
Js.on[soccerMatch].kind = "match"
Js.on[soccerPens].kind = "pens"
return M
