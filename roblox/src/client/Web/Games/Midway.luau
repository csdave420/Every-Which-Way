--!nocheck
-- The midway
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, S, NAN, OF, LEN = Js.T, Js.S, Js.NAN, Js.OF, Js.LEN
local W_sport = require(Web.Games.Sport)
local W_sky = require(Web.Games.Sky)
local W_jobs = require(Web.Jobs)
local W_fair = require(Web.Games.Fair)
local S_, PAL, G, SP, Builder, R, you, scene = W_fair.S, W_sport.PAL, W_sport.G, W_sport.SP, W_sport.Builder, W_sport.R, W_fair.you, W_sport.scene
local fig, save, sin, gain, V3, THREE, lerp, damp = W_sport.fig, W_sport.save, W_sport.sin, W_sport.gain, W_sport.V3, W_sport.THREE, W_sport.lerp, W_sport.damp
local abs, I, ease, clamp, lv, KINDS, matS, cos = W_sport.abs, W_sport.I, W_fair.ease, W_sport.clamp, W_sport.lv, W_fair.KINDS, W_sport.matS, W_sport.cos
local P, rider, play, fee, win, STAND, K, W = W_sport.P, W_sport.rider, W_fair.play, W_fair.fee, W_fair.win, W_fair.STAND, W_sport.K, W_sport.W
local spots, extra, J, mat, sign, hyp, finish, strand = W_sport.spots, W_sky.extra, W_jobs.J, W_sport.mat, W_sport.sign, W_sport.hyp, W_sport.finish, W_sky.strand
local M = {}
local Y0, KB, HS, WM, sway, bottles, tie, bal, HOLES, mallet, moles, botI
local ballM, puck, stack, over, tickets, stand, topple, drawBottles, putMoles, capM, teddy, wears
local at, cross, LIFT, SLAM, T4, mole, ted, star, p4, q4, e4, o4
local WIND, TOSS, PRIZES
Y0 = W.FUN.y
over = function(title, text, best)
	finish()
	G.big(title, text)
	G.sfx(if T(best) then "win" else "chime")
end
tickets = function(n)
	return S(n) .. " prize " .. (if n == 1 then "ticket" else "tickets")
end
stand = function(x, z, yaw)
	P:set(x, Y0, z)
	G.yaw = yaw
	rider.position:copy(P)
	rider.rotation:set(0, yaw, 0)
	fig.raw(you.j)
end
cross = function()
	local V
	do
		if SP.cam == nil then
			SP.cam = { eye = V3.new(), look = V3.new(), fov = 50, el = 0, yaw = 0 }
		end
		V = SP.cam
	end
	V.hide = false
	return V
end
HS = { x = 879, z = 131, h = 6.6 }
do
	local b = Builder.new()
	local x, z, h
	do
		x = HS.x
		z = HS.z
		h = HS.h
	end
	b:box(PAL.cream, x, Y0 + h / 2 + 0.6, z, 1.1, h + 1.2, 0.3)
		:box(PAL.red, x, Y0 + h / 2 + 0.6, z - 0.17, 0.22, h, 0.06)
		:box(PAL.wood, x, Y0 + 0.2, z - 0.5, 2, 0.4, 1.8)
		:cyl(PAL.ink, x, Y0 + 0.5, z - 0.9, 0.26, 0.24, 0, 0, 0, 12)
		:cyl(PAL.mustard, x, Y0 + h + 1.5, z - 0.2, 0.5, 0.16, math.pi / 2, 0, 0, 18)
	for i = 1, 6 do
		b:box(({ [0] = PAL.teal, PAL.teal, PAL.mustard, PAL.mustard, PAL.coral, PAL.red })[i - 1], x + (if math.fmod(i, 2) ~= 0 then 0.36 else -0.36), Y0 + 0.6 + i * h / 7, z - 0.17, 0.3, 0.12, 0.06)
	end
	W.addBox(x, z, 1, 0.6, Y0 - 1, Y0 + h + 1)
	scene:add(b:mesh(matS, "map"))
	local s = sign("HIGH STRIKER", 4, 0.9, "#d93a30", "map")
	s.position:set(x, Y0 + h + 2.6, z - 0.1)
	s.rotation.y = math.pi
	scene:add(s)
end
puck = Builder.new():box(PAL.mustard, 0, 0, 0, 0.46, 0.16, 0.14):mesh()
puck.position:set(HS.x, Y0 + 0.75, HS.z - 0.24)
scene:add(puck)
mallet = Builder.new():rod(PAL.wood, 0, -0.25, 0.05, 0, -0.25, 1.05, 0.03, 6):cyl(PAL.red, 0, -0.25, 1.1, 0.11, 0.34, math.pi / 2 - math.pi / 2, 0, 0, 10):mesh()
mallet.visible = false
fig.arm[1].e:add(mallet)
LIFT = { [0] = 0.92, 0, -0.12, 0, -0.2, 0, 0, 0, -2.75, 0.1, -0.5, -2.75, -0.1, -0.5, -0.1, 0.14, 0.2, 0, 0.1, -0.14, 0.2, 0 }
SLAM = { [0] = 0.78, 0, 0.75, 0, -0.3, 0, 0, 0, -0.85, -0.1, -0.2, -0.85, 0.1, -0.2, -0.6, 0.18, 0.7, 0, -0.3, -0.18, 0.7, 0 }
KINDS.strike = {
	start = function()
		if not T(fee(2)) then
			return
		end
		play("strike", "High striker", { [0] = HS.x, HS.z - 4.4, 0, Y0 }, { n = 0, bells = 0, best = 0, st = "aim", u = 0, h = 0, vh = 0 })
		you.j = Js.cat(STAND)
		mallet.visible = true
		G.cam.yaw = 0.5
		G.say("Three swings. Tap Swing when the needle is in the green.")
	end,
	step = function(dt)
		S_.t += dt
		S_.was = S_.u
		local sp = (1.15 + S_.n * 0.32) * lv(0.8, 1, 1.25)
		do
			if S_.st == "aim" then
				S_.u += dt * sp
				local v = 1 - abs(math.fmod(S_.u, 2) - 1)
				local z = { [0] = K("fair", "strong", 0.86, 0.92), 1.02 }
				SP.meter = { v = v * 1.08, zone = z }
				ease(you, LIFT, dt, 9)
				if T(I.hit.now) and (S_.t or NAN) > 0.4 then
					local q = v * 1.08
					S_.pow = if q >= (z[0] or NAN) and q <= (z[1] or NAN) then 1 else if q > (z[1] or NAN) then 0.93 else clamp(q / z[0]) * 0.97
					S_.st = "swing"
					S_.w = 0.16
				end
			else
				ease(you, SLAM, dt, 24)
				do
					local _1 = S_.st == "swing"
					if _1 then
						S_.w -= dt
						_1 = S_.w <= 0
					end
					if _1 then
						S_.st = "fly"
						S_.vh = math.sqrt(2 * 9.8 * HS.h) * (if S_.pow == 1 then 1.06 else S_.pow)
						G.sfx("bonk")
						G.shake = 0.12
						S_.top = 0
					end
				end
				if S_.st == "fly" then
					S_.vh -= 9.8 * dt
					S_.h += S_.vh * dt
					if (S_.h or NAN) >= (HS.h or NAN) and (S_.vh or NAN) > 0 then
						S_.vh = -1
						S_.bells += 1
						S_.rung = true
						G.sfx("bell")
						gain("fair", 3, { [0] = "Rang the bell" })
					end
					S_.top = math.max(S_.top, S_.h)
					if (S_.h or NAN) <= 0 then
						S_.h = 0
						S_.best = math.max(S_.best, S_.top)
						if not T(S_.rung) then
							G.say(Js.toFixed(math.min(HS.h - 0.1, S_.top), 1) .. " m of " .. S(HS.h) .. " m. " .. (if (S_.top or NAN) > 5.4 then "So close!" else "Wait for the green."))
						end
						S_.rung = false
						S_.n += 1
						S_.st = if (S_.n or NAN) >= 3 then "end" else "aim"
						S_.w = 1.2
						S_.u = R() * 0.3
						S_.t = 0
					end
				end
				do
					local _2 = S_.st == "end"
					if _2 then
						S_.w -= dt
						_2 = S_.w <= 0
					end
					if _2 then
						local b = S_.bells
						local w = win(if b == 3 then 5 else b)
						gain("fair", 1)
						return over(
							if T(b) then S(b) .. " " .. (if b == 1 then "bell" else "bells") .. "!" else "Not today",
							if T(w) then "You win " .. S(tickets(w)) .. "." else "Your best was " .. Js.toFixed(S_.best, 1) .. " m.",
							b
						)
					end
				end
			end
		end
		stand(HS.x + 0.1, HS.z - 2.2, 0)
		SP.view = { x = HS.x, y = Y0, z = HS.z - 1.4, yaw = 0.5, d = 7.6, h = 2.6, pit = -0.12, k = 4, fov = 62 }
		SP.num = S(math.min(3, S_.n + 1)) .. "/3"
		SP.unit = "swings"
		SP.sub = if T(S_.bells) then S(S_.bells) .. " " .. (if S_.bells == 1 then "bell" else "bells") else "Ring the bell"
	end,
	pads = function(add)
		add("now", "Swing", "Space", "main big")
	end,
	stop = function()
		mallet.visible = false
		S_.h = 0
		puck.position.y = Y0 + 0.75
	end,
}
KB = { x = 893, y = Y0 + 1.42, z = 131.6 }
bottles = Js.Array.from({ length = 6 }, function()
	return {}
end)
botI = THREE.InstancedMesh.new(
	Builder.new():cyl(PAL.cream, 0, 0.13, 0, 0.085, 0.26, 0, 0, 0, 10):cyl(PAL.cream, 0, 0.3, 0, 0.06, 0.1, 0, 0, 0, 8, 0.55):cyl(PAL.red, 0, 0.12, 0, 0.088, 0.06, 0, 0, 0, 10):build(),
	mat,
	6
)
ballM = Builder.new():ball(PAL.white, 0, 0, 0, 0.075, 0.075, 0.075, 2):box(PAL.red, 0, 0, 0, 0.02, 0.152, 0.1):mesh()
botI.frustumCulled = false
botI.castShadow = true
ballM.visible = false
scene:add(botI, ballM)
do
	local b = Builder.new():box(PAL.wood, KB.x, KB.y - 0.06, KB.z, 1.7, 0.12, 0.5):box(PAL.dark, KB.x, KB.y - 0.75, KB.z, 1.5, 1.3, 0.4)
	scene:add(b:mesh(matS, "map"))
end
stack = function()
	local i = 0
	do
		for _, _3 in OF({ [0] = { [0] = 0, 3 }, { [0] = 1, 2 }, { [0] = 2, 1 } }) do
			local row = _3[0]
			local n = _3[1]
			do
				for k = 0, n - 1e-6 do
					do
						local _17 = bottles[i]
						local _5 = KB.x + (k - (n - 1) / 2) * 0.21
						local _6 = KB.y + row * 0.355
						local _7 = KB.z
						local _8 = 0
						local _9 = 0
						local _10 = 0
						local _11 = 0
						local _12 = 0
						local _13 = 0
						local _14 = 0
						local _15 = false
						local _16 = if row == 2 then { [0] = 3, 4 } else if row == 1 then { [0] = k, k + 1 } else nil
						local _4 = i
						i += 1
						Js.Object.assign(_17, { x = _5, y = _6, z = _7, vx = _8, vy = _9, vz = _10, rx = _11, rz = _12, wx = _13, wz = _14, down = _15, on = _16, i = _4 })
					end
				end
			end
		end
	end
end
stack()
topple = function(b, vx, vy, vz)
	if T(b.down) then
		return
	end
	Js.Object.assign(b, { down = true, vx = vx, vy = vy, vz = vz, wx = (R() - 0.3) * 9 + vz * 1.6, wz = (R() - 0.5) * 9 - vx * 2 })
	S_.hits += 1
end
drawBottles = function()
	Js.forEach(bottles, function(b, i)
		T4:compose(p4:set(b.x, b.y, b.z), q4:setFromEuler(e4:set(b.rx, 0, b.rz)), o4)
		botI:setMatrixAt(i, T4)
	end)
	botI.instanceMatrix.needsUpdate = true
end
T4 = THREE.Matrix4.new()
p4 = V3.new()
q4 = THREE.Quaternion.new()
e4 = THREE.Euler.new()
o4 = V3.new(1, 1, 1)
drawBottles()
WIND = { [0] = 0.92, 0, -0.05, -0.75, 0, 0.7, 0, 0, -1.35, 0.15, -0.3, -1.1, -1.35, -1.75, -0.4, 0.08, 0.3, 0, 0.3, -0.1, 0.35, 0.2 }
TOSS = { [0] = 0.92, 0, 0.3, 0.7, -0.2, -0.5, 0, 0, 0.3, 0.3, -0.8, -1.4, 0.15, -0.2, -0.4, 0.06, 0.4, 0, 0.45, -0.08, 0.5, 0.5 }
KINDS.cans = {
	start = function()
		if not T(fee(2)) then
			return
		end
		play("cans", "Knock ’em down", { [0] = KB.x, 126.6, 0, Y0 }, { n = 0, balls = 3, hits = 0, all = 0, ax = 0, ay = 0.3, st = "aim", ph = R() * 9 })
		stack()
		you.j = Js.cat(STAND)
		G.say("Three stacks, three balls each. Move the aim, then tap Throw. Low and central knocks the most down.")
	end,
	step = function(dt)
		S_.t += dt
		local wob = lv(0.09, 0.15, 0.21) * K("fair", "aim", 0.5)
		local wx = sin(G.t * 2.1 + S_.ph) * wob + sin(G.t * 3.7) * wob * 0.4
		local wy = cos(G.t * 1.7 + S_.ph * 2) * wob * 0.8
		if S_.st ~= "fly" then
			S_.ax = clamp(S_.ax - I.x * 0.95 * dt, -0.9, 0.9)
			S_.ay = clamp(S_.ay + I.y * 0.8 * dt, -0.05, 1.15)
		end
		local tx = KB.x + S_.ax + wx
		local ty = KB.y + S_.ay + wy
		if S_.st == "aim" then
			ease(you, WIND, dt, 8)
			if T(I.hit.now) and (S_.t or NAN) > 0.3 then
				S_.st = "fly"
				S_.bt = 0
				S_.balls -= 1
				local D = KB.z - 128.2
				local T_ = D / 15
				S_.b = Js.ordered({ x = KB.x - 0.35, y = Y0 + 1.75, z = 128.3, vx = (tx - KB.x + 0.35) / T_, vy = (ty - Y0 - 1.75 + 4.9 * T_ * T_) / T_, vz = 15 }, "x y z vx vy vz")
				S_.before = S_.hits
				G.sfx("stroke")
			end
		end
		if S_.st == "fly" then
			ease(you, TOSS, dt, 20)
			local b = S_.b
			S_.bt += dt
			for k = 0, 2 do
				local h = dt / 3
				b.vy -= 9.8 * h
				b.x += b.vx * h
				b.y += b.vy * h
				b.z += b.vz * h
				if (b.vz or NAN) > 0 then
					for _, o in OF(bottles) do
						if T(o.down) or abs(b.z - o.z) > 0.16 then
							continue
						end
						local dx = b.x - o.x
						local dy = b.y - o.y - 0.17
						if abs(dx) < 0.165 and abs(dy) < 0.25 then
							local f = 1 - abs(dx) / 0.165
							topple(o, -dx * 9 + (R() - 0.5), 0.8 + R() * 1.4, 3 + f * 4.5)
							for _, q in OF(bottles) do
								if not T(q.down) and q ~= o and hyp(q.x - o.x, q.y - o.y) < 0.42 and R() < 0.28 + f * 0.5 then
									topple(q, (q.x - o.x) * 7, 1 + R(), 1.4 + R() * 2.6)
								end
							end
							b.vz *= 0.5
							b.vx *= 0.6
							G.sfx("bonk")
						end
					end
				end
				if b.z > 132.4 and (b.vz or NAN) > 0 then
					b.vz *= -0.25
					G.sfx("kick")
				end
				if b.y < Y0 + 0.08 then
					b.y = Y0 + 0.08
					b.vy *= -0.4
				end
			end
			local moved = true
			while moved do
				moved = false
				for _, o in OF(bottles) do
					if not T(o.down) and T(o.on) and LEN(Js.filter(bottles, function(q)
						return Js.includes(o.on, q.i) and not T(q.down)
					end)) < 2 then
						local lost = Js.find(bottles, function(q)
							return Js.includes(o.on, q.i) and q.down
						end)
						topple(o, if lost ~= nil then (lost.x - o.x) * 3 else 0, 0.1, 0.4)
						moved = true
					end
				end
			end
			if (S_.bt or NAN) > 1.35 then
				local left = LEN(Js.filter(bottles, function(o)
					return not T(o.down)
				end))
				local got = S_.hits - S_.before
				if got ~= 0 then
					gain("fair", got * 0.35)
				end
				if not (left ~= 0) or (S_.balls or NAN) <= 0 then
					if not (left ~= 0) then
						S_.all += 1
						gain("fair", 3, { [0] = "Cleared the stack" })
						G.sfx("win")
						if (S_.balls or NAN) >= 2 then
							S_.bonus = (if S_.bonus ~= nil then S_.bonus else 0) + 1
							G.say("All down with one ball!")
						end
					end
					S_.st = "next"
					S_.w = 0.9
				else
					S_.st = "aim"
					G.say(S(left) .. " left.")
				end
			end
		end
		do
			local _18 = S_.st == "next"
			if _18 then
				S_.w -= dt
				_18 = S_.w <= 0
			end
			if _18 then
				S_.n += 1
				S_.balls = 3
				if (S_.n or NAN) >= 3 then
					local w = win(S_.all * 2 + (if S_.bonus ~= nil then S_.bonus else 0))
					save.best.cans = math.max(if save.best.cans ~= nil then save.best.cans else 0, S_.hits)
					do
						if G.scored ~= nil then
							G.scored("cans", S_.hits)
						end
					end
					return over(S(S_.hits) .. " of 18", if T(w) then "You win " .. S(tickets(w)) .. "." else "Clear a whole stack to win tickets.", S_.all)
				end
				stack()
				S_.st = "aim"
			end
		end
		for _, o in OF(bottles) do
			if T(o.down) then
				o.vy -= 9.8 * dt
				o.x += o.vx * dt
				o.y += o.vy * dt
				o.z += o.vz * dt
				o.rx += o.wx * dt
				o.rz += o.wz * dt
				if o.z > 132.3 then
					o.z = 132.3
					o.vz *= -0.2
				end
				if o.y < Y0 + 0.08 then
					o.y = Y0 + 0.08
					o.vy *= -0.25
					o.vx *= 0.8
					o.vz *= 0.8
					o.wx *= 0.7
					o.wz *= 0.7
				end
			end
		end
		drawBottles()
		ballM.visible = S_.st == "fly"
		if T(S_.b) then
			ballM.position:set(S_.b.x, S_.b.y, S_.b.z)
		end
		stand(KB.x + 0.55, 127.9, 0)
		local V = cross()
		V.eye:set(KB.x - 0.25, Y0 + 1.95, 127.1)
		V.yaw = math.atan2(KB.x - V.eye.x, KB.z - V.eye.z) + S_.ax * 0.06
		V.el = math.atan2(KB.y + 0.4 - V.eye.y, KB.z - V.eye.z) + S_.ay * 0.04
		V.fov = 46
		V.look:copy(P)
		if S_.st == "aim" then
			SP.tags = { [0] = { x = tx, y = ty, z = KB.z - 0.2, t = "", cls = "aim" } }
		end
		SP.num = S_.balls
		SP.unit = if S_.balls == 1 then "ball left" else "balls left"
		SP.sub = "Stack " .. S(math.min(3, S_.n + 1)) .. " of 3"
		if T(S_.hits) then
			Js.push(SP.rows, S(S_.hits) .. " down")
		end
	end,
	pads = function(add)
		add("now", "Throw", "Space", "main big")
	end,
	stop = function()
		ballM.visible = false
		stack()
		drawBottles()
	end,
}
WM = { x = 910, z = 131 }
HOLES = { [0] = { [0] = -1.05, 0 }, { [0] = -0.52, 0.34 }, { [0] = 0, 0 }, { [0] = 0.52, 0.34 }, { [0] = 1.05, 0 } }
mole = function(c)
	return Builder.new()
		:cyl(c, 0, 0.1, 0, 0.15, 0.3, 0, 0, 0, 12)
		:ball(c, 0, 0.26, 0, 0.15, 0.15, 0.15, 2)
		:ball(if PAL.pink ~= nil then PAL.pink else 0xf29a9a, 0, 0.25, -0.15, 0.045)
		:ball(PAL.ink, 0.06, 0.31, -0.12, 0.022)
		:ball(PAL.ink, -0.06, 0.31, -0.12, 0.022)
		:box(0xffffff, 0, 0.19, -0.145, 0.05, 0.05, 0.02)
		:mesh()
end
moles = Js.map(HOLES, function()
	local g = {
		[0] = mole(0x7a5238),
		mole(PAL.mustard),
		Builder.new()
			:cyl(0xf4f0ea, 0, 0.1, 0, 0.13, 0.3, 0, 0, 0, 12)
			:ball(0xf4f0ea, 0, 0.26, 0, 0.14, 0.14, 0.14, 2)
			:ball(0xf4f0ea, 0.06, 0.46, 0, 0.035, 0.13, 0.03)
			:ball(0xf4f0ea, -0.06, 0.46, 0, 0.035, 0.13, 0.03)
			:ball(0xf29a9a, 0, 0.26, -0.14, 0.03)
			:ball(PAL.ink, 0.055, 0.31, -0.12, 0.02)
			:ball(PAL.ink, -0.055, 0.31, -0.12, 0.02)
			:mesh(),
	}
	local f = THREE.Group.new()
	f:add(Js.unpack(g))
	scene:add(f)
	return { f = f, g = g, up = 0, k = 0, t = 0, st = 0, bop = 0 }
end)
do
	local b = Builder.new()
	b:box(PAL.teal, WM.x, Y0 + 0.55, WM.z - 0.6, 3, 1.1, 1.3):box(PAL.coral, WM.x, Y0 + 1.12, WM.z - 0.6, 3.1, 0.08, 1.4)
	for _, _19 in OF(HOLES) do
		local x = _19[0]
		local z = _19[1]
		b:cyl(PAL.ink, WM.x + x, Y0 + 1.17, WM.z - 0.85 + z, 0.2, 0.02, 0, 0, 0, 14)
	end
	scene:add(b:mesh(matS, "map"))
end
putMoles = function()
	return Js.forEach(moles, function(m, i)
		m.f.position:set(WM.x + HOLES[i][0], Y0 + 0.72 + m.up * 0.46 - m.bop * 0.1, WM.z - 0.85 + HOLES[i][1])
		m.f.scale:set(1 + m.bop * 0.25, 1 - m.bop * 0.4, 1 + m.bop * 0.25)
		Js.forEach(m.g, function(g, k)
			g.visible = k == m.k
		end)
	end)
end
putMoles()
KINDS.mole = {
	start = function()
		if not T(fee(2)) then
			return
		end
		play("mole", "Whack-a-mole", { [0] = WM.x, 126.6, 0, Y0 }, { left = 40, pts = 0, next = 1, bops = 0, miss = 0 })
		for _, m in OF(moles) do
			Js.Object.assign(m, { up = 0, st = 0, bop = 0 })
		end
		you.j = Js.cat(STAND)
		mallet.visible = true
		G.say(
			if T(Js.document.body.classList:contains("touch"))
				then "Tap the moles. Gold ones are worth 3. Leave the rabbit alone!"
				else "Hit the matching button. Gold moles are worth 3. Leave the rabbit alone!"
		)
	end,
	step = function(dt)
		S_.t += dt
		S_.left -= dt
		local go = 1 - S_.left / 40
		local stay = lerp(1.25, 0.62, go) * lv(1.25, 1, 0.8)
		S_.next -= dt
		if S_.next <= 0 then
			local F = Js.filter(moles, function(m)
				return m.st == 0 and (m.up or NAN) < 0.05
			end)
			if LEN(F) ~= 0 then
				local m = F[math.floor(R() * LEN(F))]
				local r = R()
				m.st = 1
				m.k = if r < 0.12 then 1 else if r < 0.28 then 2 else 0
				m.t = stay * (if m.k == 1 then 0.75 else 1)
			end
			S_.next = lerp(0.85, 0.34, go) * (0.7 + R() * 0.6) * lv(1.2, 1, 0.85)
		end
		Js.forEach(moles, function(m, i)
			m.up = damp(m.up, if m.st == 1 then 1 else 0, 16, dt)
			m.bop = damp(m.bop, 0, 7, dt)
			do
				local _20 = m.st == 1
				if _20 then
					m.t -= dt
					_20 = m.t <= 0
				end
				if _20 then
					m.st = 0
					if m.k ~= 2 then
						S_.miss += 1
					end
				end
			end
			if T(I.hit["m" .. S(i)]) then
				S_.sw = 0.22
				S_.at = i
				if m.st == 1 or (m.up or NAN) > 0.55 and (m.bop or NAN) < 0.1 then
					local v = ({ [0] = 1, 3, -2 })[m.k]
					m.st = 0
					m.bop = 1
					S_.pts = math.max(0, S_.pts + v)
					if v > 0 then
						S_.bops += 1
						gain("fair", 0.3)
						G.sfx("bonk")
					else
						G.sfx("bad")
						G.say("Not the rabbit!")
					end
					S_.pop = { i = i, t = 0.6, s = if v > 0 then "+" .. S(v) else S(v) }
				else
					G.sfx("tick")
				end
			end
		end)
		putMoles()
		S_.sw = math.max(0, (if S_.sw ~= nil then S_.sw else 0) - dt)
		ease(you, if (S_.sw or NAN) > 0 then SLAM else LIFT, dt, if (S_.sw or NAN) > 0 then 26 else 12)
		stand(WM.x + (if S_.at ~= nil then HOLES[S_.at][0] * 0.5 else 0), 128.4, 0)
		local V = cross()
		V.eye:set(WM.x, Y0 + 3.1, 127.9)
		V.yaw = 0
		V.el = -0.62
		V.fov = 50
		V.hide = true
		V.look:set(WM.x, Y0, 129)
		SP.tags = Js.map(moles, function(m, i)
			return {
				x = WM.x + HOLES[i][0],
				y = Y0 + 1.38,
				z = WM.z - 0.85 + HOLES[i][1],
				t = if (S_.pop and S_.pop.i) == i and (S_.pop.t or NAN) > 0 then S_.pop.s else "",
				k = "m" .. S(i),
				cls = "mole",
			}
		end)
		if T(S_.pop) then
			S_.pop.t -= dt
		end
		SP.num = S_.pts
		SP.unit = if S_.pts == 1 then "point" else "points"
		SP.sub = S(math.max(0, math.ceil(S_.left))) .. " s left"
		if (S_.left or NAN) <= 0 then
			local n = S_.pts
			local w = win(if n >= 40 then 5 else if n >= 30 then 4 else if n >= 22 then 3 else if n >= 14 then 2 else if n >= 7 then 1 else 0)
			local best = n > (if save.best.mole ~= nil then save.best.mole else 0)
			save.best.mole = math.max(n, if save.best.mole ~= nil then save.best.mole else 0)
			do
				if G.scored ~= nil then
					G.scored("mole", n)
				end
			end
			gain("fair", 1 + n * 0.12)
			return over(S(n) .. " points", (if best and T(n) then "Your best yet! " else "") .. (if T(w) then "You win " .. S(tickets(w)) .. "." else ""), w)
		end
	end,
	pads = function(add)
		if not T(Js.document.body.classList:contains("touch")) then
			for i = 4, 0, -1 do
				add("m" .. S(i), S(i + 1), "Digit" .. S(i + 1))
			end
		end
	end,
	stop = function()
		mallet.visible = false
		for _, m in OF(moles) do
			Js.Object.assign(m, { up = 0, st = 0, bop = 0 })
		end
		putMoles()
	end,
}
PRIZES = Js.ordered(
	{ cap = { [0] = "Comet cap", 6, "Wear it anywhere." }, balloon = { [0] = "Star balloon", 9, "It floats along behind you." }, teddy = { [0] = "Big teddy", 18, "Rides on your back." } },
	"cap balloon teddy"
)
M.PRIZES = PRIZES
capM = Builder.new():ball(PAL.blue, 0, 0.25, -0.015, 0.195, 0.155, 0.195, 2):box(PAL.mustard, 0, 0.245, 0.2, 0.22, 0.028, 0.16):ball(PAL.mustard, 0, 0.4, -0.01, 0.035):mesh()
ted = Builder.new()
	:ball(0xb9793f, 0, 0.4, -0.42, 0.21, 0.24, 0.17, 2)
	:ball(0xb9793f, 0, 0.74, -0.42, 0.17, 0.16, 0.15, 2)
	:ball(0xe9c79a, 0, 0.7, -0.56, 0.08, 0.065, 0.05)
	:ball(PAL.ink, 0, 0.73, -0.6, 0.022)
	:ball(PAL.ink, 0.06, 0.78, -0.55, 0.018)
	:ball(PAL.ink, -0.06, 0.78, -0.55, 0.018)
	:ball(PAL.red, 0, 0.57, -0.52, 0.07, 0.05, 0.05)
for _, s in OF({ [0] = -1, 1 }) do
	ted:ball(0xb9793f, s * 0.13, 0.88, -0.42, 0.065):ball(0xb9793f, s * 0.22, 0.5, -0.36, 0.07, 0.12, 0.08):ball(0xb9793f, s * 0.15, 0.2, -0.46, 0.085, 0.08, 0.13)
end
teddy = ted:mesh()
star = Builder.new():ball(PAL.mustard, 0, 0, 0, 0.2, 0.2, 0.1, 1)
for i = 0, 4 do
	local a = i / 5 * 6.283
	star:cone(PAL.mustard, sin(a) * 0.26, cos(a) * 0.26, 0, 0.12, 0.26, 6, 0, 0, -a)
end
bal = star:mesh()
bal.visible = false
teddy.visible = false
capM.visible = teddy.visible
fig.head:add(capM)
fig.body:add(teddy)
scene:add(bal)
wears = function(k)
	return not not T(save.own["pz_" .. S(k)]) and save.opt["wear_" .. S(k)] ~= false
end
M.wears = wears
sway = V3.new()
tie = V3.new()
Js.push(extra, function(dt, eye)
	local m = G.mode
	local show = m ~= "title" and rider.visible
	local busy = Js.includes({ [0] = "dive", "swim", "hang", "sport", "hunt" }, m)
	do
		local _21 = wears("cap")
		local _22 = if T(_21) then not T(fig.helmet.visible) else _21
		capM.visible = if T(_22) then not Js.includes({ [0] = "dive", "hunt" }, m) else _22
	end
	do
		local _23 = wears("teddy")
		local _24 = if T(_23) then not busy else _23
		local _25 = if T(_24) then m ~= "fall" else _24
		teddy.visible = if T(_25) then m ~= "chute" else _25
	end
	local on
	do
		local _26 = wears("balloon")
		local _27 = if T(_26) then not busy else _26
		local _28 = if T(_27) then not T(G.veh) else _27
		local _29 = if T(_28) then m ~= "fall" else _28
		local _30 = if T(_29) then m ~= "chute" else _29
		on = if T(_30) then show else _30
	end
	bal.visible = on
	if not T(on) then
		return
	end
	fig.body:updateWorldMatrix(true, false)
	tie:set(0.2, 0.45, -0.3):applyMatrix4(fig.body.matrixWorld)
	if sway:distanceTo(tie) > 5 then
		sway:copy(tie)
	end
	sway.x = damp(sway.x, tie.x - sin(G.yaw) * 0.3, 3, dt)
	sway.z = damp(sway.z, tie.z - cos(G.yaw) * 0.3, 3, dt)
	sway.y = damp(sway.y, tie.y, 6, dt)
	bal.position:set(sway.x + sin(G.t * 1.1) * 0.06, sway.y + 1.35 + sin(G.t * 1.7) * 0.05, sway.z)
	bal.rotation.y = sin(G.t * 0.8) * 0.7
	strand(function(u, o)
		return o:set(lerp(tie.x, bal.position.x, u), lerp(tie.y, bal.position.y - 0.22, u), lerp(tie.z, bal.position.z, u))
	end, 0xfffaf0, 0.7, eye)
end)
Js.push(extra, function()
	puck.position.y = Y0 + 0.75 + (if SP.kind == "strike" and T(SP.on) then clamp(S_.h, 0, HS.h) else 0)
end)
at = function(x, z, label, k)
	return Js.push(spots, {
		x = x,
		z = z,
		y = Y0,
		r = 3,
		label = label,
		on = function()
			return not T(SP.on) and not T(G.testing) and not T(J.on)
		end,
		go = function()
			return KINDS[k].start()
		end,
	})
end
at(HS.x, HS.z - 3.4, "High striker, $2", "strike")
at(KB.x, 127, "Knock ’em down, $2", "cans")
at(WM.x, 127, "Whack-a-mole, $2", "mole")
Js.push(spots, {
	x = 927,
	z = 127,
	y = Y0,
	r = 3,
	label = "Prize booth",
	on = function()
		return not T(SP.on) and not T(G.testing) and not T(J.on)
	end,
	go = function()
		local _31
		do
			if G.onPrizes ~= nil then
				_31 = G.onPrizes()
			end
		end
		return _31
	end,
})
return M
