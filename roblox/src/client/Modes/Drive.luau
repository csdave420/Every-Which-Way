--!strict
-- Cars, motorcycles and the truck. A tug on the handbrake in a car starts a drift; the stick sets the angle and the
-- throttle holds it.
local C = script.Parent.Parent.Controllers
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)

local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp
local damp, wrap = Num.damp, Num.wrap
local SEA = Space.SEA

local Drive = {}
Drive.v = 0
Drive.drift = 0 -- which way you're drifting, or 0
Drive.angle = 0
Drive.boost = -99 -- seconds of boost left, then counts down through its recharge
Drive.nitro = 0 -- boosts carried in a race
Drive.points, Drive.mult, Drive.said, Drive.saidAt = 0, 1, "", -9 -- the drift chain
Drive.last, Drive.lastAt = 0, -9
Drive.rolling = false

local mv, steer, vy, vg, lastY, air = 0, 0, 0, 0, 0, false
local da, dw, dt0, lean, pitch, roll = 0, 0, 0, 0, 0, 0
local run, cool, near = 0, 0, 0
local roadX, roadY, roadZ, roadYaw, wetT = 0, 0, 0, 0, 0

local function spec(): any
	return State.spec("drive", Move.ride or "car", Move.tier)
end
local function k(skill: string, yes: number, no: number?): number
	return State.k(Move.ride or "car", skill, yes, no)
end

function Drive.bank()
	if Drive.points < 1 then
		return
	end
	local total = math.floor(Drive.points * Drive.mult / 10 + 0.5) * 10
	Drive.points, Drive.mult, run = 0, 1, 0
	if total >= 100 then
		Drive.last, Drive.lastAt = total, Move.t
		Net.ask("Drift", total)
		Fx.sound("chime")
	end
end
local function lose()
	if Drive.points > 0 then
		Drive.points, Drive.mult, run = 0, 1, 0
		Drive.last, Drive.lastAt = -1, Move.t
		Fx.sound("bad")
	end
end

local function drifting(dt: number)
	local deg = if Drive.drift ~= 0 then math.deg(da) else 0
	Drive.angle = deg
	if Drive.drift ~= 0 and deg > 12 and Drive.v > 6.5 then
		cool = 0
		run += dt
		Drive.points += math.min(deg, 62) * Drive.v * 0.42 * dt
		if run > 2.2 then
			run = 0
			Drive.mult = math.min(9, Drive.mult + 1)
		end
		near -= dt
		if near < 0 and Drive.v > 9 then -- the tail brushing past a wall
			for side = -1, 1, 2 do
				local x = Move.x - sin(Move.yaw) * 1.9
				local z = Move.z - cos(Move.yaw) * 1.9
				if Space.wall(x, Move.y + 0.8, z, cos(Move.yaw) * side, -sin(Move.yaw) * side, 2.2, 0.1) then
					near = 1.6
					Drive.points += 220
					Drive.said, Drive.saidAt = "Wall tap", Move.t
					Fx.sound("tick")
					break
				end
			end
		end
	elseif Drive.points > 0 then
		cool += dt
		if cool > 1.3 then
			Drive.bank()
		end
	end
end

Drive.dare = false -- a street racer is beside you, up for a race
local function thrown(why: string, nx: number, nz: number, into: number)
	Move.vx, Move.vy, Move.vz = nx * 5, 4, nz * 5
	Move.hurt(into * 1.4)
	Fx.kick(0.4)
	Move.set("tumble", { why = why, back = "drive" })
end

-- you've hit something solid that pushes back along (nx, nz). Returns false if you've come off.
local function struck(s: any, id: string, dt: number, nx: number, nz: number, fx: number, fz: number, traffic: number): boolean
	local into = -(nx * fx + nz * fz) * abs(Drive.v) + traffic
	if into <= 0.3 then
		return true
	end
	Drive.v *= clamp(1 - into / math.max(1, abs(Drive.v)) * 1.25 * k("bump", 0.5), -0.25, 1)
	if into > 1.6 then
		local nose = s.circ[2] + s.r
		Fx.sound("bump")
		Fx.kick(clamp(into * 0.04, 0.05, 0.5))
		Move.bumped(into)
		Fx.puff(Move.x + fx * nose, Move.y + 0.6, Move.z + fz * nose, 5, 2, 0.25)
		if into > 2.2 then
			lose()
		end
		if id == "moto" and into > k("stay", 16, 8) then
			thrown("Thrown off. Get back on.", nx, nz, into)
			return false
		elseif into > 8 then
			Move.hurt((into - 8) * 1.8)
		end
	end
	-- glance along the wall rather than sticking to it
	local side = if -nz * fx + nx * fz < 0 then -1 else 1
	local along = math.atan2(-nz * side, nx * side)
	mv = Num.dampAngle(mv, along, 5, dt)
	Move.yaw = Num.dampAngle(Move.yaw, along, 5, dt)
	return true
end
local function bump(s: any, id: string, dt: number): boolean
	local way = if Drive.v < 0 then -1 else 1
	local fx, fz = sin(mv) * way, cos(mv) * way
	-- other traffic
	for _, o in s.circ do
		local m, nx, nz, deep = Space.meet(Move.x + sin(Move.yaw) * o, Move.y, Move.z + cos(Move.yaw) * o, s.r)
		if m then
			Move.x += nx * deep
			Move.z += nz * deep
			local theirs = math.max(0, (sin(m.yaw) * nx + cos(m.yaw) * nz) * m.v)
			if theirs > 0 then
				m.stop = 2.5
			end
			if not struck(s, id, dt, nx, nz, fx, fz, theirs * 0.5) then
				return false
			end
		end
	end
	-- walls
	local reach = s.circ[2] + s.r + abs(Drive.v) * dt
	local d, n = Space.wall(Move.x, Move.y + 0.85, Move.z, fx, fz, reach + 0.2, s.r * 0.75)
	if d and n and d < reach then
		local flat = Vector3.new(n.X, 0, n.Z)
		if flat.Magnitude > 0.05 then
			flat = flat.Unit
			Move.x += flat.X * (reach - d)
			Move.z += flat.Z * (reach - d)
			return struck(s, id, dt, flat.X, flat.Z, fx, fz, 0)
		end
	end
	return true
end

local function step(dt: number): ()
	local id = Move.ride or "car"
	local s = spec()
	local throttle = clamp(Input.y + (if Input.down("gas") then 1 else 0) - (if Input.down("brake") then 1 else 0), -1, 1)
	local fell = if air then math.max(0, -vy * dt) else 0
	local g = Space.ground(Move.x, Move.z, Move.y, 1.2 + fell)
	local kind = Space.kind
	local ice = kind == 4
	local paved = kind == 2 or kind == 3
	local soft = if paved then 1 elseif ice then 0.8 else math.min(1, s.off * k("rough", 1.65))
	local hand = Input.down("hand")
	if Input.hit("horn") and not State.busy then
		Fx.horn(if id == "truck" then 1.7 else 1)
	end
	Drive.boost -= dt
	if Input.hit("boost") then
		if Drive.nitro > 0 and Drive.boost <= 0 then
			Drive.nitro -= 1
			Drive.boost = 2.4
			Fx.sound("whoosh")
			Fx.kick(0.12)
		elseif Drive.nitro == 0 and Drive.boost < -9 and State.has(id, "boost") then
			Drive.boost = 3
			Fx.sound("whoosh")
		end
	end
	local boosting = Drive.boost > 0
	local top = math.max(Config.RIDE_FLOOR + 1, s.max * soft) * k("top", 1.14) * (if boosting then 1.34 else 1)
	local brake = s.brk * k("brakes", 1.35)
	local grip = if ice then 0.25 else 1
	local v = Drive.v
	local rate = 0
	if Move.frozen then
		v = 0
		if throttle > 0.1 and math.random() < dt * 20 then
			Fx.puff(Move.x - sin(Move.yaw) * 1.6, Move.y + 0.1, Move.z - cos(Move.yaw) * 1.6, 1, 1, 0.35)
		end
	elseif not air then
		local a = 0
		if throttle > 0.08 then
			a = if v < -0.3 then brake * grip * throttle else (throttle * s.acc * k("pull", 1.22) + (if boosting then 9 else 0)) * grip * math.max(0, 1 - v / top)
		elseif throttle < -0.08 then
			a = if v > 0.4 then brake * throttle * grip elseif v > -s.rev then s.acc * 0.5 * throttle else 0
		else
			a = -clamp(v, -1, 1) * 1.3
		end
		if v > top then
			a -= (v - top) * 1.1
		end
		if hand then
			a -= clamp(v, -1, 1) * k("drift", 2.2, 6) * grip
		end
		local low = if throttle > 0.1 and v > -0.5 then clamp((8.6 - v) / 1.2, 0, 1) else 0 -- always quicker than running
		a += low * (if ice then 0 else 2.4) * math.max(0, throttle)
		a -= sin(pitch) * 7 * (if pitch > 0 and pitch < 0.5 then 1 - low else 1)
		v += a * dt
		if abs(v) < 0.25 and abs(throttle) < 0.08 then
			v = 0
		end
		local most = math.min(s.st * k("tight", 1.25), math.atan(s.wb * s.lat * k("grip", 1.25) / (v * v + 1)))
		steer = damp(steer, Input.x * most, if id == "truck" then 4 else 7, dt)
		rate = -v * math.tan(steer) / s.wb * (if hand and v > 6 then 1.7 else 1)
		if id == "car" and not ice and Drive.drift == 0 and hand and v > 8.5 and abs(Input.x) > 0.25 then
			Drive.drift = -math.sign(Input.x)
			da = math.max(0.12, abs(wrap(Move.yaw - mv)))
			dw, dt0 = 1.5, 0
		end
		if Drive.drift ~= 0 then
			local d = Drive.drift
			local into, gas = -Input.x * d, throttle > 0.1
			local want = clamp((if abs(into) < 0.1 then 0.03 elseif gas then 0.3 else 0.12) + (if into > 0 then 0.75 else 0.6) * into + (if hand then 0.3 else 0), -0.5, 1.12)
			dw = damp(dw, (want - da) * 3.4, 7, dt)
			da += dw * dt
			dt0 += dt
			local pull = d * sin(math.min(da, 1.2)) * (15 * k("grip", 1.12)) / math.max(8, v)
			mv += pull * dt
			Move.yaw = mv + da * d
			rate = pull
			v -= da * v * 0.155 * k("drift", 0.55) * dt
			steer = clamp(da * d * 0.75, -s.st, s.st)
			if da < 0.1 and dt0 > 0.3 then
				if into < -0.45 and gas and v > 8 then -- flick it the other way
					Drive.drift, da, dw, dt0 = -d, 0.1, 1.9, 0
					if Drive.points > 0 then
						Drive.mult = math.min(9, Drive.mult + 1)
						Drive.said, Drive.saidAt = "Switchback", Move.t
						Fx.sound("tick")
					end
				elseif not hand then
					Drive.drift = 0
				end
			end
			if v < 5.5 then
				Drive.drift = 0
			end
		else
			Move.yaw += rate * dt
			mv = Num.dampAngle(mv, Move.yaw, (if hand then 1.7 else 9) * (if ice then 0.15 else 1), dt)
		end
		lean = damp(lean, clamp(-math.atan(v * rate / 9.8), -0.85, 0.85), 8, dt)
		local slide = abs(wrap(mv - Move.yaw)) > 0.25 and abs(v) > 6
		if slide and math.random() < (if Drive.drift ~= 0 then 0.8 else 0.4) then
			local w = if id == "moto" then 0 elseif math.random() < 0.5 then 0.75 else -0.75
			Fx.puff(Move.x - sin(Move.yaw) * 1.3 + cos(Move.yaw) * w, Move.y + 0.12, Move.z - cos(Move.yaw) * 1.3 - sin(Move.yaw) * w, 1, 0.8, 0.34, Color3.fromRGB(233, 228, 238))
		elseif not paved and not ice and abs(v) > 8 and math.random() < 0.2 then
			Fx.puff(Move.x - sin(Move.yaw) * 1.6, Move.y + 0.1, Move.z - cos(Move.yaw) * 1.6, 1, 1.2, 0.35, if kind == 6 then Color3.new(1, 1, 1) else Color3.fromRGB(203, 181, 138))
		end
		if boosting and math.random() < 0.7 then
			Fx.puff(Move.x - sin(Move.yaw) * 2.2, Move.y + 0.35, Move.z - cos(Move.yaw) * 2.2, 1, 0.5, 0.18, Color3.fromRGB(127, 220, 255))
		end
	end
	Drive.v = v
	Move.x += sin(mv) * v * dt
	Move.z += cos(mv) * v * dt
	Move.vx, Move.vz = sin(mv) * v, cos(mv) * v
	if not bump(s, id, dt) then
		return
	end
	v = Drive.v

	local fx, fz = Move.face()
	local f = s.wb / 2
	local hf = Space.height(Move.x + fx * f, Move.z + fz * f, Move.y, 1.1 + fell)
	local hb = Space.height(Move.x - fx * f, Move.z - fz * f, Move.y, 1.1 + fell)
	if hf and hb and g then
		local h = (hf + hb) / 2
		if not air then
			if h < Move.y - 0.25 - abs(v) * dt * 1.1 then
				air = true
				vy = clamp(vg * (if vg > 1 then k("air", 1.28) else 1), -3, 15)
			else
				vg = damp(vg, clamp((h - lastY) / math.max(dt, 0.004), -20, 20), 18, dt)
				Move.y = h
				local w = if id == "moto" then 0 else 0.8
				local hl = if w > 0 then Space.height(Move.x + fz * w, Move.z - fx * w, Move.y, 1) or h else 0
				local hr = if w > 0 then Space.height(Move.x - fz * w, Move.z + fx * w, Move.y, 1) or h else 0
				pitch = damp(pitch, math.atan2(hf - hb, s.wb), 12, dt)
				roll = damp(roll, math.atan2(hr - hl, 1.6) + clamp(lean, -0.09, 0.09) * 0.6, 10, dt)
			end
		else
			Drive.drift = 0
			vy -= 13 * dt
			Move.y += vy * dt
			pitch = damp(pitch, clamp(vy * 0.03, -0.5, 0.3), 2, dt)
			if Move.y <= h then
				Move.y = h
				air, vg = false, 0
				if vy < -4 then
					Fx.sound("land")
					Fx.kick(0.2)
					Fx.puff(Move.x, h, Move.z, 7, 2.5, 0.4)
				end
			end
		end
	end
	Move.vy = if air then vy else 0
	lastY = Move.y
	drifting(dt)

	-- remember the last bit of road, in case you end up in the sea
	if paved and not air and abs(v) > 1 then
		roadX, roadY, roadZ, roadYaw = Move.x, Move.y, Move.z, Move.yaw
	end
	if Move.y < SEA - 0.5 then
		local w = Space.water(Move.x, Move.z, Move.y)
		if w and w - Move.y > 0.8 then
			wetT += dt
			if wetT > 0.4 then
				wetT = 0
				Fx.puff(Move.x, w, Move.z, 20, 6, 0.8, Color3.fromRGB(216, 244, 245))
				Fx.sound("splash")
				lose()
				if roadX ~= 0 then
					Move.x, Move.y, Move.z, Move.yaw, mv = roadX, roadY + 0.2, roadZ, roadYaw, roadYaw
					Drive.v, vy = 0, 0
					Move.say("Fished out and back on the road.")
				else
					Move.off()
				end
				return
			end
		end
	else
		wetT = 0
	end
	Move.speed = abs(v)
	local me = Body.mine
	me.speed, me.steer, me.hitch = v, -steer, k("trail", 5, 8)
	me.tuck = clamp(v / 50, 0, 1)
	Fx.loop("wind", clamp(abs(v) / 70, 0, 0.4), 0.55 + abs(v) / 45 + (if boosting then 0.3 else 0))
	Move.place(pitch, if id == "moto" then -lean else roll)
end

Move.add({
	name = "drive",
	enter = function(from: string)
		mv = Move.yaw
		Drive.v = 0
		steer, vy, vg, lastY, air = 0, 0, 0, Move.y, false
		da, dw, lean, pitch, roll = 0, 0, 0, 0, 0
		Drive.drift, Drive.points, Drive.mult = 0, 0, 1
		roadX = 0
	end,
	step = step,
	moved = function()
		Drive.v, Drive.drift, mv, vy, air, lastY = 0, 0, Move.yaw, 0, false, Move.y
	end,
	exit = function()
		Drive.bank()
		Fx.loop("wind", 0, 1)
		Body.mine.steer = 0
	end,
	buttons = function()
		local list = { { "gas", "Gas" }, { "brake", "Brake" }, { "hand", if Move.ride == "car" then "Drift" else "Handbrake" } }
		if Drive.nitro > 0 or State.has(Move.ride or "", "boost") then
			table.insert(list, { "boost", "Boost" })
		end
		if not State.busy then
			table.insert(list, { "horn", "Horn" })
			if Drive.dare then
				table.insert(list, { "dare", "Challenge" })
			end
		end
		return list
	end,
})

return Drive
