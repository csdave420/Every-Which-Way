--!nocheck
-- Hunting
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, NAN, LEN, OF, S = Js.T, Js.NAN, Js.LEN, Js.OF, Js.S
local W_sport = require(Web.Games.Sport)
local W_archery = require(Web.Games.Archery)
local W_play = require(Web.Player)
local W_sky = require(Web.Games.Sky)
local W_core = require(Web.Core)
local G, P, hyp, R, sin, PAL, B, Builder = W_sport.G, W_sport.P, W_sport.hyp, W_sport.R, W_sport.sin, W_sport.PAL, W_archery.B, W_sport.Builder
local lerp, abs, THREE, cos, save, clamp, fig, damp = W_sport.lerp, W_sport.abs, W_sport.THREE, W_sport.cos, W_sport.save, W_sport.clamp, W_sport.fig, W_sport.damp
local scene, has, W, I, dampAngle, gain, K, V3 = W_sport.scene, W_sport.has, W_sport.W, W_sport.I, W_sport.dampAngle, W_sport.gain, W_sport.K, W_sport.V3
local wrap, windAt, teleport, rest, people, mat, matS, sign = W_sport.wrap, W_sport.windAt, W_sport.teleport, W_archery.rest, W_play.people, W_sport.mat, W_sport.matS, W_sport.sign
local sstep, lv, spots, MODES, carry, carrying, PINS, ALL = W_sport.sstep, W_sport.lv, W_sport.spots, W_sport.MODES, W_archery.carry, W_archery.carrying, W_archery.PINS, W_archery.ALL
local peds, BAG, stow, extra, matBush = W_play.peds, W_sky.BAG, W_sky.stow, W_sky.extra, W_core.matBush
local M = {}
local H, WILD, heightAt, hiker, hp, prints, w, parts, KIND, animals, M1, SEASON
local M0, NP, NM, spook, old, vest, flag, hk, FOE, inLand, q0, e0
local v0, T_, PR, pi, cap, cv, DEER, MOOSE, BIRD, HARE, HERDS, place
local birth, settle, M2, s0, tint, BUSH, pn, open, cov, collide, SEA, beast
local horn, grounds, one, white, pale, draw, hidden, sense, think, print, tracks, strike
local RULE, told, HUNT, downed, leave, testTick, claim, go, dots, rows, huntTick
function place(h, far)
	if far == nil then
		far = 60
	end
	for i = 0, 59 do
		local a = R() * 6.283
		local d = math.sqrt(R()) * (WILD.r - 22)
		local x = WILD.x + cos(a) * d
		local z = WILD.z + sin(a) * d
		if
			not T(inLand(x, z, 18))
			or hyp(x - P.x, z - P.z) < (far or NAN)
			or hyp(x - WILD.lodge[0], z - WILD.lodge[1]) < 62
			or LEN(HERDS) ~= 0 and Js.some(H.herd, function(q)
				return q ~= h and hyp(q.x - x, q.z - z) < 24
			end) and i < 30
		then
			continue
		end
		h.x = x
		h.z = z
		return
	end
	h.x = WILD.x
	h.z = WILD.z
end
function settle()
	H.herd = Js.map(HERDS, function(_1)
		local k = _1[0]
		local m = _1[1]
		local f = _1[2]
		local h = { k = k, x = 0, z = 0 }
		place(h, 75)
		h.A = Js.map(Js.cat(Js.fill(Js.Array(m), true), Js.fill(Js.Array(f), false)), function(s)
			return birth(h, s)
		end)
		return h
	end)
end
function draw()
	local near
	near = hyp(P.x - WILD.x, P.z - WILD.z) < 520 and G.mode ~= "title" and G.testing ~= true
	for _, k in OF(Js.Object.keys(parts)) do
		parts[k].n = 0
	end
	if near then
		for _, q in OF(animals()) do
			if T(q.gone) then
				continue
			end
			local p = parts[S(q.k) .. (if T(q.male) then "m" else "f")]
			local i = p.n
			if i >= NM then
				continue
			end
			p.n += 1
			local run = clamp(q.v / q.S.run)
			local hop = if q.k == "hare" then abs(sin(q.ph * 0.5)) * math.min(1, q.v) * 0.22 else run * abs(sin(q.ph)) * 0.16 * q.S.H
			local down = q.roll
			M0:compose(v0:set(q.x, q.y + hop + down * q.S.hw * 0.7 * q.size, q.z), q0:setFromEuler(e0:set(run * sin(q.ph) * 0.09, q.yaw, down * math.pi / 2)), s0:setScalar(q.size))
			if T(down) then
				M0:multiply(T_(M1, 0, -q.S.H * 0.72 * down, 0))
			end
			p.B:setMatrixAt(i, M0)
			local lx = if q.k == "turkey" then 1.9 else if q.k == "hare" then 0.9 else 1.45
			p.H:setMatrixAt(i, M1:multiplyMatrices(M0, T_(M2, 0, p.py, p.pz, lerp(q.nod * lx - run * 0.1, 0.5, down), q.look * (1 - down), 0)))
			local c = if q.k == "hare" and H.season == "winter" then pale else white
			p.B:setColorAt(i, c)
			p.H:setColorAt(i, c)
			local st = if q.st == "down" then 0 else clamp(q.v / 2.2) * (0.4 + run * 0.5)
			for l = 0, 3 do
				local f = if l < 2 then 1 else -1
				local s = if math.fmod(l, 2) ~= 0 then 1 else -1
				if T(p.two) and l > 1 then
					p.L:setMatrixAt(i * 4 + l, M1:makeScale(0, 0, 0))
					continue
				end
				local a = if run > 0.4 then sin(q.ph + (if f > 0 then 0 else 2.2) + s * 0.25) else sin(q.ph + (if f * s > 0 or T(p.two) and s > 0 then 0 else math.pi))
				p.L:setMatrixAt(i * 4 + l, M1:multiplyMatrices(M0, T_(M2, s * p.hx, p.hh, f * p.hz, -a * st + down * f * 0.5)))
				p.L:setColorAt(i * 4 + l, c)
			end
		end
	end
	for _, k in OF(Js.Object.keys(parts)) do
		local p = parts[k]
		for _, m in OF({ [0] = p.B, p.H, p.L }) do
			m.count = if m == p.L then p.n * 4 else p.n
			m.visible = (p.n or NAN) > 0
			m.instanceMatrix.needsUpdate = true
			if T(m.instanceColor) then
				m.instanceColor.needsUpdate = true
			end
		end
	end
end
function sense(q, cover)
	local S_, dx, dz, d, sp, low, best, why, add, rs, off, rh
	S_ = q.S
	dx = P.x - q.x
	dz = P.z - q.z
	d = hyp(dx, dz)
	sp = hyp(G.vel.x, G.vel.z)
	low = H.sneak
	best = 0
	why = ""
	add = function(r, y)
		if (r or NAN) > best then
			best = r
			why = y
		end
	end
	rs = S_.see
		* (if T(low) then 0.55 else 1)
		* (if sp > 0.3 or (B.draw or NAN) > 0.05 and (B.draw or NAN) < 1 then 1 else 0.55)
		* (if T(cover) then 0.5 else 1)
		* K("hunt", "still", 0.7)
		* (if (q.h.lure or NAN) > 0 then 0.7 else 1)
		* (if (q.nod or NAN) > 0.5 then 0.55 else 1)
	off = abs(wrap(math.atan2(dx, dz) - q.yaw - q.look))
	if d < rs and off < 2.55 then
		add((0.2 + (1 - d / rs) * 1.5) * (if sp > 5 then 1.15 else 0.8) * (if T(low) then 0.7 else 1), "saw")
	end
	rh = S_.hear * clamp(sp / 6.5, 0, 1.15) * (if T(low) then 0.5 else 1) * K("hunt", "soft", 0.6)
	if d < rh then
		add(0.2 + (1 - d / rh) * 1.2, "heard")
	end
	if T(S_.smell) then
		windAt(P.x, P.y + 1.2, P.z, w)
		local rn = S_.smell * clamp(w.s / 3, 0.35, 1.1) * K("hunt", "scent", 0.5)
		local c = (-dx * w.x - dz * w.z) / (d * (if T(w.s) then w.s else 1))
		if d < rn and c > 0.82 then
			add(0.18 + (1 - d / rn) * 0.55, "smelled")
		end
	end
	return { [0] = best * lv(0.6, 1, 1.35), why, d }
end
M.sense = sense
function spook(q, why, loud)
	if loud == nil then
		loud = true
	end
	local a0
	a0 = math.atan2(q.x - P.x, q.z - P.z)
	for _, o in OF(if T(loud) then q.h.A else { [0] = q }) do
		if o.st == "down" or T(o.gone) then
			continue
		end
		local a = a0 + (R() - 0.5) * 0.9
		local d = 70 + R() * 60
		o.st = "flee"
		o.t = 5 + R() * 3
		o.aw = 0.5
		local x = o.x + sin(a) * d
		local z = o.z + cos(a) * d
		if not T(inLand(x, z, 16)) then
			local s = if R() < 0.5 then 1.7 else -1.7
			x = WILD.x + (o.x - WILD.x) * 0.3 + sin(a + s) * 90
			z = WILD.z + (o.z - WILD.z) * 0.3 + cos(a + s) * 90
		end
		o.tx = x
		o.tz = z
	end
	q.h.x = q.tx
	q.h.z = q.tz
	q.h.lure = 0
	if T(why) and G.t - (if H.told ~= nil then H.told else -9) > 4 then
		H.told = G.t
		G.say(
			"It "
				.. S(why)
				.. " you. "
				.. (if why == "smelled" then "Keep the wind blowing from them to you." else if why == "heard" then "Go slower, or tap Sneak." else "Stay low, stay still, and use the bushes.")
		)
	end
end
function think(q, dt, cover)
	local want, nod, look, h
	if T(q.gone) then
		q.gone -= dt
		if q.gone <= 0 then
			local h = q.h
			if Js.every(h.A, function(o)
				return if T(o.gone) then o.gone else o == q
			end) then
				place(h, 110)
			end
			Js.Object.assign(q, birth(h, q.male))
		end
		return
	end
	q.y = damp(if T(q.y) then q.y else heightAt(q.x, q.z), heightAt(q.x, q.z), 14, dt)
	if q.st == "down" then
		q.roll = damp(q.roll, 1, 5, dt)
		q.v = 0
		q.nod = 0
		q.t -= dt
		if q.t < 0 then
			q.gone = 1
			G.say("You left that one too long. Always go and find it.")
		end
		return
	end
	q.t -= dt
	want = 0
	nod = 0
	look = 0
	h = q.h
	do
		if T(H.on) and q.st ~= "flee" then
			local r, why, d
			do
				local _2 = sense(q, cover)
				r = _2[0]
				why = _2[1]
				d = _2[2]
			end
			q.d = d
			if r > 0 then
				q.aw += r * dt
				q.last = G.t
			else
				q.aw = math.max(0, q.aw - 0.13 * dt)
			end
			if (q.aw or NAN) >= 1 then
				return spook(q, if T(why) then why else "saw")
			end
			if (q.aw or NAN) > 0.38 and q.st ~= "alert" then
				q.st = "alert"
				q.t = 3
				G.sfx(if q.k == "turkey" then "cluck" else "")
			end
			if d < 28 and (q.aw or NAN) < 0.3 and not T(q.near) and T(q.male) then
				q.near = true
				gain("hunt", 3, { [0] = "Close and unseen" })
			end
		elseif not T(H.on) then
			q.aw = 0
		end
	end
	if q.st == "alert" then
		look = clamp(wrap(math.atan2(P.x - q.x, P.z - q.z) - q.yaw), -1.3, 1.3)
		if abs(look) > 1.2 then
			q.yaw = dampAngle(q.yaw, math.atan2(P.x - q.x, P.z - q.z), 0.8, dt)
		end
		if (q.aw or NAN) < 0.2 and (q.t or NAN) < 0 then
			q.st = "graze"
			q.t = 3 + R() * 5
		end
	elseif q.st == "graze" then
		local up = sin(G.t * 0.55 + q.ph * 0.01 + q.size * 90) > 0.62
		nod = if up then 0 else 1
		look = if up then sin(G.t * 0.8 + q.size * 50) * 0.8 else 0
		if (q.t or NAN) < 0 then
			q.st = "walk"
			q.t = 9
			local a = R() * 6.283
			local d = if (h.lure or NAN) > 0 then R() * 3 else 3 + R() * 10
			if R() < 0.22 and not ((h.lure or NAN) > 0) then
				local b = R() * 6.283
				local x = h.x + cos(b) * 26
				local z = h.z + sin(b) * 26
				if T(inLand(x, z, 20)) and hyp(x - WILD.lodge[0], z - WILD.lodge[1]) > 55 then
					h.x = x
					h.z = z
				end
			end
			q.tx = h.x + cos(a) * d
			q.tz = h.z + sin(a) * d
		end
	else
		local dx = q.tx - q.x
		local dz = q.tz - q.z
		local d = hyp(dx, dz)
		local fast = q.st == "flee"
		if d < 1.2 or (q.t or NAN) < 0 then
			if fast and d > 6 and (q.d or NAN) < 120 then
				q.t = 2
			else
				q.st = "graze"
				q.t = 4 + R() * 7
				if fast then
					q.aw = 0.15
					h.x = lerp(h.x, q.x, 0.5)
					h.z = lerp(h.z, q.z, 0.5)
				end
			end
		end
		want = if fast then q.S.run else if (h.lure or NAN) > 0 then q.S.walk * 1.2 + 1.3 else q.S.walk
		q.yaw = dampAngle(q.yaw, math.atan2(dx, dz) + (if q.dodge ~= nil then q.dodge else 0), if fast then 5 else 2.4, dt)
		if fast then
			q.d = hyp(P.x - q.x, P.z - q.z)
		end
	end
	q.v = damp(q.v, want, if want > 3 then 3.4 else 2.4, dt)
	q.nod = damp(q.nod, nod, 3, dt)
	q.look = damp(q.look, look, 3.5, dt)
	if (q.v or NAN) > 0.08 then
		hp.x = q.x + sin(q.yaw) * q.v * dt
		hp.z = q.z + cos(q.yaw) * q.v * dt
		local c = collide(hp, 0.4 * q.S.H + 0.15, q.y + 0.1, 1)
		q.dodge = if T(c) then if T(q.dodge) then q.dodge else if R() < 0.5 then 0.9 else -0.9 else damp(if q.dodge ~= nil then q.dodge else 0, 0, 1.5, dt)
		if heightAt(hp.x, hp.z) < SEA + 1 or hp.x < -356 then
			q.tx = WILD.x
			q.tz = WILD.z
			q.h.x = WILD.x + 20
		else
			q.foot += hyp(hp.x - q.x, hp.z - q.z)
			q.x = hp.x
			q.z = hp.z
		end
		q.ph += dt * (if (q.v or NAN) > 3 then 7 + q.v * 0.55 else 2 + q.v * 3.4) * (if (q.S.H or NAN) < 0.6 then 1.4 else 1)
		local gap = if (q.S.H or NAN) < 0.6 then 1.3 else 2.1
		if (q.foot or NAN) > gap then
			q.foot = 0
			print(q)
		end
	end
end
function print(q)
	PR[pi] = {
		x = q.x,
		z = q.z,
		y = heightAt(q.x, q.z),
		yaw = q.yaw,
		t = G.t,
		s = if (q.S.H or NAN) > 1.4 then 2 else if (q.S.H or NAN) > 0.8 then 1.35 else 0.7,
		sx = heightAt(q.x, q.z + 0.5) - heightAt(q.x, q.z - 0.5),
		k = q.k,
	}
	pi = math.fmod(pi + 1, NP)
end
function tracks()
	local on, sharp
	on = H.on
	prints.visible = on
	do
		local _3 = not T(on)
		if not _3 then
			pn = math.fmod(pn + 1, 6)
			_3 = pn ~= 0
		end
		if _3 then
			return
		end
	end
	sharp = has("hunt", "track")
	for i = 0, NP - 1e-6 do
		local p = PR[i]
		local age = if T(p) then G.t - p.t else 999
		if not T(p) or age > old or age < 0 or hyp(p.x - P.x, p.z - P.z) > (if sharp then 70 else 32) then
			prints:setMatrixAt(i, M1:makeScale(0, 0, 0))
			continue
		end
		local k = p.s * (if sharp then 1.9 else 1.35) * (1 - 0.5 * age / old)
		prints:setMatrixAt(i, M1:compose(v0:set(p.x, p.y + 0.05, p.z), q0:setFromEuler(e0:set(-math.atan(p.sx), p.yaw, 0)), s0:set(k, 1, k)))
		prints:setColorAt(i, if sharp then tint:setRGB(lerp(1, 0.5, age / old), lerp(0.78, 0.36, age / old), 0.16) else tint:set(0x5a4330))
	end
	prints.instanceMatrix.needsUpdate = true
	if T(prints.instanceColor) then
		prints.instanceColor.needsUpdate = true
	end
end
function strike(a, x, y, z)
	for _, q in OF(animals()) do
		if T(q.gone) or q.st == "down" or abs(a.x - q.x) > 2.6 or abs(a.z - q.z) > 2.6 then
			continue
		end
		local S_ = q.S
		local k = q.size
		local c = cos(q.yaw)
		local s = sin(q.yaw)
		local L = function(X, Y, Z)
			local dx = X - q.x
			local dz = Z - q.z
			return { [0] = (dx * c - dz * s) / k, (Y - q.y) / k, (dx * s + dz * c) / k }
		end
		for i = 1, 5 do
			local u = i / 5
			local p = L(lerp(x, a.x, u), lerp(y, a.y, u), lerp(z, a.z, u))
			local hit = (p[0] / S_.hw) ^ 2 + ((p[1] - S_.H) / S_.hh) ^ 2 + (p[2] / S_.hl) ^ 2 < 1
				or hyp(p[0], p[1] - S_.H * 1.42, p[2] - S_.hl * 1.35) < S_.hw * 0.8
				or (p[1] or NAN) > 0.05 and (p[1] or NAN) < (S_.H or NAN) and abs(p[0]) < S_.hw * 0.75 and abs(abs(p[2]) - S_.hl * 0.6) < 0.07 * S_.H
			if not hit then
				continue
			end
			local v = hyp(a.vx, a.vy, a.vz)
			local d = { [0] = (a.vx * c - a.vz * s) / v, a.vy / v, (a.vx * s + a.vz * c) / v }
			local deep = S_.hw * 2.1
			local m = 9
			for t = 0, 1, 0.1 do
				m = math.min(m, hyp(p[0] + d[0] * deep * t, p[1] + d[1] * deep * t - S_.vit[0], p[2] + d[2] * deep * t - S_.vit[1]))
			end
			return { t = "game", q = q, clean = m < (S_.vit[2] or NAN) }
		end
	end
	return nil
end
function told(a)
	local h, d
	h = a.hit
	d = math.floor(if h.d ~= nil then h.d else 0 + 0.5)
	if h.t == "game" then
		local q = h.q
		if not T(h.clean) then
			gain("hunt", 0.6)
			spook(q, "")
			G.say("Not a clean shot. It’s unhurt, but it’s gone. Aim just behind the front leg.")
			return
		end
		local bad = RULE(q)
		q.st = "down"
		q.t = 200
		q.roll = 0
		q.far = d
		for _, o in OF(q.h.A) do
			if o ~= q then
				spook(o, "", false)
			end
		end
		if T(bad) then
			q.gone = 6
			H.warn = (if H.warn ~= nil then H.warn else 0) + 1
			save.stat.poach = (if save.stat.poach ~= nil then save.stat.poach else 0) + 1
			G.pay(-40)
			G.dirty = true
			if (save.stat.poach or NAN) >= 3 then
				save.stat.poach = 0
				save.lic.hunt = false
				leave()
				G.big("Licence suspended", "Three broken rules. Take the hunting test again.")
			else
				G.big(bad[0], S(bad[1]) .. " $40 fine.")
			end
			G.sfx("bad")
			return
		end
		G.big("Clean shot", S(if T(q.male) and q.k ~= "hare" then KIND[q.k].m[0] else KIND[q.k].name) .. " at " .. S(d) .. " m. Go and tag it.")
		G.sfx("chime")
		return
	end
	if h.t == "foam" then
		G.say(S(h.s) .. " points.")
		if h.q == FOE and (h.s or NAN) >= 8 then
			do
				if G.onDo ~= nil then
					G.onDo("vital")
				end
			end
		end
		return
	end
	for _, q in OF(animals()) do
		if not T(q.gone) and q.st ~= "down" and hyp(q.x - a.x, q.z - a.z) < 14 then
			spook(q, "")
			G.say("Missed. That scared them off.")
			return
		end
	end
end
function claim(q, give)
	local S_, id, L, best, x, left
	S_ = q.S
	H.tags[q.k] -= 1
	q.gone = 14
	id = "h_" .. S(q.k)
	do
		if save.log[id] == nil then
			save.log[id] = { n = 0, cm = 0, kg = 0 }
		end
		L = save.log[id]
	end
	best = (q.kg or NAN) > (L.kg or NAN)
	L.n += 1
	L.cm = math.max(L.cm, q.pts)
	if best then
		L.kg = q.kg
	end
	x = S_.xp * (1 + clamp(q.kg / S_.kg[1]) * 0.3) * (if T(give) then 1.3 else 1)
	gain("hunt", x, { [0] = if T(give) then "Food bank" else "Tagged" })
	if not T(give) then
		G.pay(math.floor(S_.pay * (0.7 + 0.6 * q.kg / S_.kg[1]) + 0.5))
	end
	G.dirty = true
	save.stat.hunts = (if save.stat.hunts ~= nil then save.stat.hunts else 0) + 1
	left = Js.some(Js.Object.values(H.tags), function(n)
		return (n or NAN) > 0
	end)
	G.say(
		if T(give)
			then "The food bank says thank you."
			else if best and (L.n or NAN) > 1
				then "Your biggest " .. Js.toLowerCase(S_.name) .. " yet."
				else if left then "Tagged. Good hunt." else "That’s all your tags. Start another season at the lodge."
	)
	if not left then
		G.sfx("win")
	end
end
M.claim = claim
function open(s)
	H.season = s
	H.tags = Js.Object.assign({}, SEASON[s].tags)
	settle()
	for i = 0, NP - 1e-6 do
		PR[i] = nil
	end
end
M.open = open
function go(s)
	do
		local _4
		do
			if G.locked ~= nil then
				_4 = G.locked("hunt")
			end
		end
		if T(_4) then
			return G.onNeed("hunt")
		end
	end
	if s ~= H.season or not Js.some(Js.Object.values(H.tags), function(n)
		return (n or NAN) > 0
	end) then
		open(s)
	end
	do
		if G.toSeason ~= nil then
			G.toSeason(s)
		end
	end
	teleport(WILD.lodge[0] - 12, WILD.lodge[1] + 6, -1.9)
	G.equip("hunt")
	G.say(S(SEASON[s].name) .. " season. " .. S(SEASON[s].text) .. ".")
end
M.go = go
function testTick(dt, step)
	if step == "close" then
		local d = hyp(P.x - FOE.x, P.z - FOE.z)
		if d < 21 then
			if T(H.sneak) and hyp(G.vel.x, G.vel.z) < 4 then
				G.onDo("close")
			elseif d < 17 then
				G.onHit(3, "loud")
				teleport(-176, 513, -1.3)
			end
		end
	end
	if step == "wait" then
		if T(hiker.hide) then
			hiker.hide = false
			hk = 0
		end
		hk += dt
		local u = hk / 9
		hiker.x = lerp(-216, -226, u)
		hiker.z = lerp(512, 540, u)
		hiker.y = heightAt(hiker.x, hiker.z) + 0.06 + abs(sin(hk * 5)) * 0.05
		hiker.yaw = math.atan2(-10, 28)
		if B.st == "draw" and not T(H.held) then
			H.held = true
			G.onHit(3, "safety")
		end
		if B.st ~= "draw" then
			H.held = false
		end
		if u >= 1 then
			hiker.hide = true
			G.onDo("wait")
		end
	else
		hiker.hide = true
	end
end
M.testTick = testTick
function huntTick(dt)
	if (H.call or NAN) > 0 then
		H.call -= dt
	end
	if G.mode == "title" or hyp(P.x - WILD.x, P.z - WILD.z) > 460 then
		return
	end
	H.on = G.mode == "hunt" and not T(G.testing)
	cov -= dt
	if cov < 0 then
		cov = 0.2
		cv = if T(H.on) then hidden() else H.on
		H.cover = cv
	end
	for _, h in OF(H.herd) do
		if (h.lure or NAN) > 0 then
			h.lure -= dt
		end
		for _, q in OF(h.A) do
			think(q, dt, cv)
		end
	end
end
M.huntTick = huntTick
do
	heightAt = W.heightAt
	collide = W.collide
	WILD = W.WILD
	SEA = W.SEA
end
w = {}
FOE = ALL[8]
beast = function(o)
	local c, L, H, r, wd, n, h, leg, sn
	do
		c = o.c
		L = o.L
		H = o.H
		r = o.r
		wd = o.wd
		n = o.n
		h = o.h
		leg = o.leg
		sn = o.sn
	end
	local u = if o.under ~= nil then o.under else c
	local body = Builder.new()
		:ball(c, 0, H, 0, wd, r, L, 2)
		:ball(c, 0, H + 0.02 * r, L * 0.5, wd * 1.03, r * 1.1, L * 0.52, 2)
		:ball(c, 0, H + r * 0.05, -L * 0.55, wd * 0.98, r * 0.98, L * 0.46, 2)
		:ball(u, 0, H - r * 0.42, -0.02, wd * 0.82, r * 0.68, L * 0.78, 2)
	local head = Builder.new()
		:rod(c, 0, -r * 0.2, -h * 0.6, 0, n[0], n[1], h * 0.84, 8)
		:ball(c, 0, n[0] + h * 0.2, n[1] + h * 0.25, h * 0.9, h, h * 1.2, 2)
		:rod(if o.nose ~= nil then o.nose else c, 0, n[0] + h * 0.1, n[1] + h * 0.7, 0, n[0] - h * 0.28, n[1] + h * 0.7 + sn, h * 0.46, 7)
		:ball(PAL.ink, 0, n[0] - h * 0.2, n[1] + h * 0.7 + sn, h * 0.2)
	for _, s in OF({ [0] = -1, 1 }) do
		head:cone(
			c,
			s * h * 0.82,
			n[0] + h * (1.05 + (if o.ear ~= nil then o.ear else 0.8) * 0.4),
			n[1] - h * 0.05,
			h * 0.32,
			h * (if o.ear ~= nil then o.ear else 0.8) * 1.3,
			5,
			0,
			0,
			-s * (if o.flop ~= nil then o.flop else 0.7)
		):ball(PAL.ink, s * h * 0.72, n[0] + h * 0.42, n[1] + h * 0.72, h * 0.17)
	end
	do
		if o.top ~= nil then
			o.top(head, n, h)
		end
	end
	do
		if o.tail ~= nil then
			o.tail(body, L, H, r)
		end
	end
	local hh = H - r * 0.25
	return {
		body = body:build(),
		head = head:build(),
		leg = Builder.new()
			:rod(c, 0, 0.06, 0, 0, -hh * 0.5, 0, leg * 1.35, 7)
			:rod(if o.sock ~= nil then o.sock else c, 0, -hh * 0.5, 0, 0, -hh + 0.05, 0, leg, 7)
			:box(PAL.ink, 0, -hh + 0.035, leg * 0.4, leg * 2.3, 0.07, leg * 3)
			:build(),
		hx = wd * 0.55,
		hz = L * 0.62,
		hh = hh,
		py = H + r * 0.35,
		pz = L * 0.8,
	}
end
horn = function(b, y, z, k, pts)
	for _, s in OF({ [0] = -1, 1 }) do
		b:rod(0xe9d7b0, s * 0.05, y, z, s * 0.16 * k, y + 0.26 * k, z - 0.12 * k, 0.019, 5):rod(0xe9d7b0, s * 0.16 * k, y + 0.26 * k, z - 0.12 * k, s * 0.23 * k, y + 0.46 * k, z + 0.1 * k, 0.016, 5)
		if (pts or NAN) > 1 then
			b:rod(0xe9d7b0, s * 0.16 * k, y + 0.26 * k, z - 0.12 * k, s * 0.14 * k, y + 0.46 * k, z - 0.1 * k, 0.013, 4)
		end
		if (pts or NAN) > 2 then
			b:rod(0xe9d7b0, s * 0.2 * k, y + 0.36 * k, z, s * 0.17 * k, y + 0.54 * k, z + 0.02, 0.012, 4)
		end
	end
end
DEER = {
	c = 0xb27a40,
	under = 0xe9cfa4,
	L = 0.55,
	H = 1.02,
	r = 0.24,
	wd = 0.185,
	n = { [0] = 0.44, 0.26 },
	h = 0.115,
	leg = 0.04,
	sn = 0.15,
	nose = 0x8a5a2c,
	tail = function(b, L, H, r)
		return b:ball(0xfffaf0, 0, H + r * 0.1, -L * 1.02, 0.05, 0.12, 0.05)
	end,
}
MOOSE = {
	c = 0x5a4238,
	under = 0x6d5346,
	L = 0.98,
	H = 1.72,
	r = 0.42,
	wd = 0.32,
	n = { [0] = 0.3, 0.5 },
	h = 0.2,
	leg = 0.072,
	sn = 0.42,
	nose = 0x4a352c,
	sock = 0xa58d78,
	ear = 0.7,
	tail = function(b, L, H, r)
		return b:ball(0x5a4238, 0, H + r * 0.85, L * 0.42, 0.16, 0.22, 0.3)
	end,
}
BIRD = function(c, tom)
	return {
		body = (function(b)
			if T(tom) then
				b:cyl(c, 0, 0.66, -0.24, 0.36, 0.035, math.pi / 2 - 0.3, 0, 0, 18)
					:cyl(0xe0b070, 0, 0.66, -0.225, 0.3, 0.035, math.pi / 2 - 0.3, 0, 0, 18)
					:cyl(c, 0, 0.65, -0.21, 0.27, 0.035, math.pi / 2 - 0.3, 0, 0, 18)
			else
				b:box(c, 0, 0.47, -0.27, 0.13, 0.05, 0.26, 0.3, 0, 0)
			end
			return b:ball(c, 0, 0.47, 0, 0.165, 0.18, 0.25, 2)
				:ball(if T(tom) then 0x7a5540 else 0x9a7a5c, 0.1, 0.49, -0.03, 0.08, 0.12, 0.19)
				:ball(if T(tom) then 0x7a5540 else 0x9a7a5c, -0.1, 0.49, -0.03, 0.08, 0.12, 0.19)
		end)(Builder.new()):build(),
		head = (function(b)
			b:rod(if T(tom) then 0xb5563f else 0x8d7a78, 0, -0.03, -0.03, 0, 0.27, 0.08, 0.03)
				:ball(if T(tom) then 0x8fb3d9 else 0x9a8a88, 0, 0.3, 0.1, 0.045, 0.05, 0.058)
				:cone(PAL.mustard, 0, 0.29, 0.17, 0.018, 0.07, 5, math.pi / 2)
			if T(tom) then
				b:rod(PAL.red, 0, 0.27, 0.14, 0, 0.17, 0.145, 0.018):rod(PAL.ink, 0, -0.06, 0.05, 0, -0.24, 0.1, 0.012)
			end
			return b:ball(PAL.ink, 0.04, 0.31, 0.12, 0.011):ball(PAL.ink, -0.04, 0.31, 0.12, 0.011)
		end)(Builder.new()):build(),
		leg = Builder.new():rod(0xd98a4a, 0, 0.03, 0, 0, -0.29, 0, 0.016, 5):box(0xd98a4a, 0, -0.3, 0.035, 0.07, 0.02, 0.12):build(),
		hx = 0.065,
		hz = 0,
		hh = 0.31,
		py = 0.56,
		pz = 0.17,
		two = true,
	}
end
HARE = {
	c = 0xa98660,
	under = 0xf6ead2,
	L = 0.19,
	H = 0.2,
	r = 0.115,
	wd = 0.1,
	n = { [0] = 0.1, 0.07 },
	h = 0.062,
	leg = 0.022,
	sn = 0.035,
	ear = 2.6,
	flop = 0.22,
	tail = function(b, L, H)
		return b:ball(0xfffaf0, 0, H + 0.02, -L * 1.02, 0.045)
	end,
}
KIND = Js.ordered({
	deer = {
		name = "White-tailed deer",
		m = { [0] = "Buck", Js.Object.assign({}, DEER, {
			top = function(b, n, h)
				return horn(b, n[0] + h * 1.1, n[1] + 0.02, 1, 3)
			end,
		}) },
		f = { [0] = "Doe", DEER },
		see = 62,
		hear = 36,
		smell = 110,
		walk = 1.1,
		run = 13,
		kg = { [0] = 58, 135 },
		vit = { [0] = 0.99, 0.24, 0.19 },
		hw = 0.19,
		hh = 0.3,
		hl = 0.62,
		H = 1.02,
		pay = 45,
		xp = 22,
		legal = "antlered deer only",
	},
	moose = {
		name = "Moose",
		m = {
			[0] = "Bull",
			Js.Object.assign({}, MOOSE, {
				top = function(b, n, h)
					for _, s in OF({ [0] = -1, 1 }) do
						b:rod(0xe2c99a, s * 0.1, n[0] + h * 0.9, n[1], s * 0.42, n[0] + h * 1.5, n[1] - 0.02, 0.035)
						for i = 0, 3 do
							b:ball(0xe2c99a, s * (0.52 + i * 0.13), n[0] + h * (1.75 + i * 0.42), n[1] - 0.06 + i * 0.03, 0.14, 0.07, 0.2, 1)
								:rod(0xe2c99a, s * (0.5 + i * 0.14), n[0] + h * (1.8 + i * 0.42), n[1] + 0.08, s * (0.52 + i * 0.16), n[0] + h * (2.25 + i * 0.45), n[1] + 0.22, 0.018, 4)
						end
					end
				end,
			}),
		},
		f = { [0] = "Cow", MOOSE },
		see = 52,
		hear = 42,
		smell = 110,
		walk = 1.2,
		run = 10,
		kg = { [0] = 330, 590 },
		vit = { [0] = 1.66, 0.42, 0.32 },
		hw = 0.33,
		hh = 0.5,
		hl = 1.05,
		H = 1.72,
		pay = 80,
		xp = 32,
		legal = "bulls only",
	},
	turkey = {
		name = "Wild turkey",
		m = { [0] = "Tom", BIRD(0x4a342b, true) },
		f = { [0] = "Hen", BIRD(0x7d6450, false) },
		see = 62,
		hear = 34,
		smell = 0,
		walk = 0.8,
		run = 8,
		kg = { [0] = 6.8, 11.2 },
		vit = { [0] = 0.47, 0.03, 0.15 },
		hw = 0.17,
		hh = 0.22,
		hl = 0.27,
		H = 0.5,
		pay = 28,
		xp = 20,
		legal = "bearded birds only",
	},
	hare = {
		name = "Snowshoe hare",
		m = { [0] = "Hare", HARE },
		f = { [0] = "Hare", HARE },
		see = 34,
		hear = 26,
		smell = 40,
		walk = 1,
		run = 11,
		kg = { [0] = 1.1, 1.7 },
		vit = { [0] = 0.2, 0.02, 0.13 },
		hw = 0.11,
		hh = 0.15,
		hl = 0.22,
		H = 0.2,
		pay = 10,
		xp = 8,
		legal = "three a day",
	},
}, "deer moose turkey hare")
M.KIND = KIND
SEASON = Js.ordered({
	fall = { name = "Fall", tags = Js.ordered({ deer = 1, moose = 1, hare = 3 }, "deer moose hare"), text = "One antlered deer, one bull moose and three hares" },
	winter = { name = "Winter", tags = Js.ordered({ deer = 1, hare = 3 }, "deer hare"), text = "Late bow season: one antlered deer and three hares" },
	spring = { name = "Spring", tags = { turkey = 1 }, text = "One bearded turkey, which nearly always means a tom" },
}, "fall winter spring")
M.SEASON = SEASON
H = Js.ordered(
	{ on = false, season = "", tags = {}, sneak = false, marks = {}, call = 0, why = "", herd = {}, full = false, closeTo = nil, t = 0, step = nil },
	"on season tags sneak marks call why herd full closeTo t step"
)
M.H = H
HERDS = {
	[0] = { [0] = "deer", 1, 2 },
	{ [0] = "deer", 1, 1 },
	{ [0] = "deer", 1, 3 },
	{ [0] = "moose", 1, 1 },
	{ [0] = "turkey", 1, 3 },
	{ [0] = "turkey", 1, 4 },
	{ [0] = "hare", 1, 0 },
	{ [0] = "hare", 1, 0 },
	{ [0] = "hare", 1, 0 },
	{ [0] = "hare", 1, 0 },
	{ [0] = "hare", 1, 0 },
}
inLand = function(x, z, m)
	if m == nil then
		m = 0
	end
	return hyp(x - WILD.x, z - WILD.z) < WILD.r - m and (x or NAN) > -336
end
grounds = function()
	return hyp(P.x - WILD.x, P.z - WILD.z) < WILD.r + 48
end
M.grounds = grounds
birth = function(h, male)
	local S_ = KIND[h.k]
	local f = R()
	local a = R() * 6.283
	local d = 2 + R() * 6
	return {
		k = h.k,
		S = S_,
		h = h,
		male = male,
		x = h.x + cos(a) * d,
		z = h.z + sin(a) * d,
		y = 0,
		yaw = R() * 6.283,
		v = 0,
		st = "graze",
		t = R() * 6,
		aw = 0,
		ph = R() * 6,
		nod = 0,
		look = 0,
		tx = h.x,
		tz = h.z,
		kg = Js.num(Js.toFixed(lerp(Js.unpack(Js.cat(S_.kg, { [0] = if T(male) then 0.35 + f * 0.65 else f * 0.55 }))), if (S_.kg[1] or NAN) < 20 then 1 else 0)),
		pts = if T(male) and h.k == "deer" then 2 + 2 * math.floor(R() * R() * 6 + 0.6) else 0,
		roll = 0,
		gone = 0,
		last = 0,
		size = lerp(0.92, 1.08, f),
		foot = 0,
	}
end
settle()
local _ = LEN(H.herd)
animals = function()
	return Js.flatMap(H.herd, function(h)
		return h.A
	end)
end
M.animals = animals
NM = 14
parts = {}
for _, k in OF(Js.Object.keys(KIND)) do
	for _, s in OF({ [0] = "m", "f" }) do
		if k == "hare" and s == "f" then
			parts.haref = parts.harem
			continue
		end
		local g = KIND[k][s][1]
		local b = if T(g.body) then g else beast(g)
		local mk = function(geo, n)
			local m = THREE.InstancedMesh.new(geo, mat, n)
			m.castShadow = true
			m.frustumCulled = false
			m.count = 0
			m.visible = false
			scene:add(m)
			return m
		end
		parts[S(k) .. S(s)] = Js.Object.assign({}, b, { B = mk(b.body, NM), H = mk(b.head, NM), L = mk(b.leg, NM * 4) })
	end
end
M0 = THREE.Matrix4.new()
M1 = THREE.Matrix4.new()
M2 = THREE.Matrix4.new()
q0 = THREE.Quaternion.new()
e0 = THREE.Euler.new(0, 0, 0, "YXZ")
v0 = V3.new()
one = V3.new(1, 1, 1)
s0 = V3.new()
T_ = function(o, x, y, z, rx, ry, rz)
	if rx == nil then
		rx = 0
	end
	if ry == nil then
		ry = 0
	end
	if rz == nil then
		rz = 0
	end
	return o:compose(v0:set(x, y, z), q0:setFromEuler(e0:set(rx, ry, rz)), one)
end
white = THREE.Color.new(1, 1, 1)
pale = THREE.Color.new(2.1, 2.3, 2.6)
tint = THREE.Color.new()
BUSH = {}
M.BUSH = BUSH
do
	local b = Builder.new()
	local s = 7
	local r = function()
		s = math.fmod(s * 16807, 2147483647)
		return s / 2147483647
	end
	for i = 0, 73 do
		local a = r() * 6.283
		local d = math.sqrt(r()) * (WILD.r - 6)
		local x = WILD.x + cos(a) * d
		local z = WILD.z + sin(a) * d
		if x < -350 or hyp(x - WILD.lodge[0], z - WILD.lodge[1]) < 24 or hyp(x + 209, z - 523) < 18 or T(W.inside(x, heightAt(x, z) + 0.8, z)) then
			continue
		end
		local k = 0.55 + r() * 0.5
		Js.push(BUSH, { [0] = x, z, k })
		for j = 0, 2 do
			local u = x + (r() - 0.5) * k * 1.7
			local v = z + (r() - 0.5) * k * 1.7
			b:ball(({ [0] = PAL.leaf2, 0x3f8f4f, 0x57a357, 0x4f8a45 })[math.fmod(i + j, 4)], u, heightAt(u, v) + k * 0.42, v, k * (0.75 + r() * 0.4), k * 0.72, k * (0.75 + r() * 0.4), 1)
		end
	end
	scene:add(b:mesh(matBush, "map"))
end
hidden = function()
	for _, _5 in OF(BUSH) do
		local x = _5[0]
		local z = _5[1]
		local k = _5[2]
		if abs(x - P.x) < 2.6 and hyp(x - P.x, z - P.z) < k + 1.1 then
			return true
		end
	end
	for _, t in OF(W.trees) do
		if abs(t[0] - P.x) < 1.8 and hyp(t[0] - P.x, t[1] - P.z) < 1.5 then
			return true
		end
	end
	return false
end
hp = {}
NP = 420
prints = THREE.InstancedMesh.new(
	Builder.new():box(0xffffff, 0.045, 0, 0, 0.055, 0.02, 0.15, 0, 0.08, 0):box(0xffffff, -0.045, 0, 0, 0.055, 0.02, 0.15, 0, -0.08, 0):build(),
	THREE.MeshBasicMaterial.new({ color = 0xffffff, polygonOffset = true, polygonOffsetFactor = -2, polygonOffsetUnits = -40, transparent = true, opacity = 0.75, depthWrite = false }),
	NP
)
prints.frustumCulled = false
prints.visible = false
scene:add(prints)
PR = Js.Array.from({ length = NP }, function()
	return nil
end)
pi = 0
old = 170
pn = 0
RULE = function(q)
	local S_ = SEASON[H.season]
	if not (S_.tags[q.k] ~= nil) then
		return { [0] = "Not in season", S(KIND[q.k].name) .. " season isn’t " .. Js.toLowerCase(S_.name) .. "." }
	end
	if not ((H.tags[q.k] or NAN) > 0) then
		return { [0] = "Over your limit", "You’ve already filled your " .. S(q.k) .. " tag" .. (if q.k == "hare" then "s" else "") .. "." }
	end
	if not T(q.male) and q.k ~= "hare" then
		return { [0] = "Wrong animal", "That was a " .. Js.toLowerCase(KIND[q.k].f[0]) .. ". " .. S(({ deer = "Antlered deer only", moose = "Bulls only", turkey = "Bearded birds only" })[q.k]) .. "." }
	end
	return nil
end
HUNT = Js.getters(
	Js.Object.assign({}, PINS, {
		strike = strike,
		told = told,
		no = function()
			if T(G.testing) or T(grounds()) then
				return false
			end
			G.say("Hunting is only allowed in the hunting grounds, in the hills south-west of town.")
			return true
		end,
	}),
	{
		walk = function()
			return if T(H.sneak) then 0.42 else 1
		end,
	}
)
downed = function()
	local b = nil
	local m = 3.2
	for _, q in OF(animals()) do
		if q.st == "down" and not T(q.gone) then
			local d = hyp(q.x - P.x, q.z - P.z)
			if d < m then
				m = d
				b = q
			end
		end
	end
	return b
end
M.downed = downed
vest = Builder.new():box(0xff6a13, 0, 0.345, 0, 0.455, 0.44, 0.3):box(0xffe9a8, 0, 0.3, 0, 0.462, 0.045, 0.306):box(0xffe9a8, 0, 0.18, 0, 0.462, 0.045, 0.306):mesh()
cap = Builder.new():ball(0xff6a13, 0, 0.25, -0.015, 0.195, 0.155, 0.195, 2):box(0xff6a13, 0, 0.24, 0.2, 0.22, 0.028, 0.16):mesh()
for _, m in OF({ [0] = vest, cap }) do
	m.visible = false
end
fig.body:add(vest)
fig.head:add(cap)
BAG.hunt = {
	name = "Hunting gear",
	verb = "Carry",
	need = "hunt",
	tip = "Walk softly, keep the wind in your face, and get within 35 m.",
	start = function()
		rest()
		B.view = nil
		B.shot = nil
		B.a.act = ""
		H.sneak = false
		H.call = 0
		if not T(H.season) then
			open("fall")
		end
	end,
}
leave = function()
	B.view = nil
	rest()
	stow()
end
MODES.hunt = function(dt)
	local q = downed()
	if T(I.hit.use) and T(q) and B.st ~= "draw" and not ((B.wait or NAN) > 0) then
		I.hit.use = false
		do
			if G.onHunt ~= nil then
				G.onHunt(q)
			end
		end
		return
	end
	if T(I.hit.sneak) then
		H.sneak = not T(H.sneak)
		G.sfx("tick")
		if T(H.sneak) and not T(H.taught) then
			H.taught = true
			G.say("Sneaking: slower, quieter and harder to see.")
		end
	end
	if T(I.hit.call) and has("hunt", "call") then
		if (H.call or NAN) > 0 then
			G.say("Give it a minute. Too much calling scares them.")
		else
			H.call = 14
			G.sfx(if H.season == "spring" then "gobble" else "grunt")
			local n = 0
			for _, h in OF(H.herd) do
				local m = h.A[0]
				local d = hyp(m.x - P.x, m.z - P.z)
				if h.k == "hare" or not (SEASON[H.season].tags[h.k] ~= nil) or d > 140 or T(m.gone) or m.st == "flee" or m.st == "down" or (m.aw or NAN) > 0.4 or R() > 0.85 then
					continue
				end
				n += 1
				local a = math.atan2(m.x - P.x, m.z - P.z) + (R() - 0.5) * 0.5
				local D = math.min(d * 0.7, 20 + R() * 8)
				h.lure = 34
				h.x = P.x + sin(a) * D
				h.z = P.z + cos(a) * D
				for _, o in OF(h.A) do
					o.st = "walk"
					o.t = 32
					o.tx = h.x + (R() - 0.5) * 7
					o.tz = h.z + (R() - 0.5) * 7
				end
			end
			G.say(if n ~= 0 then "Something answered. Stay still and watch." else "Nothing answered.")
		end
	end
	carry(dt, HUNT)
	if G.mode ~= "hunt" then
		return
	end
	local low
	do
		local _6 = if T(H.sneak) then not T(B.view) else H.sneak
		low = if T(_6) then G.ground else _6
	end
	fig.lift = if T(low) then -0.2 else 0
	if T(low) then
		local e = 1 - math.exp(-12 * dt)
		fig.body.rotation.x += 0.5 * e
		fig.head.rotation.x -= 0.4 * e
		Js.forEach(fig.leg, function(l)
			l.rotation.x -= 0.5 * e
			l.k.rotation.x += 0.85 * e
		end)
	end
end
B.also = function()
	return if G.mode == "hunt"
		then Js.map(
			Js.filter(animals(), function(q)
				return not T(q.gone) and q.st ~= "down"
			end),
			function(q)
				return { x = q.x, y = q.y, z = q.z, vit = { [0] = 0, q.S.vit[0] } }
			end
		)
		else {}
end
dots = function()
	return if T(H.on) and has("hunt", "eyes")
		then Js.filter(animals(), function(q)
			return not T(q.gone) and hyp(q.x - P.x, q.z - P.z) < 130
		end)
		else {}
end
M.dots = dots
rows = function()
	local t = Js.map(
		Js.filter(Js.Object.entries(H.tags), function(_7)
			local n = _7[1]
			return (n or NAN) > 0
		end),
		function(_8)
			local k = _8[0]
			local n = _8[1]
			return S(({ deer = "Buck", moose = "Bull moose", turkey = "Tom turkey", hare = "Hare" })[k]) .. (if (n or NAN) > 1 then " ×" .. S(n) else "")
		end
	)
	return { [0] = if LEN(t) ~= 0 then "Tags: " .. Js.join(t, ", ") else "No tags left" }
end
M.rows = rows
do
	local x, z
	do
		local _9 = WILD.lodge
		x = _9[0]
		z = _9[1]
	end
	local y = heightAt(x, z)
	local b = Builder.new()
	local yaw = -math.pi / 2
	for i = 0, 8 do
		b:box(({ [0] = 0x9a6238, 0x8a5530 })[math.fmod(i, 2)], x, y + 0.25 + i * 0.32, z, 7, 0.33, 9)
	end
	b:prism(0x4d7a4a, { [0] = { [0] = -5.6, 0 }, { [0] = 0, 2.7 }, { [0] = 5.6, 0 } }, 8.4, x, y + 3.1, z)
		:box(0x8a5530, x, y + 0.12, z, 7.6, 0.5, 9.6)
		:box(PAL.wood, x - 4.8, y + 0.16, z, 2.6, 0.24, 9)
		:box(PAL.dark, x - 3.52, y + 1.3, z, 0.06, 2.1, 1.1)
		:box(PAL.glass, x - 3.53, y + 1.7, z - 2.7, 0.06, 1, 1.4)
		:box(PAL.glass, x - 3.53, y + 1.7, z + 2.7, 0.06, 1, 1.4)
		:box(0x8d8a94, x + 1.6, y + 4.8, z + 2.4, 1, 3.4, 1)
	for _, s in OF({ [0] = -4, 4 }) do
		b:rod(PAL.wood, x - 5.9, y, z + s, x - 5.9, y + 3.1, z + s, 0.1)
	end
	b:box(PAL.wood, x - 5.9, y + 3.05, z, 0.2, 0.2, 9)
	W.addBox(x, z, 3.5, 4.5, y - 2, y + 5)
	local s = sign("HUNTING LODGE", 5.4, 1.1, "#4d7a4a", "map")
	s.position:set(x - 6.05, y + 3.5, z)
	s.rotation.y = yaw
	scene:add(s)
	for _, _10 in OF({ [0] = { [0] = 0.32, 0 }, { [0] = 0.24, -0 } }) do
		local r = _10[0]
		local dz = _10[1]
		for _, e in OF({ [0] = -1, 1 }) do
			b:rod(0xe9d7b0, x - 3.6, y + 2.75, z + e * 0.08, x - 3.75, y + 2.95 + r * 0.6, z + e * r, 0.03, 5)
				:rod(0xe9d7b0, x - 3.75, y + 2.95 + r * 0.6, z + e * r, x - 3.7, y + 3.2 + r * 0.6, z + e * r * 0.8 + dz, 0.024, 5)
		end
	end
	local bx = x - 7.4
	local bz = z - 6
	b:rod(PAL.wood, bx, heightAt(bx, bz) - 0.2, bz, bx, heightAt(bx, bz) + 3, bz, 0.07):cyl(PAL.steel, bx, heightAt(bx, bz) + 3, bz, 0.05, 0.1)
	H.sock = { [0] = bx, heightAt(bx, bz) + 2.95, bz }
	scene:add(b:mesh(matS, "map"))
	Js.push(people, { st = -1, x = x - 5.2, z = z + 1.7, y = y + 0.28, yaw = -math.pi / 2, show = 1 })
	Js.push(spots, {
		x = x - 7,
		z = z,
		y = heightAt(x - 7, z),
		r = 5,
		label = "Hunting lodge",
		on = function()
			return not T(G.testing)
		end,
		go = function()
			local _11
			do
				if G.onLodge ~= nil then
					_11 = G.onLodge()
				end
			end
			return _11
		end,
	})
end
flag = Builder.new():cone(0xff6a13, 0, 0, 0.6, 0.2, 1.2, 8, math.pi / 2, 0, 0):mesh()
flag.castShadow = false
flag.position:set(Js.unpack(H.sock))
scene:add(flag)
hiker = { st = -1, x = 0, z = 0, y = 0, yaw = 0, show = 1, hide = true }
Js.push(people, hiker)
hk = 0
G.huntTest = testTick
Js.push(extra, function(dt, eye)
	local on = G.mode == "hunt"
	H.on = on and not T(G.testing)
	if not on and T(vest.visible) then
		fig.lift = 0
	end
	cap.visible = on
	vest.visible = on
	tracks()
	draw()
	if hyp(P.x - H.sock[0], P.z - H.sock[2]) < 300 then
		windAt(H.sock[0], H.sock[1], H.sock[2], w)
		flag.rotation:set(clamp(0.8 - w.s * 0.2, 0, 0.8), w.a + sin(G.t * 4) * 0.1, 0, "YXZ")
	end
	H.marks = {}
	if T(H.on) then
		for _, q in OF(animals()) do
			if T(q.gone) then
				continue
			end
			local d = hyp(q.x - P.x, q.z - P.z)
			local y = q.y + (q.S.H * 1.75 + 0.3) * q.size
			if q.st == "down" then
				Js.push(H.marks, { t = "Tag", x = q.x, y = q.y + q.S.hw * 2 + 0.4, z = q.z, cls = "hit good" })
			elseif d < 130 and (q.aw or NAN) > 0.38 then
				Js.push(H.marks, { t = if q.st == "flee" then "!" else "?", x = q.x, y = y, z = q.z, cls = if q.st == "flee" then "hit" else "hit good" })
			end
			if T(B.view) and B.st == "draw" and has("hunt", "vital") and d < 80 and q.st ~= "down" and q.st ~= "flee" then
				Js.push(H.marks, { t = "", x = q.x + sin(q.yaw) * q.S.vit[1] * q.size, y = q.y + q.S.vit[0] * q.size, z = q.z + cos(q.yaw) * q.S.vit[1] * q.size, cls = "vit" })
			end
		end
	end
end)
cov = 0
cv = false
return M
