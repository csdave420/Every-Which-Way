--!strict
-- Motorboats, sailboats and submarines.
local C = script.Parent.Parent.Controllers
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Places = require(Shared.Data.Places) :: any
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)

local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp
local damp, wrap, lerp = Num.damp, Num.wrap, Num.lerp
local SEA = Space.SEA

local Water = {}
Water.sail = 1 -- 1 up, 0 down
Water.off = 0 -- degrees between the bow and where the wind comes from
Water.wind = 0
Water.irons = false
Water.depth = 0

local v, mv, pitch, roll, up, boost, tipT, vdown, warned = 0, 0, 0, 0, 0, -99, 0, 0, -99
local SPRAY = Color3.fromRGB(234, 250, 255)

local function deep(x: number, z: number): number
	local h = Space.height(x, z, SEA, 1)
	return if h then SEA - h else 30
end

local function edge()
	local m = 1555
	if abs(Move.x) > m or abs(Move.z) > m then
		Move.x, Move.z = clamp(Move.x, -m, m), clamp(Move.z, -m, m)
		v *= 0.9
		if Move.t - warned > 6 then
			warned = Move.t
			Move.say("Open ocean out there. Turn back toward the island.")
		end
	end
end

-- treasure: picked up by drifting over it, if you can reach that far down
local lootT = 0
local function loot(dt: number, reach: number)
	lootT -= dt
	if lootT > 0 then
		return
	end
	lootT = 0.4
	for i, t in Places.loot do
		if not State.p.loot["t" .. i] and (Vector3.new(t[1], t[2] + 1, t[3]) - Vector3.new(Move.x, Move.y, Move.z)).Magnitude < reach then
			Net.ask("Loot", i)
		end
	end
end
Water.loot = loot

Water.onRod = nil :: (() -> ())? -- fish from the boat
Water.onPing = nil :: (() -> ())?
local function ping(reach: number)
	Fx.sound("chime", 1.2)
	local best, at = reach, nil
	for i, t in Places.loot do
		local d = math.sqrt((t[1] - Move.x) ^ 2 + (t[3] - Move.z) ^ 2)
		if not State.p.loot["t" .. i] and d < best then
			best, at = d, t
		end
	end
	Move.say(if at then `Treasure {math.floor(best + 0.5)} m away, {math.floor(SEA - at[2] + 0.5)} m deep. Follow the marker.` else "Nothing nearby. Try somewhere else.")
	Water.found, Water.foundAt = if at then Vector3.new(at[1], at[2], at[3]) else nil, Move.t
	if Water.onPing then
		Water.onPing()
	end
end
Water.found = nil :: Vector3?
Water.foundAt = -99

local function hullHit(length: number)
	local fx, fz = Move.face(mv)
	local way = if v < 0 then -1 else 1
	local d, n = Space.wall(Move.x, SEA + 0.6, Move.z, fx * way, fz * way, length + abs(v) * 0.05, 0.9)
	if d and n then
		local into = -(n.X * fx + n.Z * fz) * v
		if into > 0.2 then
			v *= clamp(1 - into / math.max(1, abs(v)) * 1.2 * State.k(Move.ride or "boat", "bump", 0.5), -0.2, 1)
			if into > 1.2 then
				Fx.sound("bump")
				Fx.kick(clamp(into * 0.04, 0.05, 0.4))
				Move.bumped(into)
			end
		end
		Move.x += n.X * (length - d + 0.05)
		Move.z += n.Z * (length - d + 0.05)
	end
end

local function boating(dt: number): ()
	local id = Move.ride or "boat"
	local sailing = id == "sail"
	local s = State.spec("water", id, Move.tier)
	local function k(skill: string, yes: number, no: number?): number
		return State.k(id, skill, yes, no)
	end
	local y = clamp(Input.y + (if Input.down("gas") then 1 else 0) - (if Input.down("brake") then 1 else 0), -1, 1)
	local w = Space.wind(Move.x, SEA + (if sailing then 7 else 2), Move.z)
	Water.wind = w.s
	local rate, heel, grip = 0, 0, 2.6
	if not sailing then
		boost -= dt
		if Input.hit("boost") and boost < -9 and State.has(id, "boost") then
			boost = 3
			Fx.sound("whoosh")
		end
		local go = boost > 0
		local chop = clamp(w.s / 12, 0, 1) * clamp(v / 12, 0, 1) * k("wave", 0, 1)
		local top = s.max * k("top", 1.18) * (if go then 1.35 else 1) * (1 - chop * 0.16)
		local a = 0
		if y > 0.08 then
			a = (y * s.acc * k("pull", 1.25) + (if go then 5 else 0)) * math.max(0, 1 - v / top)
		elseif y < -0.08 then
			a = if v > 0.5 then 4.6 * y * k("brakes", 1.5) elseif v > -3 then 2 * y else 0
		end
		if v > top then
			a -= (v - top) * 0.8
		end
		v += (a - v * 0.14) * dt
		rate = -Input.x * 1.05 * k("turn", 1.3) * clamp(abs(v) / 5, 0, 1) / (1 + abs(v) * 0.035) * (if v < 0 then -1 else 1)
		pitch = damp(pitch, clamp(v / top, 0, 1) * 0.1 + math.max(0, y) * 0.05 * (if v < 8 then 1 else 0) + chop * sin(Move.t * 5.5) * 0.05, 3, dt)
		heel = clamp(-rate * v * 0.035, -0.45, 0.45)
		if v > 6 and math.random() < 0.4 then
			Fx.puff(Move.x + sin(Move.yaw) * 1.2 + (math.random() - 0.5) * 2.4, SEA + 0.2, Move.z + cos(Move.yaw) * 1.2 + (math.random() - 0.5) * 2.4, 1, 2.2, 0.3, SPRAY)
		end
	else
		if Input.hit("hoist") then
			Water.sail = 1 - Water.sail
			Fx.sound("whoosh")
			Move.say(if Water.sail == 1 then "Sail up." else "Sail down. Push forward to use the little motor.")
		end
		up = damp(up, Water.sail, 2.4, dt)
		local from = wrap(Move.yaw - w.a - math.pi)
		local off, side = math.deg(abs(from)), if from < 0 then -1 else 1
		Water.off = off
		local ng = 40 - (if State.has(id, "point") then 9 else 0)
		local f = if off < ng
			then 0
			elseif off < 60 then lerp(0.55, 0.92, (off - ng) / (60 - ng))
			elseif off < 105 then lerp(0.92, 1.2, (off - 60) / 45)
			elseif off < 140 then lerp(1.2, 1, (off - 105) / 35)
			else lerp(1, k("spin", 1.05, 0.72), (off - 140) / 40)
		local ws = math.max(w.s, k("light", 3.4, 0))
		Water.irons = off < ng and up > 0.5
		local perk = ({ 0.84, 1, 1.28 })[Move.tier]
		local goal = math.max(if f > 0 then 7.6 * clamp(f + 0.2, 0, 1) else 0, math.min(17, ws * f * 1.7 * perk * k("cloth", 1.18))) * up
			+ (if up < 0.5 or Water.irons then y * 7.6 * k("oars", 1.35) else 0)
		v = damp(v, goal, if Water.irons then k("tack", 0.1, 0.42) elseif goal > v then 0.4 else 0.32, dt)
		rate = -Input.x * 0.85 * clamp(0.35 + abs(v) / 4, 0, 1)
		grip = 3.4
		local boom = clamp((off - 10) / 2 / 57.3, 0.12, 1.35) * side
		Body.mine.boom = damp(Body.mine.boom, if off < ng then sin(Move.t * 7) * 0.12 else boom, 3.2, dt)
		heel = side * clamp(sin(math.rad(off)) * w.s * 0.052 * up * k("keel", 0.5), 0, 0.85)
		pitch = damp(pitch, sin(Move.t * 1.6) * 0.03, 2, dt)
		if abs(roll) > 0.74 and not State.has(id, "keel") then
			tipT += dt
			if tipT > 2.2 then
				tipT, v, Water.sail, up = 0, 0, 0, 0
				Move.say("Capsized! She rights herself. Hoist the sail again when you’re ready.")
				Fx.sound("splash")
				Fx.puff(Move.x, SEA, Move.z, 20, 5, 0.7, SPRAY)
			end
		else
			tipT = 0
		end
	end
	Move.yaw += rate * dt
	mv = Num.dampAngle(mv, Move.yaw, grip, dt)
	roll = damp(roll, heel, 2.2, dt)
	local vx, vz = sin(mv) * v + w.x * 0.05, cos(mv) * v + w.z * 0.05
	local need = s.draft * k("shallow", 0.45)
	local bow = if v < 0 then -2.4 else 2.4
	local nx, nz = Move.x + vx * dt, Move.z + vz * dt
	local bx, bz = sin(Move.yaw) * bow, cos(Move.yaw) * bow
	local ahead, here = math.min(deep(nx, nz), deep(nx + bx, nz + bz)), math.min(deep(Move.x, Move.z), deep(Move.x + bx, Move.z + bz))
	if ahead > need or ahead > here then
		Move.x, Move.z = nx, nz
	else
		if abs(v) > 1.5 then
			Move.say("Run aground. Turn back to deeper water.")
			Fx.sound("bump")
			Fx.kick(0.2)
			Move.bumped(abs(v))
		end
		v *= -0.25
	end
	hullHit(3)
	edge()
	Move.y = SEA + sin(Move.t * 1.3 + Move.x * 0.06) * 0.06
	Move.vx, Move.vy, Move.vz = vx, 0, vz
	Move.speed = abs(v)
	Body.mine.speed = v
	Fx.loop("water", clamp(abs(v) / 30, 0, 0.4), 0.8 + abs(v) / 40)
	Move.place(pitch, -roll)
	if Input.hit("horn") then
		Fx.horn(1.5)
	end
	if Input.hit("rod") and Water.onRod then
		Water.onRod()
	end
end

Move.add({
	name = "boat",
	enter = function()
		v, mv, pitch, roll, up, boost, tipT = 0, Move.yaw, 0, 0, 0, -99, 0
		Water.sail = 1
		Move.y = SEA
		Move.say(if Move.ride == "sail" then "Sail across the wind, not straight into it. The arrow shows where it’s blowing." else "Push forward to go. Slow down near the pier.")
	end,
	step = boating,
	moved = function()
		v, mv = 0, Move.yaw
	end,
	exit = function()
		Fx.loop("water", 0, 1)
		Move.y = SEA + 1
	end,
	buttons = function()
		if Move.ride == "sail" then
			return { { "hoist", "Sail up / down" }, { "rod", "Fish" }, { "horn", "Horn" } }
		end
		local list = { { "gas", "Gas" }, { "brake", "Reverse" }, { "rod", "Fish" }, { "horn", "Horn" } }
		if State.has("boat", "boost") then
			table.insert(list, { "boost", "Boost" })
		end
		return list
	end,
})

local function diving(dt: number): ()
	local s = State.spec("water", "sub", Move.tier)
	local k = State.k
	local deepest = SEA - k("sub", "hull", 75, 40) - (if Move.tier == 3 then 12 else 0)
	local y = Input.y
	local top = s.max * k("sub", "top", 1.25)
	local a = if y > 0.08 then y * s.acc * k("sub", "pull", 1.35) * math.max(0, 1 - v / top) elseif y < -0.08 then (if v > 0.3 then 4 * y else 1.6 * y * (if v > -3 then 1 else 0)) else 0
	v += (a - v * 0.22) * dt
	Move.yaw += -Input.x * 0.85 * k("sub", "turn", 1.35) * clamp(0.3 + abs(v) / 6, 0, 1) * dt
	local rise = (if Input.down("jump") then 1 else 0) - (if Input.down("less") or Input.down("sprint") then 1 else 0)
	vdown = damp(vdown, rise * 4.4 * k("sub", "quick", 1.6), 1.8, dt)
	pitch = damp(pitch, clamp(vdown * 0.05, -0.3, 0.3), 2, dt)
	roll = damp(roll, Input.x * 0.18 * clamp(v / 8, 0, 1), 3, dt)
	local fx, fz = Move.face()
	local nx, nz = Move.x + fx * v * dt, Move.z + fz * v * dt
	local ny = math.min(SEA - 0.55, Move.y + vdown * dt)
	local bed = Space.height(nx + fx * 3, nz + fz * 3, ny, 3)
	local under = Space.height(nx, nz, ny, 2)
	if (bed and ny - 1.6 < bed) or (under and ny - 1.6 < under) then
		if abs(v) > 3 then
			Fx.sound("bump")
			Fx.kick(0.2)
			Move.bumped(abs(v))
			Move.hurt((abs(v) - 3) * 1.5)
		end
		v *= -0.2
		vdown = math.max(0.6, vdown)
	else
		Move.x, Move.z = nx, nz
	end
	if ny < deepest then
		ny = deepest
		if Move.t - warned > 8 then
			warned = Move.t
			Move.say("The hull is creaking. That’s as deep as this one goes.")
		end
	end
	Move.y = math.min(SEA - 0.55, Move.y + (ny - Move.y))
	hullHit(4.5)
	edge()
	Water.depth = math.max(0, SEA - 0.55 - Move.y)
	Move.vx, Move.vy, Move.vz = fx * v, vdown, fz * v
	Move.speed = abs(v)
	Fx.loop("water", 0.1 + clamp(abs(v) / 60, 0, 0.25), 0.5)
	loot(dt, if State.has("sub", "claw") then 11 else 6)
	if Input.hit("sonar") then
		ping(k("sub", "sonar", 420, 210))
	end
	Move.place(pitch, -roll)
end

Move.add({
	name = "sub",
	enter = function()
		v, vdown, pitch, roll = 0, 0, 0, 0
		Move.y = SEA - 0.55
		Move.say("Hold Dive to go down. Treasure nearby shows on your screen.")
	end,
	step = diving,
	moved = function()
		v, vdown = 0, 0
	end,
	exit = function()
		Fx.loop("water", 0, 1)
	end,
	buttons = function()
		return { { "less", "Dive" }, { "jump", "Rise" }, { "sonar", "Sonar" } }
	end,
})

return Water
