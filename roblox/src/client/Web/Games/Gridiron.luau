--!nocheck
-- Football
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, OF, LEN, S, NAN = Js.T, Js.OF, Js.LEN, Js.S, Js.NAN
local W_sport = require(Web.Games.Sport)
local G, hyp, go, SP, O, I, THREE, clamp = W_sport.G, W_sport.hyp, W_sport.go, W_sport.SP, W_sport.O, W_sport.I, W_sport.THREE, W_sport.clamp
local act, has, abs, R, PAL, lv, FLOOR, lerp = W_sport.act, W_sport.has, W_sport.abs, W_sport.R, W_sport.PAL, W_sport.lv, W_sport.FLOOR, W_sport.lerp
local save, gain, damp, cos, watch, K, sin, fly = W_sport.save, W_sport.gain, W_sport.damp, W_sport.cos, W_sport.watch, W_sport.K, W_sport.sin, W_sport.fly
local PARK, scene, ath, drive, live, begin, result, stamina = W_sport.PARK, W_sport.scene, W_sport.ath, W_sport.drive, W_sport.live, W_sport.begin, W_sport.result, W_sport.stamina
local apart, drawCrew, drawYou, showBall, lob, inField, GAMES, FB = W_sport.apart, W_sport.drawCrew, W_sport.drawYou, W_sport.showBall, W_sport.lob, W_sport.inField, W_sport.GAMES, W_sport.FB
local windAt = W_sport.windAt
local M = {}
local S_, dots, Y, GL, E, HW, PLAYS, dead, BAR, scrim, gain1, end_
local r, fresh, arrow, RANGE, UP, sgn, touchdown, nearest, hold, setKick, BACK, START
local m4, dc, strip, huddle, routes, ahead, zone, air, US, TH, nil_, drill
local path, hike, live1, throwTo, after, caught, defend, drillStep, settle, tackles, kickTry, fieldGoals
local kicking, need
function drill()
	begin("football", "drill", PARK.field, BACK)
	Js.Object.assign(S_, { kind = "drill", pts = 0, clock = 120, tds = 0, yds = 0 })
	G.cam.yaw = math.pi / 2
	fresh()
	G.say("Two minutes. Pick a play, tap Hike, then tap a receiver’s letter to throw.")
end
M.drill = drill
function huddle()
	local x, mk, spots
	S_.st = "pick"
	S_.play = if S_.play ~= nil then S_.play else 0
	S_.own = 0
	S_.star = 0
	S_.tgt = -1
	S_.t = 0
	S_.big = 0
	x = S_.los
	mk = function(id, team, role, X, Z, o)
		return ath(
			Js.Object.assign(
				{},
				{ id = id, team = team, role = role, x = X, z = Z, look = if T(team) then -math.pi / 2 else math.pi / 2, yaw = if T(team) then -math.pi / 2 else math.pi / 2 },
				if T(team) then TH else US,
				o
			)
		)
	end
	spots = { [0] = -10.5, 8.5, 12.5 }
	S_.A = Js.cat(
		{ [0] = mk(0, 0, "qb", x - 5, 0, { st = "qb", hat = 0 }) },
		Js.map(spots, function(z, i)
			return mk(1 + i, 0, "wr", x - 0.8 - (if i == 1 then 1 else 0), z)
		end),
		{
			[0] = mk(4, 0, "ol", x - 0.7, -1.3, { st = "ready" }),
			mk(5, 0, "ol", x - 0.7, 1.3, { st = "ready" }),
			mk(6, 1, "dl", x + 0.8, -1.4, { st = "ready" }),
			mk(7, 1, "dl", x + 0.8, 1.4, { st = "ready" }),
		},
		Js.map(spots, function(z, i)
			return mk(8 + i, 1, "cb", x + 5.5 + (if i == 1 then -1 else 0), z * 0.96, { man = 1 + i, st = "wide" })
		end),
		{ [0] = mk(11, 1, "fs", x + 15, 1, { st = "wide" }) }
	)
	S_.b = Js.ordered({ x = x - 5, y = 1, z = 0, vx = 0, vy = 0, vz = 0 }, "x y z vx vy vz")
	for _, a in OF(S_.A) do
		a.j[0] = 0.85
	end
	routes()
end
function routes()
	local n
	n = 0
	do
		for i = 1, 3 do
			local w = S_.A[i]
			w.way = path(i)
			w.leg = 0
			local p = { [0] = w.x, w.z }
			dc:set(({ [0] = PAL.mustard, 0x9be0ae, 0xf4a9c4 })[i - 1])
			do
				for _, q in OF(w.way) do
					local L = hyp(q[0] - p[0], q[1] - p[1])
					do
						do
							local s = 0.8
							while s < L and n < 90 do
								dots:setMatrixAt(n, m4:makeTranslation(O.x + lerp(p[0], q[0], s / L), FLOOR + 0.06, O.z + lerp(p[1], q[1], s / L)))
								do
									local _1 = n
									n += 1
									dots:setColorAt(_1, dc)
								end
								s += 1.1
							end
						end
					end
					p = q
				end
			end
		end
	end
	do
		while n < 90 do
			dots:setMatrixAt(n, nil_)
			n += 1
		end
	end
	dots.instanceMatrix.needsUpdate = true
	if T(dots.instanceColor) then
		dots.instanceColor.needsUpdate = true
	end
end
function hike()
	S_.st = "live"
	S_.t = 0
	S_.rush = Js.map({ [0] = 0, 1 }, function()
		return lv(4.6, 3.5, 2.5) * (0.75 + R() * 0.6) * K("football", "line", 1.4) * (if T(PLAYS[S_.play].run) then 1.2 else 1)
	end)
	for _, a in OF(S_.A) do
		a.look = nil
		a.st = if a.role == "qb" then "qb" else ""
		a.stun = 0
	end
	S_.A[0].hold = 0
	G.sfx("whistle")
end
function throwTo(i, bullet)
	local q, w, b, v, T_, f, D, mv, sg
	q = S_.A[0]
	w = S_.A[i]
	b = S_.b
	b.x = q.x + 0.3
	b.z = q.z - 0.25
	b.y = 2
	v = (if T(bullet) then 23 else 17.5) * K("football", "arm", 1.15)
	T_ = 0.5
	for k = 0, 4 do
		local f = ahead(w, T_)
		T_ = math.max(0.35, hyp(f.x - b.x, f.z - b.z) / v + (if T(bullet) then 0 else 0.22))
	end
	f = ahead(w, T_)
	D = hyp(f.x - b.x, f.z - b.z)
	mv = if has("football", "run") then 0 else hyp(q.vx, q.vz) * 0.05
	sg = (0.12 + D * 0.02 + mv + (if T(S_.press) then 0.35 else 0)) * (if has("football", "touch") then 0.6 else 1) * lv(0.75, 1, 1.25)
	lob(b, clamp(f.x, -E, E + 1) + (R() - 0.5) * 2 * sg, 1.45, f.z + (R() - 0.5) * 2 * sg, T_)
	Js.Object.assign(S_, { st = "air", tgt = i, T = T_, own = -1, bullet = bullet, t = 0, to = { x = b.x + b.vx * T_, z = b.z + b.vz * T_ } })
	q.look = math.atan2(b.vx, b.vz)
	act(q, "throw", 0.5)
	q.u = 0.55
	G.sfx("whoosh")
end
function ahead(w, T_)
	local x, z, leg, left
	x = w.x
	z = w.z
	leg = w.leg
	left = T_ * 6.6
	while leg < LEN(w.way) and left > 0 do
		local a, c
		do
			local _2 = w.way[leg]
			a = _2[0]
			c = _2[1]
		end
		local d = hyp(a - x, c - z)
		if d > left then
			x += (a - x) / d * left
			z += (c - z) / d * left
			left = 0
		else
			x = a
			z = c
			left -= d
			leg += 1
		end
	end
	return { x = x, z = z }
end
function dead(x, why, o)
	if o == nil then
		o = {}
	end
	local g
	if S_.st == "dead" then
		return
	end
	S_.st = "dead"
	S_.t = if T(o.td) then 2.6 else 1.7
	S_.why = o
	S_.stop = not not T(o.stop)
	g = math.floor((x - S_.los) / Y + 0.5)
	if not T(o.inc) and not T(o.pick) then
		S_.yds += math.max(0, g)
		S_.spot = clamp(x, -GL + 0.5, GL - 0.3)
		if g > 0 then
			gain("football", math.min(g, 40) * 0.16)
		end
	else
		S_.spot = S_.los
	end
	G.big(
		why,
		if T(o.td)
			then S(S_.pts) .. " points"
			else if T(o.inc) or T(o.pick)
				then ""
				else if g > 0 then S(g) .. " " .. (if g == 1 then "yard" else "yards") else if g < 0 then S(-g) .. " " .. (if g == -1 then "yard" else "yards") .. " lost" else "No gain"
	)
	G.sfx(if T(o.td) then "crowd" else if T(o.pick) then "bad" else "whistle")
end
function after()
	local o
	o = S_.why
	if (S_.clock or NAN) <= 0 then
		return end_()
	end
	if T(o.td) then
		return kickTry()
	end
	if T(o.pick) then
		S_.clock -= 12
		G.say("Their ball. They punt it back, and 12 seconds are gone.")
		return if (S_.clock or NAN) <= 0 then end_() else fresh()
	end
	do
		if (S_.spot or NAN) >= S_.first - 0.05 then
			S_.down = 1
			S_.first = math.min(GL, S_.spot + 10 * Y)
			G.say("First down.")
			G.sfx("chime")
		else
			do
				S_.down += 1
				local _3 = S_.down
				if _3 > 4 then
					S_.clock -= 12
					G.say("Turned over on downs. 12 seconds gone, and you start again.")
					return if (S_.clock or NAN) <= 0 then end_() else fresh()
				end
			end
		end
	end
	S_.los = S_.spot
	huddle()
end
function caught(i)
	local q, w, keep
	q = S_.A[0]
	w = S_.A[i]
	keep = { x = q.x, z = q.z, vx = q.vx, vz = q.vz, yaw = q.yaw, j = q.j }
	Js.Object.assign(q, { x = w.x, z = w.z, y = w.y, vx = w.vx, vz = w.vz, yaw = w.yaw, j = w.j, act = "", st = "hold", look = nil })
	Js.Object.assign(w, keep, { act = "", look = nil, st = "ready" })
	w.role = "qb0"
	S_.star = 0
	S_.own = 0
	S_.st = "run"
	S_.air = 0
	S_.jk = 0
	S_.stiff = if has("football", "stiff") then 1 else 0
	G.sfx("glove")
	gain("football", 2)
	if q.x >= GL then
		return touchdown()
	end
end
function touchdown()
	S_.pts += 6
	S_.tds += 1
	gain("football", 9)
	act(S_.A[0], "cheer", 2.6, true)
	save.stat.tds = (if save.stat.tds ~= nil then save.stat.tds else 0) + 1
	dead(S_.A[0].x, "Touchdown!", { td = true })
end
function defend(a, i, c, dt)
	local sp, mx, mz
	sp = lv(6.1, 6.85, 7.3)
	if (a.stun or NAN) > 0 then
		a.stun -= dt
		return go(a, a.x, a.z, 0, dt, 4)
	end
	if a.role == "dl" then
		local k = i - 6
		if S_.st == "live" and (S_.t or NAN) < (S_.rush[k] or NAN) then
			local ol = S_.A[4 + k]
			go(a, ol.x + 0.75, ol.z + sin(S_.t * 3 + i) * 0.4, 2.2, dt)
			return
		end
		if S_.st == "live" then
			return go(a, S_.A[0].x, S_.A[0].z, sp * 0.84, dt, 5)
		end
	end
	if S_.st == "run" or S_.st == "live" and S_.A[0].x > S_.los - 0.5 then
		local v = hyp(c.vx, c.vz)
		local d = hyp(c.x - a.x, c.z - a.z)
		local T_ = clamp(d / (sp + 1), 0, 1.4)
		return go(a, c.x + c.vx * T_ * (if d < 2 then 0.5 else 1), c.z + c.vz * T_, sp * (if a.role == "dl" then 0.82 else if a.role == "fs" then 0.97 else 0.95), dt, 4.6, 0.02)
	end
	if S_.st == "air" then
		local w = S_.A[S_.tgt]
		local d = hyp(a.x - S_.to.x, a.z - S_.to.z)
		if a.man == S_.tgt or a.role == "fs" and d < 14 or d < 5 then
			return go(a, S_.to.x - 0.3, S_.to.z, sp * (if a.man == S_.tgt then 0.97 else 0.9), dt, 5, 0.05)
		end
	end
	if T(a.man) then
		local w = S_.A[a.man]
		local lag = lv(3, 4.4, 6.5)
		a.gx = damp(if a.gx ~= nil then a.gx else w.x, w.x + w.vx * 0.15, lag, dt)
		a.gz = damp(if a.gz ~= nil then a.gz else w.z, w.z + w.vz * 0.1, lag, dt)
		return go(a, math.max(a.gx + 1, S_.los + 1), a.gz + (if w.z > 0 then -0.5 else 0.5), sp * lv(0.93, 0.98, 1.03), dt, 5)
	end
	mx = -99
	mz = 0
	for k = 1, 3 do
		if S_.A[k].x > mx then
			mx = S_.A[k].x
			mz = S_.A[k].z
		end
	end
	go(a, math.max(S_.los + 13, mx + 4), mz * 0.55, sp * 0.85, dt, 4)
end
function drillStep(dt)
	local A, b, q, f
	A = S_.A
	b = S_.b
	q = A[0]
	f = inField()
	S_.t += if S_.st == "dead" then -dt else dt
	gain1.visible = true
	scrim.visible = true
	scrim.position.x = O.x + S_.los
	gain1.position.x = O.x + S_.first
	gain1.position.z = O.z
	scrim.position.z = gain1.position.z
	dots.visible = S_.st == "pick"
	if Js.includes({ [0] = "live", "air", "run" }, S_.st) or S_.st == "pick" and not T(S_.stop) or S_.st == "dead" and not T(S_.stop) then
		S_.clock -= dt * (if S_.st == "pick" then 0.5 else 1)
	end
	do
		if S_.st == "pick" then
			for _, a in OF(A) do
				a.vz = 0
				a.vx = 0
			end
			for k = 0, 2 do
				if T(I.hit["p" .. S(k)]) then
					S_.play = k
					routes()
					G.sfx("tick")
				end
			end
			if T(I.hit.hike) then
				hike()
			end
			if (S_.clock or NAN) <= 0 then
				return end_()
			end
		else
			do
				if S_.st == "dead" then
					for _, a in OF(A) do
						go(a, a.x, a.z, 0, dt, 3)
					end
					if (S_.own or NAN) >= 0 then
						hold(q, dt)
					else
						fly(b, dt, { r = r, e = 0.4, mu = 5 })
					end
					if (S_.t or NAN) <= 0 then
						return after()
					end
				else
					local run = PLAYS[S_.play].run
					do
						if S_.st == "live" then
							local s = stamina(dt, if T(I.b.sprint) then (f.m or NAN) > 0.3 else I.b.sprint)
							local v = if q.x > (S_.los or NAN) or T(run) then (if T(s) then 7.3 else 6.1) * K("football", "speed", 1.08) else 4.7
							drive(q, f.x, f.z, v, dt, 7)
							q.look = if (f.m or NAN) > 0.3 and (T(run) or q.x > (S_.los or NAN)) then nil else math.pi / 2
							q.st = if q.x > (S_.los or NAN) or T(run) then "hold" else "qb"
							S_.press = Js.some(A, function(a)
								return if T(a.team) then hyp(a.x - q.x, a.z - q.z) < 2.6 else a.team
							end)
							hold(q, dt)
							if q.x < S_.los + 0.3 then
								for k = 1, 3 do
									if T(I.hit["t" .. S(k)]) then
										S_.aim = { k = k, t = 0 }
									end
								end
							end
							if T(S_.aim) then
								S_.aim.t += dt
								if not T(I.b["t" .. S(S_.aim.k)]) or (S_.aim.t or NAN) > 0.32 then
									local h = S_.aim
									S_.aim = nil
									if q.x < S_.los + 0.6 then
										throwTo(h.k, (h.t or NAN) > 0.24)
									end
								end
							end
						else
							do
								if S_.st == "run" then
									S_.jk = math.max(-1.2, S_.jk - dt)
									local s = stamina(dt, if T(I.b.sprint) then (f.m or NAN) > 0.3 else I.b.sprint)
									local v = (if T(s) then 7.15 else 6) * K("football", "speed", 1.08)
									if q.act ~= "dive" then
										drive(q, f.x, f.z, v, dt, if (S_.jk or NAN) > 0 then 16 else 6.5)
									end
									q.look = nil
									hold(q, dt)
									do
										if T(I.hit.juke) and has("football", "juke") and (S_.jk or NAN) <= -1.2 + 0.000001 then
											S_.jk = 0.5
											local n
											do
												local _4 = sgn(f.z)
												n = if T(_4) then _4 else if R() < 0.5 then -1 else 1
											end
											q.vz += n * 6
											G.sfx("whoosh")
										end
									end
								end
							end
						end
					end
					do
						if S_.st == "live" and q.x > S_.los - 1 or S_.st == "run" then
							do
								if T(I.hit.dive) and q.act ~= "dive" then
									act(q, "dive", 0.6, true)
									local n
									do
										local _5 = hyp(q.vx, q.vz)
										n = if T(_5) then _5 else 1
									end
									do
										local _6 = q.vx / n * 8
										q.vx = if _6 ~= 0 then _6 else 8
									end
									q.vz = q.vz / n * 8
									q.vy = 2.4
									S_.dv = 0.55
								end
							end
						end
					end
					do
						local _7 = q.act == "dive"
						if _7 then
							S_.dv -= dt
							_7 = S_.dv < 0
						end
						if _7 then
							return if q.x >= GL then touchdown() else dead(q.x + 0.7, "Down", {})
						end
					end
					for i = 1, LEN(A) - 1 do
						local a = A[i]
						if T(a.team) then
							defend(a, i, q, dt)
							continue
						end
						if a.role == "wr" then
							if S_.st == "run" or S_.st == "live" and q.x > (S_.los or NAN) then
								local e = nearest(a, 1)
								if T(e) then
									go(a, e.x - 0.5, e.z, 5.6, dt)
								else
									go(a, a.x, a.z, 0, dt)
								end
								continue
							end
							if S_.st == "air" and i == S_.tgt and S_.T - S_.t < 1.1 then
								go(a, S_.to.x, S_.to.z, 7.4, dt, 8, 0.05)
								continue
							end
							local p = live1(a)
							if go(a, p[0], p[1], 6.6 * (1 + (if a.id == 1 then 0.02 else 0)), dt, 6, 0.1) < 0.7 and (a.leg or NAN) < LEN(a.way) - 1 then
								a.leg += 1
							elseif a.leg == LEN(a.way) - 1 and hyp(p[0] - a.x, p[1] - a.z) < 0.7 and (S_.t or NAN) > 1.2 then
								a.look = math.atan2(q.x - a.x, q.z - a.z)
							end
							if hyp(a.vx, a.vz) > 1 then
								a.look = nil
							end
						elseif a.role == "ol" then
							local d = A[i + 2]
							if T(run) or S_.st == "run" then
								go(a, math.max(d.x - 0.7, a.x + 1), d.z, 3.4, dt)
							else
								go(a, lerp(q.x, d.x, 0.55), lerp(q.z, d.z, 0.6), 2.6, dt)
							end
							if S_.st == "live" and (S_.t or NAN) < (S_.rush[i - 4] or NAN) then
								a.look = math.pi / 2
							end
						else
							go(a, a.x, a.z, 0, dt)
						end
					end
					apart(A, 0.7, 0.4)
					if S_.st == "air" then
						for k = 0, 1 do
							fly(b, dt / 2, { r = r, e = 0.4, mu = 5, drag = 0, wind = if has("football", "touch") then 0 else 0.12 })
						end
						local w = A[S_.tgt]
						if (S_.t or NAN) > S_.T - 0.3 and not T(w.act) then
							act(w, "up", 0.5)
						end
						if (S_.t or NAN) >= S_.T - 0.02 or b.y < 0.6 then
							settle(w)
						end
					else
						tackles(q)
					end
				end
			end
		end
	end
	for _, a in OF(A) do
		a.z = clamp(a.z, -HW - 3, HW + 3)
		a.x = clamp(a.x, -E - 1, E + 1)
		live(a, dt)
	end
end
function settle(w)
	local b, d, e, g, sep
	b = S_.b
	d = hyp(w.x - b.x, w.z - b.z)
	e = nearest(w, 1)
	g = hyp(e.x - b.x, e.z - b.z)
	sep = hyp(e.x - w.x, e.z - w.z)
	if d < 1.35 then
		local cover = clamp((1.9 - sep) / 1.9)
		local p = clamp(0.97 - cover * (if T(S_.bullet) then 0.4 else 0.55) - math.max(0, d - 0.4) * 0.25 + (if has("football", "hands") then 0.14 else 0) * (1 + cover), 0.05, 0.98)
		if R() < p then
			if abs(w.z) > HW then
				return dead(S_.los, "Out of bounds", { inc = true, stop = true })
			end
			return caught(S_.tgt)
		end
	end
	if g < 1.3 and R() < lv(0.12, 0.24, 0.36) * (if T(S_.bullet) then 0.7 else 1) then
		act(e, "cheer", 1.6, true)
		S_.own = -1
		return dead(S_.los, "Intercepted", { pick = true, stop = true })
	end
	b.vx *= 0.2
	b.vz *= 0.3
	dead(S_.los, if d < 1.6 then if sep < 1.4 then "Broken up" else "Dropped" else "Incomplete", { inc = true, stop = true })
end
function tackles(q)
	if q.x >= GL then
		return touchdown()
	end
	if abs(q.z) > HW then
		return dead(q.x, "Out of bounds", { stop = true })
	end
	for _, e in OF(S_.A) do
		if not T(e.team) or (e.stun or NAN) > 0 then
			continue
		end
		local d = hyp(e.x - q.x, e.z - q.z)
		local behind = q.x > (S_.los or NAN) or S_.st == "run"
		if d > 0.92 then
			continue
		end
		if (S_.jk or NAN) > 0 then
			e.stun = 1
			act(e, "dive", 0.8)
			gain("football", 1.5)
			continue
		end
		if T(S_.stiff) and behind then
			S_.stiff = 0
			e.stun = 1.1
			act(e, "down", 0.9)
			G.sfx("bump")
			G.say("Shook one off.")
			continue
		end
		act(q, "down", 1.6, true)
		act(e, "dive", 1.2, true)
		q.vx *= 0.3
		q.vz *= 0.3
		G.sfx("bump")
		G.shake = 0.1
		local sack = not behind
		return dead(q.x, if sack then "Sacked" else "Tackled", {})
	end
end
function end_()
	local p, was, tier
	p = S_.pts
	was = if save.best.drill ~= nil then save.best.drill else 0
	tier = Js.find({ [0] = { [0] = 21, 100 }, { [0] = 14, 60 }, { [0] = 7, 30 } }, function(q)
		return p >= (q[0] or NAN)
	end)
	if p > was then
		save.best.drill = p
	end
	do
		local _9 = if T(p) then S(p) .. " points" else "No score"
		local _10 = S(S_.tds)
			.. " "
			.. (if S_.tds == 1 then "touchdown" else "touchdowns")
			.. " and "
			.. S(S_.yds)
			.. " yards in two minutes."
			.. (if p > was and T(was) then " That’s your best." else if p < 21 then " " .. (if p < 7 then "A touchdown" else if p < 14 then "14 points" else "21 points") .. " pays more." else "")
		local _8 = tier and tier[1]
		result(_9, _10, { money = if _8 ~= nil then _8 else 0, xp = 9 + p * 0.6, win = p > 0 })
	end
end
function setKick(yd)
	local x, a
	x = E - yd * Y
	a = S_.A[0]
	Js.Object.assign(S_, { st = "kick", yd = yd, k = "aim", m = 0, dir = 1, ang = 0, own = -1, hitBar = 0 })
	S_.A = { [0] = if a ~= nil then a else ath({ id = 0 }) }
	Js.Object.assign(S_.A[0], { x = x - 2.1, z = -0.9, vx = 0, vz = 0, y = 0, vy = 0, act = "", st = "", look = math.pi / 2, yaw = math.pi / 2 })
	S_.b = Js.ordered({ x = x, y = 0.16, z = 0, vx = 0, vy = 0, vz = 0 }, "x y z vx vy vz")
	gain1.visible = false
	scrim.visible = false
	dots.visible = scrim.visible
	G.cam.yaw = math.pi / 2
	S_.go = if has("football", "leg") then 1.12 else 1
end
function kickTry()
	S_.xp = true
	setKick(20)
	G.say("Kick for the extra point.")
end
function fieldGoals()
	begin("football", "kicks", PARK.field, BACK)
	Js.Object.assign(S_, { kind = "kicks", A = {}, n = 0, good = {}, xp = false })
	setKick(RANGE[0])
	G.say("Lean the stick to aim off for the wind. Tap Kick, tap for power, then tap in the green.")
end
M.fieldGoals = fieldGoals
function kicking(dt)
	local a, b, z
	a = S_.A[0]
	b = S_.b
	z = zone()
	do
		if S_.k == "aim" then
			S_.ang = clamp(S_.ang + I.x * 0.22 * dt, -0.3, 0.3)
			if T(I.hit.kick) then
				S_.k = "up"
				S_.m = 0
				S_.dir = 1
			end
		else
			do
				if S_.k == "up" then
					S_.m += S_.dir * dt / 1.05
					if (S_.m or NAN) >= 1.05 then
						S_.dir = -1
					end
					if (S_.m or NAN) <= 0 then
						S_.k = "aim"
						S_.m = 0
					end
					if T(I.hit.kick) then
						S_.pw = clamp(S_.m, 0.05, 1)
						S_.k = "down"
					end
				else
					do
						if S_.k == "down" then
							S_.m -= dt / 0.95
							if T(I.hit.kick) or (S_.m or NAN) < -0.14 then
								S_.err = if T(I.hit.kick) then if abs(S_.m) < z then 0 else (abs(S_.m) - z) * sgn(S_.m) else -0.14
								S_.k = "step"
								S_.t = 0.34
								act(a, "kick", 0.7)
							end
						else
							do
								if S_.k == "step" then
									S_.t -= dt
									go(a, b.x - 0.4, -0.22, 6, dt, 12)
									if (S_.t or NAN) <= 0 then
										local v = (13.2 + 14.8 * S_.pw) * S_.go * (1 - abs(S_.err) * 1.1)
										local t = S_.ang + S_.err * 3.1
										local up = 0.72
										Js.Object.assign(b, { vx = cos(t) * cos(up) * v, vz = sin(t) * cos(up) * v, vy = sin(up) * v, n = 0 })
										G.sfx("boot")
										S_.k = "fly"
										S_.t = 0
									end
								else
									do
										if S_.k == "fly" then
											S_.t += dt
											local x0 = b.x
											for i = 0, 2 do
												fly(b, dt / 3, { r = r, e = 0.45, mu = 5, drag = 0.006, wind = 1.9 })
												for _, t in OF({ [0] = -1, 1 }) do
													if not T(S_.hitBar) and b.y > BAR and b.y < BAR + 7 and hyp(b.x - E, b.z - t * UP) < 0.22 then
														S_.hitBar = 1
														b.vx *= -0.4
														b.vz += (R() - 0.5) * 5
														G.sfx("post")
													end
												end
												if not T(S_.hitBar) and abs(b.x - E) < 0.2 and abs(b.y - BAR) < 0.2 and abs(b.z) < UP then
													S_.hitBar = 1
													b.vy = 3
													b.vx *= if R() < 0.5 then 0.35 else -0.35
													G.sfx("post")
												end
											end
											if x0 < E and b.x >= E and S_.ok == nil then
												S_.ok = b.y > BAR + 0.05 and abs(b.z) < UP - 0.05
												S_.side = b.z
												S_.low = b.y <= BAR
												S_.t = 9
											end
											if S_.ok == nil and b.y < 0.2 and (S_.t or NAN) > 0.5 then
												S_.ok = false
												S_.low = true
												S_.t = 9
											end
											if (S_.t or NAN) >= 9 then
												local ok = S_.ok
												S_.k = "done"
												S_.t = 1.8
												G.big(if T(ok) then "It’s good!" else if T(S_.low) then "Short" else if (S_.side or NAN) > 0 then "Wide right" else "Wide left", "")
												G.sfx(if T(ok) then "crowd" else "bad")
												if T(ok) then
													act(a, "cheer", 1.8, true)
												end
												if T(S_.xp) then
													if T(ok) then
														S_.pts += 1
														gain("football", 2)
													end
												else
													Js.push(S_.good, ok)
													if T(ok) then
														gain("football", 3 + S_.yd * 0.08)
													end
												end
											end
										else
											S_.t -= dt
											for i = 0, 2 do
												fly(b, dt / 3, { r = r, e = 0.45, mu = 5 })
											end
											do
												if (S_.t or NAN) <= 0 then
													S_.ok = nil
													if T(S_.xp) then
														S_.xp = false
														return if (S_.clock or NAN) <= 0 then end_() else fresh()
													end
													do
														S_.n += 1
														local _11 = S_.n
														if _11 < LEN(RANGE) then
															return setKick(RANGE[S_.n])
														end
													end
													local g = LEN(Js.filter(S_.good, Js.Boolean))
													local far = math.max(
														0,
														Js.unpack(Js.filter(RANGE, function(_, i)
															return S_.good[i]
														end))
													)
													if far > (if save.best.fieldgoal ~= nil then save.best.fieldgoal else 0) then
														save.best.fieldgoal = far
													end
													return result(
														S(g) .. " of 5 are good",
														if far ~= 0 then "Your longest was " .. S(far) .. " yards." else "They get harder from further out.",
														{ money = ({ [0] = 0, 0, 10, 25, 45, 80 })[g], xp = 7, win = g > 1 }
													)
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
	live(a, dt)
	arrow.visible = S_.k == "aim" or S_.k == "up" or S_.k == "down"
	for i = 0, 13 do
		arrow:setMatrixAt(i, m4:makeTranslation(O.x + S_.b.x + cos(S_.ang) * (1 + i * 0.75), FLOOR + 0.07, O.z + S_.b.z + sin(S_.ang) * (1 + i * 0.75)))
	end
	arrow.instanceMatrix.needsUpdate = true
end
do
	Y = FB.Y
	GL = FB.G
	E = FB.E
	HW = FB.W
	UP = FB.P
	BAR = FB.B
end
r = 0.13
BACK = { [0] = PARK.field[0] + 8, PARK.field[1] + 20.5, math.pi }
US = { shirt = PAL.coral, short = PAL.white, sock = PAL.coral, cap = PAL.mustard, hat = 2 }
TH = { shirt = 0x2f5fa8, short = PAL.white, sock = 0x2f5fa8, cap = PAL.white, hat = 2 }
START = -GL + 15 * Y
sgn = Js.Math.sign
S_ = Js.ordered({ A = {}, b = {}, st = "" }, "A b st")
PLAYS = {
	[0] = {
		name = "Quick",
		tip = "Short and fast. Throw early.",
		r = { [0] = { [0] = { [0] = 3, 0 }, { [0] = 7, 6 }, { [0] = 9, 14 } }, { [0] = { [0] = 2, 0 }, { [0] = 4, -5 } }, { [0] = { [0] = 6, 0 }, { [0] = 5, 1 } } },
	},
	{ name = "Deep", tip = "Give it time, then hit the open runner.", r = { [0] = { [0] = { [0] = 34, 0 } }, { [0] = { [0] = 11, 0 }, { [0] = 24, 9 } }, { [0] = { [0] = 7, 0 }, { [0] = 9, 22 } } } },
	{ name = "Sweep", tip = "Tuck it and run behind your blockers.", r = { [0] = { [0] = { [0] = 5, 2 } }, { [0] = { [0] = 5, 1 } }, { [0] = { [0] = 4, 0 } } }, run = true },
}
dots = THREE.InstancedMesh.new(
	THREE.CircleGeometry.new(0.17, 10):rotateX(-math.pi / 2),
	THREE.MeshBasicMaterial.new({ color = 0xffffff, polygonOffset = true, polygonOffsetFactor = -2, polygonOffsetUnits = -200 }),
	90
)
dots.frustumCulled = false
dots.visible = false
scene:add(dots)
m4 = THREE.Matrix4.new()
nil_ = THREE.Matrix4.new():makeScale(0, 0, 0)
dc = THREE.Color.new()
strip = function(x, c, w)
	if w == nil then
		w = 0.16
	end
	local m =
		THREE.Mesh.new(THREE.PlaneGeometry.new(w, HW * 2):rotateX(-math.pi / 2), THREE.MeshBasicMaterial.new({ color = c, polygonOffset = true, polygonOffsetFactor = -2, polygonOffsetUnits = -160 }))
	m.visible = false
	m.position.y = FLOOR + 0.05
	scene:add(m)
	return m
end
scrim = strip(0, 0x3f7fd0)
gain1 = strip(0, 0xf6c445, 0.2)
fresh = function()
	S_.los = START
	S_.down = 1
	S_.first = math.min(GL, START + 10 * Y)
	huddle()
end
path = function(i)
	local w = S_.A[i]
	local z0 = w.z
	local x0 = w.x
	local s
	do
		local _12 = sgn(-z0)
		s = if T(_12) then _12 else 1
	end
	return Js.map(PLAYS[S_.play].r[i - 1], function(_13)
		local d = _13[0]
		local m = _13[1]
		return { [0] = x0 + d * Y, clamp(z0 + m * Y * s, -HW + 1, HW - 1) }
	end)
end
live1 = function(w)
	local p = w.way[w.leg]
	if not T(p) then
		return { [0] = w.x + w.vx, w.z + w.vz }
	end
	return p
end
nearest = function(a, team)
	local m = 1000000000
	local w = nil
	for _, e in OF(S_.A) do
		if e.team == team and not ((e.stun or NAN) > 0) then
			local d = hyp(e.x - a.x, e.z - a.z)
			if d < m then
				m = d
				w = e
			end
		end
	end
	return w
end
hold = function(q, dt)
	local h = q.hand[1]
	local b = S_.b
	b.x = damp(b.x, h.x - O.x, 40, dt)
	b.y = damp(b.y, math.max(0.2, h.y - FLOOR), 40, dt)
	b.z = damp(b.z, h.z - O.z, 40, dt)
	b.vx = q.vx
	b.vz = q.vz
	b.vy = 0
end
arrow = (function()
	local m = THREE.InstancedMesh.new(
		THREE.CircleGeometry.new(0.1, 8):rotateX(-math.pi / 2),
		THREE.MeshBasicMaterial.new({ color = 0xfff3b0, polygonOffset = true, polygonOffsetFactor = -2, polygonOffsetUnits = -200 }),
		14
	)
	m.frustumCulled = false
	m.visible = false
	scene:add(m)
	return m
end)()
RANGE = { [0] = 20, 30, 38, 45, 52 }
zone = function()
	return (if has("football", "leg") then 0.045 else 0.03) * lv(1.6, 1, 0.65)
end
air = {}
need = function(yd)
	return clamp((math.sqrt(math.max(0, 9.8 * (yd * Y) ^ 2 / (2 * cos(0.72) ^ 2 * (yd * Y * math.tan(0.72) - BAR - 0.6)))) * 1.09 / S_.go - 13.2) / 14.8, 0.05, 1)
end
M.need = need
GAMES.football = {
	step = function(dt)
		SP.meter = nil
		SP.tags = {}
		if S_.st == "kick" then
			kicking(dt)
		else
			drillStep(dt)
		end
		if not T(SP.on) then
			return
		end
		local q = S_.A[0]
		local b = S_.b
		local m = showBall("field", O.x + b.x, FLOOR + b.y, O.z + b.z)
		local v = hyp(b.vx, b.vz)
		if S_.st == "air" or S_.k == "fly" and S_.st == "kick" then
			m.rotation:set(0, 0, 0)
			m.rotation.order = "YXZ"
			m.rotation.y = math.atan2(b.vx, b.vz)
			m.rotation.x = if S_.st == "kick" then -S_.t * 14 else -math.atan2(b.vy, v)
		elseif S_.st == "kick" then
			m.rotation:set(-1.45, math.pi / 2, 0, "YXZ")
		else
			m.rotation.order = "YXZ"
			m.rotation:set(0.3, q.yaw, 0)
		end
		drawCrew(Js.slice(S_.A, 1))
		drawYou(q)
		do
			if S_.st == "kick" then
				if S_.k == "fly" or S_.k == "done" then
					watch(math.min(b.x, E - 4) - 1, math.max(1.4, b.y * 0.7), b.z * 0.5, math.pi / 2, 9, 0.6, 0, 5, 5, dt)
				else
					watch(b.x - 0.2, 0.4, 0, math.pi / 2 - S_.ang, 6.4, 1.3, -0.02, 6, 8, dt)
					local z = zone()
					if S_.k ~= "step" then
						SP.meter = { v = if S_.k == "aim" then 0.14 else S_.m + 0.14, line = false, zone = { [0] = 0.14 - z, 0.14 + z }, pin = need(S_.yd) * 1 + 0.14 }
					end
				end
				windAt(O.x, FLOOR + 9, O.z, air)
				SP.wind = air
				SP.name = if T(S_.xp) then "Extra point" else "Field goals"
				SP.num = S(S_.yd)
				SP.unit = "yards"
				do
					local _16
					if T(S_.xp) then
						_16 = { [0] = S(S_.pts) .. " points" }
					else
						local _15 = "Kick " .. S(math.min(5, S_.n + 1)) .. " of 5"
						local _14 = Js.join(
							Js.map(S_.good, function(g)
								return if T(g) then "●" else "×"
							end),
							" "
						)
						_16 = { [0] = _15, if _14 ~= "" then _14 else "None yet" }
					end
					SP.rows = _16
				end
				return
			end
		end
		SP.name = "Two-minute drill"
		SP.num = S(S_.pts)
		SP.unit = "points"
		local c = math.max(0, math.ceil(S_.clock))
		SP.rows = {
			[0] = S(math.floor(c / 60)) .. ":" .. Js.padStart(S(math.fmod(c, 60)), 2, "0") .. " left",
			S(({ [0] = "1st", "2nd", "3rd", "4th" })[S_.down - 1]) .. " and " .. S(if (S_.first or NAN) >= GL then "goal" else math.max(1, math.floor((S_.first - S_.los) / Y + 0.5))),
			S(math.max(1, math.floor((GL - S_.los) / Y + 0.5))) .. " yards to score",
		}
		if S_.st == "pick" then
			Js.push(SP.rows, PLAYS[S_.play].tip)
		end
		if Js.includes({ [0] = "pick", "live" }, S_.st) then
			for k = 1, 3 do
				local w = S_.A[k]
				local e = nearest(w, 1)
				local g = hyp(e.x - w.x, e.z - w.z)
				if q.x < S_.los + 0.5 and not T(PLAYS[S_.play].run) then
					Js.push(SP.tags, {
						x = O.x + w.x,
						y = FLOOR + 2.2,
						z = O.z + w.z,
						t = ("ABC")[k - 1],
						k = if S_.st == "live" then "t" .. S(k) else nil,
						cls = if S_.st == "pick" then "free tap" else if g > 2.4 then "free" else if g < 1.3 then "shut" else "",
					})
				end
			end
		end
		if S_.st == "run" then
			watch(q.x + 1.5, 0.5, q.z * 0.85, math.pi / 2, 10, 0.7, 0.16, 4, 6, dt)
		elseif S_.st == "air" then
			watch(lerp(q.x, b.x, 0.75), 1, lerp(q.z, b.z, 0.6), math.pi / 2, 12, 0.8, 0.22, 4, 4, dt)
		else
			watch(if S_.st == "dead" then q.x else math.max(q.x + 3, S_.los), 0.4, q.z * 0.4, math.pi / 2, 14.5, 0.8, 0.27, 4, 4, dt)
		end
	end,
	pads = function(add)
		if S_.st == "kick" then
			if Js.includes({ [0] = "aim", "up", "down" }, S_.k) then
				add("kick", if S_.k == "aim" then "Kick" else "Now", "Space", if S_.k == "aim" then "main" else "stop big")
			end
			return
		end
		if S_.st == "pick" then
			add("hike", "Hike", "Space", "main")
			Js.forEach(PLAYS, function(p, i)
				return add("p" .. S(i), p.name, ({ [0] = "KeyQ", "KeyE", "KeyR" })[i], if i == S_.play then "on" else "")
			end)
			return
		end
		if S_.st == "live" and not T(PLAYS[S_.play].run) and S_.A[0].x < S_.los + 0.3 then
			Js.forEach({ [0] = "A", "B", "C" }, function(t, i)
				return add("t" .. S(i + 1), t, ({ [0] = "KeyQ", "KeyE", "KeyR" })[i], "main")
			end)
			return
		end
		if S_.st == "run" or S_.st == "live" then
			add("dive", "Dive", "Space", "main")
			if has("football", "juke") and S_.st == "run" then
				add("juke", "Juke", "KeyE", "main")
			end
			add("sprint", "Sprint", "KeyQ")
		end
	end,
	stop = function()
		gain1.visible = false
		scrim.visible = false
		arrow.visible = scrim.visible
		dots.visible = arrow.visible
	end,
	S = S_,
}
Js.on[drill].kind = "drill"
Js.on[fieldGoals].kind = "kicks"
return M
