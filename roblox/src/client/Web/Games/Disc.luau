--!nocheck
-- Frisbee
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, NAN, S, OF, LEN = Js.T, Js.NAN, Js.S, Js.OF, Js.LEN
local W_sport = require(Web.Games.Sport)
local W_play = require(Web.Player)
local W_sky = require(Web.Games.Sky)
local G, P, sin, hyp, cos, I, PAL, SP = W_sport.G, W_sport.P, W_sport.sin, W_sport.hyp, W_sport.cos, W_sport.I, W_sport.PAL, W_sport.SP
local damp, save, has, THREE, Builder, scene, clamp, gain = W_sport.damp, W_sport.save, W_sport.has, W_sport.THREE, W_sport.Builder, W_sport.scene, W_sport.clamp, W_sport.gain
local lv, dampAngle, K, rider, live, abs, windAt, W = W_sport.lv, W_sport.dampAngle, W_sport.K, W_sport.rider, W_sport.live, W_sport.abs, W_sport.windAt, W_sport.W
local fig, puff, O, extra, matS, sign, MODES, LIGHT = W_sport.fig, W_sport.puff, W_sport.O, W_sky.extra, W_sport.matS, W_sport.sign, W_sport.MODES, W_sport.LIGHT
local GAMES, begin, finish, ath, act, drawYou, drawCrew, FLOOR = W_sport.GAMES, W_sport.begin, W_sport.finish, W_sport.ath, W_sport.act, W_sport.drawYou, W_sport.drawCrew, W_sport.FLOOR
local R, V3, foot, BAG, stow = W_sport.R, W_sport.V3, W_play.foot, W_sky.BAG, W_sky.stow
local M = {}
local D, dog, S_, flyer, dots, hp, hole, w, gap, groundAt, sim, SEA
local paws, trot, post, heightAt, glide, hv, at, collide, fly, toss, reach, leapH
local biscuit, charge, launch, line, look, pose, inHand, HOLES, discGolf, tee, stand, pinAt
local score, top, m4, nil_, holed, over, playFetch
function glide(d, dt, wind)
	if wind == nil then
		wind = 1
	end
	local ax, az, ay, s, h, aoa, L, k, up, side, rx, rz
	windAt(d.x, d.y, d.z, w)
	ax = d.vx - w.x * wind
	az = d.vz - w.z * wind
	ay = d.vy - (if w.up ~= nil then w.up else 0) * wind
	do
		local _1 = hyp(ax, ay, az)
		s = if T(_1) then _1 else 0.01
	end
	do
		local _2 = hyp(ax, az)
		h = if T(_2) then _2 else 0.01
	end
	aoa = clamp(d.nose - math.atan2(ay, h), -0.35, 0.6)
	L = 0.2 * (0.15 + 1.4 * aoa) * s * s
	k = 0.2 * (0.062 + 2 * aoa * aoa) * s
	up = L * cos(d.bank)
	side = L * sin(d.bank)
	rx = -az / h
	rz = ax / h
	d.vx += (-ax * k + rx * side - ax / h * up * ay / s) * dt
	d.vz += (-az * k + rz * side - az / h * up * ay / s) * dt
	d.vy += (-ay * k + up * h / s - 9.8) * dt
	d.bank = clamp(d.bank - d.hand * (0.1 + 1.5 * math.max(0, aoa - 0.12) - 0.022 * math.max(0, s - 15)) * dt, -1.35, 1.35)
	d.x += d.vx * dt
	d.y += d.vy * dt
	d.z += d.vz * dt
	d.t = (if d.t ~= nil then d.t else 0) + dt
	return s
end
M.glide = glide
function fly(d, dt)
	do
		for i = 0, 1 do
			glide(d, dt / 2)
			hp.x = d.x
			hp.z = d.z
			local c = collide(hp, 0.12, d.y - 0.1, 0.2)
			if T(c) and c.o.t ~= 2 and (c.o.y1 or NAN) > d.y then
				d.x = hp.x
				d.z = hp.z
				local n = d.vx * c.x + d.vz * c.z
				if n < -2 then
					d.vx -= 1.25 * n * c.x
					d.vz -= 1.25 * n * c.z
					d.vx *= 0.3
					d.vz *= 0.3
					d.vy = math.min(d.vy, 0)
					d.clip = true
					G.sfx("knock")
				end
			end
			local g = groundAt(d.x, d.z, d.y + 0.3)
			local sea
			do
				local _5
				if g < SEA then
					_5 = SEA
				else
					local _3
					do
						local _4 = W.pondAt(d.x, d.z)
						if _4 ~= nil then
							_3 = _4.y
						end
					end
					_5 = if _3 ~= nil then _3 else -99
				end
				sea = _5
			end
			if sea > g and d.y < sea then
				d.y = sea
				d.wet = true
				puff(d.x, sea, d.z, 6, 1.6, 0.16, 0xd8f4f5)
				G.sfx("splash")
				return true
			end
			if d.y <= g + 0.03 then
				d.y = g + 0.03
				local v = hyp(d.vx, d.vz)
				if T(d.slid) then
					d.vx *= 1 - 5 * dt
					d.vz *= 1 - 5 * dt
					d.vy = 0
					if v < 0.6 then
						return true
					end
				else
					d.slid = true
					d.vx *= 0.4
					d.vz *= 0.4
					d.vy = 0
					d.bank *= 0.2
					puff(d.x, g, d.z, 2, 0.9, 0.1)
				end
			end
		end
	end
	return (d.t or NAN) > 14
end
function toss(d, yaw, pw, bank, loft, hand, putt)
	local v, l
	v = (if T(putt) then 4.5 else 8) + pw * (top(putt) - (if T(putt) then 4.5 else 8))
	l = loft + (if T(putt) then 0.2 else 0.1)
	return Js.Object.assign(
		d,
		{ vx = sin(yaw) * cos(l) * v, vz = cos(yaw) * cos(l) * v, vy = sin(l) * v, nose = l + 0.055, bank = bank, hand = hand, t = 0, slid = false, wet = false, clip = false, ["in"] = false }
	)
end
M.toss = toss
function reach(yaw, pw, bank, loft, hand, putt, from, wind, each)
	toss(Js.Object.assign(sim, from), yaw, pw, bank, loft, hand, putt)
	for i = 0, 259 do
		glide(sim, 1 / 30, wind)
		do
			if each ~= nil then
				each(sim, i)
			end
		end
		if sim.y < from.g + 0.05 then
			break
		end
	end
	return sim
end
M.reach = reach
function trot(tx, tz, sp, dt)
	local dx, dz, d, mv
	dx = tx - dog.x
	dz = tz - dog.z
	d = hyp(dx, dz)
	dog.v = damp(dog.v, if d < 0.3 then 0 else math.min(sp, d * 3.2), 6, dt)
	if d > 0.3 then
		dog.yaw = dampAngle(dog.yaw, math.atan2(dx, dz), 9, dt)
	end
	hp.x = dog.x + sin(dog.yaw) * dog.v * dt
	hp.z = dog.z + cos(dog.yaw) * dog.v * dt
	collide(hp, 0.3, dog.y + 0.2, 0.7)
	mv = hyp(hp.x - dog.x, hp.z - dog.z)
	dog.x = hp.x
	dog.z = hp.z
	do
		if (dog.v or NAN) > 2 and mv < dog.v * dt * 0.3 then
			dog.jam = (if dog.jam ~= nil then dog.jam else 0) + dt
			do
				if (dog.jam or NAN) > 0.4 then
					do
						local _7 = dog.x
						local _6 = cos(dog.yaw) * dt * 5
						if dog.side == nil then
							dog.side = 1
						end
						dog.x = _7 + (_6 * dog.side)
					end
					dog.z -= sin(dog.yaw) * dt * 5 * dog.side
				end
			end
		else
			dog.jam = 0
		end
	end
	return d
end
function biscuit(dt)
	local d, g, wet, far, a, s, run, sit
	d = D.d
	dog.t += dt
	g = groundAt(dog.x, dog.z, dog.y + 0.6)
	wet = g < SEA - 0.3
	if wet then
		g = SEA - 0.42
	end
	if dog.y > g + 0.02 or (dog.vy or NAN) > 0 then
		dog.vy -= 13 * dt
		dog.y += dog.vy * dt
		if dog.y <= g then
			dog.y = g
			dog.vy = 0
		end
	else
		dog.y = g
	end
	far = hyp(dog.x - P.x, dog.z - P.z)
	if dog.st == "heel" and D.st == "aim" then
		trot(P.x + sin(G.yaw) * 8 + cos(G.yaw) * 1.2, P.z + cos(G.yaw) * 8 - sin(G.yaw) * 1.2, paws() * 0.8, dt)
	elseif dog.st == "heel" then
		local a = G.yaw + 1.1
		if far > 60 then
			dog.x = P.x - sin(G.yaw) * 2
			dog.z = P.z - cos(G.yaw) * 2
			dog.y = P.y
		end
		local mv = hyp(G.vel.x, G.vel.z)
		if far > 2.6 or mv > 1.5 then
			trot(P.x + sin(a) * 1.5, P.z + cos(a) * 1.5, math.max(4, mv + 1.5), dt)
		else
			dog.v = damp(dog.v, 0, 8, dt)
			dog.yaw = dampAngle(dog.yaw, math.atan2(P.x - dog.x, P.z - dog.z), 4, dt)
		end
	elseif dog.st == "chase" then
		dog.plan = (if dog.plan ~= nil then dog.plan else 0) - dt
		if dog.plan < 0 then
			dog.plan = 0.16
			local c = Js.Object.assign({}, d)
			local best = nil
			for i = 0, 199 do
				glide(c, 1 / 25)
				local gg = heightAt(c.x, c.z)
				local t = (i + 1) / 25
				if c.y < gg + 0.05 then
					if best == nil then
						best = { [0] = c.x, c.z }
					end
					break
				end
				if c.y - gg < leapH() * 0.82 and hyp(c.x - dog.x, c.z - dog.z) / paws() <= t then
					best = { [0] = c.x, c.z }
					break
				end
			end
			dog.goal = if best ~= nil then best else { [0] = c.x, c.z }
		end
		if D.st ~= "fly" then
			dog.goal = { [0] = d.x, d.z }
		end
		trot(Js.unpack(Js.cat(dog.goal, { [0] = paws() * (if wet then 0.45 else 1), dt })))
		local r = hyp(d.x - dog.x, d.z - dog.z)
		local hgt = d.y - dog.y
		if D.st == "fly" and (d.t or NAN) > 0.5 and r < 2.1 and hgt > 0.7 and hgt < leapH() and dog.vy == 0 then
			dog.vy = math.sqrt(2 * 13 * math.max(0.15, hgt - 0.55))
			G.sfx("hop")
		end
		if r < (if D.st == "fly" then 1.15 else 0.85) and ((d.t or NAN) > 0.6 or D.st ~= "fly") and abs(hgt - 0.7) < (if D.st == "fly" then 0.75 else 1.2) then
			local air = D.st == "fly" and not T(d.slid) and not T(d.clip)
			dog.has = true
			dog.st = "back"
			dog.t = 0
			dog.plan = 0
			D.st = "fetch"
			D.view = nil
			local L = math.floor(hyp(d.x - D.x0, d.z - D.z0) + 0.5)
			if air then
				D.streak += 1
				local was = if save.best.fetch ~= nil then save.best.fetch else 0
				if L > was then
					save.best.fetch = L
					G.dirty = true
				end
				gain("disc", (1.2 + L * 0.055) * (if has("disc", "treat") then 1.5 else 1))
				G.big("Caught at " .. S(L) .. " m!", if (D.streak or NAN) > 1 then S(D.streak) .. " in a row" else if L > was and was > 10 then "Your longest yet" else "")
				G.sfx("bark")
			else
				D.streak = 0
				gain("disc", 0.5)
				G.sfx("glove")
			end
		end
		if (dog.t or NAN) > 26 then
			D.st = "carry"
			dog.st = "heel"
			G.say("Biscuit lost that one. Here’s another.")
		end
	elseif dog.st == "back" then
		local r = trot(P.x, P.z, paws() * 0.8 * (if wet then 0.5 else 1), dt)
		if r < 1.5 or (dog.t or NAN) > 30 then
			if (dog.t or NAN) > 30 then
				dog.x = P.x + 1
				dog.z = P.z
			end
			dog.has = false
			dog.st = "heel"
			D.st = "carry"
			G.sfx("bark")
		end
	end
	dog.ph += (3 + dog.v * 2.1) * dt
	a = clamp(dog.v / 7)
	s = sin(dog.ph)
	run = (dog.v or NAN) > 5
	sit = dog.st == "heel" and (dog.v or NAN) < 0.25
	dog.g.position:set(dog.x, dog.y - (if sit then 0.1 else 0), dog.z)
	dog.g.rotation:set(if dog.y > g + 0.1 then -0.5 else if sit then -0.32 else 0, dog.yaw, 0, "YXZ")
	Js.forEach(dog.leg, function(l, i)
		local p = if run then if (i or NAN) < 2 then s else sin(dog.ph + 2.4) else if i == 0 or i == 3 then s else -s
		l.rotation.x = p * a * 1.1 + (if sit and (i or NAN) > 1 then -0.9 else if sit then 0.3 else 0) + (if dog.y > g + 0.1 then if (i or NAN) < 2 then -1 else 0.9 else 0)
	end)
	dog.body.rotation.x = if run then s * 0.1 else 0
	dog.head.rotation.x = if run then -s * 0.1 else if sit then 0.2 else sin(G.t * 1.3) * 0.06
	dog.tail.rotation.z = sin(G.t * (if sit then 11 else 15)) * 0.5
end
function charge(dt, putt)
	D.pw += D.up * dt / (if T(putt) then 1.5 else 1.15)
	if (D.pw or NAN) >= 1 then
		D.pw = 1
		D.up = -1
	end
	if (D.pw or NAN) <= 0 then
		D.pw = 0
		D.up = 1
	end
	D.bank = damp(D.bank, clamp(I.x, -1, 1) * 0.62, 9, dt)
	D.loft = damp(D.loft, clamp(I.y, -1, 1) * (if T(putt) then 0.12 else 0.2), 9, dt)
end
function launch(x, y, z, yaw, putt)
	local e, n
	e = (if has("disc", "smooth") then 0.25 else 1) * lv(0.5, 1, 1.6) * (0.4 + D.pw)
	n = function()
		return (R() - 0.5) * 2
	end
	Js.Object.assign(D.d, { x = x, y = y, z = z })
	toss(D.d, yaw + n() * 0.035 * e, D.pw, D.bank + n() * 0.09 * e, D.loft + n() * 0.025 * e, D.hand, putt)
	D.x0 = x
	D.z0 = z
	D.pw = 0
	D.up = 1
	G.sfx("whoosh")
end
function line(yaw, putt, from)
	local all, show, n, T_, keep
	all = has("disc", "wind")
	show = all or lv(1, 0.55, 0)
	dots.visible = show > 0
	if not T(show) then
		return
	end
	n = 0
	T_ = 40
	reach(yaw, if T(D.pw) then D.pw else 0.02, D.bank, D.loft, D.hand, putt, from, if all then 1 else 0, function(s, i)
		do
			if math.fmod(i, 5) == 2 and n < T_ then
				do
					local _8 = n
					n += 1
					dots:setMatrixAt(_8, m4:makeTranslation(s.x, s.y, s.z))
				end
			end
		end
	end)
	keep = math.ceil(n * show)
	for i = keep, T_ - 1e-6 do
		dots:setMatrixAt(i, nil_)
	end
	dots.instanceMatrix.needsUpdate = true
end
function pose(a, dt, hold)
	a.x = P.x
	a.z = P.z
	a.vy = 0
	a.y = 0
	a.vz = a.y
	a.vx = a.vz
	a.yaw = G.yaw
	a.look = a.yaw
	if T(hold) then
		a.act = "disc"
		a.u = 0.5
		a.dur = 1000000000
	end
	live(a, dt)
	rider.position:copy(P)
	rider.rotation:set(0, G.yaw, 0)
	fig.raw(a.j)
end
function inHand()
	rider:updateMatrixWorld(true)
	hv:set(0, -0.34, 0.1):applyMatrix4(fig.arm[1].e.matrixWorld)
	flyer.position:copy(hv)
	flyer.rotation:set(if D.st == "aim" then -D.loft else 0.3, G.yaw, if D.st == "aim" then D.bank else 0.2, "YXZ")
end
function discGolf()
	begin("disc", "golf", { [0] = 0, 0 }, { [0] = -205, -155, math.pi })
	Js.Object.assign(S_, { i = 0, card = {}, n = 0 })
	tee()
	G.say("Turn with the stick, then hold Throw for power. While you hold it, the stick tilts the disc.")
end
M.discGolf = discGolf
function tee()
	local h
	h = hole()
	S_.n = 0
	S_.lx = h.t[0]
	S_.lz = h.t[1]
	stand()
	if T(S_.i) then
		G.say("Basket " .. S(h.n) .. ": par 3, " .. S(math.floor(h.len + 0.5)) .. " m.")
	end
end
function stand()
	local a
	D.st = "hold"
	D.pw = 0
	D.up = 1
	D.loft = 0
	D.bank = 0
	S_.yaw = math.atan2(hole().x - S_.lx, hole().z - S_.lz)
	S_.put = gap() < 12.5
	S_.ly = groundAt(S_.lx, S_.lz)
	S_.pin = nil
	a = D.a
	a.act = ""
	a.st = ""
	a.vy = 0
	a.vz = 0
	a.vx = a.vz
	D.view = nil
	pinAt()
end
function pinAt()
	local from, D0, lo, hi
	from = at()
	D0 = gap()
	lo = 0
	hi = 1
	for i = 0, 8 do
		local m = (lo + hi) / 2
		local s = reach(S_.yaw, m, 0, 0, D.hand, S_.put, from, 0)
		local r = hyp(s.x - from.x, s.z - from.z)
		if r > D0 + (if T(S_.put) then 1.2 else -2) then
			hi = m
		else
			lo = m
		end
	end
	S_.pin = (lo + hi) / 2
end
function holed()
	local n, d
	n = S_.n
	d = n - 3
	gain("disc", if n == 1 then 45 else math.max(1.5, 7 - d * 3))
	if n == 1 then
		save.stat.aces = (if save.stat.aces ~= nil then save.stat.aces else 0) + 1
		G.pay(150)
	end
	G.big(
		if n == 1 then "Ace!" else if d == -1 then "Birdie" else if d == 0 then "Par" else if d == 1 then "Bogey" else S(n) .. " throws",
		if n == 1 then "In the basket off the tee. You win $150." else "Basket " .. S(hole().n) .. " in " .. S(n)
	)
	G.sfx(if d <= 0 then "win" else "chime")
	score()
end
function score()
	Js.push(S_.card, S_.n)
	D.st = "next"
	S_.t = 2.4
end
function over()
	local tot, d, was, prize, card
	tot = Js.reduce(S_.card, function(a, b)
		return a + b
	end, 0)
	d = tot - 27
	was = save.best.disc9
	prize = if d <= 0 then 70 else if d <= 6 then 30 else 0
	if not T(was) or tot < was then
		save.best.disc9 = tot
	end
	if prize ~= 0 then
		G.pay(prize)
	end
	gain("disc", 14)
	G.dirty = true
	card = Js.slice(S_.card)
	finish()
	do
		if G.onCard ~= nil then
			G.onCard({
				title = "Disc golf scorecard",
				label = "Basket",
				play = discGolf,
				list = { [0] = 0, 1, 2, 3, 4, 5, 6, 7, 8 },
				card = card,
				pars = Js.fill(Js.Array(9), 3),
				tot = tot,
				d = d,
				prize = prize,
				best = not not T(was) and tot < was,
			})
		end
	end
end
function playFetch()
	do
		if G.jump ~= nil then
			G.jump(-250, -83, math.pi)
		end
	end
	do
		if G.equip ~= nil then
			G.equip("disc")
		end
	end
end
M.playFetch = playFetch
do
	groundAt = W.groundAt
	collide = W.collide
	heightAt = W.heightAt
	SEA = W.SEA
end
w = {}
D = Js.ordered(
	{ st = "carry", pw = 0, up = 1, bank = 0, loft = 0, hand = 1, view = nil, streak = 0, d = Js.ordered({ x = 0, y = 0, z = 0 }, "x y z"), a = ath({ id = 0 }) },
	"st pw up bank loft hand view streak d a"
)
M.D = D
hp = {}
top = function(putt)
	return if T(putt) then 11.5 else 17.5 * K("disc", "snap", 1.13) * K("disc", "snap2", 1.13)
end
sim = {}
flyer = Builder.new():cyl(PAL.coral, 0, 0, 0, 0.15, 0.03, 0, 0, 0, 22, 0.86):cyl(PAL.white, 0, 0.016, 0, 0.085, 0.008, 0, 0, 0, 18):box(PAL.mustard, 0.06, 0.021, 0, 0.03, 0.004, 0.03):mesh()
flyer.visible = false
scene:add(flyer)
dots = THREE.InstancedMesh.new(THREE.SphereGeometry.new(0.07, 8, 6), THREE.MeshBasicMaterial.new({ color = 0xfff3b0 }), 40)
dots.frustumCulled = false
dots.visible = false
scene:add(dots)
m4 = THREE.Matrix4.new()
nil_ = THREE.Matrix4.new():makeScale(0, 0, 0)
dog = (function()
	local g = THREE.Group.new()
	local tan = 0xd99a4e
	local cream = 0xf6e3bf
	local J = function(x, y, z, b)
		local j = THREE.Group.new()
		j.position:set(x, y, z)
		j:add(b:mesh())
		g:add(j)
		return j
	end
	local body = J(0, 0.46, 0, Builder.new():box(tan, 0, 0, 0, 0.26, 0.27, 0.62):box(cream, 0, -0.09, 0.12, 0.2, 0.14, 0.34):box(0x3f7fd0, 0, 0.07, 0.27, 0.28, 0.1, 0.07))
	local head = J(
		0,
		0.66,
		0.36,
		Builder.new()
			:box(tan, 0, 0.04, 0.04, 0.23, 0.22, 0.23)
			:box(cream, 0, -0.01, 0.2, 0.13, 0.11, 0.15)
			:box(PAL.ink, 0, 0.035, 0.285, 0.06, 0.045, 0.03)
			:box(PAL.ink, -0.06, 0.08, 0.16, 0.03, 0.04, 0.02)
			:box(PAL.ink, 0.06, 0.08, 0.16, 0.03, 0.04, 0.02)
			:box(0xa96f30, -0.125, 0.06, -0.01, 0.04, 0.18, 0.11)
			:box(0xa96f30, 0.125, 0.06, -0.01, 0.04, 0.18, 0.11)
	)
	local leg = Js.map({ [0] = { [0] = 0.09, 0.22 }, { [0] = -0.09, 0.22 }, { [0] = 0.09, -0.22 }, { [0] = -0.09, -0.22 } }, function(_9)
		local x = _9[0]
		local z = _9[1]
		return J(x, 0.36, z, Builder.new():box(tan, 0, -0.13, 0, 0.08, 0.28, 0.09):box(cream, 0, -0.31, 0.015, 0.085, 0.09, 0.12))
	end)
	local tail = J(0, 0.54, -0.3, Builder.new():rod(tan, 0, 0, 0, 0, 0.16, -0.18, 0.035):ball(cream, 0, 0.18, -0.2, 0.05))
	g.visible = false
	scene:add(g)
	return { g = g, body = body, head = head, leg = leg, tail = tail, x = 0, y = 0, z = 0, yaw = 0, v = 0, vy = 0, ph = 0, st = "heel", has = false, t = 0 }
end)()
leapH = function()
	return if has("disc", "high") then 2.7 else 1.9
end
paws = function()
	return lv(10.4, 9.6, 8.6) * K("disc", "fast", 1.18)
end
look = function(d, yaw, dt, q)
	if q == nil then
		q = 6
	end
	local v
	do
		if D.view == nil then
			D.view = { x = d.x, y = d.y, z = d.z, yaw = yaw }
		end
		v = D.view
	end
	v.x = damp(v.x, d.x, q, dt)
	v.y = damp(v.y, d.y, q, dt)
	v.z = damp(v.z, d.z, q, dt)
	v.yaw = yaw
	return v
end
BAG.disc = {
	name = "Frisbee",
	verb = "Play",
	tip = "Hold Throw for power and lean the stick to tilt it. Biscuit does the rest.",
	start = function()
		Js.Object.assign(D, { st = "carry", pw = 0, up = 1, bank = 0, loft = 0, view = nil, streak = 0, hold = 0 })
		Js.Object.assign(dog, { x = P.x - cos(G.yaw) * 1.6, z = P.z + sin(G.yaw) * 1.6, y = P.y, st = "heel", has = false, v = 0, vy = 0 })
	end,
}
LIGHT:add("disc")
MODES.disc = function(dt)
	if T(I.hit.use) then
		D.view = nil
		stow()
		return G.say("Good dog, Biscuit.")
	end
	local d = D.d
	if T(I.hit.flip) and has("disc", "forehand") then
		D.hand *= -1
	end
	if D.st == "aim" then
		G.vel.z = 0
		G.vel.x = 0
		G.yaw = dampAngle(G.yaw, G.cam.yaw + 0, 12, dt)
		local a = D.a
		charge(dt, false)
		pose(a, dt, true)
		P.y = groundAt(P.x, P.z, P.y)
		local from = { x = P.x + sin(G.yaw) * 0.5, y = P.y + 1.15, z = P.z + cos(G.yaw) * 0.5, g = P.y }
		line(G.yaw, false, from)
		if not T(I.b.throw) then
			launch(from.x, from.y, from.z, G.yaw, false)
			D.st = "fly"
			act(a, "disc", 0.5)
			a.u = 0.55
			dog.st = "chase"
			dog.t = 0
			dog.plan = 0
			dog.jam = 0
			dots.visible = false
		end
		biscuit(dt)
		return
	end
	dots.visible = false
	if D.st == "fly" and (D.d.t or NAN) < 1.1 then
		pose(D.a, dt)
		G.vel:set(0, 0, 0)
	else
		foot(dt, { light = false })
		if G.mode ~= "disc" then
			D.view = nil
			return
		end
	end
	if D.st == "fly" then
		local end_ = fly(d, dt)
		if T(end_) then
			D.st = "down"
			D.view = nil
			local L = math.floor(hyp(d.x - D.x0, d.z - D.z0) + 0.5)
			if L > (if save.best.toss ~= nil then save.best.toss else 0) then
				save.best.toss = L
			end
			G.say(if T(d.wet) then "Splash. Biscuit doesn’t mind." else S(L) .. " m" .. (if T(d.clip) then ". It clipped something" else "") .. ".")
		end
		if (D.d.t or NAN) > 0.35 and not T(D.view) and D.st == "fly" and hyp(I.x, I.y) < 0.2 then
			look(d, G.cam.yaw, dt)
		end
		if T(D.view) then
			local v = look(d, math.atan2(d.vx, d.vz), dt)
			v.d = 7
			v.h = 0.7
			v.pit = 0.06
			v.k = 1.5
			if hyp(I.x, I.y) > 0.5 then
				D.view = nil
			end
		end
	end
	if D.st == "carry" and T(I.b.throw) and T(G.ground) then
		D.st = "aim"
		D.pw = 0
		D.up = 1
		D.view = nil
	elseif T(I.hit.throw) and D.st ~= "carry" then
		G.say("Biscuit has it. Wait for him to bring it back.")
	end
	biscuit(dt)
end
Js.push(extra, function(dt)
	local bag = G.mode == "disc"
	local on = bag or G.mode == "sport" and SP.skill == "disc"
	local d = D.d
	dog.g.visible = bag
	if T(D.view) and not on then
		D.view = nil
	end
	flyer.visible = on
	if not on then
		dots.visible = false
		return
	end
	if bag and D.st ~= "fly" and D.st ~= "down" then
		if T(dog.has) then
			dog.g:updateMatrixWorld(true)
			flyer.position:set(0, -0.01, 0.3):applyMatrix4(dog.head.matrixWorld)
			flyer.rotation:set(0, dog.yaw, 0)
			d.x = flyer.position.x
			d.y = flyer.position.y
			d.z = flyer.position.z
		else
			inHand()
		end
	elseif not bag and Js.includes({ [0] = "aim", "hold" }, D.st) then
		inHand()
	else
		flyer.position:set(d.x, d.y, d.z)
		local y = math.atan2(d.vx, d.vz)
		flyer.rotation:set(if T(d.slid) then 0 else -(if d.nose ~= nil then d.nose else 0), y, if T(d.slid) then 0 else d.bank, "YXZ")
		flyer:rotateY((if d.t ~= nil then d.t else 0) * -22 * d.hand)
	end
	flyer.scale:setScalar(math.max(1, if T(D.eye) then D.eye:distanceTo(flyer.position) * (if Js.includes({ [0] = "fly", "down", "rest" }, D.st) then 0.075 else 0.045) else 1))
end)
hv = V3.new()
Js.push(extra, function(dt, eye)
	D.eye = eye
end)
G.onTeleport = (function(was)
	return function()
		was()
		if G.mode == "disc" then
			D.view = nil
			D.st = "carry"
			dog.st = "heel"
			dog.has = false
			dog.x = P.x + 1.5
			dog.z = P.z
		end
	end
end)(G.onTeleport)
HOLES = Js.map({
	[0] = { [0] = -205, -162, -214, -217 },
	{ [0] = -222, -226, -190, -276 },
	{ [0] = -181, -284, -214, -323 },
	{ [0] = -204, -327, -138, -301 },
	{ [0] = -129, -296, -66, -254 },
	{ [0] = -58, -246, -92, -201 },
	{ [0] = -100, -193, -158, -207 },
	{ [0] = -168, -214, -180, -262 },
	{ [0] = -187, -250, -187, -172 },
}, function(_10, i)
	local a = _10[0]
	local b = _10[1]
	local x = _10[2]
	local z = _10[3]
	return { t = { [0] = a, b }, x = x, z = z, y = heightAt(x, z), n = i + 1, len = hyp(x - a, z - b) }
end)
M.HOLES = HOLES
do
	local B = Builder.new()
	do
		for _, h in OF(HOLES) do
			local x, y, z
			do
				x = h.x
				y = h.y
				z = h.z
			end
			B:rod(PAL.steel, x, y, z, x, y + 1.55, z, 0.03, 8)
				:cyl(PAL.mustard, x, y + 1.45, z, 0.3, 0.16, 0, 0, 0, 16)
				:cyl(PAL.steel, x, y + 0.62, z, 0.33, 0.03, 0, 0, 0, 16)
				:cyl(PAL.mustard, x, y + 1.62, z, 0.05, 0.1)
			for i = 0, 11 do
				local a = i / 12 * 6.283
				local c = cos(a)
				local s = sin(a)
				B:rod(PAL.steel, x + c * 0.32, y + 0.62, z + s * 0.32, x + c * 0.32, y + 0.84, z + s * 0.32, 0.008, 3)
					:rod(0xdfe4ec, x + c * 0.28, y + 1.38, z + s * 0.28, x + c * 0.05, y + 0.72, z + s * 0.05, 0.009, 3)
			end
			for i = 0, 15 do
				local a = i / 16 * 6.283
				local b = (i + 1) / 16 * 6.283
				B:rod(PAL.steel, x + cos(a) * 0.32, y + 0.84, z + sin(a) * 0.32, x + cos(b) * 0.32, y + 0.84, z + sin(b) * 0.32, 0.012, 4)
			end
			local tx, tz
			do
				local _11 = h.t
				tx = _11[0]
				tz = _11[1]
			end
			local ty = heightAt(tx, tz)
			local a = math.atan2(x - tx, z - tz)
			h.yaw = a
			B:box(PAL.pave, tx, ty + 0.03, tz, 1.6, 0.1, 3, 0, a, 0)
			local s = sign("BASKET " .. S(h.n), 1.7, 0.8, "#36a398", "#fff", "Par 3, " .. S(math.floor(h.len + 0.5)) .. " m", "map")
			local sx = tx + cos(a) * 1.9
			local sz = tz - sin(a) * 1.9
			s.position:set(sx, ty + 1.25, sz)
			s.rotation.y = a + math.pi
			scene:add(s)
			B:rod(PAL.wood, sx + sin(a) * 0.06, ty, sz + cos(a) * 0.06, sx + sin(a) * 0.06, ty + 1.6, sz + cos(a) * 0.06, 0.04)
		end
	end
	scene:add(B:mesh(matS, "map"))
end
S_ = Js.ordered({ A = { [0] = D.a }, b = D.d, i = 0, n = 0, card = {} }, "A b i n card")
post = (function()
	local b = Builder.new():rod(PAL.mustard, 0, 0, 0, 0, 1, 0, 0.02):ball(PAL.mustard, 0, 1.06, 0, 0.08):cone(PAL.mustard, 0, 0.93, 0, 0.078, 0.2, 8, math.pi):mesh()
	b.visible = false
	b.castShadow = false
	scene:add(b)
	return b
end)()
hole = function()
	return HOLES[S_.i]
end
gap = function()
	return hyp(S_.lx - hole().x, S_.lz - hole().z)
end
at = function()
	return { x = S_.lx + sin(S_.yaw) * 0.45, y = S_.ly + 1.15, z = S_.lz + cos(S_.yaw) * 0.45, g = S_.ly }
end
GAMES.disc = {
	step = function(dt)
		local a = D.a
		local h = hole()
		local d = D.d
		O.z = 0
		O.x = 0
		SP.meter = nil
		SP.tags = {}
		do
			if D.st == "hold" then
				if T(I.hit.flip) and has("disc", "forehand") then
					D.hand *= -1
					pinAt()
				end
				S_.yaw -= I.x * abs(I.x) * 1.1 * dt + I.x * 0.12 * dt
				if T(I.b.throw) and not T(S_.used) then
					D.st = "aim"
					D.pw = 0
					D.up = 1
				end
				if not T(I.b.throw) then
					S_.used = false
				end
				dots.visible = false
			else
				do
					if D.st == "aim" then
						charge(dt, S_.put)
						line(S_.yaw, S_.put, at())
						a.act = "disc"
						a.u = math.min(0.5, a.u + dt * 2)
						SP.meter = { v = D.pw, pin = if T(lv(1, 1, 0)) then S_.pin else nil }
						if not T(I.b.throw) then
							S_.n += 1
							local p = at()
							launch(p.x, p.y, p.z, S_.yaw, S_.put)
							D.st = "fly"
							a.act = "disc"
							a.u = 0.56
							a.dur = 0.5
							S_.used = true
							dots.visible = false
						end
					else
						do
							if D.st == "fly" then
								local end_ = false
								do
									local i = 0
									while i < 3 and not T(end_) do
										end_ = fly(d, dt / 3)
										local r = hyp(d.x - h.x, d.z - h.z)
										local y = d.y - h.y
										local v = hyp(d.vx, d.vy, d.vz)
										if not T(d["in"]) and not T(d.miss) and r < (if has("disc", "putt") then 0.46 else 0.34) and y > 0.62 and y < 1.48 then
											if v < 15 * lv(1.3, 1, 0.85) then
												d["in"] = true
												end_ = true
												G.sfx("chain")
											else
												d.miss = true
												d.vx *= -0.2
												d.vz *= -0.2
												G.sfx("chain")
												G.say("Too hard. It bounced off the chains.")
											end
										end
										i += 1
									end
								end
								if T(end_) then
									if T(d["in"]) then
										d.x = h.x + 0.1
										d.z = h.z
										d.y = h.y + 0.68
										d.slid = true
										holed()
									else
										local L = math.floor(hyp(d.x - S_.lx, d.z - S_.lz) + 0.5)
										if not T(S_.put) and L > (if save.best.toss ~= nil then save.best.toss else 0) then
											save.best.toss = L
										end
										if T(d.wet) or hyp(d.x - h.x, d.z - h.z) > 140 then
											S_.n += 1
											G.say("Out of bounds. One penalty throw, and you go again from here.")
										else
											S_.lx = d.x
											S_.lz = d.z
											gain("disc", if T(S_.put) then 0.3 else 0.8)
											G.say(S(if gap() < 9.5 then Js.toFixed(gap(), 1) else math.floor(gap() + 0.5)) .. " m to the basket.")
										end
										if (S_.n or NAN) >= 8 then
											G.big("Picked up", "Eight is the limit. On to the next basket.")
											score()
										else
											D.st = "rest"
											S_.t = 0.8
										end
									end
								end
							else
								do
									if D.st == "rest" then
										S_.t -= dt
										if S_.t < 0 then
											stand()
										end
									else
										do
											if D.st == "next" then
												do
													S_.t -= dt
													if S_.t < 0 or (S_.t or NAN) < 1.4 and T(I.hit.throw) then
														do
															S_.i += 1
															local _12 = S_.i
															if _12 < 9 then
																tee()
															else
																return over()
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
			end
		end
		if not T(SP.on) then
			return
		end
		a.x = S_.lx + cos(S_.yaw) * 0.62
		a.z = S_.lz - sin(S_.yaw) * 0.62
		a.y = 0
		a.look = S_.yaw
		if D.st == "aim" then
			local u = a.u
			live(a, dt)
			a.act = "disc"
			a.u = u
		else
			live(a, dt)
		end
		a.y = groundAt(a.x, a.z) - FLOOR
		drawYou(a)
		drawCrew({})
		local dist = gap()
		local eg = if T(D.eye) then D.eye:distanceTo(hv:set(h.x, h.y, h.z)) else 50
		post.visible = eg > 16
		post.position:set(h.x, h.y + 1.6, h.z)
		post.scale:setScalar(math.max(1.5, eg * 0.06))
		if Js.includes({ [0] = "hold", "aim" }, D.st) then
			local v
			do
				if SP.view == nil then
					SP.view = {}
				end
				v = SP.view
			end
			Js.Object.assign(v, {
				x = damp(if v.x ~= nil then v.x else S_.lx, S_.lx, 9, dt),
				y = damp(if v.y ~= nil then v.y else S_.ly, S_.ly, 9, dt),
				z = damp(if v.z ~= nil then v.z else S_.lz, S_.lz, 9, dt),
				yaw = S_.yaw,
				d = if T(S_.put) then 3.8 else 4.6,
				h = if T(S_.put) then 1.35 else 1.6,
				pit = -0.04,
				k = 8,
			})
		else
			local v
			do
				if SP.view == nil then
					SP.view = {}
				end
				v = SP.view
			end
			local q = 5.5
			Js.Object.assign(v, {
				x = damp(v.x, d.x, q, dt),
				y = damp(v.y, d.y, q, dt),
				z = damp(v.z, d.z, q, dt),
				yaw = if hyp(d.vx, d.vz) > 1.5 then math.atan2(d.vx, d.vz) else v.yaw,
				d = 6.5,
				h = 0.9,
				pit = 0.04,
				k = 1.8,
			})
		end
		windAt(S_.lx, S_.ly + 6, S_.lz, w)
		SP.wind = w
		SP.name = "Disc golf"
		SP.num = S(if dist < 9.5 then Js.toFixed(dist, 1) else math.floor(dist + 0.5))
		SP.unit = "m to go"
		local t = Js.reduce(S_.card, function(x, y)
			return x + y - 3
		end, 0)
		SP.rows = { [0] = "Basket " .. S(h.n) .. " of 9, par 3", "Throw " .. S(S_.n + (if Js.includes({ [0] = "hold", "aim" }, D.st) then 1 else 0)) }
		if LEN(S_.card) ~= 0 then
			Js.push(SP.rows, if T(t) then S(abs(t)) .. " " .. (if t > 0 then "over" else "under") .. " par" else "Level par")
		end
		if has("disc", "forehand") then
			Js.push(SP.rows, if (D.hand or NAN) > 0 then "Backhand" else "Forehand")
		end
	end,
	pads = function(add)
		if Js.includes({ [0] = "hold", "aim" }, D.st) then
			add("throw", if T(S_.put) then "Putt" else "Throw", "Space", "main big")
			if has("disc", "forehand") and D.st == "hold" then
				add("flip", if (D.hand or NAN) > 0 then "Forehand" else "Backhand", "KeyE")
			end
		elseif D.st == "next" then
			add("throw", "Next", "Space", "main")
		end
	end,
	stop = function()
		flyer.visible = false
		dots.visible = false
		post.visible = dots.visible
		D.view = nil
		D.st = "carry"
	end,
	S = S_,
}
Js.on[discGolf].kind = "golf"
return M
