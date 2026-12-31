--!nocheck
-- Fishing
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local LEN, OF, T, HYP, NAN, S = Js.LEN, Js.OF, Js.T, Js.HYP, Js.NAN, Js.S
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_skills = require(Web.Skills)
local W_wind = require(Web.Wind)
local W_play = require(Web.Player)
local W_sky = require(Web.Games.Sky)
local G, PAL, K, clamp, damp, THREE, lerp, scene = W_play.G, W_core.PAL, W_skills.k, W_core.clamp, W_core.damp, W_core.THREE, W_core.lerp, W_play.scene
local Builder, save, has, fig, gain, rider, puff, matDS = W_core.Builder, W_skills.save, W_skills.has, W_play.fig, W_skills.gain, W_play.rider, W_play.puff, W_core.matDS
local addV, dampAngle, wrap, MODES, stow, air, windAt, wear = W_play.addV, W_core.dampAngle, W_core.wrap, W_play.MODES, W_sky.stow, W_wind.air, W_wind.windAt, W_play.wear
local leave, BAG, face, foot, hitCars, mat, sign, sstep = W_play.leave, W_sky.BAG, W_sky.face, W_play.foot, W_play.hitCars, W_core.mat, W_core.sign, W_core.sstep
local rng, LIGHT, WATER, vehicles, board, people, strand, extra = W_core.rng, W_play.LIGHT, W_play.WATER, W_play.vehicles, W_play.board, W_play.people, W_sky.strand, W_sky.extra
local M = {}
local F, P, sin, SEA, D, I, cos, PIER, w, heightAt, tip, groundAt
local q1, rod, loot, caught, R, deepAt, lineIn, BASE, V3, swell, deep, fishI
local hole, addBox, motorboat, whale, bubI, floatSync, airMax, bobM, collide, sailboat, bubble, dockExit
local dark, kindAt, hull, pick, fishG, NF, fishes, bubs, edgeT, edge, S_, tank
local mask, swimOut, FISH, fishWater, _m, _q, _p, _s, addCyl, submarine, chestG, lootLeft
local pinged, turtles, bi, noGo, diveLimit, fins, startFish, choose, tele, crew, _e, WRECK
local RUIN, lootDots, WHERE, settle, seaTick
function hull(B, col, trim, S_)
	local L, C, Kq, m, a
	L = function(s)
		return { [0] = s[1], s[3], s[0] }
	end
	C = function(s)
		return { [0] = s[1] * 0.82, lerp(s[2], s[3], 0.42), s[0] }
	end
	Kq = function(s)
		return { [0] = 0, s[2], s[0] }
	end
	m = function(p)
		return { [0] = -p[0], p[1], p[2] }
	end
	for i = 0, LEN(S_) - 1 - 1 do
		local a = S_[i]
		local b = S_[i + 1]
		B:quad(L(a), L(b), C(b), C(a), col):quad(C(a), C(b), Kq(b), Kq(a), trim):quad(m(L(b)), m(L(a)), m(C(a)), m(C(b)), col):quad(m(C(b)), m(C(a)), Kq(a), Kq(b), trim)
		B:quad({ [0] = a[1] * 0.9, a[3] - 0.22, a[0] }, m({ [0] = a[1] * 0.9, a[3] - 0.22, a[0] }), m({ [0] = b[1] * 0.9, b[3] - 0.22, b[0] }), { [0] = b[1] * 0.9, b[3] - 0.22, b[0] }, PAL.wood)
		for _, s in OF({ [0] = 1, -1 }) do
			B:rod(PAL.white, s * a[1], a[3], a[0], s * b[1], b[3], b[0], 0.06)
		end
	end
	a = S_[0]
	B:quad(m(L(a)), L(a), C(a), m(C(a)), col):tri(m(C(a)), C(a), Kq(a), trim)
	return B
end
function motorboat(c, t)
	local B
	B = hull(
		Builder.new(),
		c,
		t,
		{ [0] = { [0] = -3, 1.15, -0.35, 0.75 }, { [0] = -1, 1.25, -0.45, 0.8 }, { [0] = 1.2, 1.15, -0.42, 0.95 }, { [0] = 2.6, 0.65, -0.2, 1.12 }, { [0] = 3.4, 0.04, 0.35, 1.25 } }
	)
	B:quad({ [0] = 1.05, 1, 1.25 }, { [0] = -1.05, 1, 1.25 }, { [0] = -0.6, 1.14, 2.6 }, { [0] = 0.6, 1.14, 2.6 }, PAL.white)
		:tri({ [0] = 0.6, 1.14, 2.6 }, { [0] = -0.6, 1.14, 2.6 }, { [0] = 0, 1.24, 3.35 }, PAL.white)
		:quad({ [0] = 0.95, 1, 1.25 }, { [0] = 0.8, 1.62, 0.85 }, { [0] = -0.8, 1.62, 0.85 }, { [0] = -0.95, 1, 1.25 }, PAL.glass)
		:quad({ [0] = -0.95, 1, 1.25 }, { [0] = -0.8, 1.62, 0.85 }, { [0] = 0.8, 1.62, 0.85 }, { [0] = 0.95, 1, 1.25 }, PAL.glass)
		:box(PAL.dark, 0.35, 1, 0.7, 0.7, 0.5, 0.3)
		:box(PAL.cream, 0.35, 0.8, -0.35, 0.7, 0.35, 0.6)
		:box(PAL.cream, 0.35, 1.15, -0.65, 0.7, 0.5, 0.14)
		:box(PAL.cream, 0, 0.75, -2, 1.9, 0.35, 0.6)
		:box(PAL.dark, 0, 1.05, -3.2, 0.5, 0.75, 0.5)
		:box(t, 0, 1.45, -3.2, 0.55, 0.2, 0.6)
		:box(PAL.dark, 0, 0.2, -3.3, 0.16, 1.3, 0.3)
		:cyl(PAL.steel, 0.35, 1.2, 0.5, 0.17, 0.04, 1.1, 0, 0, 12)
	return { g = B:mesh(matDS) }
end
function sailboat(c, a, b)
	local B, g, main, jib, N, rig, jb
	B = hull(
		Builder.new(),
		c,
		PAL.white,
		{ [0] = { [0] = -3.6, 0.95, -0.2, 0.85 }, { [0] = -1.6, 1.25, -0.5, 0.85 }, { [0] = 0.8, 1.25, -0.55, 0.95 }, { [0] = 2.8, 0.75, -0.3, 1.12 }, { [0] = 4.1, 0.04, 0.35, 1.3 } }
	)
	B:box(PAL.white, 0, 1.15, 0.9, 1.5, 0.55, 2.2)
		:box(PAL.glass, 0.76, 1.2, 0.9, 0.03, 0.22, 1.5)
		:box(PAL.glass, -0.76, 1.2, 0.9, 0.03, 0.22, 1.5)
		:box(PAL.white, 0, -1.1, 0, 0.12, 1.4, 1.2)
		:box(PAL.wood, 0, 0.3, -3.75, 0.1, 1.5, 0.4)
		:rod(PAL.wood, 0, 1.05, -3.6, 0, 1.2, -2.5, 0.04)
		:cyl(PAL.steel, 0, 5.6, 1.1, 0.07, 9.4)
		:rod(PAL.dark, 0, 10.1, 1.1, 0, 1.3, 4, 0.012)
		:rod(PAL.dark, 0, 10.1, 1.1, 0, 0.9, -3.5, 0.012)
		:rod(PAL.dark, 0, 8.6, 1.1, 1.2, 0.9, 0.9, 0.012)
		:rod(PAL.dark, 0, 8.6, 1.1, -1.2, 0.9, 0.9, 0.012)
	g = THREE.Group.new()
	g:add(B:mesh(matDS))
	main = Builder.new()
	jib = Builder.new()
	N = 6
	for i = 0, N - 1e-6 do
		local u = i / N
		local v = (i + 1) / N
		local e = function(t)
			return 3.9 * (1 - t) + 0.15
		end
		local y = function(t)
			return 0.35 + t * 7.6
		end
		local bl = function(t)
			return 0.55 * sin(math.min(1, t * 1.15 + 0.12) * math.pi) * (1 - t * 0.3)
		end
		local q = if math.fmod(i, 2) ~= 0 then a else b
		for j = 0, 2 do
			local p = j / 3
			local r = (j + 1) / 3
			local pt = function(s, t)
				return { [0] = bl(t) * sin(s * math.pi * 0.92), y(t), -s * e(t) }
			end
			main:quad(pt(p, u), pt(r, u), pt(r, v), pt(p, v), q)
		end
		local J = function(s, t)
			return { [0] = 0.35 * sin(s * math.pi) * (1 - t), 0.4 + t * 6.9, lerp(2.7, 0.15, t) - s * 2.5 * (1 - t) }
		end
		for j = 0, 2 do
			jib:quad(J(j / 3, u), J((j + 1) / 3, u), J((j + 1) / 3, v), J(j / 3, v), if math.fmod(i, 2) ~= 0 then b else PAL.white)
		end
	end
	main:rod(PAL.steel, 0, 0.28, 0, 0, 0.28, -4, 0.05)
	rig = THREE.Group.new()
	jb = jib:mesh(matDS)
	rig:add(main:mesh(matDS))
	rig.position:set(0, 1.5, 1.1)
	jb.position:set(0, 1.1, 1.25)
	g:add(rig, jb)
	return { g = g, rig = rig, jib = jb }
end
function submarine(c)
	local B, g, prop
	B = Builder.new()
		:loft(
			c,
			{ [0] = { [0] = -4.6, 0.12, 0.12, 0 }, { [0] = -3.4, 0.8, 0.8, 0 }, { [0] = -1.8, 1.25, 1.3, 0 }, { [0] = 0.8, 1.35, 1.4, 0 }, { [0] = 2.6, 1.15, 1.2, 0 }, { [0] = 3.4, 0.95, 1, 0 } },
			14
		)
		:loft(PAL.glass, { [0] = { [0] = 3.38, 0.92, 0.97, 0 }, { [0] = 4, 0.7, 0.75, 0 }, { [0] = 4.35, 0.3, 0.3, 0 } }, 14)
		:loft(PAL.cream, { [0] = { [0] = -1.6, 1.29, 0.34, -0.1 }, { [0] = 2.2, 1.24, 0.32, -0.1 } }, 14)
		:prism(c, { [0] = { [0] = -0.9, 1.1 }, { [0] = -0.7, 2.5, 0.8 }, { [0] = 0.7, 2.5, 0.8 }, { [0] = 1.1, 1.1 } }, 1.1)
		:cyl(PAL.dark, 0, 2.56, 0, 0.38, 0.1)
		:rod(PAL.steel, 0.25, 2.5, 0.35, 0.25, 3.5, 0.35, 0.05)
		:box(PAL.steel, 0.25, 3.5, 0.45, 0.14, 0.14, 0.3)
		:box(PAL.mustard, 0, 0, -3.5, 3.4, 0.1, 0.9)
		:box(PAL.mustard, 0, 0.1, -3.5, 0.1, 3, 0.9)
		:box(PAL.mustard, 0, 0.2, 1.8, 3.5, 0.1, 0.7)
	for _, s in OF({ [0] = 1, -1 }) do
		for i = 0, 2 do
			B:cyl(PAL.dark, s * 1.33, 0.5, -0.9 + i * 1.1, 0.3, 0.14, 0, 0, math.pi / 2, 12):cyl(PAL.glass, s * 1.37, 0.5, -0.9 + i * 1.1, 0.22, 0.14, 0, 0, math.pi / 2, 12)
		end
		B:cyl(PAL.dark, s * 0.9, -0.75, 3.1, 0.22, 0.4, math.pi / 2, 0, 0, 10)
			:cyl(PAL.line, s * 0.9, -0.75, 3.32, 0.19, 0.06, math.pi / 2, 0, 0, 10)
			:rod(PAL.steel, s * 0.5, -1.2, 2.2, s * 0.5, -1.35, 4, 0.06)
			:rod(PAL.steel, s * 0.5, -1.35, 4, s * 0.25, -1.3, 4.6, 0.05)
	end
	g = THREE.Group.new()
	prop = Builder.new():box(PAL.steel, 0, 0, 0, 1.6, 0.28, 0.06):box(PAL.steel, 0, 0, 0, 0.28, 1.6, 0.06):cone(PAL.dark, 0, 0, -0.12, 0.16, 0.3, 8, -math.pi / 2, 0, 0):mesh()
	prop.position.z = -4.7
	g:add(B:mesh(), prop)
	return { g = g, prop = prop }
end
function pick(range, skill)
	for _, t in OF(loot) do
		if not T(save.loot[t.id]) and HYP(P.x - t.x, P.y - t.y - 0.6, P.z - t.z) < (range or NAN) then
			save.loot[t.id] = 1
			t.m.visible = false
			G.dirty = true
			G.big("Treasure!", "$120 inside. " .. S(LEN(loot) - lootLeft()) .. " of " .. S(LEN(loot)) .. " chests found.")
			G.sfx("win")
			bubble(t.x, t.y + 1, t.z, 14)
			gain(skill, 45)
			do
				if G.pay ~= nil then
					G.pay(120)
				end
			end
		end
	end
end
M.pick = pick
function bubble(x, y, z, n, s)
	if n == nil then
		n = 1
	end
	if s == nil then
		s = 0.042
	end
	do
		for i = 0, n - 1e-6 do
			do
				local _1 = bi
				bi += 1
				Js.Object.assign(
					bubs[math.fmod(_1, 60)],
					{ x = x + (math.random() - 0.5) * 0.5, y = y, z = z + (math.random() - 0.5) * 0.5, l = 3, s = s * (0.5 + math.random()), p = math.random() * 6 }
				)
			end
		end
	end
end
M.bubble = bubble
function floatSync(v, dt)
	local g, amp
	g = v.obj.g
	amp = air.power
	v.y = SEA + swell(v.x, v.z)
	g.position:set(v.x, v.y, v.z)
	g.rotation:set(-(if v.pitch ~= nil then v.pitch else 0) + sin(G.t * 1.1 + v.x * 0.1) * 0.022 * amp, v.yaw, (if v.roll ~= nil then v.roll else 0) + sin(G.t * 0.9 + v.z * 0.13) * 0.03 * amp)
	if v.type == "sail" then
		if v.boom == nil then
			v.boom = 0.2
		end
		v.obj.rig.rotation.y = v.boom
		v.obj.rig.scale:set(if (v.boom or NAN) > 0 then -1 else 1, if v.up ~= nil then v.up else 0, 1)
		v.obj.jib.rotation.y = v.boom * 0.4
		v.obj.jib.scale:set(if (v.boom or NAN) > 0 then -1 else 1, math.max(0.001, if v.up ~= nil then v.up else 0), 1)
		v.obj.jib.visible = (if v.up ~= nil then v.up else 0) > 0.05
		v.obj.rig.scale.y = math.max(0.06, if v.up ~= nil then v.up else 0)
	end
end
function edge(v)
	local m
	m = 1555
	if math.abs(v.x) > m or math.abs(v.z) > m then
		v.x = clamp(v.x, -m, m)
		v.z = clamp(v.z, -m, m)
		v.v *= 0.9
		edgeT -= 0.016
		if edgeT < 0 then
			edgeT = 6
			G.say("Open ocean out there. Turn back toward the island.")
		end
	end
end
function swimOut(v)
	v.v = 0
	leave()
	wear(nil)
	G.mode = "dive"
	BAG.dive.start()
	fig.pack.visible = false
	D.under = true
	P:set(v.x + cos(v.yaw) * 2.8, math.min(v.y, SEA - 1.2), v.z - sin(v.yaw) * 2.8)
	G.ground = false
	G.sfx("splash")
	G.say("Hold Down to dive.")
end
function startFish(v)
	leave()
	wear(nil)
	G.mode = "fish"
	F.st = "idle"
	F.boat = v
	G.say("Hold Cast and let go to throw.")
end
M.startFish = startFish
function choose(where)
	local L, wt, r
	if math.random() < 0.1 and not has("fish", "junk") and not T(G.testing) then
		return { junk = true, name = ({ [0] = "An old boot", "A rusty can", "Somebody’s hat", "A clump of weed" })[math.floor(math.random() * 4)], str = 0.12, kg = 1 }
	end
	L = Js.filter(Js.Object.entries(FISH), function(f)
		return f[1][1] == where
	end)
	wt = function(f)
		return if (f[1][6] or NAN) < 1 then f[1][6] * K("fish", "rare", 3) else f[1][6]
	end
	r = math.random() * Js.reduce(L, function(a, f)
		return a + wt(f)
	end, 0)
	do
		for _, f in OF(L) do
			r -= wt(f)
			do
				if r <= 0 then
					local name, lo, hi, min, str, col
					do
						local _2 = f[1]
						name = _2[0]
						lo = _2[2]
						hi = _2[3]
						min = _2[4]
						str = _2[5]
						col = _2[7]
					end
					local cm = math.floor(math.min(hi * 1.2, lo + (hi - lo) * math.random() ^ 1.45 * K("fish", "big", 1.2)) + 0.5)
					return {
						id = f[0],
						name = name,
						cm = cm,
						min = min,
						col = col,
						str = str * lerp(0.6, 1.15, (cm - lo) / (hi - lo)),
						kg = Js.num(Js.toFixed(0.0000105 * cm ^ 3, if cm < 60 then 2 else 1)),
					}
				end
			end
		end
	end
end
function settle(f, keep)
	local small, L, best, v
	small = (f.cm or NAN) < (f.min or NAN)
	do
		if save.log[f.id] == nil then
			save.log[f.id] = { n = 0, cm = 0, kg = 0 }
		end
		L = save.log[f.id]
	end
	L.n += 1
	best = (f.cm or NAN) > (L.cm or NAN)
	if best then
		L.cm = f.cm
		L.kg = f.kg
	end
	G.dirty = true
	v = 7 + f.kg ^ 0.45 * 5 + (if (FISH[f.id][6] or NAN) < 1 then 30 else 0) + (if L.n == 1 then 12 else 0)
	if T(keep) and small then
		save.stat.warn = (if save.stat.warn ~= nil then save.stat.warn else 0) + 1
		local n = save.stat.warn
		if not T(G.testing) then
			do
				if G.pay ~= nil then
					G.pay(-15)
				end
			end
		end
		G.sfx("bad")
		gain("fish", 1)
		if n >= 3 and not T(G.testing) then
			save.stat.warn = 0
			save.lic.fish = false
			stow()
			G.big("Licence suspended", "Three undersized fish kept. Take the fishing test again.")
			return false
		end
		G.say(if T(G.testing) then "Too small to keep." else "Undersized: $15 fine, and warning " .. S(n) .. " of 3 on your licence.")
		return false
	end
	gain("fish", if small then v * 0.8 else if T(keep) then v else v * 1.15)
	G.say(if small then "Released. Good fishing." else if T(keep) then S(f.name) .. ", " .. S(f.kg) .. " kg, in the bag." else "Released to grow bigger.")
	if best and (L.n or NAN) > 1 then
		G.say("New record " .. Js.toLowerCase(f.name) .. ": " .. S(f.cm) .. " cm")
	end
	return true
end
M.settle = settle
function seaTick(dt, cam, view, setFade)
	local below, on, sc, out
	for _, v in OF(vehicles) do
		if T(v.spec.draft) and v ~= G.veh then
			if v.type == "sail" then
				v.up = damp(if v.up ~= nil then v.up else 0, 0, 2, dt)
				v.boom = damp(if v.boom ~= nil then v.boom else 0.2, 0.1, 2, dt)
			end
			v.pitch = damp(v.pitch, 0, 1, dt)
			v.roll = damp(v.roll, 0, 1, dt)
			floatSync(v, dt)
		end
	end
	do
		for _, c in OF(crew) do
			c.a += c.d * dt * 4.5 / c.r
			local x = c.x + sin(c.a) * c.r
			local z = c.z + cos(c.a) * c.r
			local yaw = c.a + c.d * math.pi / 2
			windAt(x, 9, z, w)
			local side
			do
				local _3 = math.sign(wrap(yaw - w.a - math.pi))
				side = if _3 ~= 0 then _3 else 1
			end
			local off = math.abs(wrap(yaw - w.a - math.pi))
			c.b = damp(if c.b ~= nil then c.b else 0, clamp(off / 2, 0.15, 1.2) * side, 1.5, dt)
			c.m.g.position:set(x, SEA + swell(x, z), z)
			c.m.g.rotation:set(sin(G.t + c.a) * 0.03, yaw, side * sin(off) * w.s * 0.035)
			c.m.rig.rotation.y = c.b
			c.m.rig.scale.x = if (c.b or NAN) > 0 then -1 else 1
			c.m.jib.rotation.y = c.b * 0.4
			c.m.jib.scale.x = if (c.b or NAN) > 0 then -1 else 1
		end
	end
	do
		local a = G.t * 0.024
		local r = 190
		local x = 60 + sin(a) * r * 1.9
		local z = 1440 + cos(a) * r * 0.42
		local b = sin(G.t * 0.13)
		local y = if b > 0.82 then lerp(-9, SEA - 1.1, sstep(0.82, 0.97, b)) else -13 - 5 * sin(G.t * 0.09)
		local yaw = math.atan2(cos(a) * r * 1.9, -sin(a) * r * 0.42)
		whale.position:set(x, math.max(y, heightAt(x, z) + 4), z)
		whale.rotation:set(-cos(G.t * 0.13) * 0.12 + sin(G.t * 0.9) * 0.05, yaw, sin(G.t * 0.5) * 0.04)
		if b > 0.96 and math.random() < 0.5 then
			puff(x + sin(yaw) * 5, SEA + 1.2, z + cos(yaw) * 5, 2, 5, 0.35, 0xeafaff)
		end
	end
	below = view.position.y < SEA
	if below ~= (dark >= 0) then
		deep.visible = below
		Js.forEach(W_world.seabed, function(m)
			m.visible = below
		end)
		W_world.clouds.visible = not below
		W_world.sky.visible = W_world.clouds.visible
		if not below then
			scene.fog.color:set(PAL.haze)
			scene.fog.near = 700
			scene.fog.far = 3000
			scene.background = nil
			setFade(90, 520)
			dark = -1
		else
			scene.background = THREE.Color.new()
		end
	end
	if below then
		local d = clamp((SEA - view.position.y) / 55)
		local far = lerp(64, 40, d) * (if G.mode == "dive" then K("dive", "torch", 1.5) else 1.25 * K("sub", "lamp", 1.5))
		dark = d
		scene.fog.color:setRGB(lerp(0.2, 0.035, d), lerp(0.66, 0.17, d), lerp(0.74, 0.32, d))
		scene.background:copy(scene.fog.color)
		scene.fog.near = 2
		scene.fog.far = far
		setFade(far * 0.3, far * 0.85)
		local friend = if G.mode == "dive" then has("dive", "friend") else if has("sub", "quiet") then nil else false
		Js.forEach(fishes, function(f, i)
			f.a += f.v * dt
			local x = f.cx + cos(f.a) * f.r
			local z = f.cz + sin(f.a) * f.r
			local y = math.min(heightAt(x, z) + f.h + sin(G.t * 0.7 + f.ph) * 0.5, SEA - 0.8)
			local dx = x + f.dx - P.x
			local dy = y + f.dy - P.y
			local dz = z + f.dz - P.z
			local r = HYP(dx, dy, dz)
			local R0 = if T(friend) then 14 else 5.5
			local push = if friend == nil then 0 else if r < R0 then if T(friend) then if r > 2 then -1.7 else 1.2 else (R0 - r) * 1.6 else 0
			f.dx = damp(f.dx + dx / (if r ~= 0 then r else 1) * push * dt, 0, 0.35, dt)
			f.dy = damp(f.dy + dy / (if r ~= 0 then r else 1) * push * dt, 0, 0.35, dt)
			f.dz = damp(f.dz + dz / (if r ~= 0 then r else 1) * push * dt, 0, 0.35, dt)
			local yaw = math.atan2(-sin(f.a) * f.v, cos(f.a) * f.v) + sin(G.t * 9 + f.ph) * 0.16
			fishI:setMatrixAt(i, _m:compose(_p:set(x + f.dx, y + f.dy, z + f.dz), _q:setFromEuler(_e:set(0, yaw, 0)), _s:setScalar(f.k)))
		end)
		fishI.instanceMatrix.needsUpdate = true
		for _, t in OF(turtles) do
			t.a += dt * 0.05
			local x = t.x + cos(t.a) * t.r
			local z = t.z + sin(t.a) * t.r
			t.g.position:set(x, math.min(heightAt(x, z) + 4 + sin(G.t * 0.3 + t.r) * 1.5, SEA - 1.2), z)
			t.g.rotation:set(sin(G.t * 0.5) * 0.1, -t.a, sin(G.t * 0.7) * 0.1)
			Js.forEach(t.fl, function(f, i)
				f.rotation.z = (if T(i) then -1 else 1) * sin(G.t * 1.9 + t.r) * 0.5
			end)
		end
	end
	Js.forEach(loot, function(t)
		t.m.visible = not T(save.loot[t.id])
	end)
	Js.forEach(bubs, function(b, i)
		if (b.l or NAN) > 0 then
			b.l -= dt
			b.y += 1.7 * dt
			b.x += sin(G.t * 5 + b.p) * 0.25 * dt
			if b.y > SEA then
				b.l = 0
			end
		end
		bubI:setMatrixAt(
			i,
			_m:compose(_p:set(if b.x ~= nil then b.x else 0, if b.y ~= nil then b.y else -90, if b.z ~= nil then b.z else 0), _q:identity(), _s:setScalar(if (b.l or NAN) > 0 then b.s else 0))
		)
	end)
	bubI.instanceMatrix.needsUpdate = true
	on = G.mode
	sc = on == "dive"
	mask.visible = sc
	tank.visible = sc
	Js.forEach(fins, function(f)
		f.visible = sc
	end)
	rod.visible = on == "fish"
	out = on == "fish" and F.st ~= "idle" and F.st ~= "charge"
	bobM.visible = out and F.st ~= "fight"
	bobM.position:copy(F.bob)
	hole.visible = out and F.ice
	if T(hole.visible) then
		hole.position:set(F.to[0], BASE + 0.13, F.to[2])
	end
	caught.visible = out and F.st == "fight" and not T(F.ice) and not T(F.fish.junk)
	if T(caught.visible) then
		caught.position:copy(F.bob)
		caught.scale:setScalar(clamp(F.fish.cm / 80, 0.4, 2.6))
		caught.rotation:set(0, math.atan2(P.x - F.bob.x, P.z - F.bob.z) + sin(G.t * 16) * 0.35, 0)
	end
end
M.seaTick = seaTick
do
	groundAt = W_world.groundAt
	heightAt = W_world.heightAt
	kindAt = W_world.kindAt
	collide = W_world.collide
	addBox = W_world.addBox
	addCyl = W_world.addCyl
	SEA = W_world.SEA
	BASE = W_world.BASE
end
sin = Js.Math.sin
cos = Js.Math.cos
V3 = THREE.Vector3
P = G.p
I = G.inp
w = {}
R = rng(314)
PIER = { x = 300, z0 = 1064, z1 = 1200, y = SEA + 1.7 }
M.PIER = PIER
deepAt = function(x, z)
	return SEA - heightAt(x, z)
end
M.deepAt = deepAt
swell = function(x, z)
	return (sin(x * 0.06 + G.t * 1.1) + sin(z * 0.075 - G.t * 0.9)) * 0.1 * (0.4 + air.s * air.power / 8)
end
M.swell = swell
do
	local B = Builder.new()
	local y = PIER.y
	local x = PIER.x
	local L = PIER.z1 - PIER.z0
	local mz = (PIER.z0 + PIER.z1) / 2
	addBox(x, mz, 2.5, L / 2, y - 0.5, y)
	addBox(x, PIER.z1 - 5, 14, 5, y - 0.5, y)
	for i = 0, L / 1.5 - 1e-6 do
		B:box(if math.fmod(i, 2) ~= 0 then 0xb98050 else 0xc99160, x, y - 0.1, PIER.z0 + 0.75 + i * 1.5, 5, 0.2, 1.42)
	end
	for i = 0, 17 do
		for _, s in OF({ [0] = -1, 1 }) do
			if math.abs(i - 8.5) * 1.5 + 0.75 > 2.4 or true then
				B:box(if math.fmod(i + Js.num(s > 0), 2) ~= 0 then 0xb98050 else 0xc99160, x + (i - 8.5) * 1.55, y - 0.12, PIER.z1 - 5, 1.46, 0.2, 10)
			end
		end
	end
	for z = PIER.z0 + 8, PIER.z1 - 1e-6, 11 do
		for _, s in OF({ [0] = -1, 1 }) do
			B:cyl(PAL.wood, x + s * 2.4, y - 5.5, z, 0.2, 12.4, 0, 0, 0, 8):cyl(PAL.white, x + s * 2.4, y + 0.75, z, 0.22, 0.12, 0, 0, 0, 8)
		end
	end
	for _, s in OF({ [0] = -13.5, 13.5 }) do
		for _, z in OF({ [0] = PIER.z1 - 9.5, PIER.z1 - 0.5 }) do
			B:cyl(PAL.wood, x + s, y - 8, z, 0.22, 18, 0, 0, 0, 8)
		end
	end
	local hx = 322
	local hz = 1052
	local h = heightAt(hx, hz)
	B:box(PAL.blue, hx, h + 1.8, hz, 11, 4.6, 7)
		:prism(PAL.white, { [0] = { [0] = -4.4, 0 }, { [0] = 0, 2.8 }, { [0] = 4.4, 0 } }, 12, hx, h + 4, hz)
		:box(PAL.dark, hx - 1, h + 1.2, hz + 3.55, 1.4, 2.6, 0.12)
		:box(PAL.glass, hx + 3, h + 2, hz + 3.55, 2, 1.4, 0.12)
	addBox(hx, hz, 5.5, 3.5, h - 2, h + 5.6)
	local s = sign("HARBOUR", 6, 1.5, "#1f4fa3", "map")
	s.position:set(hx, h + 3.5, hz + 3.64)
	scene:add(s)
	G.harbour = { x = hx - 1, z = hz + 5.5, y = h }
	local lx = 420
	local lz = 1052
	local lh = heightAt(lx, lz)
	for i = 0, 4 do
		B:cyl(if math.fmod(i, 2) ~= 0 then PAL.white else PAL.red, lx, lh + 2.4 + i * 4.6, lz, 3.1 - i * 0.3, 4.7, 0, 0, 0, 14, 0.9)
	end
	B:cyl(PAL.dark, lx, lh + 24, lz, 2.7, 0.5, 0, 0, 0, 14):cyl(PAL.line, lx, lh + 25.4, lz, 1.3, 2.4, 0, 0, 0, 10):cone(PAL.red, lx, lh + 27.6, lz, 1.9, 2, 12)
	addCyl(lx, lz, 2.6, lh - 2, lh + 24.2)
	B:box(PAL.wood, -407, SEA + 1.45, 120, 20, 0.25, 3)
	addBox(-407, 120, 10, 1.5, SEA + 1, SEA + 1.6)
	for _, q in OF({ [0] = -400, -408, -416 }) do
		for _, u in OF({ [0] = -1.3, 1.3 }) do
			B:cyl(PAL.wood, q, SEA - 1.5, 120 + u, 0.15, 7, 0, 0, 0, 6)
		end
	end
	scene:add(B:mesh("map"))
end
deep = THREE.Group.new()
deep.visible = false
scene:add(deep)
WRECK = { x = 130, z = 1262 }
RUIN = { x = 330, z = 1462 }
M.WRECK = WRECK
M.RUIN = RUIN
chestG = Builder.new()
	:box(PAL.wood, 0, 0.35, 0, 1.3, 0.7, 0.85)
	:prism(PAL.wood, { [0] = { [0] = -0.42, 0 }, { [0] = -0.3, 0.3 }, { [0] = 0.3, 0.3 }, { [0] = 0.42, 0 } }, 1.3, 0, 0.72, 0)
	:box(PAL.mustard, 0, 0.55, 0, 1.36, 0.12, 0.9)
	:box(PAL.mustard, 0, 0.62, 0.45, 0.24, 0.3, 0.06)
	:box(PAL.mustard, -0.5, 0.5, 0, 0.12, 1.06, 0.9)
	:box(PAL.mustard, 0.5, 0.5, 0, 0.12, 1.06, 0.9)
	:build()
loot = Js.map({
	[0] = { [0] = 75, 1182 },
	{ [0] = 215, 1206 },
	{ [0] = 455, 1172 },
	{ [0] = -165, 1215 },
	{ [0] = 138, 1274 },
	{ [0] = 600, 1168 },
	{ [0] = -20, 1312 },
	{ [0] = 325, 1476 },
	{ [0] = 90, 1500 },
	{ [0] = -240, 1470 },
	{ [0] = 560, 1490 },
	{ [0] = -430, 420 },
	{ [0] = -352, -430 },
	{ [0] = -1390, 300 },
}, function(_4, i)
	local x = _4[0]
	local z = _4[1]
	local m = THREE.Mesh.new(chestG, mat)
	m.position:set(x, heightAt(x, z), z)
	m.rotation.y = i * 1.3
	return { id = "t" .. S(i), x = x, z = z, y = heightAt(x, z), m = m }
end)
M.loot = loot
lootLeft = function()
	return LEN(Js.filter(loot, function(t)
		return not T(save.loot[t.id])
	end))
end
M.lootLeft = lootLeft
pinged = function()
	return (G.t or NAN) < (if S_.ping ~= nil then S_.ping else -9)
end
M.pinged = pinged
lootDots = function()
	local a = if G.mode == "dive" and has("dive", "sense")
		then 160
		else if G.mode == "boat" and (G.veh and G.veh.type) == "boat" and has("boat", "finder") then 220 else if T(pinged()) then K("sub", "sonar", 420, 210) else 0
	return if T(a)
		then Js.filter(loot, function(t)
			return not T(save.loot[t.id]) and HYP(t.x - P.x, t.z - P.z) < a
		end)
		else {}
end
M.lootDots = lootDots
fishG = Builder.new()
	:loft(0xffffff, { [0] = { [0] = -0.42, 0.03, 0.06, 0 }, { [0] = -0.15, 0.1, 0.19, 0 }, { [0] = 0.15, 0.12, 0.22, 0 }, { [0] = 0.38, 0.08, 0.13, 0 }, { [0] = 0.5, 0.02, 0.03, 0 } }, 8)
	:tri({ [0] = 0, 0, -0.38 }, { [0] = 0, 0.24, -0.68 }, { [0] = 0, -0.24, -0.68 }, 0xffffff)
	:tri({ [0] = 0, 0.2, 0.1 }, { [0] = 0, 0.36, -0.12 }, { [0] = 0, 0.16, -0.18 }, 0xffffff)
	:box(PAL.ink, 0.085, 0.05, 0.32, 0.02, 0.06, 0.06)
	:box(PAL.ink, -0.085, 0.05, 0.32, 0.02, 0.06, 0.06)
	:build()
NF = 150
fishI = THREE.InstancedMesh.new(fishG, matDS, NF)
fishI.frustumCulled = false
deep:add(fishI)
fishes = {}
do
	local c = THREE.Color.new()
	local CC = { [0] = PAL.mustard, PAL.coral, PAL.blue, 0xffffff, PAL.teal, 0xff9fb0, PAL.plum }
	local sp = {
		[0] = { [0] = 60, 1175 },
		{ [0] = 230, 1200 },
		{ [0] = 420, 1180 },
		{ [0] = -150, 1212 },
		{ [0] = 130, 1262 },
		{ [0] = 570, 1160 },
		{ [0] = -20, 1310 },
		{ [0] = 330, 1455 },
		{ [0] = 90, 1490 },
		{ [0] = 300, 1230 },
	}
	for i = 0, NF - 1e-6 do
		local s = math.fmod(i, 10)
		local q = sp[s]
		Js.push(fishes, {
			cx = q[0],
			cz = q[1],
			r = 6 + R() * 13,
			a = R() * 6.3,
			v = (0.25 + R() * 0.25) * (if math.fmod(s, 2) ~= 0 then 1 else -1),
			h = 1.6 + R() * 6,
			ph = R() * 6,
			k = (if s == 7 or s == 8 then 1.9 else 1) * (0.8 + R() * 0.7),
			dx = 0,
			dy = 0,
			dz = 0,
		})
		fishI:setColorAt(i, c:set(CC[math.fmod(s, 7)]))
	end
end
whale = Builder.new()
	:loft(
		PAL.blue,
		{ [0] = { [0] = -9, 0.3, 0.25, 0.4 }, { [0] = -6, 0.9, 1, 0.3 }, { [0] = -2, 2.1, 2.2, 0 }, { [0] = 3, 2.4, 2.4, 0 }, { [0] = 6, 1.9, 1.8, -0.1 }, { [0] = 7.6, 0.8, 0.8, -0.2 } },
		14
	)
	:loft(PAL.cream, { [0] = { [0] = -1.5, 1.7, 1.5, -0.75 }, { [0] = 3, 2.05, 1.8, -0.7 }, { [0] = 6.4, 1.6, 1.2, -0.65 } }, 14)
	:box(PAL.blue, 0, 0.5, -9.6, 5.2, 0.22, 1.5)
	:box(PAL.blue, 2.9, -0.8, 2.6, 3, 0.2, 1.3, 0, 0.5, -0.35)
	:box(PAL.blue, -2.9, -0.8, 2.6, 3, 0.2, 1.3, 0, -0.5, 0.35)
	:box(PAL.ink, 1.95, 0.3, 5.2, 0.12, 0.25, 0.25)
	:box(PAL.ink, -1.95, 0.3, 5.2, 0.12, 0.25, 0.25)
	:mesh()
whale.rotation.order = "YXZ"
scene:add(whale)
turtles = Js.map({ [0] = 0, 1, 2 }, function(i)
	local g = THREE.Group.new()
	local b = Builder.new():ball(PAL.leaf, 0, 0, 0, 0.75, 0.38, 0.95, 2):ball(PAL.mustard, 0, -0.1, 0, 0.68, 0.28, 0.88, 2):ball(PAL.leaf2, 0, 0.05, 1.12, 0.24, 0.2, 0.28):mesh()
	local fl = Js.map({ [0] = 1, -1 }, function(s)
		local f = Builder.new():box(PAL.leaf2, s * 0.55, 0, 0, 1.1, 0.08, 0.42):mesh()
		f.position:set(s * 0.5, 0, 0.5)
		g:add(f)
		return f
	end)
	g:add(b)
	g.rotation.order = "YXZ"
	deep:add(g)
	return { g = g, fl = fl, x = ({ [0] = 40, 260, -120 })[i], z = ({ [0] = 1190, 1222, 1225 })[i], r = 26 + i * 8, a = i * 2 }
end)
bubs = Js.Array.from({ length = 60 }, function()
	return { l = 0 }
end)
bubI = THREE.InstancedMesh.new(THREE.IcosahedronGeometry.new(1, 1), THREE.MeshBasicMaterial.new({ color = 0xdff6fb }), 60)
bubI.frustumCulled = false
scene:add(bubI)
bi = 0
dockExit = function(v, out)
	if math.abs(v.v) > 2.5 then
		return G.say("Slow down first.")
	end
	v.v = 0
	for r = 1.8, 8.2 - 1e-6, 0.4 do
		for a = 0, 15 do
			local x = v.x + sin(a * 0.3927) * r
			local z = v.z + cos(a * 0.3927) * r
			local y = groundAt(x, z, SEA + 2.6)
			if y > SEA - 0.3 and y < SEA + 2.4 then
				return out(x, z, y)
			end
		end
	end
	leave()
	wear(nil)
	P:set(v.x + cos(v.yaw) * 2.6, SEA - 1.1, v.z - sin(v.yaw) * 2.6)
	G.ground = false
	G.sfx("splash")
	puff(P.x, SEA, P.z, 8, 2.5, 0.3, 0xd8f4f5)
end
Js.Object.assign(WATER, {
	boat = {
		name = "Motorboat",
		mode = "boat",
		rider = true,
		verb = "Drive motorboat",
		circ = { [0] = -1.8, 0, 1.8 },
		r = 1.05,
		reach = 5.2,
		cam = { [0] = 10, 3.6 },
		max = 20,
		acc = 5.2,
		draft = 0.8,
		build = motorboat,
		sync = floatSync,
		exit = dockExit,
		tall = 2,
		board = function()
			G.say("Push forward to go. Slow down near the pier.")
		end,
	},
	sail = {
		name = "Sailboat",
		mode = "boat",
		rider = true,
		verb = "Sail",
		circ = { [0] = -2.2, 0, 2.2 },
		r = 1.1,
		reach = 5.6,
		cam = { [0] = 15, 6.4 },
		draft = 1.5,
		sync = floatSync,
		exit = dockExit,
		tall = 9.6,
		board = function(v)
			v.want = 1
			G.say("Sail across the wind, not straight into it. The arrow shows where it’s blowing.")
		end,
	},
	sub = {
		name = "Submarine",
		mode = "sub",
		verb = "Drive submarine",
		circ = { [0] = -2.6, 0, 2.6 },
		r = 1.4,
		reach = 6.5,
		cam = { [0] = 14, 4.4 },
		max = 17,
		acc = 5.6,
		sync = function(v, dt)
			local g = v.obj.g
			g.position:set(v.x, v.y, v.z)
			g.rotation:set(-(if v.pitch ~= nil then v.pitch else 0), v.yaw, if v.roll ~= nil then v.roll else 0)
			v.obj.prop.rotation.z += (if v.v ~= nil then v.v else 0) * dt * 3
		end,
		exit = function(v, out)
			if math.abs(v.v) > 2 then
				return G.say("Stop first.")
			end
			if v.y > SEA - 1.6 then
				return dockExit(v, out)
			end
			if not T(save.lic.dive) then
				return G.say("Surface first. You need a diving licence to swim out down here.")
			end
			swimOut(v)
		end,
		board = function()
			G.say("Hold Down to dive. Sonar shows treasure nearby.")
		end,
	},
})
addV("boat", motorboat(PAL.coral, PAL.white), PIER.x + 5.4, 1140, 0, SEA)
addV("boat", motorboat(PAL.teal, PAL.cream), PIER.x - 5.4, 1152, math.pi, SEA)
addV("boat", motorboat(PAL.mustard, PAL.white), -418, 126, 0, SEA)
addV("sail", sailboat(PAL.blue, PAL.white, PAL.coral), PIER.x - 5.8, 1172, 0, SEA)
addV("sail", sailboat(PAL.brick, PAL.cream, PAL.mustard), PIER.x + 5.8, 1168, 0, SEA)
addV("sub", submarine(PAL.coral), PIER.x, 1206.5, math.pi / 2, SEA - 0.55)
noGo = function()
	return 40 - 9 * Js.num(has("sail", "point"))
end
M.noGo = noGo
MODES.boat = function(dt)
	local v = G.veh
	local s = v.spec
	local T_ = v.type
	local y = clamp(I.y + (if T(I.b.gas) then 1 else 0) - (if T(I.b.brake) then 1 else 0), -1, 1)
	windAt(v.x, SEA + (if T_ == "sail" then 7 else 2), v.z, w)
	local rate
	local grip = 2.6
	local heel = 0
	v.kind = 1
	v.wind = w.s
	do
		if T_ == "boat" then
			v.boost = (if v.boost ~= nil then v.boost else 0) - dt
			if T(I.hit.boost) and (v.boost or NAN) < -9 and has(T_, "boost") then
				v.boost = 3
				G.sfx("whoosh")
			end
			local bo = (v.boost or NAN) > 0
			local chop = clamp(w.s / 12) * clamp(v.v / 12) * K(T_, "wave", 0, 1)
			local max = s.max * K(T_, "top", 1.18) * (if bo then 1.35 else 1) * (1 - chop * 0.16)
			local a = if y > 0.08
				then (y * s.acc * K(T_, "pull", 1.25) + (if bo then 5 else 0)) * math.max(0, 1 - v.v / max)
				else if y < -0.08 then if (v.v or NAN) > 0.5 then 4.6 * y * K(T_, "brakes", 1.5) else if (v.v or NAN) > -3 then 2 * y else 0 else 0
			if (v.v or NAN) > max then
				a -= (v.v - max) * 0.8
			end
			a -= v.v * 0.14
			v.v += a * dt
			if math.abs(v.v) < 0.1 and math.abs(y) < 0.08 then
				v.v = 0
			end
			rate = -I.x * 1.05 * K(T_, "turn", 1.3) * clamp(math.abs(v.v) / 5, 0, 1) / (1 + math.abs(v.v) * 0.035) * math.sign(if T(v.v) then v.v else 1)
			v.pitch = damp(v.pitch, clamp(v.v / max) * 0.1 + math.max(0, y) * 0.05 * (if (v.v or NAN) < 8 then 1 else 0) + chop * sin(G.t * 5.5) * 0.05, 3, dt)
			heel = clamp(-rate * v.v * 0.035, -0.45, 0.45)
			if (v.v or NAN) > 6 and math.random() < 0.4 then
				puff(v.x + sin(v.yaw) * 1.2 + (math.random() - 0.5) * 2.4, SEA + 0.2, v.z + cos(v.yaw) * 1.2 + (math.random() - 0.5) * 2.4, 1, 2.2, 0.2, 0xeafaff)
			end
			gain(T_, dt * clamp(math.abs(v.v), 0, 24) * 0.034)
		else
			if T(I.hit.hoist) then
				v.want = if T(v.want) then 0 else 1
				G.sfx("whoosh")
			end
			v.up = damp(if v.up ~= nil then v.up else 0, if v.want ~= nil then v.want else 0, 2.4, dt)
			local off = math.abs(wrap(v.yaw - w.a - math.pi)) * 57.3
			local ng = noGo()
			local side
			do
				local _5 = math.sign(wrap(v.yaw - w.a - math.pi))
				side = if _5 ~= 0 then _5 else 1
			end
			v.off = off
			local f = if off < ng
				then 0
				else if off < 60
					then lerp(0.55, 0.92, (off - ng) / (60 - ng))
					else if off < 105 then lerp(0.92, 1.2, (off - 60) / 45) else if off < 140 then lerp(1.2, 1, (off - 105) / 35) else lerp(1, K("sail", "spin", 1.05, 0.72), (off - 140) / 40)
			local ws = math.max(w.s, K("sail", "light", 3.4, 0))
			v.irons = off < ng and (v.up or NAN) > 0.5
			local goal
			do
				local _8 = if f > 0 then 7.4 * clamp(f + 0.2) else 0
				local _7 = ws * f * 1.7
				local _6
				do
					if G.perk ~= nil then
						_6 = G.perk("sail")
					end
				end
				goal = math.max(_8, math.min(17, _7 * (if _6 ~= nil then _6 else 1) * K("sail", "cloth", 1.18))) * v.up
					+ (if (v.up or NAN) < 0.5 or T(v.irons) then y * 7 * K("sail", "oars", 1.35) else 0)
			end
			v.v = damp(v.v, goal, if T(v.irons) then K("sail", "tack", 0.1, 0.42) else if goal > (v.v or NAN) then 0.4 else 0.32, dt)
			rate = -I.x * 0.85 * clamp(0.35 + math.abs(v.v) / 4, 0, 1)
			grip = 3.4
			local boom = clamp((off - 10) / 2 / 57.3, 0.12, 1.35) * side
			v.boom = damp(if v.boom ~= nil then v.boom else 0.2, if off < ng then sin(G.t * 7) * 0.12 else boom, 3.2, dt)
			heel = side * clamp(sin(off / 57.3) * w.s * 0.052 * v.up * K("sail", "keel", 0.5), 0, 0.85)
			v.pitch = damp(v.pitch, sin(G.t * 1.6) * 0.03, 2, dt)
			do
				local _9 = math.abs(v.roll) > 0.74 and not has("sail", "keel")
				if _9 then
					v.tip = (if v.tip ~= nil then v.tip else 0) + dt
					_9 = v.tip > 2.2
				end
				if _9 then
					v.tip = 0
					v.v = 0
					v.want = 0
					v.up = 0
					v.roll = side * 1.5
					G.say("Capsized! She rights herself. Hoist the sail again when you’re ready.")
					G.sfx("splash")
					puff(v.x, SEA, v.z, 20, 5, 0.7, 0xd8f4f5)
					G.onHit(3, "hit")
				elseif math.abs(v.roll) < 0.7 then
					v.tip = 0
				end
			end
			if not T(v.irons) then
				gain(T_, dt * v.v * 0.062)
			end
		end
	end
	v.yaw += rate * dt
	v.mv = dampAngle(v.mv, v.yaw, grip, dt)
	v.roll = damp(v.roll, heel, 2.2, dt)
	local vx = sin(v.mv) * v.v + w.x * 0.05
	local vz = cos(v.mv) * v.v + w.z * 0.05
	local need = s.draft * K(T_, "shallow", 0.45)
	local nx = v.x + vx * dt
	local nz = v.z + vz * dt
	local bow = math.sign(if T(v.v) then v.v else 1) * 2.4
	local dn = math.min(deepAt(nx, nz), deepAt(nx + sin(v.yaw) * bow, nz + cos(v.yaw) * bow))
	local d0 = math.min(deepAt(v.x, v.z), deepAt(v.x + sin(v.yaw) * bow, v.z + cos(v.yaw) * bow))
	do
		if dn > need or dn > d0 then
			v.x = nx
			v.z = nz
		else
			if math.abs(v.v) > 1.5 then
				G.say("Run aground. Turn back to deeper water.")
				G.sfx("bump")
				G.shake = 0.2
				G.onHit(math.abs(v.v), "hit")
			end
			v.v *= -0.25
			local e = 3
			local gx = heightAt(v.x + e, v.z) - heightAt(v.x - e, v.z)
			local gz = heightAt(v.x, v.z + e) - heightAt(v.x, v.z - e)
			local l
			do
				local _10 = HYP(gx, gz)
				l = if _10 ~= 0 then _10 else 1
			end
			v.x -= gx / l * dt * 1.6
			v.z -= gz / l * dt * 1.6
		end
	end
	local q = q1:set(0, SEA, 0)
	for _, o in OF(s.circ) do
		q.x = v.x + sin(v.yaw) * o
		q.z = v.z + cos(v.yaw) * o
		local ax = q.x
		local az = q.z
		local h1 = collide(q, s.r, SEA, s.tall)
		local hx = h1 and h1.x
		local hz = h1 and h1.z
		local c = hitCars(q, s.r, v)
		if not T(h1) and not T(c) then
			continue
		end
		v.x += q.x - ax
		v.z += q.z - az
		local ux = if T(c) then c.x else hx
		local uz = if T(c) then c.z else hz
		local into = -(ux * sin(v.mv) + uz * cos(v.mv)) * v.v
		if into > 0.2 then
			v.v *= clamp(1 - into / math.abs(v.v) * 1.2 * K(T_, "bump", 0.5), -0.2, 1)
			if into > 1.2 then
				G.sfx("bump")
				G.shake = clamp(into * 0.04, 0.05, 0.4)
				G.onHit(into + 0.5, "hit")
			end
		end
	end
	edge(v)
	floatSync(v, dt)
	P:set(v.x, v.y, v.z)
	G.yaw = v.yaw
	local sail = T_ == "sail"
	local ox = if sail then 0.1 else 0.35
	local oz = if sail then -2.5 else -0.35
	fig.pose("sit", dt, {})
	rider.position:set(v.x + cos(v.yaw) * ox + sin(v.yaw) * oz, v.y + (if sail then 0.62 else 0.52), v.z - sin(v.yaw) * ox + cos(v.yaw) * oz)
	rider.rotation:set(-(if v.pitch ~= nil then v.pitch else 0), v.yaw, v.roll)
	if T(I.hit.rod) then
		if math.abs(v.v) > 1.2 then
			G.say("Stop the boat first.")
		else
			v.v = 0
			v.want = 0
			startFish(v)
		end
	end
	if T(I.hit.scuba) then
		if math.abs(v.v) > 1.5 then
			G.say("Stop the boat first.")
		else
			v.want = 0
			swimOut(v)
		end
	end
end
q1 = V3.new()
edgeT = 0
S_ = { ping = -9 }
M.S = S_
MODES.sub = function(dt)
	local v = G.veh
	local s = v.spec
	local y = clamp(I.y, -1, 1)
	local max = s.max * K("sub", "top", 1.25)
	local lim = math.floor(K("sub", "hull", 75, 40) * (if s.hull ~= nil then s.hull else 1) + 0.5)
	local top = SEA - 0.55 + swell(v.x, v.z) * 0.5
	v.kind = 1
	v.v += ((if y > 0.08 then y * s.acc * K("sub", "pull", 1.35) * math.max(0, 1 - v.v / max) else if y < -0.08 then if (v.v or NAN) > -2.5 then y * 2.4 else 0 else 0) - v.v * 0.22) * dt
	local depth = SEA - v.y
	v.depth = math.max(0, depth)
	v.yaw -= I.x * 0.62 * K("sub", "turn", 1.35) * clamp(0.3 + math.abs(v.v) / 4, 0, 1) * dt
	v.mv = dampAngle(v.mv, v.yaw, 1.7, dt)
	local ty = ((if T(I.b.up) then 1 else 0) - (if T(I.b.down) then 1 else 0)) * 2.7 * K("sub", "quick", 1.6)
	if depth > lim then
		v.crush = (if v.crush ~= nil then v.crush else 0) + dt
		G.shake = math.max(G.shake, 0.05)
		if (v.crush or NAN) > 1 and not T(v.creak) then
			v.creak = 1
			G.say("Below " .. S(lim) .. " m the hull creaks. Go up!")
			G.sfx("bump")
		end
		if (v.crush or NAN) > 6 then
			ty = 4
		end
	else
		v.crush = 0
		v.creak = 0
	end
	v.vy = damp(if v.vy ~= nil then v.vy else 0, ty, 1.4, dt)
	local nx = v.x + sin(v.mv) * v.v * dt
	local nz = v.z + cos(v.mv) * v.v * dt
	local nose = groundAt(nx + sin(v.yaw) * 4 * math.sign(if T(v.v) then v.v else 1), nz + cos(v.yaw) * 4 * math.sign(if T(v.v) then v.v else 1), v.y)
	local g = groundAt(nx, nz, v.y)
	v.y = math.min(v.y + v.vy * dt, top)
	if v.y >= top - 0.01 then
		v.vy = math.min(0, v.vy)
	end
	if nose + 1.2 > v.y + 1.6 or g + 1.5 > v.y + 1.2 then
		if math.abs(v.v) > 2 then
			G.sfx("bump")
			G.shake = 0.25
			G.onHit(math.abs(v.v), "hit")
		end
		v.v *= -0.3
	else
		v.x = nx
		v.z = nz
	end
	if v.y < g + 1.5 then
		v.y = g + 1.5
		v.vy = math.max(0, v.vy)
		if g + 1.5 > top then
			v.x -= sin(v.yaw) * dt * 2
			v.z -= cos(v.yaw) * dt * 2
		end
	end
	do
		for _, o in OF(s.circ) do
			q1:set(v.x + sin(v.yaw) * o, v.y, v.z + cos(v.yaw) * o)
			local ax = q1.x
			local az = q1.z
			local c
			do
				local _11 = collide(q1, s.r, v.y - 1, 2.6)
				c = if _11 ~= nil then _11 else hitCars(q1, s.r, v)
			end
			if T(c) then
				v.x += q1.x - ax
				v.z += q1.z - az
				local into = -(c.x * sin(v.mv) + c.z * cos(v.mv)) * v.v
				if into > 0.3 then
					if into > 1.2 then
						G.sfx("bump")
						G.onHit(into, "hit")
					end
					v.v *= 0.2
				end
			end
		end
	end
	edge(v)
	v.pitch = damp(v.pitch, clamp(v.vy * 0.07, -0.25, 0.25), 2, dt)
	v.roll = damp(v.roll, -I.x * -0.12 * clamp(v.v / 5), 2, dt)
	G.under = v.y < SEA - 1.7
	s.sync(v, dt)
	P:set(v.x, v.y, v.z)
	G.yaw = v.yaw
	if T(G.under) then
		gain("sub", dt * (0.22 + clamp(v.v / 9) * 0.25 + depth * 0.006))
		if math.random() < dt * (1 + v.v) then
			bubble(v.x - sin(v.yaw) * 4.6, v.y, v.z - cos(v.yaw) * 4.6, 1, 0.09)
		end
	end
	pick(K("sub", "claw", 10, 5), "sub")
	if T(I.hit.ping) then
		S_.ping = G.t + 12
		G.sfx("ping")
		local r = K("sub", "sonar", 420, 210)
		local near = Js.sort(
			Js.map(
				Js.filter(loot, function(t)
					return not T(save.loot[t.id])
				end),
				function(t)
					return { [0] = HYP(t.x - v.x, t.z - v.z), t }
				end
			),
			function(a, b)
				return a[0] - b[0]
			end
		)[0]
		G.say(
			if T(near) and (near[0] or NAN) < r
				then "Treasure " .. S(math.floor(near[0] + 0.5)) .. " m away, " .. S(math.floor(SEA - near[1].y + 0.5)) .. " m deep. It’s on your map."
				else "Nothing nearby. Try somewhere else."
		)
		do
			if G.onDo ~= nil then
				G.onDo("ping")
			end
		end
	end
end
D = Js.ordered({ under = false, air = 300, max = 0, stop = 0, dizzy = 0, kick = 0, depth = 0, warn = 0 }, "under air max stop dizzy kick depth warn")
M.D = D
airMax = function()
	return 300 * (1 + 0.4 * (Js.num(has("dive", "tank1")) + Js.num(has("dive", "tank2"))))
end
diveLimit = function()
	return K("dive", "deep", 50, 22)
end
M.airMax = airMax
M.diveLimit = diveLimit
tank = Builder.new()
	:cyl(PAL.mustard, 0.09, 0.34, -0.24, 0.085, 0.52, 0, 0, 0, 10)
	:cyl(PAL.mustard, -0.09, 0.34, -0.24, 0.085, 0.52, 0, 0, 0, 10)
	:box(PAL.dark, 0, 0.34, -0.15, 0.3, 0.4, 0.04)
	:cyl(PAL.steel, 0, 0.66, -0.24, 0.04, 0.1)
	:mesh()
mask = Builder.new():box(PAL.dark, 0, 0.19, 0.14, 0.25, 0.11, 0.07):box(PAL.glass, 0, 0.19, 0.175, 0.2, 0.07, 0.03):box(PAL.dark, 0, 0.1, 0.17, 0.1, 0.05, 0.06):mesh()
fig.body:add(tank)
fig.head:add(mask)
fins = Js.map(fig.leg, function(l)
	local m = Builder.new():box(PAL.blue, 0, -0.02, 0.28, 0.2, 0.05, 0.52):mesh()
	l.f:add(m)
	return m
end)
BAG.dive = {
	name = "Scuba gear",
	verb = "Put on",
	need = "dive",
	tip = "Walk into deep water to dive. Watch your air.",
	start = function()
		Js.Object.assign(D, { under = false, air = airMax(), max = 0, stop = 0, dizzy = 0, kick = 0 })
		fig.helmet.visible = false
	end,
}
MODES.dive = function(dt)
	local here = groundAt(P.x, P.z, P.y)
	local wet = SEA - here > 1.35 and P.y < SEA + 0.05
	if wet and not T(D.under) then
		D.under = true
		G.vel:set(G.vel.x * 0.3, -1, G.vel.z * 0.3)
		G.sfx("splash")
		puff(P.x, SEA, P.z, 10, 3, 0.35, 0xd8f4f5)
	end
	if not T(D.under) then
		G.under = false
		D.air = math.min(airMax(), D.air + 60 * dt)
		D.depth = 0
		D.max = 0
		foot(dt, { v = 0.72 })
		if G.mode ~= "dive" then
			return
		end
		if T(I.hit.use) then
			if T(G.near) then
				return G.near.go()
			end
			stow()
		end
		return
	end
	local fx, fz
	do
		local _12 = face(G.cam.yaw)
		fx = _12[0]
		fz = _12[1]
	end
	local m = math.min(1, HYP(I.x, I.y))
	local sp = 3.5 * K("dive", "fins", 1.3) * (if (D.dizzy or NAN) > 0 then 0.4 else 1) + (if (D.kick or NAN) > 0 then 5 else 0)
	local wq = 1 / math.max(1, HYP(I.x, I.y))
	local wx = (fx * I.y - fz * I.x) * wq
	local wz = (fz * I.y + fx * I.x) * wq
	local top = SEA - 1.05 + swell(P.x, P.z)
	D.dizzy -= dt
	D.kick -= dt
	if T(I.hit.kick) and has("dive", "kick") and (D.kick or NAN) < -1.4 then
		D.kick = 0.55
		G.sfx("whoosh")
		D.air -= 3
	end
	G.vel.x = damp(G.vel.x, if m > 0.05 then wx / m * sp * m else 0, 2.4, dt)
	G.vel.z = damp(G.vel.z, if m > 0.05 then wz / m * sp * m else 0, 2.4, dt)
	G.vel.y = damp(G.vel.y, ((if T(I.b.up) then 1 else 0) - (if T(I.b.down) then 1 else 0)) * 2.4 * K("dive", "fins", 1.2), 2.6, dt)
	if m > 0.05 then
		G.yaw = dampAngle(G.yaw, math.atan2(wx, wz), 5, dt)
	end
	P:addScaledVector(G.vel, dt)
	collide(P, 0.45, P.y, 1)
	local g = groundAt(P.x, P.z, P.y) + 0.45
	if P.y > top then
		P.y = top
		G.vel.y = math.min(0, G.vel.y)
	end
	if P.y < g then
		P.y = math.min(g, top)
		G.vel.y = math.max(0, G.vel.y)
	end
	local depth
	do
		D.depth = math.max(0, SEA - 1 - P.y)
		depth = D.depth
	end
	local up = P.y > top - 0.35
	local lim = diveLimit()
	G.under = depth > 0.7
	do
		if up then
			if (D.max or NAN) > 12 and (D.stop or NAN) < 4 then
				D.dizzy = 6
				G.say("Up too fast. Next time, wait at 5 m for a few seconds first.")
				G.sfx("bad")
				G.onHit(3, "bends")
			elseif (D.max or NAN) > 12 then
				gain("dive", 8)
				G.say("Safe ascent. Nicely done.")
			end
			D.max = 0
			D.stop = 0
			D.air = math.min(airMax(), D.air + 45 * dt)
			do
				if G.onDo ~= nil then
					G.onDo("surface")
				end
			end
		else
			D.max = math.max(D.max, depth)
			if depth > 3.4 and depth < 7.2 and (D.max or NAN) > 8 then
				D.stop += dt
			elseif depth > 8 then
				D.stop = 0
			end
			D.air -= dt * (1 + depth / 12) * K("dive", "calm", 0.75) * (if m > 0.1 then 1 else 0.7) * (if depth > lim then 5 else 1)
			do
				local _13 = depth > lim
				if _13 then
					D.warn -= dt
					_13 = D.warn < 0
				end
				if _13 then
					D.warn = 5
					G.say("Too deep for this gear. Stay above " .. S(lim) .. " m.")
					G.sfx("bad")
				end
			end
			gain("dive", dt * (0.28 + depth * 0.012))
			D.bt = (if D.bt ~= nil then D.bt else 0) - dt
			if D.bt < 0 then
				D.bt = 2.6 + math.random()
				bubble(P.x + sin(G.yaw) * 0.5, P.y + 0.4, P.z + cos(G.yaw) * 0.5, 6)
			end
			do
				if G.onDo ~= nil then
					G.onDo("under")
				end
			end
		end
	end
	if (D.air or NAN) <= 0 then
		D.air = airMax() * 0.3
		P.y = top
		D.max = 0
		G.under = false
		G.say("Out of air. The harbour crew pulled you up.")
		G.sfx("bad")
		G.onHit(9, "air")
		do
			if G.onHurt ~= nil then
				G.onHurt(25)
			end
		end
	end
	pick(2.6, "dive")
	fig.pose("prone", dt, {})
	local kq = sin(G.t * (if m > 0.1 or math.abs(G.vel.y) > 0.5 then 7 else 2.2)) * (if m > 0.1 then 0.42 else 0.15)
	fig.leg[0].rotation.x += kq * 0.5
	fig.leg[1].rotation.x -= kq * 0.5
	local lay = if up and m < 0.1 then 0 else 1
	D.lay = damp(if D.lay ~= nil then D.lay else 1, lay, 4, dt)
	rider.position:set(P.x - sin(G.yaw) * 0.8 * D.lay, P.y + 0.3 * D.lay, P.z - cos(G.yaw) * 0.8 * D.lay)
	rider.rotation:set(clamp(-G.vel.y * 0.16, -0.6, 0.6) - (1 - D.lay) * 1.35, G.yaw, sin(G.t * 1.3) * 0.05)
	if SEA - groundAt(P.x, P.z, P.y) < 1.25 then
		D.under = false
		G.under = false
		P.y = groundAt(P.x, P.z, P.y)
		G.ground = true
		rider.rotation:set(0, G.yaw, 0)
	end
	if T(I.hit.use) then
		if T(G.near) then
			return G.near.go()
		end
		if up then
			stow()
			P.y = SEA - 1.1
		else
			G.say("Surface first.")
		end
	end
end
FISH = Js.ordered({
	mackerel = { [0] = "Mackerel", "sea", 18, 42, 25, 0.3, 5, "#3f7f9f" },
	bass = { [0] = "Sea bass", "sea", 28, 85, 42, 0.5, 3, "#8d99a6" },
	flounder = { [0] = "Flounder", "sea", 18, 52, 28, 0.35, 4, "#a58a5c" },
	garfish = { [0] = "Garfish", "sea", 35, 80, 45, 0.4, 2, "#4f9c86" },
	cod = { [0] = "Cod", "deep", 38, 125, 50, 0.55, 4, "#a08c5f" },
	tuna = { [0] = "Tuna", "deep", 80, 230, 110, 0.95, 2, "#2c4f86" },
	sword = { [0] = "Swordfish", "deep", 150, 330, 180, 1.1, 0.5, "#5a5f8c" },
	trout = { [0] = "Brown trout", "river", 16, 62, 25, 0.35, 5, "#b98343" },
	salmon = { [0] = "Salmon", "river", 45, 112, 55, 0.65, 3, "#d98476" },
	pike = { [0] = "Pike", "river", 40, 125, 60, 0.7, 2, "#7a9048" },
	eel = { [0] = "Eel", "river", 28, 95, 40, 0.45, 2, "#5c5a4a" },
	perch = { [0] = "Perch", "lake", 11, 42, 18, 0.3, 5, "#c79a3c" },
	char = { [0] = "Arctic char", "lake", 24, 78, 35, 0.5, 3, "#d9694e" },
	burbot = { [0] = "Burbot", "lake", 30, 95, 40, 0.5, 2, "#7f7463" },
	golden = { [0] = "Golden char", "lake", 30, 60, 40, 0.8, 0.35, "#f0b429" },
}, "mackerel bass flounder garfish cod tuna sword trout salmon pike eel perch char burbot golden")
M.FISH = FISH
WHERE = { sea = "near the shore", deep = "over deep water", river = "in the river", lake = "through the ice" }
M.WHERE = WHERE
F = { st = "idle", pow = 0, dir = 1, t = 0, ten = 0, dist = 0, bob = V3.new(), boat = nil, fish = nil }
M.F = F
rod = THREE.Group.new()
do
	local B = Builder.new()
		:rod(PAL.dark, 0, 0, -0.35, 0, 0, 0.3, 0.03)
		:rod(PAL.brick, 0, 0, 0.3, 0, 0, 1.5, 0.018)
		:rod(PAL.white, 0, 0, 1.5, 0, 0, 2.6, 0.01)
		:cyl(PAL.steel, 0, -0.07, 0.1, 0.07, 0.08, 0, 0, math.pi / 2, 8)
	rod:add(B:mesh())
	rod.position:set(-0.24, 1.2, 0.38)
	rider:add(rod)
	rod.visible = false
end
bobM = Builder.new():ball(PAL.red, 0, 0.05, 0, 0.13, 0.13, 0.13, 2):ball(PAL.white, 0, -0.02, 0, 0.125, 0.11, 0.125, 2):rod(PAL.dark, 0, 0.1, 0, 0, 0.32, 0, 0.015):mesh()
bobM.visible = false
scene:add(bobM)
hole = THREE.Mesh.new(THREE.CircleGeometry.new(0.55, 16):rotateX(-math.pi / 2), THREE.MeshBasicMaterial.new({ color = 0x1d4f6b }))
hole.visible = false
scene:add(hole)
caught = THREE.Mesh.new(fishG, matDS)
caught.visible = false
scene:add(caught)
fishWater = function(x, z)
	return if kindAt(x, z) == 3 then "lake" else if deepAt(x, z) < 0.7 then nil else if HYP(x, z) < 1010 then "river" else if deepAt(x, z) > 24 then "deep" else "sea"
end
BAG.fish = {
	name = "Fishing rod",
	verb = "Hold",
	need = "fish",
	tip = "Face the water. Hold Cast and let go to throw.",
	start = function()
		F.st = "idle"
		F.boat = nil
	end,
}
lineIn = function(why)
	F.st = "idle"
	F.pow = 0
	if T(why) then
		G.say(why)
	end
end
MODES.fish = function(dt)
	local v = F.boat
	local act = I.hit.cast
	local hold = I.b.cast
	if T(v) then
		P:set(v.x - sin(v.yaw) * (if v.type == "sail" then 2.6 else 1.6), v.y + 0.55, v.z - cos(v.yaw) * (if v.type == "sail" then 2.6 else 1.6))
	end
	if not T(v) and F.st == "idle" then
		foot(dt, {})
		if G.mode ~= "fish" then
			return
		end
	else
		G.vel:set(0, 0, 0)
		local aim = if F.st == "idle" or F.st == "charge" then G.cam.yaw else math.atan2(F.bob.x - P.x, F.bob.z - P.z)
		G.yaw = dampAngle(G.yaw, aim, 6, dt)
		fig.pose("walk", dt, { amp = 0 })
		rider.position:copy(P)
		rider.rotation:set(0, G.yaw, 0)
		if T(I.x) and F.st == "idle" then
			G.cam.yaw -= I.x * 1.4 * dt
		end
	end
	Js.forEach(fig.arm, function(a, i)
		a.rotation:set(-1.05, if T(i) then 0.25 else -0.35, 0)
		a.e.rotation.x = -0.55
	end)
	local tilt = -0.75
	local fx, fz
	do
		local _14 = face()
		fx = _14[0]
		fz = _14[1]
	end
	F.t += dt
	do
		if F.st == "idle" then
			if T(I.hit.cast) then
				F.st = "charge"
				F.pow = 0
				F.dir = 1
			end
		else
			do
				if F.st == "charge" then
					F.pow += F.dir * dt * 1.05
					if (F.pow or NAN) > 1 then
						F.pow = 1
						F.dir = -1
					end
					if (F.pow or NAN) < 0 then
						F.pow = 0
						F.dir = 1
					end
					tilt = -1.6 - F.pow * 0.7
					do
						if not T(hold) then
							local cx, cz
							do
								local _15 = face(G.cam.yaw)
								cx = _15[0]
								cz = _15[1]
							end
							local ice = kindAt(P.x + cx * 1.8, P.z + cz * 1.8) == 3 and not T(v)
							local d = if ice then 1.8 else (6 + F.pow * 20) * K("fish", "far", 1.5)
							windAt(P.x, P.y + 4, P.z, w)
							local push = if ice then 0 else K("fish", "aim", 0, 0.55)
							F.from = { [0] = P.x, P.y + 2.6, P.z }
							F.to = { [0] = P.x + cx * d + w.x * push, 0, P.z + cz * d + w.z * push }
							F.ice = ice
							F.d = d
							F.st = "fly"
							F.t = 0
							G.sfx("whoosh")
						end
					end
				elseif F.st == "fly" then
					local u = clamp(F.t / (if T(F.ice) then 0.35 else 0.55 + F.d * 0.02))
					local gy = if T(F.ice) then BASE + 0.1 else SEA
					tilt = lerp(-0.1, -0.6, u)
					F.bob:set(lerp(F.from[0], F.to[0], u), lerp(F.from[1], gy, u) + sin(u * math.pi) * F.d * 0.22, lerp(F.from[2], F.to[2], u))
					if u >= 1 then
						F.where = fishWater(F.bob.x, F.bob.z)
						local over = groundAt(F.bob.x, F.bob.z, 60)
						if not T(F.where) or F.where ~= "lake" and over > SEA then
							return lineIn("That landed on dry ground. Aim for the water.")
						end
						G.sfx(if T(F.ice) then "tick" else "splash")
						puff(F.bob.x, gy, F.bob.z, 5, 1.6, 0.16, 0xd8f4f5)
						F.st = "wait"
						F.t = 0
						F.bite = (4.5 + math.random() * 8) * K("fish", "quick", 0.55) * (if T(G.testing) then 0.6 else 1)
						F.nib = F.bite - 0.8 - math.random() * 1.6
						if (F.d or NAN) > 14 then
							do
								if G.onDo ~= nil then
									G.onDo("cast")
								end
							end
						elseif T(G.testing) and not T(F.ice) then
							G.say("Good, but throw it further: at least 14 m.")
						end
					end
				elseif F.st == "wait" then
					local nib = (F.t or NAN) > (F.nib or NAN) and (F.t or NAN) < F.nib + 0.5
					F.bob.y = (if T(F.ice) then BASE + 0.1 else SEA + swell(F.bob.x, F.bob.z)) - (if nib then 0.1 * math.abs(sin(F.t * 14)) else 0)
					if (F.t or NAN) > (F.bite or NAN) then
						F.st = "bite"
						F.t = 0
						F.fish = choose(F.where)
						G.sfx("bite")
						puff(F.bob.x, F.bob.y, F.bob.z, 6, 1.8, 0.15, 0xd8f4f5)
						G.say("Bite! Hook it!")
					elseif T(act) then
						return lineIn()
					end
				elseif F.st == "bite" then
					F.bob.y = (if T(F.ice) then BASE else SEA) - 0.3 - math.abs(sin(F.t * 11)) * 0.12
					tilt = -0.6
					if T(act) then
						F.st = "fight"
						F.t = 0
						F.ten = 0.45
						F.len = math.max(7, HYP(F.bob.x - P.x, F.bob.z - P.z)) + F.fish.str * 6
						F.dist = F.len
						F.slack = 0
						F.over = 0
						F.side = 1
						F.run = 0
						F.ang = math.atan2(F.bob.x - P.x, F.bob.z - P.z)
						G.sfx("hop")
						do
							if G.onDo ~= nil then
								G.onDo("hook")
							end
						end
						if not T(F.told) then
							F.told = 1
							G.say("Hold Reel, but let go when the needle nears red. Lean against the fish.")
						end
					elseif (F.t or NAN) > 1.25 then
						return lineIn("Too slow. It got away.")
					end
				elseif F.st == "fight" then
					local f = Js.Object.assign({}, F.fish, { str = F.fish.str * math.max(0.35, 1 - F.t / 65) })
					local calm = K("fish", "calm", 0.7)
					local run
					do
						F.run -= dt
						run = F.run > 0
					end
					if (F.run or NAN) < -math.max(1.1, 2 - f.str * 0.8) - math.random() * 40 * dt then
						F.run = 0.7 + f.str * 1.3 * math.random()
						F.side = if math.random() > 0.5 then 1 else -1
					end
					local lean = if I.x * F.side < -0.3 then 0.32 else if I.x * F.side > 0.3 then -0.15 else 0
					F.ten += ((if T(hold) then 0.62 else -0.72) + (if run then f.str * 0.78 else -0.08) + (sin(G.t * 3.1) + sin(G.t * 5.3)) * 0.08 - (if run then lean else 0)) * calm * dt
					F.ten = clamp(F.ten, 0, 1.08)
					if T(hold) and (F.ten or NAN) > 0.18 and (F.ten or NAN) < 1 then
						F.dist -= (3.4 - f.str * 1.25) * K("fish", "reel", 1.4) * (if run then 0.35 else 1) * dt
					end
					if run and not T(hold) then
						F.dist += f.str * 1.05 * dt
					end
					F.dist = math.min(F.dist, F.len + 14)
					F.ang += F.side * (if run then 0.28 else 0.05) * dt
					local r = math.max(1.2, F.dist)
					local nx = P.x + sin(F.ang) * r
					local nz = P.z + cos(F.ang) * r
					if not T(F.ice) and (T(fishWater(nx, nz)) or r < 5) then
						F.bob:set(nx, SEA - 0.1 + sin(G.t * 9) * 0.06, nz)
					elseif not T(F.ice) then
						F.ang -= F.side * 0.3 * dt
					end
					if run and math.random() < 0.3 then
						puff(F.bob.x, if T(F.ice) then BASE + 0.1 else SEA, F.bob.z, 1, 2, 0.14, 0xeafaff)
					end
					F.over = if (F.ten or NAN) >= 1 then F.over + dt else math.max(0, F.over - dt)
					F.slack = if (F.ten or NAN) < 0.07 then F.slack + dt else 0
					tilt = -0.9 - F.ten * 0.45
					if (F.over or NAN) > K("fish", "line", 1.3, 0.6) then
						G.sfx("snap")
						return lineIn("The line snapped. " .. (if T(f.junk) then "" else "It was a big one."))
					end
					if (F.slack or NAN) > 2.1 then
						return lineIn("Too slack. It shook the hook out.")
					end
					if (F.dist or NAN) < 2.2 then
						F.st = "idle"
						F.pow = 0
						G.sfx("chime")
						if T(f.junk) then
							gain("fish", 2)
							return G.say(S(f.name) .. ". At least the water’s cleaner.")
						end
						do
							if G.onDo ~= nil then
								G.onDo("land")
							end
						end
						G.onCatch(F.fish)
					end
				end
			end
		end
	end
	rod.rotation.x = damp(rod.rotation.x, tilt, 10, dt)
	if T(I.hit.use) then
		if F.st ~= "idle" and F.st ~= "charge" then
			return lineIn()
		end
		if T(v) then
			F.boat = nil
			G.mode = "foot"
			board(v)
			return
		end
		stow()
	end
end
for _, m in OF({ [0] = "fish", "dive" }) do
	LIGHT:add(m)
end
tele = G.onTeleport
G.onTeleport = function()
	tele()
	D.under = false
	D.max = 0
	D.depth = 0
	F.st = "idle"
	F.boat = nil
end
crew = Js.map({ [0] = { [0] = 0, 1 }, { [0] = 1, 2 }, { [0] = 2, 0 } }, function(_16, i)
	local a = _16[0]
	local b = _16[1]
	local m = sailboat(({ [0] = PAL.teal, PAL.plum, PAL.coral })[i], ({ [0] = PAL.white, PAL.cream, PAL.white })[i], ({ [0] = PAL.teal, PAL.mustard, PAL.blue })[i])
	m.g.rotation.order = "YXZ"
	scene:add(m.g)
	return { m = m, a = i * 2, x = ({ [0] = -250, 620, 60 })[i], z = ({ [0] = 1330, 1290, 1420 })[i], r = ({ [0] = 130, 110, 170 })[i], d = if math.fmod(i, 2) ~= 0 then 1 else -1 }
end)
_m = THREE.Matrix4.new()
_q = THREE.Quaternion.new()
_e = THREE.Euler.new(0, 0, 0, "YXZ")
_p = V3.new()
_s = V3.new()
tip = V3.new()
dark = -1
Js.push(extra, function(dt, eye)
	if G.mode ~= "fish" then
		return
	end
	rider:updateMatrixWorld()
	tip:set(0, 0, 2.6)
	rod:localToWorld(tip)
	local out = F.st ~= "idle" and F.st ~= "charge"
	local b = if out then F.bob else tip
	local sag = if F.st == "fight" then 0.1 * (1 - F.ten) else if F.st == "fly" then 0.2 else 0.9
	strand(function(u, o)
		return if out then o:set(lerp(tip.x, b.x, u), lerp(tip.y, b.y + 0.2, u) - sin(u * math.pi) * sag, lerp(tip.z, b.z, u)) else o:set(tip.x, tip.y - u * 0.8, tip.z)
	end, 0xfffaf0, 0.5, eye)
end)
Js.push(people, { st = -1, x = PIER.x + 1.6, z = 1186, y = PIER.y, yaw = math.pi / 2, show = 1 }, { st = -1, x = PIER.x - 11, z = 1196, y = PIER.y, yaw = -0.6, show = 1 })
return M
