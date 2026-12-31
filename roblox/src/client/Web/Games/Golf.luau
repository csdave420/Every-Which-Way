--!nocheck
-- Golf
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, NAN, OF, HYP, LEN, S = Js.T, Js.NAN, Js.OF, Js.HYP, Js.LEN, Js.S
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_skills = require(Web.Skills)
local W_wind = require(Web.Wind)
local W_water = require(Web.Games.Water)
local W_sky = require(Web.Games.Sky)
local W_play = require(Web.Player)
local PAL, G, THREE, Builder, clamp, K, lerp, scene = W_core.PAL, W_play.G, W_core.THREE, W_core.Builder, W_core.clamp, W_skills.k, W_core.lerp, W_play.scene
local has, fig, save, sign, gain, puff, spots, matS = W_skills.has, W_play.fig, W_play.save, W_core.sign, W_skills.gain, W_play.puff, W_play.spots, W_core.matS
local sstep, damp, level, rider, wear, MODES, cover, windAt = W_core.sstep, W_core.damp, W_skills.mode, W_play.rider, W_play.wear, W_play.MODES, W_core.cover, W_wind.windAt
local BAG, stow, strand, extra, LIGHT = W_sky.BAG, W_sky.stow, W_sky.strand, W_sky.extra, W_play.LIGHT
local M = {}
local GF, bp, cos, heightAt, RANGE, sin, MINI, I, ring, P, groundAt, club
local R0, put, ready, box, CLUBS, vel, dots, holes, LIE, dist, SEA, ballAt
local ball, pinPost, landPost, V3, lieAt, hp, reach, fromLie, LANES, hard, orange, clubs
local ND, pondAt, nrm, putting, begin, stand, dot, addBox, CLUB, w, flight, launch
local easy, hole, parOf, teeUp, hide, FELT, clock, segD, ell, wall, speed, toPar
local quitGolf, pick, hit, record, over, score, post, _p, flat, lane, mills, toys
local collide, RUN, NAMES, parText, playRound, playRange, playMini, swing, zone, strike, flying, after
local holed, next_, tick, _m, _q, _s, preview, bell, defs, COLUMN, ROW, kindAt
local pin, pinMark, clubReach, toPin, lieName, fast, laneStep, golfTick
function lieAt(x, z, y)
	if y == nil then
		y = 1000000000
	end
	local o, h0, k
	o = groundAt(x, z, y)
	h0 = heightAt(x, z)
	if o > h0 + 0.3 and o > SEA then
		return "road"
	end
	if h0 < SEA - 0.1 or T(pondAt(x, z)) then
		return "water"
	end
	if (x or NAN) > (W_world.COURSE.x0 or NAN) and (x or NAN) < (W_world.COURSE.x1 or NAN) and (z or NAN) > (W_world.COURSE.z0 or NAN) and (z or NAN) < (W_world.COURSE.z1 or NAN) then
		for _, h in OF(holes) do
			local g = ell(x, z, { [0] = h.g[0], h.g[1], h.g[2], h.g[2] * 0.92, 0.4 })
			if g < 1 then
				return "green"
			end
			for _, s in OF(h.sand) do
				if ell(x, z, s) < 1 then
					return "bunker"
				end
			end
			if g < 1.2 then
				return "fringe"
			end
			if HYP(x - h.pts[0][0], z - h.pts[0][1]) < 6 then
				return "tee"
			end
			for i = 0, LEN(h.way) - 1 - 1 do
				if segD(x, z, h.way[i], h.way[i + 1]) < h.w / 2 then
					return "fairway"
				end
			end
		end
	end
	k = W_world.surf.k
	return if k == 1 or k == 2 or k == 6 then "road" else if k == 3 then "ice" else if k == 4 or k == 7 then "bunker" else if k == 5 then "snow" else "rough"
end
M.lieAt = lieAt
function flight(b, dt, wind)
	if wind == nil then
		wind = 1
	end
	local lie, L, e, gx, gz, steep, f, v2, g
	b.t += dt
	do
		if not T(b.roll) then
			windAt(b.x, b.y, b.z, w)
			local hv
			do
				local _1 = HYP(b.vx, b.vz)
				hv = if _1 ~= 0 then _1 else 1
			end
			local c = b.curve
			b.vx += (w.x * 0.2 * wind - b.vx * 0.03 + b.vz / hv * c) * dt
			b.vz += (w.z * 0.2 * wind - b.vz * 0.03 - b.vx / hv * c) * dt
			b.vy -= 9.8 * dt
			b.x += b.vx * dt
			b.y += b.vy * dt
			b.z += b.vz * dt
			wall(b)
			local g = groundAt(b.x, b.z, b.y + 0.4)
			local pond = pondAt(b.x, b.z)
			if T(pond) and b.y < pond.y or b.y < SEA and heightAt(b.x, b.z) < SEA then
				b.wet = true
				b.y = if T(pond) then pond.y else SEA
				return "water"
			end
			do
				if b.y <= g then
					local e = 0.35
					local L
					do
						local _2 = LIE[lieAt(b.x, b.z, b.y + 0.4)]
						L = if _2 ~= nil then _2 else LIE.rough
					end
					nrm:set(heightAt(b.x - e, b.z) - heightAt(b.x + e, b.z), 2 * e, heightAt(b.x, b.z - e) - heightAt(b.x, b.z + e)):normalize()
					vel:set(b.vx, b.vy, b.vz)
					local n = vel:dot(nrm)
					b.y = g
					b.hits = (if b.hits ~= nil then b.hits else 0) + 1
					if b.land == nil then
						b.land = { x = b.x, z = b.z }
					end
					if n < 0 then
						vel:addScaledVector(nrm, -n)
						local keep = L[3] * (if b.hits == 1 then 1 - b.soft else 1)
						vel:multiplyScalar(keep)
						if -n * L[2] > 0.9 then
							vel:addScaledVector(nrm, -n * L[2])
						else
							b.roll = true
						end
						b.vx = vel.x
						b.vy = if T(b.roll) then 0 else vel.y
						b.vz = vel.z
						b.curve *= 0.2
						b.bump = -n
					end
				end
			end
			return nil
		end
	end
	lie = lieAt(b.x, b.z, b.y + 0.4)
	L = LIE[lie]
	e = 0.3
	gx = (groundAt(b.x + e, b.z, b.y + 0.4) - groundAt(b.x - e, b.z, b.y + 0.4)) / (2 * e)
	gz = (groundAt(b.x, b.z + e, b.y + 0.4) - groundAt(b.x, b.z - e, b.y + 0.4)) / (2 * e)
	local v = HYP(b.vx, b.vz)
	if lie == "water" then
		b.wet = true
		return lie
	end
	steep = HYP(gx, gz)
	if steep < 2.5 then
		b.vx -= gx * 7 * dt
		b.vz -= gz * 7 * dt
	end
	f = L[1] * dt
	v2 = HYP(b.vx, b.vz)
	if v2 <= f or v2 < 0.06 and steep * 7 < (L[1] or NAN) then
		b.vz = 0
		b.vx = 0
		b.still = true
	else
		b.vx -= b.vx / v2 * f
		b.vz -= b.vz / v2 * f
	end
	b.x += b.vx * dt
	b.z += b.vz * dt
	wall(b)
	g = groundAt(b.x, b.z, b.y + 0.4)
	if g < b.y - 0.5 then
		b.roll = false
		b.vy = 0
	else
		b.y = g
	end
	return lie
end
function wall(b)
	local h
	hp.x = b.x
	hp.z = b.z
	h = collide(hp, 0.06, b.y - 0.6, 0.7)
	if T(h) and h.o.t ~= 2 and (h.o.y1 or NAN) > b.y + 0.05 then
		b.x = hp.x
		b.z = hp.z
		local n = b.vx * h.x + b.vz * h.z
		if n < 0 then
			b.vx -= 1.45 * n * h.x
			b.vz -= 1.45 * n * h.z
			b.vx *= 0.7
			b.vz *= 0.7
			b.knock = -n
		end
	end
end
function launch(b, c, pow, aim, acc, shape, lie)
	if shape == nil then
		shape = 0
	end
	local e, v, a
	e = Js.Object.assign(b, { t = 0, hits = 0, land = nil, sunk = 0, lip = 0, knock = 0, roll = false, still = false, wet = false, curve = 0, soft = 0, bump = 0 })
	if not T(c.a) then
		local v = math.sqrt(2 * LIE.green[1] * c.d * pow)
		e.roll = true
		e.vx = sin(aim) * v
		e.vz = cos(aim) * v
		e.vy = 0
		return e
	end
	v = speed[c.name] * math.sqrt(pow * fromLie(c, lie) * reach(c) / c.d) * (1 - math.min(math.abs(acc), 1.4) * 0.07)
	a = aim - acc * (if T(hard()) then 0.13 else 0.1) + shape * 0.055
	e.vx = sin(a) * cos(c.a) * v
	e.vz = cos(a) * cos(c.a) * v
	e.vy = sin(c.a) * v
	e.curve = -acc * 2.2 * (v / 40) + -shape * 2.6 * (v / 45)
	e.soft = clamp((c.a - 0.5) * 0.75 * K("golf", "soft", 1.45), 0, 0.85)
	return e
end
function pinMark()
	local c, d
	if not T(GF.pin) or T(hard()) then
		return nil
	end
	c = club()
	ballAt(bp)
	d = dist(bp, GF.pin)
	if GF.kind == "mini" then
		return clamp((d + 0.5) / 20, 0, 1)
	end
	if not T(c.a) then
		return clamp((d + 0.4 + (GF.pin.y - GF.b.y) * 9.7) / c.d, 0.02, 1)
	end
	return clamp((d - RUN[GF.club] + (GF.pin.y - GF.b.y) * 0.7) / (reach(c) * fromLie(c, GF.lie)), 0.02, 1)
end
M.pinMark = pinMark
function begin(kind, list)
	wear(nil)
	fig.pack.visible = false
	Js.Object.assign(GF, { on = true, kind = kind, list = list, i = 0, card = {}, best = 0, st = "aim", view = nil })
	G.mode = if kind == "mini" then "putt" else "golf"
	G.cam.free = 0
	G.cam.pitch = 0.2
end
function playRound(list)
	begin("round", list)
	teeUp()
end
M.playRound = playRound
function playRange()
	begin("range", { [0] = 0 })
	GF.pin = nil
	Js.Object.assign(GF.b, { x = RANGE.x, z = RANGE.z, y = heightAt(RANGE.x, RANGE.z) })
	GF.aim = math.pi / 2
	GF.club = 0
	GF.shots = 0
	GF.balls = 0
	ready()
	G.say("Practise as long as you like. Rings are at 50, 100, 150 and 200 m.")
end
M.playRange = playRange
function playMini(from)
	if from == nil then
		from = 0
	end
	begin(
		"mini",
		Js.Array.from({ length = 9 - from }, function(_, i)
			return i + from
		end)
	)
	teeUp()
end
M.playMini = playMini
function quitGolf()
	GF.on = false
	GF.view = nil
	G.target = nil
	hide()
	stow()
	fig.pack.visible = true
end
M.quitGolf = quitGolf
function teeUp()
	local n, h, x, z
	n = GF.list[GF.i]
	GF.shots = 0
	GF.again = if has(if GF.kind == "mini" then "putt" else "golf", "again") then 1 else 0
	if GF.kind == "mini" then
		local L = LANES[n]
		GF.lane = L
		GF.b = Js.ordered({ x = L.tee[0], z = L.tee[1], vx = 0, vz = 0, y = 0 }, "x z vx vz y")
		GF.aim = 0
		GF.pin = { x = L.o[0] + L.cup[0], z = L.o[1] + L.cup[1], y = MINI.y }
		P:set(L.o[0], MINI.y, L.o[1])
		ready()
		return G.say(S(L.name) .. ", par " .. S(L.par) .. ". " .. S(L.hint))
	end
	h = holes[n]
	do
		local _3 = h.pts[0]
		x = _3[0]
		z = _3[1]
	end
	GF.pin = h.cup
	Js.Object.assign(GF.b, { x = x, z = z, y = heightAt(x, z) })
	ready(true)
	G.say("Hole " .. S(n + 1) .. ": par " .. S(h.par) .. ", " .. S(math.floor(h.len + 0.5)) .. " m." .. (if T(n) or LEN(GF.card) ~= 0 then "" else " Turn with the stick, then tap Swing."))
end
function ready(tee)
	local b
	b = GF.b
	GF.st = "aim"
	GF.m = 0
	GF.pow = 0
	GF.sim = ""
	GF.view = nil
	if GF.kind == "mini" then
		stand()
		return
	end
	GF.lie = lieAt(b.x, b.z, b.y + 0.4)
	GF.from = { x = b.x, y = b.y, z = b.z }
	if T(GF.pin) then
		local d = dist(b, GF.pin)
		local h = hole()
		local tx = GF.pin.x
		local tz = GF.pin.z
		local top = reach(CLUBS[0]) * fromLie(CLUBS[0], GF.lie)
		GF.aim = math.atan2(tx - b.x, tz - b.z)
		GF.club = if GF.lie == "green" or GF.lie == "fringe" and d < 16 then if d > 7 then 7 else 8 else pick(d, GF.lie)
		if d > top * 1.04 and LEN(h.path) > 2 then
			local best = nil
			for i = 0, LEN(h.path) - 1 - 1 do
				for u = 0, 1, 0.05 do
					local x = lerp(h.path[i][0], h.path[i + 1][0], u)
					local z = lerp(h.path[i][1], h.path[i + 1][1], u)
					local r = HYP(x - b.x, z - b.z)
					if r > 40 and r < top * 0.98 and not T(pondAt(x, z)) then
						best = { [0] = x, z, r }
					end
				end
			end
			if T(best) then
				GF.aim = math.atan2(best[0] - b.x, best[1] - b.z)
				GF.club = pick(best[2], GF.lie)
			end
		end
	elseif GF.kind == "free" then
		GF.club = if GF.lie == "green" then 7 else math.min(GF.club, 6)
	end
	if GF.kind == "range" then
		GF.lie = "tee"
	end
	stand()
end
function stand()
	local a, r
	ballAt(bp)
	a = GF.aim
	r = if GF.kind == "mini" or T(putting()) then 0.52 else 0.64
	P:set(bp.x + cos(a) * r - sin(a) * 0.21, 0, bp.z - sin(a) * r - cos(a) * 0.21)
	do
		local _6
		if GF.kind == "mini" then
			local _5 = MINI.y
			local _4 = GF.lane.h(P.x - GF.lane.o[0], P.z - GF.lane.o[1])
			_6 = _5 + (if T(_4) then _4 else 0) + 0.02
		else
			_6 = groundAt(P.x, P.z, bp.y + 1)
		end
		P.y = _6
	end
	G.yaw = a - math.pi / 2
end
function swing(dt)
	local mini, p, t
	mini = GF.kind == "mini"
	p = putting()
	t = if mini then K("putt", "steady", 0.7) else if T(p) then 0.8 else 1
	if GF.st == "aim" then
		local s = I.x * math.abs(I.x) * (if T(p) then 0.55 else 0.95) + I.x * 0.12
		if T(I.x) then
			GF.aim -= s * dt
			GF.sim = ""
		end
		if not mini then
			local max = if GF.lie == "green" or GF.kind == "free" or GF.lie == "fringe" then 8 else 6
			if T(I.hit.clubUp) and (GF.club or NAN) > 0 then
				GF.club -= 1
				GF.sim = ""
				G.sfx("tick")
			end
			if T(I.hit.clubDn) and (GF.club or NAN) < max then
				GF.club += 1
				GF.sim = ""
				G.sfx("tick")
			end
		end
		if T(I.hit.swing) then
			GF.st = "up"
			GF.m = 0
			GF.dir = 1
		end
		if T(I.hit.again) and T(GF.again) and T(GF.undo) then
			GF.again = 0
			Js.Object.assign(GF.b, GF.undo.b, { vx = 0, vz = 0 })
			GF.shots = GF.undo.shots
			GF.undo = nil
			ready()
			G.say("Take that one again.")
			G.sfx("chime")
		end
		stand()
		return
	end
	if GF.st == "up" then
		GF.m += GF.dir * dt / 1.2 * t
		if (GF.m or NAN) >= 1 then
			GF.m = 1
			GF.dir = -1
		end
		if (GF.m or NAN) <= 0 and (GF.dir or NAN) < 0 then
			GF.st = "aim"
			GF.m = 0
			return
		end
		if T(I.hit.swing) then
			GF.pow = math.max(GF.m, 0.02)
			if T(p) or T(easy()) then
				GF.acc = 0
				hit()
			else
				GF.st = "down"
			end
		end
	elseif GF.st == "down" then
		GF.m -= dt / 0.95
		if T(I.hit.swing) or (GF.m or NAN) < -0.158 then
			local z = zone()
			local e = GF.m
			GF.acc = if T(I.hit.swing) then if math.abs(e) < z then 0 else clamp((math.abs(e) - z) / 0.14, 0, 1.3) * math.sign(e) else -1.3
			hit()
		end
	end
end
function hit()
	local mini
	mini = GF.kind == "mini"
	GF.undo = { b = Js.ordered({ x = GF.b.x, y = GF.b.y, z = GF.b.z }, "x y z"), shots = GF.shots }
	GF.shots += 1
	GF.st = "strike"
	GF.t = 0
	GF.shape = if not mini and not T(putting()) and has("golf", "shape") and math.abs(I.x) > 0.4 then math.sign(I.x) else 0
end
function strike()
	local b, c
	b = GF.b
	c = club()
	GF.st = "fly"
	GF.t = 0
	GF.trail = {}
	GF.fast = 1
	if GF.kind == "mini" then
		local v = math.sqrt(2 * FELT * 20 * GF.pow)
		Js.Object.assign(b, { vx = sin(GF.aim) * v, vz = cos(GF.aim) * v, still = false, wet = false, sunk = 0, tun = nil, t = 0 })
		G.sfx("putt")
		return
	end
	launch(b, c, GF.pow, GF.aim, GF.acc, GF.shape, GF.lie)
	G.sfx(if T(c.a) then "drive" else "putt")
	if T(c.a) then
		local col = ({ bunker = 0xf3dda3, rough = 0x9ccb52, fairway = 0x9ccb52, snow = 0xffffff })[GF.lie]
		if T(col) then
			puff(b.x, b.y, b.z, if GF.lie == "bunker" then 12 else 5, 2.4, 0.12, col)
		end
		if not T(easy()) and math.abs(GF.acc) < 0.01 then
			G.say("Perfect strike.")
			gain("golf", 1)
		elseif math.abs(GF.acc) > 0.55 then
			G.say(if (GF.acc or NAN) > 0 then "Pulled it left." else "Pushed it right.")
		end
	end
end
function flying(dt)
	local b, mini, n, tr
	b = GF.b
	mini = GF.kind == "mini"
	if T(I.hit.swing) then
		GF.fast = 4
	end
	n = 4 * GF.fast
	GF.t += dt
	do
		local i = 0
		while i < n and not T(b.still) and not T(b.wet) and not T(b.sunk) do
			if mini then
				lane(b, dt / 4)
				b.t = (if b.t ~= nil then b.t else 0) + dt / 4
				if b.t > 25 then
					b.still = true
				end
			else
				local lie = flight(b, dt / 4)
				if T(b.bump) then
					local v = b.bump
					b.bump = 0
					if v > 1.5 then
						G.sfx("bounce")
						local L = lieAt(b.x, b.z, b.y + 0.4)
						if L == "bunker" then
							puff(b.x, b.y, b.z, 9, 2, 0.14, 0xf3dda3)
						end
						if L == "snow" then
							puff(b.x, b.y, b.z, 7, 1.6, 0.12, 0xffffff)
						end
					end
				end
				if (b.knock or NAN) > 1.5 then
					G.sfx("knock")
					b.knock = 0
				end
				local c = GF.pin
				if T(c) and b.y < c.y + 0.25 then
					local d = dist(b, c)
					local v = HYP(b.vx, b.vz)
					if d < 0.2 and v < (if T(b.roll) then if T(easy()) then 2.7 else if T(hard()) then 1.6 else 2.1 else 1.6) then
						b.sunk = 1
					elseif d < 0.2 and T(b.roll) then
						b.vx *= 0.82
						b.vz *= 0.82
						if not T(b.lip) then
							b.lip = 1
							G.sfx("knock")
						end
					end
				end
				if (b.t or NAN) > 26 then
					b.still = true
				end
			end
			i += 1
		end
	end
	ballAt(bp)
	tr = GF.trail
	if not mini and not T(b.roll) and (not (LEN(tr) ~= 0) or HYP(bp.x - Js.at(tr, -1)[0], bp.y - Js.at(tr, -1)[1], bp.z - Js.at(tr, -1)[2]) > 1.2) then
		Js.push(tr, { [0] = bp.x, bp.y, bp.z })
	end
	if T(b.sunk) then
		GF.st = "done"
		GF.t = 0
		G.sfx("cup")
	elseif T(b.wet) then
		puff(bp.x, bp.y, bp.z, 14, 3, 0.3, 0xd8f4f5)
		G.sfx("splash")
		GF.st = "wet"
		GF.t = 0
	elseif T(b.still) then
		GF.st = "rest"
		GF.t = 0
		b.lip = 0
	end
end
function after(dt)
	local b, mini
	b = GF.b
	mini = GF.kind == "mini"
	local skill = if mini then "putt" else "golf"
	GF.t += dt
	if (GF.t or NAN) < (if GF.st == "done" then 1.1 else 0.75) then
		return
	end
	do
		if GF.st == "wet" then
			do
				if mini then
					local free = has("putt", "lucky") and not T(GF.lucky)
					if free then
						GF.lucky = 1
					else
						GF.shots += 1
					end
					Js.Object.assign(b, GF.undo.b, { vx = 0, vz = 0, wet = false })
					G.say(if free then "Lucky ball: that one came back free." else "In the water. One stroke added.")
				else
					do
						if GF.kind == "free" then
							Js.Object.assign(b, GF.from, { wet = false })
							G.say("Splash. Here’s another ball.")
						else
							local x = b.x
							local z = b.z
							local f = GF.from
							local d
							do
								local _7 = HYP(f.x - x, f.z - z)
								d = if _7 ~= 0 then _7 else 1
							end
							do
								local i = 0
								while i < 400 and (T(pondAt(x, z)) or heightAt(x, z) < SEA + 0.4) do
									x += (f.x - x) / d * 0.8
									z += (f.z - z) / d * 0.8
									i += 1
								end
							end
							x += (f.x - x) / d * 2
							z += (f.z - z) / d * 2
							Js.Object.assign(b, { x = x, z = z, y = heightAt(x, z), wet = false })
							if GF.kind == "round" then
								GF.shots += 1
							end
							G.say("In the water. One penalty stroke, and you drop a ball beside it.")
						end
					end
				end
			end
			local _8 = over()
			return if T(_8) then _8 else ready()
		end
	end
	if GF.st == "done" then
		return holed()
	end
	if GF.kind == "range" then
		local d = math.floor(HYP(b.x - RANGE.x, b.z - RANGE.z) + 0.5)
		GF.balls += 1
		if d > (GF.best or NAN) then
			GF.best = d
		end
		local ring = Js.find({ [0] = 50, 100, 150, 200 }, function(q)
			return HYP(b.x - RANGE.x - q, b.z - RANGE.z) < 9
		end)
		record(d)
		G.big(S(d) .. " m", if ring ~= nil then "Inside the " .. S(ring) .. " m ring" else "Longest today: " .. S(GF.best) .. " m")
		gain("golf", if ring ~= nil then 4 else 1.2)
		Js.Object.assign(b, { x = RANGE.x, z = RANGE.z, y = heightAt(RANGE.x, RANGE.z) })
		local keep = GF.club
		local a = GF.aim
		ready()
		GF.club = keep
		GF.aim = a
		stand()
		return
	end
	if not mini then
		local d = math.floor(HYP(b.x - GF.from.x, b.z - GF.from.z) + 0.5)
		if T(club().a) then
			record(d)
			gain("golf", if GF.kind == "round" then 1.4 else 0.8)
		end
		if GF.kind == "free" then
			G.say(S(d) .. " m")
		else
			local h = hole()
			local off = 1000000000
			for i = 0, LEN(h.path) - 1 - 1 do
				off = math.min(off, segD(b.x, b.z, h.path[i], h.path[i + 1]))
			end
			if off > 95 then
				GF.shots += 1
				Js.Object.assign(b, GF.from)
				G.say("Out of bounds. One penalty stroke, and play it again.")
			elseif T(GF.pin) and T(club().a) then
				G.say(S(LIE[lieAt(b.x, b.z, b.y + 0.4)][0]) .. ", " .. S(math.floor(dist(b, GF.pin) + 0.5)) .. " m to the pin.")
			end
		end
	end
	if not (T(over())) then
		ready()
	end
end
function over()
	local par
	par = if GF.kind == "round" then hole().par else if GF.kind == "mini" then GF.lane.par else 0
	if not T(par) or (GF.shots or NAN) < par + (if GF.kind == "mini" then 4 else 6) then
		return false
	end
	GF.shots = par + (if GF.kind == "mini" then 4 else 6)
	G.big("Picked up", "That’s the limit for this " .. (if GF.kind == "mini" then "lane" else "hole") .. ". On to the next one.")
	score()
	return true
end
function holed()
	local mini, n, par, d, ace, skill, prize, t
	mini = GF.kind == "mini"
	n = GF.list[GF.i]
	par = parOf(n)
	d = GF.shots - par
	ace = GF.shots == 1
	skill = if mini then "putt" else "golf"
	if GF.kind == "free" then
		return ready()
	end
	gain(skill, math.max(if mini then 4 else 8, if mini then 9 - d * 5 else 26 - d * 14) + (if ace then if mini then 9 else 90 else 0))
	if ace then
		save.stat.aces = (if save.stat.aces ~= nil then save.stat.aces else 0) + 1
		G.dirty = true
	end
	prize = if ace then if mini then 10 else 200 else if not mini and d < 0 then 15 * -d else 0
	if prize ~= 0 then
		G.pay(prize)
	end
	Js.push(GF.card, GF.shots)
	t = toPar()
	Js.pop(GF.card)
	G.big(
		if ace then "Hole in one!" else if NAMES[d] ~= nil then NAMES[d] else S(GF.shots) .. " strokes",
		S(GF.shots)
			.. " "
			.. (if GF.shots == 1 then "stroke" else "strokes")
			.. " on a par "
			.. S(par)
			.. ". You’re "
			.. S(parText(t))
			.. "."
			.. (if prize ~= 0 then " You win $" .. S(prize) .. "." else "")
	)
	G.sfx(if d <= 0 then "win" else "chime")
	score()
end
function score()
	Js.push(GF.card, GF.shots)
	GF.lucky = 0
	GF.undo = nil
	GF.st = "next"
	GF.t = 0
end
function next_(dt)
	local mini, full, tot, d, key, was, prize, best, r, q
	GF.t += dt
	if (GF.t or NAN) < 2.4 and not T(I.hit.swing) then
		return
	end
	do
		GF.i += 1
		local _9 = GF.i
		if _9 < LEN(GF.list) then
			return teeUp()
		end
	end
	mini = GF.kind == "mini"
	full = LEN(GF.list) == 9
	tot = Js.reduce(GF.card, function(a, b)
		return a + b
	end, 0)
	d = toPar()
	key = if mini then "putt9" else "golf9"
	was = save.best[key]
	do
		if G.scored ~= nil then
			G.scored(if full then key else if mini then "putt" else "golf3", tot)
		end
	end
	prize = 0
	best = false
	if full then
		prize = if d <= 0 then if mini then 25 else 80 else if d <= (if mini then 4 else 9) then if mini then 10 else 30 else 0
		if prize ~= 0 then
			G.pay(prize)
		end
		if not T(was) or tot < was then
			save.best[key] = tot
			best = true
		end
		gain(if mini then "putt" else "golf", if mini then 15 else 40)
		G.dirty = true
	end
	r = { mini = mini, list = Js.slice(GF.list), card = Js.slice(GF.card), pars = Js.map(GF.list, parOf), tot = tot, d = d, prize = prize, best = best and not not T(was), first = best and not T(was) }
	quitGolf()
	q = if mini then { [0] = MINI.x, MINI.z + MINI.hz + 5, math.pi } else { [0] = CLUB.x + 12, CLUB.z, -math.pi / 2 }
	do
		if G.jump ~= nil then
			G.jump(Js.unpack(q))
		end
	end
	do
		if G.onCard ~= nil then
			G.onCard(r)
		end
	end
end
function tick(dt)
	local s, pt, a, fly, v, b, mv, q
	if T(I.hit.use) then
		local was = GF.kind
		quitGolf()
		return G.say(if was == "free" then "Clubs back in the bag." else if was == "range" then "Good practice." else "Round stopped.")
	end
	if GF.st == "aim" or GF.st == "up" or GF.st == "down" then
		swing(dt)
	elseif GF.st == "strike" then
		GF.t += dt
		if (GF.t or NAN) > 0.16 then
			strike()
		end
	elseif GF.st == "fly" then
		flying(dt)
	elseif GF.st == "next" then
		next_(dt)
	else
		after(dt)
	end
	if not T(GF.on) then
		return
	end
	s = GF.st
	pt = putting()
	a = if s == "up" or s == "down"
		then -(if s == "up" then GF.m else math.max(GF.m, 0))
		else if s == "strike" then lerp(-GF.pow, 0.3, clamp(GF.t / 0.16)) else if s == "fly" and (GF.t or NAN) < 1.6 then 1 else 0
	fig.pose("golf", dt, { s = if T(pt) then a * 0.3 else a, putt = pt, k = if s == "strike" then 40 else if s == "fly" then 13 else 16 })
	clubs.wood.visible = not T(pt) and (GF.club or NAN) < 2
	clubs.iron.visible = not T(pt) and (GF.club or NAN) >= 2
	clubs.putter.visible = pt
	rider.position:copy(P)
	rider.rotation:set(0, G.yaw, 0)
	fig.helmet.visible = false
	ballAt(bp)
	fly = s == "fly" or s == "rest" or s == "wet" or s == "done" or s == "next"
	do
		if GF.view == nil then
			GF.view = { x = bp.x, y = bp.y, z = bp.z, yaw = GF.aim }
		end
		v = GF.view
	end
	b = GF.b
	mv = HYP(if b.vx ~= nil then b.vx else 0, if b.vz ~= nil then b.vz else 0)
	if fly and not T(pt) then
		if mv > 1.5 then
			v.yaw = math.atan2(b.vx, b.vz)
		end
		v.d = 8.5
		v.h = 1.1
		v.pit = 0.06
		v.k = 1.6
	else
		v.yaw = GF.aim
		v.d = if T(pt) then if GF.kind == "mini" then 3.5 else 4.3 else 5.6
		v.h = if T(pt) then if GF.kind == "mini" then 0.9 else 0.75 else 1.9
		v.pit = if T(pt) then if GF.kind == "mini" then 0.32 else 0.16 else 0.03
		v.k = if fly then 0.4 else 9
	end
	q = if fly and (GF.fast or NAN) < 2 then 9 else 14
	v.x = damp(v.x, bp.x, q, dt)
	v.y = damp(v.y, bp.y, q, dt)
	v.z = damp(v.z, bp.z, q, dt)
	if HYP(v.x - bp.x, v.z - bp.z) > 40 then
		v.x = bp.x
		v.y = bp.y
		v.z = bp.z
	end
	G.target = if T(GF.pin) and GF.kind == "round" and dist(bp, GF.pin) > 25 then { x = GF.pin.x, z = GF.pin.z, y = GF.pin.y } else nil
end
function preview()
	local key, mini, n
	key = Js.join({ [0] = Js.toFixed(GF.aim, 3), GF.club, Js.toFixed(GF.b.x, 2), Js.toFixed(GF.b.z, 2), GF.kind })
	if key == GF.sim then
		return
	end
	GF.sim = key
	mini = GF.kind == "mini"
	n = 0
	do
		if mini then
			local L = GF.lane
			local b = Js.ordered({ x = GF.b.x, z = GF.b.z, vx = sin(GF.aim) * 3.4, vz = cos(GF.aim) * 3.4 }, "x z vx vz")
			local max = K("putt", "look", 4.4, 2)
			local bank = has("putt", "bank")
			local go = 0
			local last = 0
			do
				do
					local i = 0
					while i < 900 and go < max do
						local x = b.x
						local z = b.z
						local hits = L.bounce(b, 1 / 240, true)
						b.x += b.vx / 240
						b.z += b.vz / 240
						local s = HYP(b.x - x, b.z - z)
						go += s
						last += s
						if T(hits) and not bank then
							break
						end
						do
							if last > 0.16 and n < ND then
								last = 0
								do
									local _10 = n
									n += 1
									dot(_10, L.o[0] + b.x, MINI.y + 0.115 + L.h(b.x, b.z), L.o[1] + b.z, 0.024)
								end
							end
						end
						i += 1
					end
				end
			end
			ring.visible = false
		else
			do
				if not T(club().a) then
					local d = if T(GF.pin) then dist(GF.b, GF.pin) else club().d * 0.5
					local read = has("golf", "reader")
					do
						if read and T(GF.pin) then
							local c = CLUBS[7]
							local b = Js.Object.assign({}, GF.b)
							launch(b, c, math.min(1, (d + 0.4) / c.d), GF.aim, 0, 0, "green")
							local go = 0
							while not T(b.still) and go < d + 1 and (b.t or NAN) < 14 and n < ND do
								local x = b.x
								local z = b.z
								for i = 0, 3 do
									flight(b, 1 / 60, 0)
								end
								go += HYP(b.x - x, b.z - z)
								do
									local _11 = n
									n += 1
									dot(_11, b.x, b.y + 0.02, b.z, 0.035)
								end
							end
						else
							do
								do
									local s = 0.35
									while s < math.min(3.2, d) and n < ND do
										local x = GF.b.x + sin(GF.aim) * s
										local z = GF.b.z + cos(GF.aim) * s
										do
											local _12 = n
											n += 1
											dot(_12, x, heightAt(x, z) + 0.02, z, 0.035)
										end
										s += 0.35
									end
								end
							end
						end
					end
					ring.visible = false
				else
					local b = Js.Object.assign({}, GF.b)
					launch(b, club(), 1, GF.aim, 0, 0, GF.lie)
					while not T(b.land) and (b.t or NAN) < 12 and not T(b.wet) do
						flight(b, 1 / 45, if has("golf", "wind") then 1 else 0)
					end
					local q = if b.land ~= nil then b.land else b
					ring.position:set(q.x, groundAt(q.x, q.z, 1000000000) + 0.1, q.z)
					GF.mark = q
					ring.visible = not T(hard())
				end
			end
		end
	end
	for i = n, ND - 1e-6 do
		dot(i, 0, -90, 0, 0.001)
	end
	dots.instanceMatrix.needsUpdate = true
	dots.visible = n > 0
end
function lane(b, dt)
	local L, e, gx, gz, v, f, n, T_, d
	L = GF.lane
	if T(b.tun) then
		b.tun -= dt
		if (b.tun or NAN) <= 0 then
			b.tun = nil
			b.x = L.tunnel.to[0]
			b.z = L.tunnel.to[1]
			b.vx = 0
			b.vz = 1.2 + b.tv * 0.6
			G.sfx("pop")
		end
		return
	end
	e = 0.03
	gx = (L.h(b.x + e, b.z) - L.h(b.x - e, b.z)) / (2 * e)
	gz = (L.h(b.x, b.z + e) - L.h(b.x, b.z - e)) / (2 * e)
	do
		local _13
		do
			if L.wet ~= nil then
				_13 = L.wet(b.x, b.z)
			end
		end
		if T(_13) then
			b.wet = true
			return
		end
	end
	b.vx -= clamp(gx, -2, 2) * 7 * dt
	b.vz -= clamp(gz, -2, 2) * 7 * dt
	v = HYP(b.vx, b.vz)
	f = FELT * dt
	if v <= f and HYP(gx, gz) * 7 < FELT then
		b.vz = 0
		b.vx = 0
		b.still = true
	elseif v > 0 then
		b.vx -= b.vx / v * f
		b.vz -= b.vz / v * f
	end
	do
		local _14 = math.ceil(v * dt / 0.04)
		n = if _14 ~= 0 then _14 else 1
	end
	for i = 0, n - 1e-6 do
		b.x += b.vx * dt / n
		b.z += b.vz * dt / n
		L.bounce(b, dt)
	end
	for _, _15 in OF(L.mv.trains) do
		local tx = _15[0]
		local tz = _15[1]
		local v = _15[2]
		if math.abs(b.x - tx) < 0.8 + R0 and math.abs(b.z - tz) < 0.19 + R0 and math.abs(b.x) > 1.1 then
			local s = if b.z < tz then -1 else 1
			b.x = clamp(b.x, -1.3, 1.3)
			b.z = tz + s * (0.18 + R0)
			b.vx = -math.sign(b.x) * 0.9
			b.vz = s * 1.1
			b.tap = 1
		end
	end
	if (b.tap or NAN) > 0.5 then
		G.sfx("knock")
	end
	b.tap = 0
	if T(b.still) then
		for _, t in OF(L.mv.trains) do
			if math.abs(b.z - t[1]) < 0.17 + R0 then
				b.still = false
			end
		end
	end
	T_ = L.tunnel
	if T(T_) and HYP(b.x - T_.x, b.z - T_.z) < (T_.r or NAN) then
		b.tun = 0.8
		b.tv = HYP(b.vx, b.vz)
		b.still = false
		G.sfx("whoosh")
		return
	end
	d = HYP(b.x - L.cup[0], b.z - L.cup[1])
	if d < 0.17 then
		if v < K("putt", "sticky", 4.1, 2.9) then
			b.sunk = 1
		else
			b.vx *= 0.985
			b.vz *= 0.985
		end
	end
end
function golfTick(dt)
	if T(GF.on) and G.mode ~= "golf" and G.mode ~= "putt" then
		GF.on = false
		GF.view = nil
		if GF.kind == "round" then
			G.target = nil
		end
		hide()
		fig.pack.visible = true
	end
	if HYP(P.x - MINI.x, P.z - MINI.z) > 200 then
		return
	end
	clock += dt * K("putt", "slow", 0.7)
	for _, L in OF(LANES) do
		if T(L.move) then
			Js.cut(L.mv.trains, 0)
			Js.cut(L.mv.segs, 0)
			L.move(clock, L.mv)
		end
	end
	for _, m in OF(mills) do
		m.o.rotation.z = -clock * m.v
	end
	for _, t in OF(toys) do
		local q = t.L.mv.trains[t.k]
		if T(q) then
			t.o.position:set(t.L.o[0] + q[0], MINI.y + 0.1, t.L.o[1] + q[1])
			t.o.visible = math.abs(q[0]) < 2.3
		end
	end
end
M.golfTick = golfTick
do
	heightAt = W_world.heightAt
	groundAt = W_world.groundAt
	kindAt = W_world.kindAt
	collide = W_world.collide
	addBox = W_world.addBox
	holes = W_world.holes
	pondAt = W_world.pondAt
	SEA = W_world.SEA
	MINI = W_world.MINI
	CLUB = W_world.CLUB
	RANGE = W_world.RANGE
end
sin = Js.Math.sin
cos = Js.Math.cos
V3 = THREE.Vector3
P = G.p
I = G.inp
w = {}
put = function(o, x, y, z, yaw)
	if x == nil then
		x = 0
	end
	if y == nil then
		y = 0
	end
	if z == nil then
		z = 0
	end
	if yaw == nil then
		yaw = 0
	end
	o.position:set(x, y, z)
	o.rotation.y = yaw
	o:updateMatrixWorld()
	o.matrixAutoUpdate = false
	scene:add(o)
	return o
end
CLUBS = Js.map({
	[0] = { [0] = "Driver", 175, 20 },
	{ [0] = "3 wood", 152, 24 },
	{ [0] = "5 iron", 128, 30 },
	{ [0] = "7 iron", 108, 37 },
	{ [0] = "9 iron", 86, 44 },
	{ [0] = "Wedge", 60, 52 },
	{ [0] = "Sand wedge", 34, 57 },
	{ [0] = "Putter", 24, 0 },
	{ [0] = "Putter", 8, 0 },
}, function(_16)
	local name = _16[0]
	local d = _16[1]
	local a = _16[2]
	return { name = name, d = d, a = a / 57.3 }
end)
M.CLUBS = CLUBS
LIE = {
	tee = { [0] = "Tee", 3.2, 0.34, 0.62, 1 },
	green = { [0] = "Green", 0.72, 0.3, 0.6, 1 },
	fairway = { [0] = "Fairway", 3.2, 0.34, 0.62, 1 },
	fringe = { [0] = "Fringe", 1.5, 0.3, 0.62, 1 },
	rough = { [0] = "Rough", 5.5, 0.2, 0.5, 0.8 },
	bunker = { [0] = "Bunker", 13, 0, 0.1, 0.62 },
	road = { [0] = "Road", 1.1, 0.6, 0.85, 0.95 },
	ice = { [0] = "Ice", 0.3, 0.42, 0.92, 1 },
	snow = { [0] = "Snow", 9, 0.04, 0.12, 0.75 },
	water = { [0] = "Water", 9, 0, 0, 0 },
}
segD = function(x, z, a, b)
	local dx = b[0] - a[0]
	local dz = b[1] - a[1]
	local t = clamp(((x - a[0]) * dx + (z - a[1]) * dz) / (dx * dx + dz * dz))
	return HYP(x - a[0] - dx * t, z - a[1] - dz * t)
end
ell = function(x, z, _17)
	local cx = _17[0]
	local cz = _17[1]
	local rx = _17[2]
	local rz = _17[3]
	local a = _17[4]
	local dx = x - cx
	local dz = z - cz
	local u = dx * cos(a) + dz * sin(a)
	local v = -dx * sin(a) + dz * cos(a)
	return HYP(u / rx, v / rz)
end
for _, h in OF(holes) do
	local q = if h.pts[1] ~= nil then h.pts[1] else h.g
	local p = h.pts[0]
	local L = HYP(q[0] - p[0], q[1] - p[1])
	local k = math.min(0.45, 42 / L)
	h.way = Js.cat({ [0] = { [0] = lerp(p[0], q[0], k), lerp(p[1], q[1], k) } }, Js.slice(h.pts, 1), { [0] = { [0] = h.g[0], h.g[1] } })
	h.path = Js.cat(h.pts, { [0] = { [0] = h.g[0], h.g[1] } })
	h.len = Js.reduce(h.path, function(s, p, i, A)
		return if T(i) then s + HYP(p[0] - A[i - 1][0], p[1] - A[i - 1][1]) else 0
	end, 0)
	h.cup = { x = h.g[0] + h.g[2] * 0.22, z = h.g[1] - h.g[2] * 0.18 }
	h.cup.y = heightAt(h.cup.x, h.cup.z)
end
nrm = V3.new()
vel = V3.new()
hp = { x = 0, z = 0 }
speed = {}
for _, c in OF(CLUBS) do
	if T(c.a) then
		local lo = 5
		local hi = 90
		for i = 0, 21 do
			local v = (lo + hi) / 2
			local x = 0
			local y = 0
			local vx = v * cos(c.a)
			local vy = v * sin(c.a)
			while y >= 0 do
				vx -= vx * 0.03 / 120
				vy -= 9.8 / 120
				x += vx / 120
				y += vy / 120
			end
			if x > (c.d or NAN) then
				hi = v
			else
				lo = v
			end
		end
		speed[c.name] = lo
	end
end
reach = function(c)
	return if T(c.a) then c.d * K("golf", "power1", 1.08) * K("golf", "power2", 1.08) else c.d
end
fromLie = function(c, lie)
	local k = LIE[lie][4]
	if lie == "bunker" and c.name == "Sand wedge" then
		k = 0.95
	end
	if c.name == "Driver" and lie ~= "tee" then
		k *= if lie == "fairway" then 0.92 else 0.7
	end
	return if has("golf", "rough") then 1 - (1 - k) * 0.5 else k
end
GF = Js.ordered({
	on = false,
	kind = "",
	st = "aim",
	i = 0,
	list = {},
	shots = 0,
	card = {},
	b = Js.ordered({ x = 0, y = 0, z = 0 }, "x y z"),
	aim = 0,
	club = 0,
	m = 0,
	dir = 1,
	pow = 0,
	lie = "tee",
	t = 0,
	view = nil,
	pin = nil,
	msg = "",
	best = 0,
	again = 0,
}, "on kind st i list shots card b aim club m dir pow lie t view pin msg best again")
M.GF = GF
LANES = {}
M.LANES = LANES
pin = function()
	return GF.pin
end
dist = function(a, b)
	return HYP(a.x - b.x, a.z - b.z)
end
easy = function()
	return level() == "Easy"
end
hard = function()
	return level() == "Hard"
end
hole = function()
	return if GF.kind == "round" then holes[GF.list[GF.i]] else nil
end
putting = function()
	return GF.kind == "mini" or not T(CLUBS[GF.club].a)
end
club = function()
	return CLUBS[GF.club]
end
M.hole = hole
M.putting = putting
M.club = club
RUN = { [0] = 14, 12, 9, 6, 4, 2, 1 }
clubReach = function()
	return math.floor(reach(club()) * (if T(club().a) then fromLie(club(), GF.lie) else 1) + 0.5)
end
toPin = function()
	if not T(GF.pin) then
		return nil
	end
	ballAt(bp)
	return dist(bp, GF.pin)
end
M.clubReach = clubReach
M.toPin = toPin
lieName = function()
	local _18 = LIE[GF.lie] and LIE[GF.lie][0]
	return if _18 ~= nil then _18 else ""
end
M.lieName = lieName
NAMES = { ["-4"] = "Condor", ["-3"] = "Albatross", ["-2"] = "Eagle", ["-1"] = "Birdie", [0] = "Par", [1] = "Bogey", [2] = "Double bogey", [3] = "Triple bogey" }
parOf = function(i)
	return if GF.kind == "mini" then LANES[i].par else holes[i].par
end
toPar = function()
	return Js.reduce(GF.card, function(s, n, i)
		return s + n - parOf(GF.list[i])
	end, 0)
end
parText = function(n)
	return if n == 0 then "level par" else if (n or NAN) > 0 then S(n) .. " over par" else S(-n) .. " under par"
end
M.parOf = parOf
M.toPar = toPar
M.parText = parText
BAG.golf = {
	name = "Golf clubs",
	verb = "Swing",
	tip = "Hit a ball from anywhere. The course is on the map if you want to keep score.",
	start = function()
		begin("free", { [0] = 0 })
		GF.pin = nil
		local f = G.yaw
		Js.Object.assign(GF.b, { x = P.x + sin(f) * 1, z = P.z + cos(f) * 1 })
		GF.b.y = groundAt(GF.b.x, GF.b.z, P.y + 0.5)
		GF.aim = f
		GF.club = 3
		GF.shots = 0
		ready()
	end,
}
for _, m in OF({ [0] = "golf", "putt" }) do
	LIGHT:add(m)
end
pick = function(d, lie)
	for i = 6, 0, -1 do
		if reach(CLUBS[i]) * fromLie(CLUBS[i], lie) * 1.03 + (if i < 3 then 6 else 0) >= (d or NAN) and not (i == 0 and lie ~= "tee") then
			return i
		end
	end
	return if lie == "tee" then 0 else if lie == "bunker" then 4 else if lie == "rough" then 2 else 1
end
ballAt = function(o)
	local b = GF.b
	if GF.kind == "mini" then
		local L = GF.lane
		o:set(L.o[0] + b.x, MINI.y + 0.1 + L.h(b.x, b.z), L.o[1] + b.z)
	else
		o:set(b.x, b.y, b.z)
	end
	return o
end
bp = V3.new()
zone = function()
	return (if T(hard()) then 0.022 else 0.04) * K("golf", "smooth", 1.5)
end
M.zone = zone
fast = 0
record = function(d)
	if (d or NAN) > (if save.best.drive ~= nil then save.best.drive else 0) and (d or NAN) > 120 then
		save.best.drive = d
		G.dirty = true
	end
end
MODES.putt = tick
MODES.golf = tick
ball = Builder.new():ball(0xffffff, 0, 0, 0, 1, 1, 1, 2):mesh()
ball.visible = false
scene:add(ball)
orange = Builder.new():ball(0xff8a2a, 0, 0, 0, 1, 1, 1, 2):mesh()
orange.visible = false
scene:add(orange)
clubs = Js.ordered({
	wood = Builder.new():rod(PAL.steel, 0, -0.24, 0, 0, -1.14, 0.1, 0.013):cyl(PAL.ink, 0, -0.3, 0.005, 0.02, 0.2, 0, 0, 0, 6):ball(PAL.coral, 0, -1.165, 0.17, 0.052, 0.045, 0.085):mesh(),
	iron = Builder.new():rod(PAL.steel, 0, -0.24, 0, 0, -1.14, 0.1, 0.012):cyl(PAL.ink, 0, -0.3, 0.005, 0.02, 0.2, 0, 0, 0, 6):box(PAL.steel, 0, -1.15, 0.165, 0.03, 0.075, 0.13, 0, 0, 0.35):mesh(),
	putter = Builder.new():rod(PAL.steel, 0, -0.24, 0, 0, -1.02, 0.1, 0.012):cyl(PAL.ink, 0, -0.3, 0.005, 0.02, 0.2, 0, 0, 0, 6):box(PAL.mustard, 0, -1.035, 0.15, 0.045, 0.035, 0.15):mesh(),
}, "wood iron putter")
for _, c in OF(Js.Object.values(clubs)) do
	c.visible = false
	fig.arm[1].e:add(c)
end
hide = function()
	landPost.visible = false
	pinPost.visible = false
	for _, c in OF(Js.Object.values(clubs)) do
		c.visible = false
	end
	dots.visible = false
	ring.visible = false
	orange.visible = ring.visible
	ball.visible = orange.visible
end
ring = THREE.Mesh.new(
	THREE.RingGeometry.new(0.86, 1, 40):rotateX(-math.pi / 2),
	THREE.MeshBasicMaterial.new({ color = 0xfffaf0, transparent = true, opacity = 0.9, depthWrite = false, polygonOffset = true, polygonOffsetFactor = -2, polygonOffsetUnits = -60 })
)
ring.visible = false
scene:add(ring)
post = function(c, flag)
	local b = Builder.new():rod(c, 0, 0, 0, 0, 1, 0, 0.02):ball(c, 0, 1.06, 0, 0.08)
	if T(flag) then
		b:cone(c, 0, 0.93, 0, 0.078, 0.2, 8, math.pi)
	end
	return b:mesh()
end
pinPost = post(PAL.coral, true)
landPost = post(PAL.white)
for _, m in OF({ [0] = pinPost, landPost }) do
	m.castShadow = false
	m.visible = false
	m.frustumCulled = false
	scene:add(m)
end
ND = 46
dots = THREE.InstancedMesh.new(
	THREE.CircleGeometry.new(1, 12):rotateX(-math.pi / 2),
	THREE.MeshBasicMaterial.new({ color = 0xfffaf0, polygonOffset = true, polygonOffsetFactor = -2, polygonOffsetUnits = -60 }),
	ND
)
dots.visible = false
dots.frustumCulled = false
scene:add(dots)
_m = THREE.Matrix4.new()
_q = THREE.Quaternion.new()
_p = V3.new()
_s = V3.new()
dot = function(i, x, y, z, r)
	return dots:setMatrixAt(i, _m:compose(_p:set(x, y, z), _q:identity(), _s:set(r, 1, r)))
end
Js.push(extra, function(dt, eye)
	if not T(GF.on) then
		return
	end
	ballAt(bp)
	local d = eye:distanceTo(bp)
	local b = if (cover.value or NAN) > 0.45 then orange else ball
	local o = if b == ball then orange else ball
	local mini = GF.kind == "mini"
	local r = math.max(if mini then 0.058 else 0.05, d * (if not mini and GF.st == "fly" then 0.0105 else 0.0062))
	o.visible = false
	b.visible = GF.st ~= "next" and not (GF.st == "done" and (GF.t or NAN) > 0.35) and not T(GF.b.tun)
	b.position:set(bp.x, bp.y + r * (if mini then 0.8 else 0.9) - (if GF.st == "done" then GF.t * 0.5 else 0), bp.z)
	b.scale:setScalar(r)
	local pd = if T(GF.pin) and not mini then eye:distanceTo(_p:set(GF.pin.x, GF.pin.y, GF.pin.z)) else 0
	pinPost.visible = pd > 22 and GF.st ~= "next"
	if T(pinPost.visible) then
		pinPost.position:set(GF.pin.x, GF.pin.y, GF.pin.z)
		pinPost.scale:setScalar(math.max(4, pd * 0.085))
	end
	if GF.st == "aim" or GF.st == "up" or GF.st == "down" then
		preview()
		landPost.visible = ring.visible
		if T(ring.visible) then
			landPost.position:copy(ring.position)
			landPost.scale:setScalar(math.max(2, eye:distanceTo(ring.position) * 0.045))
		end
		if T(ring.visible) then
			local s = math.max(2.4, eye:distanceTo(ring.position) * 0.022)
			ring.scale:set(s, 1, s)
		end
	else
		landPost.visible = false
		dots.visible = false
		ring.visible = dots.visible
	end
	local T_ = GF.trail
	do
		local _20 = GF.st == "fly"
		if _20 then
			local _19
			do
				if T_ ~= nil then
					_19 = LEN(T_)
				end
			end
			_20 = (_19 or NAN) > 2
		end
		if _20 and not mini then
			local i0 = 0
			for i = LEN(T_) - 1, 0 + 1e-6, -1 do
				if HYP(T_[i][0] - eye.x, T_[i][1] - eye.y, T_[i][2] - eye.z) < 6.8 then
					i0 = i + 1
					break
				end
			end
			local n = LEN(T_) - 1 - i0
			local parts = if n < 1 then 0 else math.min(5, math.ceil(n / 12))
			for k = 0, parts - 1e-6 do
				strand(function(u, v)
					local f = i0 + (k + u) / parts * n
					local i = math.min(i0 + n - 1, math.floor(f))
					local t = f - i
					v:set(lerp(T_[i][0], T_[i + 1][0], t), lerp(T_[i][1], T_[i + 1][1], t), lerp(T_[i][2], T_[i + 1][2], t))
				end, 0xffffff, 4.5, eye)
			end
		end
	end
end)
do
	local B = Builder.new()
	Js.forEach(holes, function(h, i)
		local x, y, z
		do
			local _21 = h.cup
			x = _21.x
			y = _21.y
			z = _21.z
		end
		local tx, tz
		do
			local _22 = h.pts[0]
			tx = _22[0]
			tz = _22[1]
		end
		local q = h.path[1]
		local a = math.atan2(q[0] - tx, q[1] - tz)
		local ty = heightAt(tx, tz)
		local sx = tx + cos(a) * 6.5 - sin(a) * 2
		local sz = tz - sin(a) * 6.5 - cos(a) * 2
		B:cyl(PAL.white, x, y + 0.012, z, 0.215, 0.02, 0, 0, 0, 18)
			:cyl(PAL.ink, x, y + 0.02, z, 0.175, 0.02, 0, 0, 0, 18)
			:rod(PAL.white, x, y, z, x, y + 3.1, z, 0.045)
			:tri({ [0] = x, y + 3.1, z }, { [0] = x, y + 2.3, z }, { [0] = x + 1.1, y + 2.7, z }, ({ [0] = PAL.coral, PAL.mustard, PAL.blue })[math.fmod(i, 3)])
			:tri({ [0] = x, y + 3.1, z }, { [0] = x + 1.1, y + 2.7, z }, { [0] = x, y + 2.3, z }, ({ [0] = PAL.coral, PAL.mustard, PAL.blue })[math.fmod(i, 3)])
		for _, s in OF({ [0] = -1, 1 }) do
			B:ball(PAL.coral, tx + cos(a) * 2.6 * s, ty + 0.1, tz - sin(a) * 2.6 * s, 0.13)
		end
		local y0 = heightAt(sx, sz)
		local s = sign("HOLE " .. S(i + 1), 2.5, 1.25, "#1f4fa3", "#fff", "Par " .. S(h.par) .. ", " .. S(math.floor(h.len + 0.5)) .. " m", "map")
		put(s, sx, y0 + 1.5, sz, a + math.pi)
		local bk = Builder.new():box(PAL.wood, 0, 1.5, 0.05, 2.6, 1.35, 0.06):rod(PAL.wood, -1, 0, 0.08, -1, 1.1, 0.08, 0.06):rod(PAL.wood, 1, 0, 0.08, 1, 1.1, 0.08, 0.06):mesh("map")
		put(bk, sx, y0, sz, a + math.pi + math.pi)
		bk.visible = true
		Js.push(spots, {
			x = tx,
			z = tz,
			y = ty,
			r = 6,
			label = "Play from hole " .. S(i + 1),
			go = function()
				return playRound(Js.slice(Js.cat(Js.keys(holes)), i))
			end,
		})
	end)
	local x, z, y
	do
		x = CLUB.x
		z = CLUB.z
		y = CLUB.y
	end
	B:box(PAL.white, x, y + 2.2, z, 11, 5.4, 19):box(PAL.dark, x, y + 0.3, z, 11.4, 1.6, 19.4):box(PAL.wood, x + 8, y + 0.1, z, 5.4, 0.3, 17)
	for _, o in OF({ [0] = -7, -2.4, 2.4, 7 }) do
		B:box(if o > -3 and o < 0 then PAL.dark else 0xffdf9a, x + 5.56, y + (if o > -3 and o < 0 then 1.4 else 2.3), z + o, 0.12, if o > -3 and o < 0 then 2.8 else 1.9, 2.2)
			:rod(PAL.white, x + 10.4, y, z + o, x + 10.4, y + 3.4, z + o, 0.09)
	end
	B:box(PAL.coral, x + 8, y + 3.5, z, 5.8, 0.22, 18)
	put(Builder.new():prism(PAL.coral, { [0] = { [0] = -7, 0 }, { [0] = 0, 4.2 }, { [0] = 7, 0 } }, 21):mesh(matS, "map"), x, y + 4.8, z, math.pi / 2)
	addBox(x, z, 5.7, 9.7, y - 2, y + 8)
	put(sign("GOLF CLUB", 7.5, 1.5, "#1f4fa3", "map"), x + 10.95, y + 4.5, z, math.pi / 2)
	Js.push(spots, {
		x = x + 12,
		z = z,
		y = y,
		r = 5,
		label = "Golf club",
		go = function()
			local _23
			do
				if G.onClub ~= nil then
					_23 = G.onClub()
				end
			end
			return _23
		end,
	})
	for i = 0, 2 do
		local cx = x + 13
		local cz = z - 14 - i * 3.4
		local cy = heightAt(cx, cz)
		local c = ({ [0] = PAL.coral, PAL.teal, PAL.mustard })[i]
		B:box(PAL.white, cx, cy + 0.55, cz, 2.3, 0.4, 1.2)
			:box(c, cx + 0.9, cy + 0.85, cz, 0.6, 0.6, 1.2)
			:box(PAL.dark, cx - 0.15, cy + 0.95, cz, 0.6, 0.2, 1.1)
			:box(PAL.white, cx - 0.1, cy + 1.95, cz, 1.7, 0.08, 1.3)
		for _, _24 in OF({ [0] = { [0] = 0.7, 0.55 }, { [0] = 0.7, -0.55 }, { [0] = -0.85, 0.55 }, { [0] = -0.85, -0.55 } }) do
			local a = _24[0]
			local b = _24[1]
			B:rod(PAL.dark, cx + a, cy + 0.8, cz + b, cx + a * 0.95, cy + 1.95, cz + b, 0.025)
		end
		for _, _25 in OF({ [0] = { [0] = 0.75, 0.6 }, { [0] = 0.75, -0.6 }, { [0] = -0.75, 0.6 }, { [0] = -0.75, -0.6 } }) do
			local a = _25[0]
			local b = _25[1]
			B:cyl(PAL.ink, cx + a, cy + 0.25, cz + b, 0.25, 0.16, math.pi / 2, 0, 0, 10)
		end
		addBox(cx, cz, 1.2, 0.7, cy - 1, cy + 2)
	end
	for _, d in OF({ [0] = 50, 100, 150, 200 }) do
		local X = RANGE.x + d
		local Z = RANGE.z - 13
		local Y = heightAt(X, Z)
		put(sign(S(d), 2.6, 1.6, ({ [0] = "#f2745a", "#b8791a", "#36a398", "#3f7fd0" })[d / 50 - 1], "map"), X, Y + 2.1, Z, -math.pi / 2)
		B:rod(PAL.wood, X + 0.06, Y, Z - 0.9, X + 0.06, Y + 1.4, Z - 0.9, 0.06)
			:rod(PAL.wood, X + 0.06, Y, Z + 0.9, X + 0.06, Y + 1.4, Z + 0.9, 0.06)
			:box(PAL.wood, X + 0.07, Y + 2.1, Z, 0.06, 1.7, 2.7)
	end
	Js.push(
		spots,
		Js.getters({ x = RANGE.x, z = RANGE.z, r = 7, label = "Driving range", go = playRange }, {
			y = function()
				return heightAt(RANGE.x, RANGE.z)
			end,
		})
	)
	put(B:mesh(matS, "map"))
end
FELT = 0.9
R0 = 0.075
box = function(x0, z0, x1, z1)
	return { [0] = { [0] = x0, z0 }, { [0] = x1, z0 }, { [0] = x1, z1 }, { [0] = x0, z1 } }
end
flat = function()
	return 0
end
bell = function(v, c, s)
	return math.exp(-((v - c) / s) ^ 2)
end
defs = {
	[0] = { name = "Straight and true", par = 2, hint = "Nothing in the way. Just get the speed right.", polys = { [0] = box(-1, 0, 1, 10) }, cup = { [0] = 0, 8.7 } },
	{
		name = "The corner",
		par = 2,
		hint = "Bounce it off the angled board.",
		polys = { [0] = { [0] = { [0] = -1, 0 }, { [0] = 1, 0 }, { [0] = 1, 6.8 }, { [0] = 5.2, 6.8 }, { [0] = 5.2, 8.8 }, { [0] = 1, 8.8 }, { [0] = -1, 6.8 } } },
		cup = { [0] = 4.3, 7.8 },
	},
	{
		name = "The windmill",
		par = 3,
		hint = "Wait for a gap between the sails.",
		polys = { [0] = box(-1.2, 0, 1.2, 11.2) },
		cup = { [0] = 0, 10 },
		segs = {
			[0] = { [0] = -1.2, 5.6, -0.3, 5.6 },
			{ [0] = 0.3, 5.6, 1.2, 5.6 },
			{ [0] = -0.3, 5.6, -0.3, 6.8 },
			{ [0] = 0.3, 5.6, 0.3, 6.8 },
			{ [0] = -1.2, 6.8, -0.3, 6.8 },
			{ [0] = 0.3, 6.8, 1.2, 6.8 },
		},
		move = function(t, o)
			local a = math.fmod(t * 0.95, math.pi / 2)
			if a < 0.3 or a > math.pi / 2 - 0.3 then
				Js.push(o.segs, { [0] = -0.32, 5.45, 0.32, 5.45, 0, 0 })
			end
		end,
	},
	{
		name = "Camel hump",
		par = 2,
		hint = "Hit it hard enough to get over, but no harder.",
		polys = { [0] = box(-1.1, 0, 1.1, 11) },
		cup = { [0] = 0, 9.4 },
		h = function(x, z)
			return 0.34 * bell(z, 5, 0.95)
		end,
	},
	{
		name = "Pinball",
		par = 3,
		hint = "The posts are springy.",
		polys = { [0] = box(-1.9, 0, 1.9, 10.4) },
		cup = { [0] = 0, 9.3 },
		posts = { [0] = { [0] = 0, 4, 0.3 }, { [0] = -1, 5.3, 0.28 }, { [0] = 1, 5.3, 0.28 }, { [0] = 0, 6.6, 0.3 }, { [0] = -1.05, 7.9, 0.24 }, { [0] = 1.05, 7.9, 0.24 } },
	},
	{
		name = "The bridge",
		par = 3,
		hint = "Stay on the planks. Water costs a stroke.",
		polys = { [0] = box(-1.7, 0, 1.7, 11) },
		cup = { [0] = 0.5, 9.8 },
		h = function(x, z)
			return 0.24 * sstep(3, 4, z) * (1 - sstep(7, 8, z)) - (if (z or NAN) > 4 and (z or NAN) < 7 and math.abs(x) > 0.46 then 0.5 else 0)
		end,
		wet = function(x, z)
			return (z or NAN) > 4 and (z or NAN) < 7 and math.abs(x) > 0.46
		end,
	},
	{
		name = "The volcano",
		par = 3,
		hint = "The cup is in the crater.",
		polys = { [0] = box(-1.9, 0, 1.9, 9.8) },
		cup = { [0] = 0, 7.4 },
		h = function(x, z)
			local d = HYP(x, z - 7.4)
			return 0.4 * clamp((1.75 - d) / 1.4) - 0.05 * (1 - sstep(0.26, 0.36, d))
		end,
	},
	{
		name = "The lighthouse",
		par = 3,
		hint = "Roll it in the door. The faster it goes in, the faster it comes out.",
		polys = { [0] = box(-1.2, 0, 1.2, 6.6), box(2, 3.4, 4.4, 11) },
		cup = { [0] = 3.2, 9.5 },
		tunnel = { x = 0, z = 6.35, r = 0.34, to = { [0] = 3.2, 3.8 } },
	},
	{
		name = "The level crossing",
		par = 3,
		hint = "Two little trains. Don’t get hit.",
		polys = { [0] = box(-1.4, 0, 1.4, 12) },
		cup = { [0] = 0, 10.8 },
		move = function(t, o)
			for _, _26 in OF({ [0] = { [0] = 4.3, 1.15, 0 }, { [0] = 7.4, -1.35, 2 } }) do
				local z = _26[0]
				local v = _26[1]
				local ph = _26[2]
				local s = 5.4
				local x = math.fmod(math.fmod(t * v + ph, s) + s, s) - s / 2
				local L = 0.75
				Js.push(
					o.segs,
					{ [0] = x - L, z - 0.17, x + L, z - 0.17, v, 0 },
					{ [0] = x - L, z + 0.17, x + L, z + 0.17, v, 0 },
					{ [0] = x - L, z - 0.17, x - L, z + 0.17, v, 0 },
					{ [0] = x + L, z - 0.17, x + L, z + 0.17, v, 0 }
				)
				Js.push(o.trains, { [0] = x, z, v })
			end
		end,
	},
}
COLUMN = { [0] = -17.5, 0, 16 }
ROW = { [0] = -21.4, -6.3, 9.3 }
Js.forEach(defs, function(d, i)
	local r = math.floor(i / 3)
	local c = if math.fmod(r, 2) ~= 0 then 2 - math.fmod(i, 3) else math.fmod(i, 3)
	local L = Js.Object.assign(
		{},
		{ h = flat, segs = {}, posts = {} },
		d,
		{ o = { [0] = MINI.x + COLUMN[c] - (if LEN(d.polys) > 1 then 1.6 else if (d.cup[0] or NAN) > 3 then 2 else 0), MINI.z + ROW[r] }, tee = { [0] = 0, 0.9 }, mv = { segs = {}, trains = {} } }
	)
	L.walls = Js.cat(
		Js.flatMap(L.polys, function(p)
			return Js.map(p, function(a, k)
				return Js.cat(a, p[math.fmod(k + 1, LEN(p))])
			end)
		end),
		L.segs
	)
	L.bounce = function(b, dt, still)
		local n = 0
		local e = 0.74 * K("putt", "lively", 1.18)
		local seg = function(s, vx)
			if vx == nil then
				vx = 0
			end
			local dx = s[2] - s[0]
			local dz = s[3] - s[1]
			local t = clamp(((b.x - s[0]) * dx + (b.z - s[1]) * dz) / (dx * dx + dz * dz))
			local nx = b.x - s[0] - dx * t
			local nz = b.z - s[1] - dz * t
			local d = HYP(nx, nz)
			if d > R0 or d < 0.000001 then
				return
			end
			local ux = nx / d
			local uz = nz / d
			local v = (b.vx - vx) * ux + b.vz * uz
			b.x += ux * (R0 - d)
			b.z += uz * (R0 - d)
			if v < 0 then
				b.vx -= (1 + e) * v * ux
				b.vz -= (1 + e) * v * uz
				n += 1
				b.tap = -v
			end
		end
		for _, s in OF(L.walls) do
			seg(s)
		end
		if not T(still) then
			for _, s in OF(L.mv.segs) do
				seg(s, s[4])
			end
		end
		for _, _27 in OF(L.posts) do
			local x = _27[0]
			local z = _27[1]
			local q = _27[2]
			local nx = b.x - x
			local nz = b.z - z
			local d = HYP(nx, nz)
			if d < q + R0 then
				local ux = nx / d
				local uz = nz / d
				local v = b.vx * ux + b.vz * uz
				b.x = x + ux * (q + R0)
				b.z = z + uz * (q + R0)
				if v < 0 then
					b.vx -= 1.98 * v * ux
					b.vz -= 1.98 * v * uz
					n += 1
					b.tap = -v
				end
			end
		end
		return n
	end
	Js.push(LANES, L)
end)
laneStep = function(b, dt)
	return lane(b, dt)
end
M.laneStep = laneStep
mills = {}
toys = {}
do
	local B = Builder.new()
	local y = MINI.y
	local X, Z, hx, hz
	do
		X = MINI.x
		Z = MINI.z
		hx = MINI.hx
		hz = MINI.hz
	end
	B:box(PAL.pave, X, y - 0.4, Z, hx * 2, 0.85, hz * 2)
	addBox(X, Z, hx, hz, y - 2, y + 0.02)
	local TR = { [0] = PAL.coral, PAL.mustard, PAL.teal, PAL.blue, PAL.plum }
	Js.forEach(LANES, function(L, i)
		local ox, oz
		do
			local _28 = L.o
			ox = _28[0]
			oz = _28[1]
		end
		local felt = if math.fmod(i, 2) ~= 0 then 0x46b277 else 0x3fa66a
		local trim = TR[math.fmod(i, 5)]
		do
			for _, p in OF(L.polys) do
				local a = 1000000000
				local b = 1000000000
				local c = -1000000000
				local d = -1000000000
				for _, _29 in OF(p) do
					local x = _29[0]
					local z = _29[1]
					a = math.min(a, x)
					b = math.min(b, z)
					c = math.max(c, x)
					d = math.max(d, z)
				end
				local S_ = 0.2
				local inside = function(x, z)
					local k = false
					do
						do
							local m = 0
							local n = LEN(p) - 1
							while m < LEN(p) do
								if ((p[m][1] or NAN) > (z or NAN)) ~= ((p[n][1] or NAN) > (z or NAN)) and (x or NAN) < (p[n][0] - p[m][0]) * (z - p[m][1]) / (p[n][1] - p[m][1]) + p[m][0] then
									k = not k
								end
								do
									local _30 = m
									m += 1
									n = _30
								end
							end
						end
					end
					return k
				end
				do
					if L.h == flat then
						local g = THREE.ShapeGeometry
							.new(THREE.Shape.new(Js.map(p, function(q)
								return THREE.Vector2.new(q[0], -q[1])
							end)))
							:rotateX(-math.pi / 2)
						B:geo(g, felt, ox, y + 0.1, oz)
					else
						do
							do
								local x = a
								while x < c - 0.000001 do
									do
										do
											local z = b
											while z < d - 0.000001 do
												local x1 = math.min(x + S_, c)
												local z1 = math.min(z + S_, d)
												local H = function(u, v)
													return { [0] = ox + u, y + 0.1 + L.h(u, v), oz + v }
												end
												local sunk
												do
													local _31
													do
														if L.wet ~= nil then
															_31 = L.wet((x + x1) / 2, (z + z1) / 2)
														end
													end
													sunk = _31
												end
												if not T(sunk) then
													B:quad(
														H(x, z),
														H(x, z1),
														H(x1, z1),
														H(x1, z),
														if L.name == "The volcano" and HYP((x + x1) / 2, (z + z1) / 2 - 7.4) < 1.5
															then if HYP((x + x1) / 2, (z + z1) / 2 - 7.4) < 0.5 then 0xe2683d else 0x9a7466
															else if T(L.wet) and z > 3 and z < 8 and math.abs((x + x1) / 2) < 0.47 then PAL.wood else felt
													)
												end
												z += S_
											end
										end
									end
									x += S_
								end
							end
						end
					end
				end
			end
		end
		for _, _32 in OF(L.walls) do
			local x0 = _32[0]
			local z0 = _32[1]
			local x1 = _32[2]
			local z1 = _32[3]
			local l = HYP(x1 - x0, z1 - z0)
			local a = math.atan2(x1 - x0, z1 - z0)
			B:box(trim, ox + (x0 + x1) / 2, y + 0.14, oz + (z0 + z1) / 2, 0.13, 0.3, l + 0.13, 0, a, 0)
		end
		for _, _33 in OF(L.posts) do
			local x = _33[0]
			local z = _33[1]
			local r = _33[2]
			B:cyl(PAL.white, ox + x, y + 0.3, oz + z, r, 0.42, 0, 0, 0, 16)
				:cyl(PAL.coral, ox + x, y + 0.42, oz + z, r + 0.02, 0.1, 0, 0, 0, 16)
				:ball(PAL.mustard, ox + x, y + 0.55, oz + z, r * 0.6, r * 0.35, r * 0.6)
		end
		do
			local cx, cz
			do
				local _34 = L.cup
				cx = _34[0]
				cz = _34[1]
			end
			local h = y + 0.1 + L.h(cx, cz)
			B:cyl(PAL.ink, ox + cx, h + 0.006, oz + cz, 0.15, 0.012, 0, 0, 0, 16):rod(PAL.white, ox + cx, h, oz + cz, ox + cx, h + 1.35, oz + cz, 0.017)
			for _, f in OF({ [0] = { [0] = 0, 1, 2 }, { [0] = 0, 2, 1 } }) do
				local T_ = { [0] = { [0] = ox + cx, h + 1.35, oz + cz }, { [0] = ox + cx, h + 1, oz + cz }, { [0] = ox + cx + 0.5, h + 1.17, oz + cz } }
				B:tri(T_[f[0]], T_[f[1]], T_[f[2]], trim)
			end
		end
		B:box(PAL.ink, ox, y + 0.108, oz + 0.9, 0.7, 0.012, 0.34)
		local s = sign(S(i + 1), 0.8, 0.8, "#1f4fa3", "map")
		put(s, ox - (L.polys[0][1][0] + 0.7), y + 0.95, oz + 0.1, math.pi)
		B:rod(PAL.wood, ox - (L.polys[0][1][0] + 0.7), y, oz + 0.17, ox - (L.polys[0][1][0] + 0.7), y + 1.35, oz + 0.17, 0.035)
		if L.name == "The windmill" then
			B:box(PAL.cream, ox - 0.72, y + 0.75, oz + 6.2, 0.84, 1.5, 1.2)
				:box(PAL.cream, ox + 0.72, y + 0.75, oz + 6.2, 0.84, 1.5, 1.2)
				:box(PAL.cream, ox, y + 1.05, oz + 6.2, 0.7, 0.9, 1.2)
				:cyl(PAL.cream, ox, y + 2.1, oz + 6.2, 0.95, 1.4, 0, 0, 0, 8, 0.7)
				:cone(PAL.coral, ox, y + 3.2, oz + 6.2, 0.85, 0.9, 8)
			local m = Builder.new()
			for k = 0, 3 do
				local a = k * math.pi / 2
				m:rod(PAL.wood, 0, 0, 0, sin(a) * 1.95, cos(a) * 1.95, 0, 0.035):box(PAL.white, sin(a) * 1.2 + cos(a) * 0.14, cos(a) * 1.2 - sin(a) * 0.14, 0.01, 0.3, 1.35, 0.03, 0, 0, -a)
			end
			m:ball(PAL.coral, 0, 0, -0.03, 0.12)
			local o = m:mesh()
			o.position:set(ox, y + 2.1, oz + 5.36)
			scene:add(o)
			Js.push(mills, { o = o, v = 0.95 })
		end
		if T(L.wet) then
			for _, s in OF({ [0] = -1, 1 }) do
				B:box(0x3fb0c4, ox + s * 1.08, y + 0.03, oz + 5.5, 1.2, 0.06, 2.95)
					:box(0x9ae0e6, ox + s * 1.1, y + 0.07, oz + 5, 0.5, 0.01, 0.05)
					:box(0x9ae0e6, ox + s * 0.9, y + 0.07, oz + 6.2, 0.4, 0.01, 0.05)
			end
			for _, s in OF({ [0] = -1, 1 }) do
				for _, z in OF({ [0] = 4.1, 5.5, 6.9 }) do
					B:box(PAL.wood, ox + s * 0.43, y + 0.22, oz + z, 0.06, 0.3, 0.06)
				end
			end
		end
		if T(L.tunnel) then
			B:cyl(PAL.white, ox, y + 1.1, oz + 7.3, 0.85, 2.2, 0, 0, 0, 14, 0.8)
				:cyl(PAL.red, ox, y + 2.5, oz + 7.3, 0.68, 0.7, 0, 0, 0, 14, 0.92)
				:cyl(PAL.white, ox, y + 3.1, oz + 7.3, 0.62, 0.6, 0, 0, 0, 14, 0.92)
				:cyl(PAL.dark, ox, y + 3.48, oz + 7.3, 0.8, 0.12, 0, 0, 0, 14)
				:cyl(PAL.mustard, ox, y + 3.8, oz + 7.3, 0.4, 0.55, 0, 0, 0, 12)
				:cone(PAL.red, ox, y + 4.3, oz + 7.3, 0.6, 0.5, 12)
				:cyl(PAL.ink, ox, y + 0.22, oz + 6.5, 0.33, 0.12, math.pi / 2, 0, 0, 14)
				:rod(PAL.dark, ox + 0.5, y + 0.3, oz + 7.3, ox + 3.2, y + 0.3, oz + 3.3, 0.17)
				:cyl(PAL.ink, ox + 3.2, y + 0.26, oz + 3.5, 0.26, 0.1, math.pi / 2, 0, 0, 14)
		end
		if L.name == "The level crossing" then
			for _, z in OF({ [0] = 4.3, 7.4 }) do
				for _, d in OF({ [0] = -0.1, 0.1 }) do
					B:box(PAL.steel, ox, y + 0.115, oz + z + d, 5.6, 0.02, 0.03)
				end
				for k = -9, 9 do
					B:box(PAL.wood, ox + k * 0.3, y + 0.106, oz + z, 0.07, 0.012, 0.34)
				end
				for _, s in OF({ [0] = -1, 1 }) do
					B:box(PAL.brick, ox + s * 2.4, y + 0.4, oz + z, 0.9, 0.8, 0.8)
						:box(PAL.ink, ox + s * 1.94, y + 0.32, oz + z, 0.04, 0.5, 0.42)
						:box(PAL.white, ox + s * 2.4, y + 0.84, oz + z, 1, 0.1, 0.9)
				end
			end
			for k = 0, 1 do
				local f = if k ~= 0 then -1 else 1
				local t = Builder.new()
					:box(if k ~= 0 then PAL.teal else PAL.coral, f * 0.42, 0.2, 0, 0.55, 0.22, 0.24)
					:box(PAL.dark, f * 0.28, 0.36, 0, 0.2, 0.14, 0.22)
					:cyl(PAL.ink, f * 0.56, 0.37, 0, 0.045, 0.14)
					:box(PAL.mustard, f * -0.12, 0.18, 0, 0.42, 0.18, 0.22)
					:box(PAL.cream, f * -0.55, 0.18, 0, 0.38, 0.18, 0.22)
				for _, q in OF({ [0] = -0.6, -0.4, -0.2, 0, 0.25, 0.45, 0.62 }) do
					for _, s in OF({ [0] = -1, 1 }) do
						t:cyl(PAL.ink, f * q, 0.08, s * 0.12, 0.055, 0.03, math.pi / 2, 0, 0, 8)
					end
				end
				local o = t:mesh()
				scene:add(o)
				Js.push(toys, { o = o, L = L, k = k })
			end
		end
	end)
	for _, _35 in OF({ [0] = { [0] = X, Z - hz - 0.7, hx * 2 + 1.4, 0.8 }, { [0] = X - hx + 0.4, Z, 0.8, hz * 2 }, { [0] = X + hx - 0.4, Z, 0.8, hz * 2 } }) do
		local a = _35[0]
		local b = _35[1]
		local c = _35[2]
		local d = _35[3]
		B:box(PAL.leaf, a, y + 0.55, b, c, 1.1, d)
	end
	for _, s in OF({ [0] = -1, 1 }) do
		B:box(PAL.leaf, X + s * (hx / 2 + 1.6), y + 0.55, Z + hz - 0.4, hx - 3.2, 1.1, 0.8):cyl(PAL.white, X + s * 2.7, y + 1.7, Z + hz - 0.3, 0.2, 3.4)
	end
	B:box(PAL.coral, X, y + 3.6, Z + hz - 0.3, 6.6, 1.3, 0.3)
	put(sign("MINI PUTT", 6, 1.1, "#d95f45", "map"), X, y + 3.6, Z + hz - 0.12)
	for i = 0, 11 do
		local a = MINI.x + ({ [0] = -25, -9.2, 8.2, 24.6 })[math.fmod(i, 4)]
		local b = MINI.z + ({ [0] = -14, 2, 18 })[math.floor(i / 4)]
		B:box(PAL.wood, a, y + 0.22, b, 1.1, 0.5, 1.1)
			:ball(({ [0] = PAL.leaf2, PAL.leaf })[math.fmod(i, 2)], a, y + 0.75, b, 0.62, 0.5, 0.62)
			:ball(({ [0] = PAL.coral, PAL.mustard, PAL.plum })[math.fmod(i, 3)], a + 0.3, y + 1.05, b + 0.2, 0.13)
			:ball(PAL.white, a - 0.25, y + 1.05, b - 0.15, 0.12)
	end
	put(B:mesh(matS, "map"))
	Js.push(spots, {
		x = X,
		z = Z + hz + 2.5,
		y = y,
		r = 5,
		label = "Play mini putt",
		go = function()
			return playMini()
		end,
	})
end
clock = 0
G.onTeleport = (function(was)
	return function()
		was()
		if T(GF.on) then
			GF.on = false
			GF.view = nil
			G.target = nil
			hide()
			wear(nil)
			fig.pack.visible = true
		end
	end
end)(G.onTeleport)
return M
