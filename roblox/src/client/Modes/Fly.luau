--!strict
-- Planes, gliders and hang gliders. Speed comes from the engine, from height, or from rising air; turning comes from banking.
local C = script.Parent.Parent.Controllers
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Num = require(Shared.Util.Num)
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)

local sin, cos, clamp = math.sin, math.cos, math.clamp
local damp = Num.damp
local SEA = Space.SEA

local Fly = {}
Fly.throttle = 0
Fly.airspeed = 0
Fly.stall = false
Fly.lift = 0
Fly.airborne = false
Fly.height = 0

local v, vy, pitch, bank, aloft, winch, towed = 0, 0, 0, 0, 0, 0, 0
local trick, side, over, warned = 0, 1, 0, -99

local function k(skill: string, yes: number, no: number?): number
	return State.k(Move.ride or "plane", skill, yes, no)
end

local function crash(why: string, wet: boolean)
	Fx.puff(Move.x, Move.y + 1, Move.z, 30, 9, 1.4, if wet then Color3.fromRGB(216, 244, 245) else nil)
	Fx.sound(if wet then "splash" else "bump")
	Fx.kick(0.8)
	Move.hurt(if wet then 30 else 45)
	Move.off()
	Move.vx, Move.vy, Move.vz = 0, if wet then 0 else 5, 0
	if wet then
		Move.y = SEA - 1.5
		Move.say(why)
		Move.set("foot")
	else
		Move.set("tumble", { why = why })
	end
end

local function floorAt(x: number, z: number, y: number, up: number): (number, boolean)
	local g = Space.height(x, z, y, up)
	if not g then
		return -100, false
	end
	return if g < SEA - 0.5 then SEA else g, g < SEA - 0.5
end

local function home(dt: number) -- the edge of the map
	if Move.x ^ 2 + Move.z ^ 2 > 2000 ^ 2 then
		Move.yaw = Num.dampAngle(Move.yaw, math.atan2(-Move.x, -Move.z), 0.8, dt)
		if Move.t - warned > 12 then
			warned = Move.t
			Move.say("Turning back toward the island.")
		end
	end
end

local function flying(dt: number): ()
	local id = Move.ride or "plane"
	local gl = id == "glider"
	local s = State.spec("fly", id, Move.tier)
	local T, D, Vs, rot = s.T * k("pull", 1.2), s.D * k("top", 0.85) * k("slim", 0.8), s.Vs * k("stall", 0.85), s.rot * k("short", 0.75)
	local most = k("steep", 1.28, s.bank)
	local up = Input.y * (if State.p.opt.invert then -1 else 1)
	if not gl then
		Fly.throttle = clamp(Fly.throttle + ((if Input.down("more") then 1 else 0) - (if Input.down("less") then 1 else 0)) * 0.75 * dt, 0, 1)
	end
	if Input.hit("stunt") then
		if Fly.airborne and State.has(id, "barrel") and trick <= 0 then
			trick, side = 1.15, if Input.x < 0 then -1 else 1
			Fx.sound("whoosh")
		elseif gl and not Fly.airborne and towed <= 0 then
			towed = 2.6
			Move.say("The cable’s pulling. Pull back when you’re moving fast.")
		end
	end
	if trick > 0 then
		trick = math.max(0, trick - dt)
	end
	local brakes = gl and Input.down("less")
	local w = Space.wind(Move.x, Move.y, Move.z)
	local along = w.x * sin(Move.yaw) + w.z * cos(Move.yaw)
	local air = if Fly.airborne then v else v - along
	Fly.airspeed = math.max(0, air)
	local h, wet = floorAt(Move.x, Move.z, Move.y, 1.2)
	local drag = (D + (if brakes then 0.005 else 0)) * v * v
	Fly.height = Move.y - h

	if not Fly.airborne then
		local paved = (Space.ground(Move.x, Move.z, Move.y, 1.2) ~= nil) and (Space.kind == 2 or Space.kind == 3)
		if towed > 0 then
			towed -= dt
			v += 11 * dt
		end
		v += (T * Fly.throttle - drag - (if Fly.throttle > 0.05 or towed > 0 then (if paved then 0.15 else 1.4) elseif Input.y < -0.3 then 6 elseif gl then 1.6 else 2.6) * clamp(v, 0, 1)) * dt
		if v < 0.1 and Fly.throttle < 0.02 and towed <= 0 then
			v = 0
		end
		Move.yaw -= Input.x * clamp(v / 5, -1, 1) * 0.9 / (1 + v * 0.05) * dt
		bank = damp(bank, 0, 6, dt)
		Move.x += sin(Move.yaw) * v * dt
		Move.z += cos(Move.yaw) * v * dt
		local fx, fz = Move.face()
		local g1, g0 = floorAt(Move.x + fx * 1.6, Move.z + fz * 1.6, Move.y, 1.2), floorAt(Move.x - fx * 1.6, Move.z - fz * 1.6, Move.y, 1.2)
		local g = (g1 + g0) / 2
		pitch = damp(pitch, math.atan2(g1 - g0, 3.2) + (if air > rot and up > 0.1 then 0.16 else 0), 5, dt)
		if g < Move.y - 0.7 then
			Fly.airborne, vy, v = true, 0, math.max(air, 4)
		else
			Move.y = g
		end
		if air > rot * 0.97 and (up > 0.12 or air > rot * 1.28 or (gl and air > rot)) then
			Fly.airborne, v, pitch, aloft = true, air, 0.1, 0
			Move.y += 0.15
			if gl and Move.y < 60 then
				winch = 13 * State.k("glider", "winch", 1.5)
			end
			Fx.sound("whoosh")
		end
		local d = Space.wall(Move.x, Move.y + 1.2, Move.z, fx, fz, 3.4 + v * dt, 1)
		if d and d < 3.2 + v * dt then
			if v > 6 then
				return crash("Straight into a wall.", false)
			end
			v = 0
		end
		if wet then
			return crash("Off the end and into the sea.", true)
		end
	else
		aloft += dt
		local slow = clamp(v / Vs, 0, 1)
		local bite = clamp(v / (Vs * 1.1), 0.25, 1)
		local tp = up * (if up > 0 then 0.5 else 0.62) + (if gl then clamp(-0.042 - (s.trim - v) * 0.022, -0.3, 0.12) else 0.02 + (if Fly.throttle < 0.25 and v < Vs * 1.35 then -0.1 else 0))
		if winch > 0 then
			winch -= dt
			tp = 0.68
			v = damp(v, 30, 2, dt)
			if winch <= 0 then
				Move.say("Cable released. Look for birds circling: that’s rising air.")
			end
		end
		if slow < 1 then
			tp = math.min(tp, -(1 - slow) * 1.3)
		end
		pitch = damp(pitch, tp, 1.9 * bite, dt)
		bank = damp(bank, Input.x * most, 2.3 * k("roll", 1.45) * bite, dt)
		Move.yaw -= 9.8 * math.tan(bank) / math.max(v, 14) * dt
		v = math.max(3, v + (T * Fly.throttle - drag * (1 + bank * bank * 0.25) - 9.8 * sin(pitch)) * dt)
		local bump = (0.02 + w.s * 0.011 + math.max(0, -w.up) * 0.05) * dt
		bank += (sin(Move.t * 3.2) + sin(Move.t * 5.3 + 1)) * bump
		pitch += (sin(Move.t * 3.9) + sin(Move.t * 2.2)) * bump * 0.45
		Fly.lift = damp(Fly.lift, Space.lift(Move.x, Move.y, Move.z, State.k("glider", "cloud", 660, 460)) + w.up, 2, dt)
		vy = sin(pitch) * v - (1 - slow * slow) * 9 - (if brakes then 3.5 else 0) + (if gl then Fly.lift * (if Fly.lift > 0 then State.k("glider", "nose", 1.35) else 1) else Fly.lift * 0.5)
		Move.x += (sin(Move.yaw) * cos(pitch) * v + w.x) * dt
		Move.z += (cos(Move.yaw) * cos(pitch) * v + w.z) * dt
		Move.y = math.min(Move.y + vy * dt, 900)
		Fly.stall = slow < 0.98
		home(dt)
		local fx, fz = Move.face()
		h, wet = floorAt(Move.x, Move.z, Move.y, 2 + math.max(0, -vy * dt))
		local d = Space.wall(Move.x, Move.y + 1.3, Move.z, fx, fz, 4 + v * dt, 1.5)
		if d and d < 3 + v * dt then
			return crash("That was not on the flight plan.", false)
		end
		if Move.y <= h then
			local ahead = floorAt(Move.x + fx * 4, Move.z + fz * 4, Move.y, 3)
			local rise = (ahead - h) / 4
			local gs = math.max(0, v * cos(pitch) + along)
			local sink = -vy + rise * gs
			local hard, rough = k("wheels", 12.5, 8.5), k("field", 1.6)
			if wet then
				return crash("Splash.", true)
			elseif sink > hard or math.abs(bank) > 0.75 * rough or rise > 0.45 * rough then
				return crash(if sink > hard then "Too steep, too fast." else "Rough ground.", false)
			end
			Move.y = h
			Fly.airborne, winch, v = false, 0, gs
			Fx.kick(clamp(sink * 0.05, 0.04, 0.3))
			Fx.sound("land")
			Fx.puff(Move.x, h, Move.z, 6, 2, 0.4)
			if aloft > 3 then
				Move.say(if sink < 2 then "Lovely landing." elseif sink < 4.5 then "Good landing." else "Firm landing.")
			end
		end
	end
	Move.vx, Move.vy, Move.vz = sin(Move.yaw) * v, if Fly.airborne then vy else 0, cos(Move.yaw) * v
	Move.speed = if Fly.airborne then v else math.max(0, v)
	Body.mine.power = Fly.throttle
	Body.mine.speed = 0
	Fx.loop("wind", clamp((if gl then 0 else Fly.throttle * 0.25) + v / 160, 0, 0.5), 0.6 + v / 60 + (if gl then 0 else Fly.throttle * 0.5))
	local spin = if trick > 0 then side * Num.smooth(0, 1, 1 - trick / 1.15) * math.pi * 2 else 0
	Move.place(pitch, -bank, if spin ~= 0 then CFrame.new(0, 4, 0) * CFrame.Angles(0, 0, -spin) * CFrame.new(0, -4, 0) else nil)
end

Move.add({
	name = "fly",
	enter = function()
		v, vy, pitch, bank, aloft, winch, towed, trick = 0, 0, 0, 0, 0, 0, 0, 0
		Fly.throttle, Fly.airborne, Fly.stall, Fly.lift = 0, false, false, 0
		Move.say(
			if Move.ride == "glider"
				then (if Move.y > 100 then "Tap Launch to go. Keep the nose level to glide furthest." else "Tap Launch for the cable, then pull back to climb.")
				else "Hold Power for the engine. When you’re fast enough, pull back to take off."
		)
	end,
	step = flying,
	exit = function()
		Fly.airborne = false
		Body.mine.power = 0
		Fx.loop("wind", 0, 1)
	end,
	buttons = function()
		if Move.ride == "glider" then
			return { { "stunt", if State.has("glider", "barrel") then "Launch / roll" else "Launch" }, { "less", "Air brakes" } }
		end
		local list = { { "more", "Power +" }, { "less", "Power −" } }
		if State.has("plane", "barrel") then
			table.insert(list, { "stunt", "Roll" })
		end
		return list
	end,
})

----- hang glider: run off a hill, or into a good wind, and it lifts you
local function hanging(dt: number): ()
	local perk = ({ 0.84, 1, 1.28 })[Move.tier]
	local up = Input.y * (if State.p.opt.invert and Fly.airborne then -1 else 1)
	local w = Space.wind(Move.x, Move.y + 1.5, Move.z)
	local Vs = 8 * k("stall", 0.85)
	local h, wet = floorAt(Move.x, Move.z, Move.y, 1)
	local fx, fz = Move.face()
	Fly.height = Move.y - h
	if not Fly.airborne then -- running with the wing on your shoulders
		local head = -(w.x * fx + w.z * fz)
		v = damp(v, math.max(0, Input.y) * 7.6 * k("run", 1.2), 2.2, dt)
		Move.yaw -= Input.x * 2 * dt
		pitch, bank = damp(pitch, 0, 8, dt), damp(bank, 0, 8, dt)
		if not Space.wall(Move.x, Move.y + 1, Move.z, fx, fz, 1 + v * dt, 0.4) then
			Move.x += fx * v * dt
			Move.z += fz * v * dt
		end
		local g = floorAt(Move.x, Move.z, Move.y, 1)
		local down = Move.y - floorAt(Move.x + fx * 4.5, Move.z + fz * 4.5, Move.y, 1)
		if g < Move.y - 0.9 or (v + head > Vs * 0.66 and Input.y > 0.3 and down > 1.4) then
			Fly.airborne, aloft = true, 0
			v = math.max(v + head + 1.2, 6.2)
			vy = 0.5
			pitch = if v < Vs then -0.2 else 0.02
			Fx.sound("whoosh")
		else
			Move.y = g
		end
		if wet then
			Move.off()
			return
		end
	else
		aloft += dt
		local slow = clamp(v / Vs, 0, 1)
		local tp = up * (if up > 0 then 0.36 else 0.5) + clamp(-0.09 - (11.5 - v) * 0.03, -0.3, 0.1)
		if slow < 1 then
			tp = math.min(tp, -(1 - slow) * 1.2)
		end
		pitch = damp(pitch, tp, 2.2, dt)
		bank = damp(bank, Input.x * k("steep", 1.05, 0.78), 2.2 * k("roll", 1.45), dt)
		Move.yaw -= 9.8 * math.tan(bank) / math.max(v, 9) * dt
		if Input.hit("stunt") and State.has("hang", "loop") and over <= 0 and v > 11 then
			over = 1.3
			Fx.sound("whoosh")
		end
		over = math.max(0, over - dt)
		local D = 0.0052 / perk * k("slim", 0.8)
		v = math.max(2.5, v + (-D * v * v * (1 + bank * bank * 0.3) - 9.8 * sin(pitch)) * dt)
		Fly.lift = damp(Fly.lift, Space.lift(Move.x, Move.y, Move.z, k("cloud", 660, 460)) + w.up, 2, dt)
		vy = damp(vy, sin(pitch) * v - (1 - slow * slow) * 4.5 + Fly.lift * (if Fly.lift > 0 then k("nose", 1.35) else 1), 6, dt)
		Move.x += (fx * cos(pitch) * v + w.x) * dt
		Move.z += (fz * cos(pitch) * v + w.z) * dt
		Move.y = math.min(Move.y + vy * dt, 900)
		Fly.stall = slow < 0.98
		home(dt)
		local d, n = Space.wall(Move.x, Move.y + 1.2, Move.z, fx, fz, 2 + v * dt, 1)
		if d and n then
			Move.off()
			Move.vx, Move.vy, Move.vz = n.X * 4, 0, n.Z * 4
			Move.hurt(12)
			Move.set("tumble", { why = "Mind the wall." })
			return
		end
		h, wet = floorAt(Move.x, Move.z, Move.y, 1.4 + math.max(0, -vy * dt))
		if Move.y <= h then
			if wet then
				Fx.sound("splash")
				Move.y = SEA - 1.5
				Move.off()
				return
			end
			local across = v + w.x * fx + w.z * fz
			local down = -vy
			Move.y = h
			Fly.airborne = false
			Fx.sound("land")
			Fx.puff(Move.x, h, Move.z, 5, 1.6, 0.25)
			if across > k("feet", 17, 12.5) or down > k("feet", 7, 4.6) then
				Move.off()
				Move.hurt(8 + down * 1.5)
				Move.vx, Move.vy, Move.vz = fx * across * 0.5, 1, fz * across * 0.5
				Move.set("tumble", { why = "Pull back to slow down just before you land." })
				return
			end
			v = math.min(across, 5)
			if aloft > 4 then
				Move.say("On your feet. Nicely done.")
			end
		end
	end
	Move.vx, Move.vy, Move.vz = fx * v, if Fly.airborne then vy else 0, fz * v
	Move.speed = v
	Fly.airspeed = v
	Body.mine.speed = if Fly.airborne then 0 else v
	Fx.loop("wind", if Fly.airborne then clamp(v / 50, 0.05, 0.4) else 0, 0.7 + v / 40)
	local loop = if over > 0 then (1 - over / 1.3) * math.pi * 2 else 0
	Move.place(pitch, -bank, if loop ~= 0 then CFrame.new(0, 4, 0) * CFrame.Angles(loop, 0, 0) * CFrame.new(0, -4, 0) else nil)
end

Move.add({
	name = "hang",
	enter = function()
		v, vy, pitch, bank, aloft, over = 0, 0, 0, 0, 0, 0
		Fly.airborne, Fly.lift, Fly.stall = false, 0, false
		Move.say("Face downhill and run. A steep slope or a strong wind will lift you.")
	end,
	step = hanging,
	exit = function()
		Fly.airborne = false
		Fx.loop("wind", 0, 1)
	end,
	buttons = function()
		return if State.has("hang", "loop") then { { "stunt", "Loop" } } else {}
	end,
})

return Fly
