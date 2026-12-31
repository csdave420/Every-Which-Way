--!strict
-- Falling, parachutes, hot air balloons, and picking yourself up after a tumble.
local C = script.Parent.Parent.Controllers
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)

local abs, clamp = math.abs, math.clamp
local damp = Num.damp
local SEA = Space.SEA
local Air = {}
Air.look = 0 -- which way the camera faces, set by the camera
Air.flare = 1
Air.heat = 0.5
Air.height = 0

local fallTop, flipT, flips, noPack, auto = 0, 0, 0, false, false
local speed, lean, stretch = 0, 0, 0
local bx, by, bz, aloft = 0, 0, 0, 0
local SPLASH = Color3.fromRGB(216, 244, 245)

-- the ground or the sea beneath you, and whether it's water. `drop` is how far you fell this frame, so nothing is skipped.
local function below(drop: number?): (number, boolean)
	local g = Space.ground(Move.x, Move.z, Move.y, 0.5 + math.max(0, drop or 0))
	if not g then
		return Move.y - 100, false
	end
	return math.max(g, SEA), g < SEA - 0.5
end

local function onto(mode: string, info: any?)
	Move.set(mode, info)
end

----- falling
local function falling(dt: number): ()
	local fx, fz = Move.face(Air.look)
	local ix, iy = Input.x, Input.y
	local wx, wz = fx * iy - fz * ix, fz * iy + fx * ix
	local side = 17 * State.k("chute", "track", 1.4)
	local w = Space.wind(Move.x, Move.y, Move.z)
	Move.vx = damp(Move.vx, wx * side + w.x, 0.9, dt)
	Move.vz = damp(Move.vz, wz * side + w.z, 0.9, dt)
	local most = State.k("chute", "slow", 40, 50)
	Move.vy += (-9.8 * 1.6 + (if Move.vy < 0 then 9.8 * 1.6 * (Move.vy / most) ^ 2 else 0)) * dt
	if Input.hit("flip") and flipT <= 0 and State.has("chute", "flip") then
		flipT = 0.8
		Fx.sound("hop")
	end
	if flipT > 0 then
		flipT -= dt
		if flipT <= 0 then
			flips += 1
		end
	end
	Move.x += Move.vx * dt
	Move.y += Move.vy * dt
	Move.z += Move.vz * dt
	if Move.vx ^ 2 + Move.vz ^ 2 > 4 then
		Move.yaw = Num.dampAngle(Move.yaw, math.atan2(Move.vx, Move.vz), 3, dt)
	end
	local floor, wet = below(-Move.vy * dt)
	local h = Move.y - floor
	Air.height = h
	Move.speed = -Move.vy
	Fx.shake = math.max(Fx.shake, clamp(-Move.vy / 50, 0, 1) * 0.05)
	Fx.loop("wind", clamp(-Move.vy / 60, 0, 0.7), 0.8 - Move.vy / 60)
	local pack = State.owns("chute")
	if not pack and not noPack and Move.vy < -14 then
		noPack = true
		Move.say("No parachute! Aim for water.")
	end
	if pack and (Input.hit("open") or (h < 42 and fallTop - floor > 90)) then
		if not Input.hit("open") then
			Move.say("Your reserve opened by itself.")
		end
		return onto("chute")
	end
	if h <= 0.1 then
		Move.y = floor
		local hit = -Move.vy
		Fx.puff(Move.x, floor, Move.z, 16, 5, 0.6, if wet then SPLASH else nil)
		if wet then
			Fx.sound("splash")
			if hit > 22 then
				Move.hurt((hit - 22) * 1.6)
			end
			Move.y = SEA - 1.5
			Move.vx, Move.vy, Move.vz = 0, 0, 0
			return onto("foot")
		end
		Fx.sound("bump")
		Move.hurt(clamp((hit - 8) * 2.6, 6, 100))
		Move.vx, Move.vy, Move.vz = Move.vx * 0.4, 5, Move.vz * 0.4
		return onto("tumble", { why = if hit > 20 then "You bounced. Open the parachute sooner next time." else "Rough landing." })
	end
	local extra = if flipT > 0 then CFrame.new(0, 3, 0) * CFrame.Angles((1 - flipT / 0.8) * math.pi * 2, 0, 0) * CFrame.new(0, -3, 0) else nil
	Move.place(0, -Input.x * 0.3, extra)
end

Move.add({
	name = "fall",
	enter = function(from: string)
		fallTop, flipT, flips, noPack = Move.y, 0, 0, false
		Move.seat(nil)
		if State.owns("chute") and from ~= "roll" then
			Move.say("Steer with the stick, then open your parachute.")
		end
	end,
	step = falling,
	exit = function()
		Fx.loop("wind", 0, 1)
	end,
	buttons = function()
		local list = {}
		if State.owns("chute") then
			table.insert(list, { "open", "Open" })
		end
		if State.has("chute", "flip") then
			table.insert(list, { "flip", "Flip" })
		end
		return list
	end,
})

----- under the parachute
local function floating(dt: number): ()
	local k = State.k
	local pull = Input.down("flare")
	local good = pull and Air.flare > 0
	Air.flare = clamp(Air.flare + (if pull then -dt / k("chute", "flare", 5.1, 3.2) else dt / 3), 0, 1)
	Move.yaw -= Input.x * 1.05 * k("chute", "turn", 1.45) * dt
	lean = damp(lean, Input.x * 0.5, 4, dt)
	speed = damp(speed, if good then 3.6 else (9 + Input.y * 3.5) * k("chute", "fast", 1.28), 1.5, dt)
	Move.vy = damp(Move.vy, if good then -1.5 elseif pull then -6.5 else (-4.7 - math.max(0, Input.y) * 2.2 - abs(Input.x) * 1.1) * k("chute", "float", 0.78), 2.4, dt)
	local fx, fz = Move.face()
	local w = Space.wind(Move.x, Move.y, Move.z)
	Move.vx, Move.vz = fx * speed + w.x, fz * speed + w.z
	Move.x += Move.vx * dt
	Move.z += Move.vz * dt
	Move.y += (Move.vy + w.up * 0.7) * dt
	stretch = damp(stretch, 1, 4, dt)
	local d, n = Space.wall(Move.x, Move.y + 1, Move.z, fx, fz, 1.6, 0.6)
	if d and n then
		Move.yaw = math.atan2(n.X, n.Z)
		Move.x += n.X * 0.6
		Move.z += n.Z * 0.6
	end
	local floor, wet = below()
	Air.height = Move.y - floor
	Move.speed = math.sqrt(Move.vx ^ 2 + Move.vz ^ 2)
	Fx.loop("wind", 0.12, 0.8)
	if Move.y <= floor + 0.05 then
		Move.y = floor
		local down, across = -Move.vy, Move.speed
		if wet then
			Fx.sound("splash")
			Fx.puff(Move.x, SEA, Move.z, 14, 4, 0.5, SPLASH)
			Move.y = SEA - 1.5
			Move.vx, Move.vy, Move.vz = 0, 0, 0
			return onto("foot")
		end
		Fx.sound("land")
		if down > k("chute", "boots", 9, 6.2) then
			Move.hurt(8 + (down - 6) * 2.5)
			Move.vx, Move.vy, Move.vz = Move.vx * 0.6, 1, Move.vz * 0.6
			return onto("tumble", { why = "Landed hot. Hold Flare just before you touch down." })
		elseif across > k("chute", "boots", 17, 13) then
			Move.vx, Move.vy, Move.vz = Move.vx * 0.6, 1, Move.vz * 0.6
			return onto("tumble", { why = "Too fast. Turn into the wind and flare before you land." })
		end
		Net.ask("Land")
		Fx.puff(Move.x, Move.y, Move.z, 6, 1.6, 0.25)
		Move.vx, Move.vy, Move.vz = 0, 0, 0
		if down < 2.6 then
			Move.say("Soft as a feather.")
		end
		task.wait() -- let the landing be judged while the parachute is still up
		return onto("foot")
	end
	Move.place(if good then 0.25 else 0, -lean)
end

Move.add({
	name = "chute",
	enter = function()
		speed = math.sqrt(Move.vx ^ 2 + Move.vz ^ 2)
		Air.flare, lean, stretch = 1, 0, 0.1
		Move.offset = CFrame.new(0, 3, 0)
		Move.yaw = Air.look
		Fx.sound("whoosh")
		if not auto then
			auto = true
			Move.say("Hold Flare just before you touch down. The wind carries you too, so land facing into it.")
		end
	end,
	step = floating,
	exit = function()
		Fx.loop("wind", 0, 1)
	end,
	buttons = function()
		return { { "flare", "Flare" } }
	end,
})

----- a hot air balloon: the wind turns as you climb, so height is your steering
local function ballooning(dt: number): ()
	local k = State.k
	local perk = ({ 0.84, 1, 1.28 })[Move.tier]
	local burn, vent = Input.down("jump"), Input.down("less") or Input.down("sprint")
	Air.heat = clamp(
		Air.heat
			+ (
					(if burn then 0.24 * perk * k("balloon", "burner", 1.45) else 0)
					- (if vent then 0.34 * perk * k("balloon", "vent", 1.5) else 0)
					- (0.022 + Air.heat * 0.012) * k("balloon", "warm", 0.6)
				)
				* dt,
		0,
		1
	)
	local floor = below()
	local top = k("balloon", "high", 820, 520)
	by = damp(by, (Air.heat - 0.5) * 15 * (if Move.y > top and Air.heat > 0.5 then 0 else 1), k("balloon", "quick", 1.1, 0.5), dt)
	local up = Move.y > floor + 0.15
	local w = Space.wind(Move.x, Move.y, Move.z)
	local tw = 1.55 * k("balloon", "tail", 1.4) * clamp((Move.y - floor) / 12, 0, 1)
	local nudge = k("balloon", "side", 4.5, 0) * clamp((Move.y - floor) / 6, 0, 1)
	local fx, fz = Move.face(Air.look)
	local ease = if up then 0.3 else 5
	bx = damp(bx, if up then w.x * tw + (fx * Input.y - fz * Input.x) * nudge else 0, ease, dt)
	bz = damp(bz, if up then w.z * tw + (fz * Input.y + fx * Input.x) * nudge else 0, ease, dt)
	local far = math.sqrt(Move.x ^ 2 + Move.z ^ 2)
	if far > 1500 then
		bx -= Move.x / far * 6 * dt
		bz -= Move.z / far * 6 * dt
	end
	if bx ^ 2 + bz ^ 2 > 0.04 then
		local m = math.sqrt(bx ^ 2 + bz ^ 2)
		local d, n = Space.wall(Move.x, Move.y + 1, Move.z, bx / m, bz / m, 1.6 + m * dt, 1)
		if d and n then
			bx, bz = n.X * 1.5, n.Z * 1.5
		end
	end
	Move.x += bx * dt
	Move.z += bz * dt
	Move.y += (by + (if up then w.up * 0.5 else 0)) * dt
	if up then
		aloft += dt
	end
	if Move.y <= floor then
		if aloft > 15 then
			Move.say("Touchdown.")
		end
		aloft = 0
		if by < -3.5 then
			Fx.kick(if State.has("balloon", "basket") then 0 else 0.3)
			Fx.sound("land")
		end
		Move.y = floor
		by = math.max(0, by)
	end
	Air.height = Move.y - floor
	Move.vx, Move.vy, Move.vz = bx, by, bz
	Move.speed = math.sqrt(bx ^ 2 + bz ^ 2)
	Move.yaw += dt * 0.015
	Body.mine.burn = burn
	local character = Move.character
	local ride = character and character:FindFirstChild("Ride")
	if ride then
		for _, part in ride:GetChildren() do
			if part.Name == "Flame" and part:IsA("BasePart") then
				part.Transparency = if burn then 0.1 else 1
			end
		end
	end
	Fx.loop("wind", if burn then 0.5 else 0.04, if burn then 1.7 else 0.7)
	Move.place(0, 0)
end

Move.add({
	name = "balloon",
	enter = function()
		Air.heat, bx, by, bz, aloft = 0.45, 0, 0, 0, 0
		Move.say("Hold Burn to rise. The wind blows a different way at each height, so climb or sink to steer.")
	end,
	step = ballooning,
	exit = function()
		Body.mine.burn = false
		Fx.loop("wind", 0, 1)
	end,
	buttons = function()
		return { { "jump", "Burn" }, { "less", "Vent" } }
	end,
})

----- a tumble
local left, spins, backTo = 0, 0, ""
Move.add({
	name = "tumble",
	enter = function(_, info: any)
		left, spins = 1.1, 0
		backTo = info and info.back or ""
		Move.seat(nil)
		if info and info.why then
			Move.say(info.why)
		end
	end,
	step = function(dt: number)
		left -= dt
		local g = Space.ground(Move.x, Move.z, Move.y, 0.8) or Move.y
		local floor = math.max(g, SEA - 1)
		Move.vy -= 16 * dt
		local m = math.sqrt(Move.vx ^ 2 + Move.vz ^ 2)
		if m > 0.2 then
			local d, n = Space.wall(Move.x, Move.y + 0.6, Move.z, Move.vx / m, Move.vz / m, 0.5 + m * dt, 0.2)
			if d and n then
				Move.vx, Move.vz = n.X * m * 0.3, n.Z * m * 0.3
			end
		end
		Move.x += Move.vx * dt
		Move.y += Move.vy * dt
		Move.z += Move.vz * dt
		if Move.y < floor then
			Move.y = floor
			if Move.vy < -3 then
				Fx.puff(Move.x, floor, Move.z, 4, 1.6, 0.25)
			end
			Move.vy = math.max(0, -Move.vy * 0.25)
			local slow = math.exp(-2.6 * dt)
			Move.vx *= slow
			Move.vz *= slow
		end
		spins += dt * 7 * clamp(left, 0, 1)
		Move.place(0, 0)
		if left <= 0 and Move.y <= floor + 0.1 then
			Move.vx, Move.vy, Move.vz = 0, 0, 0
			if backTo ~= "" and Move.ride then -- back on, where you landed
				local mode = backTo
				Move.seat(Move.ride)
				Move.set(mode)
			else
				Move.set("foot")
			end
		end
	end,
})

function Air.off() -- stepping out of something high up
	Move.off()
	if Air.height > 12 then
		Move.set("fall")
	end
end

return Air
