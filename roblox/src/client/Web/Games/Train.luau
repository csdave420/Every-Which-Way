--!nocheck
-- The train
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, NAN, S, OF, LEN, HYP = Js.T, Js.NAN, Js.S, Js.OF, Js.LEN, Js.HYP
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_models = require(Web.Games.Models)
local W_skills = require(Web.Skills)
local W_play = require(Web.Player)
local G, train, K, wrap, rider, save, damp, scene = W_play.G, W_play.train, W_skills.k, W_core.wrap, W_play.rider, W_play.save, W_core.damp, W_play.scene
local THREE, PAL, has, gain, Builder, clamp, sstep, fig = W_core.THREE, W_core.PAL, W_skills.has, W_skills.gain, W_core.Builder, W_core.clamp, W_core.sstep, W_play.fig
local spots, MODES, wear, teleport = W_play.spots, W_play.MODES, W_play.wear, W_play.teleport
local M = {}
local L, I, rail, others, board, BASE, stopS, limitAt, place, sin, cos, P
local roadE, limits, putTrain, follow, V3, flats, flatD, SP, ahead, take, gates, nextLimit
local trainTick, ghosts
function nextLimit()
	local now
	now = limitAt(train.s)
	for d = 6, 419, 6 do
		local l = limitAt(train.s + d)
		if l ~= now then
			return { l = l, d = d }
		end
	end
	return nil
end
M.nextLimit = nextLimit
function putTrain(st)
	train.s = stopS(W_world.stations[st])
	train.v = 0
	train.notch = 0
	train.next = math.fmod(st + 1, 4)
	train.open = false
	train.served = st
	place(train, train.s)
	follow()
end
M.putTrain = putTrain
function place(T_, s)
	local a, b
	a = {}
	b = {}
	Js.forEach(T_.cars, function(c, i)
		local m = s - 8.1 - i * SP
		Js.at(rail, m + 5, a)
		Js.at(rail, m - 5, b)
		c.position:set((a.x + b.x) / 2, (a.y + b.y) / 2 + 0.17, (a.z + b.z) / 2)
		c.rotation:set(-math.atan2(a.y - b.y, 10), math.atan2(a.x - b.x, a.z - b.z), 0)
		if T(c.doors) then
			Js.forEach(c.doors, function(d)
				d.position.z = d.z0 + (if (d.z0 or NAN) < 0 then 1 else -1) * (if T_.doors ~= nil then T_.doors else 0) * 1.05
				d.position.x = -1.45 - math.min((if T_.doors ~= nil then T_.doors else 0) * 4, 1) * 0.07
			end)
		end
	end)
end
function follow()
	local c, d
	c = train.cars[0]
	train.x = c.position.x
	train.y = c.position.y
	train.z = c.position.z
	train.yaw = c.rotation.y
	d = train.cars[1]
	board.x = d.position.x
	board.z = d.position.z
	board.y = d.position.y + 1
end
function take(st)
	if st ~= nil then
		putTrain(st)
	end
	G.veh = train
	G.mode = "train"
	rider.visible = false
	G.cam.yaw = train.yaw
	G.cam.free = 0
	G.cam.pitch = 0.2
	G.sfx("door")
	G.say("Next stop: " .. S(W_world.stations[train.next].name) .. ". Watch the speed limit.")
end
M.take = take
function trainTick(dt)
	local T_, driving, a, lim
	T_ = train
	driving = G.mode == "train"
	a = if (T_.notch or NAN) > 0 then T_.notch * 0.34 * K("train", "pull", 1.3) * (1 - T_.v / 40) else T_.notch * 0.42 * K("train", "brakes", 1.35)
	if T(T_.open) then
		a = -2
	end
	if not driving and (T_.v or NAN) > 0 then
		a = -1.2
	end
	lim = limitAt(T_.s) / 3.6
	if (T_.v or NAN) > lim + K("train", "limit", 11, 6.5) then
		T_.held = 1
	end
	if T(T_.held) then
		a = -2.2
		if (T_.v or NAN) < lim then
			T_.held = 0
		end
	end
	T_.a = damp(if T_.a ~= nil then T_.a else 0, if (T_.v or NAN) > 0 or a > 0 then a else 0, 4, dt)
	T_.v = math.max(0, T_.v + (a - (if (T_.v or NAN) > 0 and not (T_.notch == 0 and not T(T_.held) and has("train", "cruise")) then 0.012 * T_.v else 0)) * dt)
	if driving then
		gain("train", T_.v * 0.015 * dt)
	end
	if (T_.v or NAN) < 0.06 and (T_.notch or NAN) <= 0 then
		T_.v = 0
	end
	T_.s = math.fmod(T_.s + T_.v * dt, L)
	T_.doors = damp(T_.doors, if T(T_.open) then 1 else 0, 4, dt)
	if (T_.wait or NAN) > 0 then
		T_.wait -= dt
		if (T_.wait or NAN) <= 0 then
			T_.open = false
			if driving then
				G.say("Doors closed. Next stop: " .. S(W_world.stations[T_.next].name))
				G.sfx("chime")
			end
		end
	end
	if (T_.v or NAN) > 0 or (T_.doors or NAN) > 0.001 or not T(T_.set) then
		T_.set = true
		place(T_, T_.s)
		follow()
	end
	for _, c in OF(gates) do
		local d = ahead(c.s)
		local low = d < 230 and (T_.v or NAN) > 0.5 or L - d < 72
		c.k = damp(c.k, if low then 1 else 0, 2.2, dt)
		Js.forEach(c.arms, function(m)
			m.rotation.z = (1 - c.k) * 1.35
		end)
	end
end
M.trainTick = trainTick
function ghosts(list)
	Js.forEach(list, function(p, i)
		if others[i] == nil then
			others[i] = { cars = W_models.makeTrain(), on = false }
		end
		local T_ = others[i]
		if not T(T_.on) then
			T_.on = true
			Js.forEach(T_.cars, function(c)
				c.rotation.order = "YXZ"
				scene:add(c)
			end)
		end
		Js.forEach(T_.cars, function(c)
			c.visible = true
		end)
		local s = rail:nearest(p.x, p.z).s + 8.1
		T_.s = if T_.s == nil or math.abs(wrap((s - T_.s) / L * 6.2832)) * L / 6.2832 > 12 then s else T_.s + wrap((s - T_.s) / L * 6.2832) * L / 6.2832 * 0.12
		place(T_, T_.s)
	end)
	for i = LEN(list), LEN(others) - 1e-6 do
		if T(others[i].on) then
			Js.forEach(others[i].cars, function(c)
				c.visible = false
			end)
		end
	end
end
M.ghosts = ghosts
do
	BASE = W_world.BASE
end
sin = Js.Math.sin
cos = Js.Math.cos
V3 = THREE.Vector3
P = G.p
I = G.inp
flats = {
	[0] = { [0] = 0, 0, 330 },
	{ [0] = 235, 90, 110 },
	{ [0] = W_world.LAKE.x, W_world.LAKE.z, 200 },
	{ [0] = W_world.FIELD.x, W_world.FIELD.z, 110 },
	{ [0] = 0, 235, 170 },
	{ [0] = 800, 120, 100 },
	{ [0] = 500, -470, 110 },
	{ [0] = -650, -80, 110 },
	{ [0] = 0, 1010, 60 },
	{ [0] = 200, 1010, 60 },
	{ [0] = -200, 1010, 60 },
	{ [0] = 380, 1000, 40 },
	{ [0] = -300, 1000, 40 },
	{ [0] = W_world.MT.x, W_world.MT.z, 80 },
}
flatD = function(x, z)
	local d = HYP(math.max(math.abs(x + 900) - 130, 0), math.max(math.abs(z) - 380, 0))
	for _, f in OF(flats) do
		d = math.min(d, math.max(0, HYP(x - f[0], z - f[1]) - f[2]))
	end
	return d
end
roadE = function(x, z)
	return BASE + 3 * (sin(x / 300 + 1) + cos(z / 260) + 1.2) * sstep(0, 260, flatD(x, z))
end
rail = W_world.Path.new("rail", {
	[0] = { [0] = -160, 235 },
	{ [0] = 0, 235 },
	{ [0] = 160, 235 },
	{ [0] = 420, 260 },
	{ [0] = 650, 330 },
	{ [0] = 770, 330 },
	{ [0] = 800, 230 },
	{ [0] = 800, 120 },
	{ [0] = 800, 0 },
	{ [0] = 800, -160 },
	{ [0] = 775, -330 },
	{ [0] = 690, -440 },
	{ [0] = 600, -470 },
	{ [0] = 500, -470 },
	{ [0] = 380, -470 },
	{ [0] = 150, -445 },
	{ [0] = -100, -440 },
	{ [0] = -350, -470 },
	{ [0] = -540, -440 },
	{ [0] = -640, -330 },
	{ [0] = -650, -190 },
	{ [0] = -650, -80 },
	{ [0] = -650, 30 },
	{ [0] = -640, 170 },
	{ [0] = -560, 260 },
	{ [0] = -400, 245 },
}, { closed = true, w = 5, step = 3, fine = 1500, elev = roadE })
M.rail = rail
SP = 16.6
L = rail.len
Js.Object.assign(train, {
	type = "train",
	cars = W_models.makeTrain(),
	s = 0,
	v = 0,
	notch = 0,
	doors = 0,
	open = false,
	wait = 0,
	next = 1,
	on = 0,
	spec = { name = "Train" },
	x = 0,
	y = 0,
	z = 0,
	yaw = 0,
	held = 0,
	dist = 0,
	hint = 0,
	served = 0,
})
Js.forEach(train.cars, function(c)
	c.rotation.order = "YXZ"
	scene:add(c)
end)
stopS = function(st)
	return st.s + 38
end
M.stopS = stopS
ahead = function(s)
	return math.fmod(math.fmod(s - train.s, L) + L, L)
end
limits = (function()
	local Q = rail.P
	local n = LEN(Q)
	local raw = Js.map(Q, function(_, i)
		local a = Q[math.fmod(i - 9 + n, n)]
		local b = Q[math.fmod(i + 9, n)]
		local t = math.abs(wrap(math.atan2(b.tx, b.tz) - math.atan2(a.tx, a.tz)))
		local R = 18 * rail.step / math.max(t, 0.0001)
		return if R < 85 then 40 else if R < 170 then 60 else if R < 330 then 80 else 100
	end)
	local o = Js.map(raw, function(_, i)
		local m = 100
		for k = -8, 8 do
			m = math.min(m, raw[math.fmod(i + k + n, n)])
		end
		return m
	end)
	for r = 0, 2 do
		for i = 0, n - 1e-6 do
			if (o[i] or NAN) > (o[math.fmod(i - 1 + n, n)] or NAN) then
				local k = 0
				while k < 45 and (o[math.fmod(i + k, n)] or NAN) >= (o[i] or NAN) do
					k += 1
				end
				if k < 45 then
					for j = 0, k - 1e-6 do
						o[math.fmod(i + j, n)] = o[math.fmod(i - 1 + n, n)]
					end
				end
			end
		end
	end
	return o
end)()
limitAt = function(s)
	return limits[math.fmod(math.floor(math.fmod(math.fmod(s, L) + L, L) / rail.step), LEN(limits))]
end
M.limitAt = limitAt
board = {
	x = 0,
	y = BASE + 1,
	z = 0,
	r = 7.5,
	moves = true,
	label = function()
		return if T(G.locked("train")) then G.tag("train") else if T(save.lic.train) then "Drive the train" else "Train: licence test"
	end,
	on = function()
		return (train.v or NAN) < 0.3 and G.mode == "foot"
	end,
	go = function()
		if T(G.locked("train")) then
			return G.onNeed("train")
		end
		if not T(save.lic.train) then
			return G.askLicence("train")
		end
		take()
	end,
}
Js.push(spots, board)
MODES.train = function(dt)
	local T_ = train
	if T(I.hit.use) then
		if (T_.v or NAN) > 0.5 then
			G.say("Stop the train first.")
			return
		end
		T_.notch = 0
		rider.visible = true
		G.veh = nil
		local c = T_.cars[0]
		local st = Js.find(W_world.stations, function(q)
			return math.abs(wrap((stopS(q) - T_.s) / L * 2 * math.pi)) * L / (2 * math.pi) < 40
		end)
		local s = 3.6
		local x = c.position.x - cos(T_.yaw) * s
		local z = c.position.z + sin(T_.yaw) * s
		wear(nil)
		teleport(x, z, T_.yaw, if st ~= nil then BASE + 1 else nil)
		G.sfx("door")
		return
	end
	if T(I.hit.power) or T(I.hit.up) then
		T_.notch = math.min(4, T_.notch + 1)
	end
	if T(I.hit.brakeN) or T(I.hit.down) then
		T_.notch = math.max(-4, T_.notch - 1)
	end
	if T(I.hit.horn) then
		G.sfx("horn")
	end
	local st = W_world.stations[T_.next]
	local d = stopS(st) - T_.s
	d = wrap(d / L * 2 * math.pi) / (2 * math.pi) * L
	T_.dist = d
	if d < -K("train", "marker", 22, 14) then
		G.say("Missed " .. S(st.name) .. ". On to the next one.")
		G.onHit(3, "missed")
		T_.next = math.fmod(T_.next + 1, 4)
	end
	T_.ready = (T_.v or NAN) < 0.05 and math.abs(d) < K("train", "marker", 20, 12) and not T(T_.open)
	do
		local need = T_.v * T_.v / (2 * 1.55 * K("train", "brakes", 1.35))
		T_.hint = if has("train", "guide") and d > 1 and d < 500 and (T_.v or NAN) > 1 then if need > d - 3 then 2 else if need > d * 0.72 then 1 else 0 else 0
	end
	if T(I.hit.doors) then
		if T(T_.ready) then
			T_.open = true
			T_.wait = K("train", "doors", 2.1, 4.2)
			T_.notch = 0
			T_.served = T_.next
			local off = math.abs(d)
			local n = math.floor((5 + math.floor(math.random() * 9)) * K("train", "crowd", 1.5) + 0.5)
			gain("train", (if off < 2 then 32 else if off < 5 then 16 else 5) * K("train", "bonus", 2))
			save.stat.riders = (if save.stat.riders ~= nil then save.stat.riders else 0) + n
			G.dirty = true
			G.big(if off < 2 then "Perfect stop" else if off < 5 then "Good stop" else "Stopped", Js.toFixed(off, 1) .. " m from the marker. " .. S(n) .. " people got on.")
			G.sfx(if off < 5 then "win" else "chime")
			T_.next = math.fmod(T_.next + 1, 4)
			G.onDo("station")
		elseif T(T_.open) then
			T_.wait = 0.01
		else
			G.say(if (T_.v or NAN) > 0.05 then "Stop first." else "Line up with the red diamond at the end of the platform.")
		end
	end
	if T(I.hit.power) or T(I.hit.brakeN) then
		if (T_.notch or NAN) > 0 and T(T_.open) then
			T_.notch = 0
			G.say("Close the doors first.")
		end
		G.sfx("tick")
	end
	if T(T_.held) and not T(T_.warned) then
		T_.warned = 1
		G.say("Too fast for this bend. Automatic brakes on.")
		G.onHit(4, "overspeed")
	end
	if not T(T_.held) then
		T_.warned = 0
	end
	P:set(T_.x, T_.y, T_.z)
	G.yaw = T_.yaw
	G.ground = false
	rider.position:copy(P)
	rider.rotation:set(0, T_.yaw, 0)
	fig.pose("sit", dt)
end
gates = Js.map(W_world.crossings, function(q, i)
	local ax = if (i or NAN) < 2 then "x" else "z"
	local t = { [0] = q.x, q.z }
	local along = if ax == "x" then { [0] = 0, 1 } else { [0] = 1, 0 }
	local arms = {}
	for _, s in OF({ [0] = -1, 1 }) do
		local arm = Builder.new()
		for k = 0, 5 do
			arm:box(if math.fmod(k, 2) ~= 0 then PAL.white else PAL.red, k + 0.5, 0, 0, 1, 0.22, 0.16)
		end
		local a = arm:mesh()
		local g = THREE.Group.new()
		local dir = { [0] = -s * along[0], -s * along[1] }
		local r = { [0] = -dir[1], dir[0] }
		a.position.y = 1.2
		g:add(a)
		g.position:set(t[0] + along[0] * s * 6 + r[0] * 5.8, roadE(Js.unpack(t)), t[1] + along[1] * s * 6 + r[1] * 5.8)
		g.rotation.y = math.atan2(-dir[0], -dir[1]) + math.pi
		scene:add(g)
		Js.push(arms, a)
	end
	return { x = q.x, z = q.z, s = rail:nearest(q.x, q.z).s, arms = arms, k = 0 }
end)
others = {}
M.others = others
putTrain(0)
local _ = { [0] = V3, clamp }
M.train = train
return M
