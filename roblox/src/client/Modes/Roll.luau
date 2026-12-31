--!strict
-- Bikes, BMX, skateboards, skates, skis, snowboards and sleds: rolling, sliding, balancing, jumping, rails, and trick mode.
local C = script.Parent.Parent.Controllers
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Places = require(Shared.Data.Places) :: any
local Tricks = require(Shared.Data.Tricks) :: any
local Trees = require(Shared.Data.Trees) :: any
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)

local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp
local damp, wrap, lerp = Num.damp, Num.wrap, Num.lerp
local SEA = Space.SEA

local Roll = {}
Roll.tricks = true -- trick mode, for the things that have one
Roll.v = 0
Roll.rush, Roll.full = 0, 0 -- the rush meter, and seconds left while it's full
Roll.combo = {} :: { string }
Roll.points, Roll.link = 0, 0
Roll.balance = 0 -- which way you're balancing: 1 back, -1 front
Roll.needle = 0 -- how far it's tipped, from -1 to 1
Roll.airborne = false
Roll.pop = "" -- the last trick's name, for the screen
Roll.popAt = -9
Roll.big = 0 -- longest time in the air, for the run screen
Roll.onBank = nil :: ((number, number, string) -> ())?
Roll.onGrind = nil :: ((metres: number) -> ())?
Roll.onSpecial = nil :: (() -> ())?

type Trick = { name: string, mv: { [string]: any }, sec: number, pts: number, t: number, special: boolean }
type Rail = { a: Vector3, b: Vector3, len: number }
local rails: { Rail } = {}
for _, r in Places.rails do
	local a, b = Vector3.new(r[1], r[2], r[3]), Vector3.new(r[4], r[5], r[6])
	table.insert(rails, { a = a, b = b, len = (b - a).Magnitude })
end

local vy, vg, lastY, airT, spin, spinV = 0, 0, 0, 0, 0, 0
local pitch, lean, tip, tipV, balT = 0, 0, 0, 0, 0
local kick, kickQ, pedal, load, wait = 0, false, 0, 0, 0
local trick: Trick? = nil
local grab: { name: string, pose: string, t: number }? = nil
local grind: { r: Rail, s: number, d: number, t: number, a: number, av: number, name: string, side: boolean, special: boolean, far: number }? = nil
local vert, vertYaw, vertX, vertZ, spine = 0, 0, 0, 0, false
local wall: { t: number, nx: number, nz: number, way: number }? = nil -- riding along a wall for a moment
local walled = -9
local want = 0 -- balance asked for in trick mode
local saved, hinted = -99, -99
local wasRamp: Space.Ramp? = nil
local whipped = false

local function gear(): any
	return State.spec("gear", Move.ride or "bike", Move.tier)
end
local function set(): any
	return Tricks[Move.ride or ""]
end
function Roll.tricking(): boolean
	return Roll.tricks and set() ~= nil
end
local function has(skill: string): boolean
	if State.busy and Roll.tricking() and (skill == "jump" or skill == "back" or skill == "front" or skill == "grind" or skill == "grab" or skill == "flip" or skill == "loop") then
		return true -- the basics are on loan during a trick run
	end
	return State.has(Move.ride or "", skill)
end
local function k(skill: string, yes: number, no: number?): number
	return State.k(Move.ride or "", skill, yes, no)
end

local function skillName(skill: string): string
	for _, col in Trees.trees[Move.ride or "bike"].cols do
		for _, s in col.skills do
			if s.id == skill then
				return s.name
			end
		end
	end
	return skill
end

local function rushUp(n: number)
	if Roll.full > 0 then
		Roll.full = math.min(24, Roll.full + n * 6)
		return
	end
	Roll.rush = math.min(1, Roll.rush + n)
	if Roll.rush >= 1 then
		Roll.full = 20
		Move.say("Rush! Tap Special in the air for something wild.")
		Fx.sound("win")
	end
end
Roll.rushUp = rushUp

local function add(name: string, pts: number)
	local seen = 0
	for _, n in Roll.combo do
		if n == name then
			seen += 1
		end
	end
	if Roll.tricking() then
		pts *= ({ 1, 0.8, 0.6, 0.4, 0.25 })[math.min(5, seen + 1)]
	end
	table.insert(Roll.combo, name)
	Roll.points += pts
	Roll.link = if Roll.tricking() then 0.9 else 1.5
	Roll.pop, Roll.popAt = name, Move.t
end
Roll.add = add

local function drop()
	Roll.combo, Roll.points = {}, 0
end

-- a combo landed: tell the server, which holds it to what's possible before it counts
local function bank()
	local n = #Roll.combo
	if n == 0 then
		return
	end
	local many = n
	if not Roll.tricking() then
		local seen: { [string]: boolean } = {}
		many = 0
		for _, name in Roll.combo do
			if not seen[name] then
				seen[name] = true
				many += 1
			end
		end
	end
	local total = math.floor(Roll.points * many / 10 + 0.5) * 10
	local names = table.concat(Roll.combo, " + ", 1, math.min(n, 5)) .. (if n > 5 then ` + {n - 5} more` else "")
	drop()
	if total < 10 then
		return
	end
	if Roll.tricking() then
		rushUp(total / (if gear().slide then 4500 else 7000))
	end
	Net.ask("Trick", total, n)
	Fx.sound("chime")
	if Roll.onBank then
		Roll.onBank(total, n, names)
	end
end
Roll.bank = bank

local function clear()
	Roll.balance, Roll.airborne = 0, false
	trick, grab, grind, wall = nil, nil, nil, nil
	vert, want, load, spin, spinV, spine = 0, 0, 0, 0, 0, false
end

local function fall(why: string, x: number, y: number, z: number, sore: number)
	if Roll.tricking() then
		Roll.rush, Roll.full = 0, 0
	end
	drop()
	if has("save") and Move.t - saved > 10 and not Roll.airborne then
		saved = Move.t
		clear()
		Roll.v *= 0.55
		Move.say("Saved it.")
		Fx.sound("land")
		return
	end
	clear()
	Move.vx, Move.vy, Move.vz = x, y, z
	Fx.sound("bump")
	Fx.kick(0.3)
	Move.hurt(sore)
	Move.set("tumble", { why = why, back = "roll" })
end

local function pressed(): string
	local x, y = Input.x, Input.y
	if abs(y) > abs(x) then
		return if y > 0.4 then "up" elseif y < -0.4 then "down" else ""
	end
	return if x > 0.4 then "right" elseif x < -0.4 then "left" else ""
end

local GRINDS: { [string]: { [string]: string } } = {
	skate = { [""] = "50-50", up = "Nosegrind", down = "5-0", left = "Boardslide", right = "Lipslide" },
	bmx = { [""] = "Double peg", up = "Toothpick", down = "Icepick", left = "Feeble", right = "Smith" },
	slide = { [""] = "50-50", up = "Nose slide", down = "Tail slide", left = "Boardslide", right = "Lipslide" },
}

local function catchRail(fx: number, fz: number): boolean
	local p = Vector3.new(Move.x, 0, Move.z)
	for _, r in rails do
		local a = Vector3.new(r.a.X, 0, r.a.Z)
		if (a - p).Magnitude > r.len + 3 then
			continue
		end
		local d = Vector3.new(r.b.X - r.a.X, 0, r.b.Z - r.a.Z)
		local flat = d.Magnitude
		local t = (p - a):Dot(d) / (flat * flat)
		if t < -0.02 or t > 0.97 then
			continue
		end
		local on = r.a:Lerp(r.b, clamp(t, 0, 1))
		if (Vector3.new(on.X, 0, on.Z) - p).Magnitude > 1.2 or Move.y > on.Y + 0.45 or Move.y < on.Y - 0.7 then
			continue
		end
		local along = (fx * d.X + fz * d.Z) / flat
		if abs(along) < 0.45 or abs(Roll.v) < 1.2 then
			continue
		end
		local turns = math.floor(abs(spin) / math.pi + 0.5)
		if turns > 0 then
			add(tostring(turns * 180), 100 * turns ^ 1.4)
		end
		local held = grab
		if held and held.t > 0.16 then
			add(held.name, 80 + 170 * held.t)
		end
		grab = nil
		local names = GRINDS[Move.ride or ""] or GRINDS.slide
		local way = pressed()
		local name = names[way]
		local dir = math.sign(along)
		grind = {
			r = r,
			s = t * r.len,
			d = dir,
			t = 0,
			a = (math.random() - 0.5) * 0.2,
			av = 0,
			name = name,
			side = Move.ride ~= "bmx" and (way == "left" or way == "right"),
			special = false,
			far = 0,
		}
		Roll.airborne = false
		Move.yaw = math.atan2(d.X * dir, d.Z * dir)
		Roll.v = math.max(4.5, abs(Roll.v) * (0.5 + 0.5 * abs(along)))
		Fx.sound("snap")
		return true
	end
	return false
end

local function steady(): number -- how settled you are, from 0 to 1
	return clamp((if State.has(Move.ride or "", "steady") then 0.6 else 0) + (State.p.xp[Move.ride or ""] or 0) / 2600, 0, 1)
end

local function grinding(dt: number)
	local e = grind
	if not e then
		return
	end
	local r = e.r
	local slope = (r.b.Y - r.a.Y) / r.len * e.d
	Roll.v = math.max(3, Roll.v - (9.8 * slope + 0.4) * dt)
	e.s += e.d * Roll.v * dt
	e.far += Roll.v * dt
	e.t += dt
	local on = r.a:Lerp(r.b, clamp(e.s / r.len, 0, 1))
	Move.x, Move.y, Move.z = on.X, on.Y + 0.03, on.Z
	pitch = damp(pitch, math.atan(slope), 12, dt)
	spin = damp(spin, if e.side then math.pi / 2 else 0, 9, dt)
	if math.random() < dt * 22 then
		Fx.puff(Move.x, Move.y, Move.z, 1, 1.4, 0.13, Color3.fromRGB(255, 217, 122))
	end
	local hard = lerp(3, 1.5, steady()) * (1 + math.min(e.t * 0.09, 1)) * (1 + math.min(1.6, #Roll.combo * 0.06))
	e.av += (e.a * hard + (sin(Move.t * 2.9) + sin(Move.t * 4.3 + 2)) * 0.34 + Input.x * 6.2) * dt
	e.av *= math.exp(-2.2 * dt)
	e.a += e.av * dt
	Roll.needle = e.a
	lean = damp(lean, e.a * 0.5, 10, dt)
	if Input.hit("special") and Roll.full > 0 and not e.special then
		e.special = true
		e.name = set() and set().g or e.name
		Fx.sound("whoosh")
	end
	if abs(e.a) > 1 then
		local fx, fz = Move.face()
		grind = nil
		return fall("Lost your balance.", fx * Roll.v * 0.6, 2.5, fz * Roll.v * 0.6, 3)
	end
	local off, hop = e.s <= 0 or e.s >= r.len, Input.hit("jump") or Input.hit("flip")
	if off or hop then
		if e.t > 0.12 then
			add(e.name, (if e.special then 900 else 100) + (if e.special then 420 else 170) * e.t)
			if Roll.onGrind then
				Roll.onGrind(e.far)
			end
			if e.special and Roll.onSpecial then
				Roll.onSpecial()
			end
		end
		grind = nil
		Roll.airborne = true
		airT, spin = 0, if e.side then 0 else spin
		vy = if hop then gear().jump * k("high", 1.35) else slope * Roll.v + 0.8
		local fx, fz = Move.face()
		Move.x += fx * 0.2
		Move.z += fz * 0.2
		if hop then
			Fx.sound("hop")
		end
	end
end

-- tricks you start by tapping, each with a version for every way you push the stick
local function startTrick()
	local T = set()
	if not T or trick then
		return
	end
	local which = if Input.hit("special") and Roll.full > 0 then "s" elseif Input.hit("flip") then "b" elseif Input.hit("loop") then "c" else nil
	if not which then
		return
	end
	if which ~= "s" and not has(if which == "b" then "flip" else "loop") then
		Move.say(`{T[which][1]} isn’t learned yet. It’s in the skill tree.`)
		return
	end
	local group = if which == "s" then T.s else T[which][2]
	local pick = group[pressed()] or group[""]
	trick = { name = pick[1], mv = pick[2], sec = pick[3], pts = pick[4], t = 0, special = which == "s" }
	Fx.sound(if which == "s" then "whoosh" else "hop")
end

local function finishTrick(t: Trick)
	add(t.name, t.pts)
	if t.special and Roll.onSpecial then
		Roll.onSpecial()
	end
	if t.mv.turn then
		spin += t.mv.turn * math.pi * 2
	end
	Fx.sound("tick")
	trick = nil
end

local function hold(dt: number)
	local T = set()
	if Input.down("grab") and has("grab") then
		if not grab then
			local pick = T.a[2][pressed()] or T.a[2][""]
			local pose = pick[2]
			grab = { name = pick[1], pose = if type(pose) == "string" then pose elseif pose.hand == 0 then "left" else "right", t = 0 }
		end
		local now = grab
		if now then
			now.t += dt
		end
	else
		if Input.hit("grab") and not has("grab") then
			Move.say(`{T.a[1]} isn’t learned yet. It’s in the skill tree.`)
		end
		local now = grab
		if now then
			if now.t > 0.16 then
				add(now.name, 80 + 170 * now.t)
			end
			grab = nil
		end
	end
end

local function takeOff(power: number, slide: boolean)
	Roll.airborne = true
	want = 0
	vy = power * gear().jump * k("high", 1.35) + (if slide then vg * (if vg > 0 then 0.7 else 0.95) else math.max(0, vg) * 0.7)
	if Roll.balance ~= 0 and Roll.tricking() and balT > 0.35 then
		add(skillName(if Roll.balance > 0 then "back" else "front"), 40 + 60 * balT)
	end
	Roll.balance, airT, spin = 0, 0, 0
	Fx.sound("hop")
end

local function onGround(dt: number, g: any, fx: number, fz: number, tricks: boolean): boolean
	local id = Move.ride or "bike"
	local slide = g.slide == true
	local kind = Space.kind
	local ramp = Space.ramp(Move.x, Move.z, Move.y)
	local soft = g.surf[kind]
	if has("rough") and kind ~= 4 then
		soft = math.max(soft, if id == "bike" then 0.9 else 0.6)
	end
	local footed = not tricks and (id == "skate" or id == "bike" or id == "bmx")
	local kicks = footed and id == "skate"
	-- pushing with a button, in ride mode
	if kicks then
		kick = math.max(0, kick - dt)
		if Input.hit("push") then
			kickQ = kick < 0.3
		end
		if (kickQ or Input.down("push")) and kick <= 0 and Roll.balance == 0 then
			kick, kickQ = 0.55, false
			Fx.sound("tick")
		end
	elseif footed then
		if Input.hit("push") then
			pedal = 0.4
		end
		pedal = if Input.down("push") then math.max(pedal, 0.1) else math.max(0, pedal - dt)
	end
	local hf = Space.height(Move.x + fx * 0.6, Move.z + fz * 0.6, Move.y, if slide then 1.1 else 0.8) or Move.y
	local hb = Space.height(Move.x - fx * 0.6, Move.z - fz * 0.6, Move.y, 0.8) or Move.y
	local slope = clamp((hf - hb) / 1.2, -1.6, 1.6)
	local floor = if (id == "ice" and kind ~= 4) or slide then 0 else Config.RIDE_FLOOR -- always quicker than running
	local max = math.max(g.max * (if has("top") then 1 else 0.82) * soft, floor)
	local v = Roll.v
	local steer = Input.x * (if Roll.balance ~= 0 then 0.55 else 1)
	local rate = -steer * g.turn * k("turn", 1.35) * math.min(1, abs(v) / 2.2) / (1 + abs(v) * (if slide then 0.042 else 0.055)) * (if v < 0 then -1 else 1)
	local iy = Input.y
	local a, drag = 0, 0
	local low = clamp((7.8 - v) / 1.2, 0, 1)
	local hill = ramp == nil and Roll.balance == 0 and slope > 0 and slope < 0.6
	local zip = 0
	Body.mine.push = 0
	if Move.frozen then
		v, a = 0, 0
	elseif slide then -- gravity does the work: point downhill for speed, turn across or pull back to lose it
		local prone = id == "sled" and Input.down("front") and has("front") and v > 1
		local top = g.max * (if has("top") then 1 else 0.82) * (if prone then 1.18 else 1)
		local push = g.push * k("legs", 1.35)
		local tuck = iy > 0.3 and Roll.balance == 0
		if tricks and Input.down("special") and (Roll.full > 0 or Roll.rush > 0) then
			zip = 1
			if Roll.full <= 0 then
				Roll.rush = math.max(0, Roll.rush - dt * 0.24)
			end
			if math.random() < dt * 40 then
				Fx.puff(Move.x - fx * 0.5, Move.y + 0.12, Move.z - fz * 0.5, 1, 0.9, 0.09, Color3.fromRGB(255, 211, 77))
			end
		end
		a = -9.8 * slope / math.sqrt(1 + slope * slope) * (if hill and slope < 0.32 and iy > 0.12 and soft > 0.5 then 1 - low else 1)
		if iy > 0.12 and v < push then
			a += iy * g.acc * k("legs", 1.35) * (1 - math.max(0, v) / push) * (if soft > 0.5 then 1 else 0.5)
		end
		if iy < -0.2 then
			a += if v > 0.15 then g.brake * iy elseif v > -1.2 then -2 else 0
		end
		local top2 = top * (1 + 0.42 * zip)
		a += zip * 7.5 * math.max(0, 1 - v / (top2 * 1.15))
		a -= math.sign(v) * v * v * 3.6 / (top2 * top2) * (if tuck or prone or zip > 0 then 1 else 1.75)
		a -= math.sign(v) * abs(steer * v) * 0.075 * k("turn", 0.5)
		drag = (g.roll + (1 - soft) * 7) * k("glide", 0.5)
		if v < -2.2 then
			a += (-2.2 - v) * 6
		end
		Body.mine.tuck = damp(Body.mine.tuck, if tuck then 1 else 0, 8, dt)
	else
		if Roll.balance ~= 0 then
			a = if soft < 0.3 then -4 elseif v > 3 then -v * 0.02 else 0.8
		elseif kicks and kick > 0 then
			Body.mine.push = kick / 0.55
			if kick > 0.19 then
				a = 8.8 * k("legs", 1.35) * math.max(0, 1 - math.max(0, v) / max)
			end
		elseif (footed and pedal > 0) or (not footed and iy > 0.12) then
			Body.mine.push = 1
			a = (if footed then 1 else iy) * g.acc * k("legs", 1.35) * math.max(0, 1 - math.max(0, v) / max)
		elseif tricks and soft > 0.5 and iy > -0.3 and Move.t - wait > 0.4 then -- in trick mode you keep rolling
			a = g.acc * 1.1 * math.max(0, 1 - math.max(0, v) / (max * 0.74)) + (if load > 0 then 1.2 else 0)
		elseif iy < -0.2 then
			a = if v > 0.15 then g.brake * iy * (if kind == 4 and id ~= "ice" then 0.3 else 1) elseif v > -1.2 then -2 else 0
		end
		if v > max then
			a -= (v - max) * 1.6
		end
		local go = if footed then pedal > 0 or kick > 0 or Input.down("push") else iy > 0.12
		if go and ramp == nil and Roll.balance == 0 and v > -0.5 then
			a *= 1 + low * 0.9
		end
		a -= slope * 8.4 * (if hill and go then 1 - low else 1)
		drag = (g.roll + abs(v) * 0.035) * k("glide", 0.5)
	end
	if abs(v) > 0.5 then
		local w = Space.wind(Move.x, Move.y + 1, Move.z)
		a += (w.x * fx + w.z * fz) * (if id == "bike" or id == "bmx" then 0.085 else 0.06)
	end
	v += a * dt
	if abs(v) > drag * dt then
		v -= math.sign(v) * drag * dt
	elseif not (footed and (pedal > 0 or kick > 0.22)) and iy <= 0.12 and not tricks then
		v = 0
	end
	Roll.v = v
	local novice = clamp(1 - (State.p.xp[id] or 0) / 40, 0, 1)
	Move.yaw += (rate + sin(Move.t * 4.1) * 0.22 * novice * clamp(v / 4, 0, 1)) * dt
	if abs(v) < 0.6 and not Move.frozen then
		Move.yaw -= Input.x * 1.6 * dt
	end
	lean = damp(lean, clamp(-math.atan(v * rate / 9.8), -0.7, 0.7) + sin(Move.t * 3.3) * 0.05 * novice, 9, dt)
	fx, fz = Move.face()
	local flat = v * cos(math.atan(slope))
	Move.x += fx * flat * dt
	Move.z += fz * flat * dt
	Move.vx, Move.vz = fx * flat, fz * flat
	if slide and soft > 0.5 and v > 5 and (abs(Input.x) > 0.55 or iy < -0.3) and math.random() < dt * 30 then
		Fx.puff(Move.x, Move.y + 0.05, Move.z, 1, 1.3 + v * 0.06, 0.16, Color3.new(1, 1, 1))
	end
	if Move.t - hinted > 25 then
		if slide and soft < 0.4 and (iy > 0.5 or abs(v) > 1) then
			hinted = Move.t
			Move.say("You need snow for this. Try the Ski Hill on the map, or wait for winter.")
		elseif id == "ice" and soft < 0.3 and v > 0.5 then
			hinted = Move.t
			Move.say("Ice skates need ice. Try the Frozen Lake on the map.")
		elseif not slide and id ~= "ice" and soft < 0.25 and (iy > 0.5 or kick > 0) then
			hinted = Move.t
			Move.say("Grass slows small wheels down. Roads and pavement are much quicker.")
		end
	end

	-- balancing on the back or the front
	if tricks then
		if Input.hit("back") and has("back") then
			want = if want == 1 then 0 else 1
		end
		if Input.hit("front") and has("front") then
			want = if want == -1 then 0 else -1
		end
	else
		want = if Input.down("back") and has("back") then 1 elseif Input.down("front") and has("front") and id ~= "sled" then -1 else 0
	end
	for _, s in { "back", "front", "jump" } do
		if Input.hit(s) and not has(s) then
			Input.eat(s)
			if Move.t - hinted > 3 then
				hinted = Move.t
				Move.say(`{skillName(s)} isn’t learned yet. Ride a little more, then open the skill tree.`)
			end
		end
	end
	if Roll.balance == 0 and want ~= 0 then
		if v > 2 and soft > 0.3 then
			Roll.balance = want
			tip, tipV, balT = (if math.random() > 0.5 then 1 else -1) * 0.12, 0, 0
		else
			want = 0
		end
	end
	if Roll.balance ~= 0 then
		balT += dt
		local s = steady()
		local hard = lerp(3.4, 1.5, s) * (1 + math.min(balT * 0.04, 0.5)) * (if tricks then 1 + math.min(1.6, #Roll.combo * 0.07) else 1)
		tipV += (tip * hard + (sin(Move.t * 2.3) + sin(Move.t * 3.7 + 1)) * lerp(0.75, 0.3, s) - Roll.balance * iy * 5.5) * dt
		tipV *= math.exp(-2.1 * dt)
		tip += tipV * dt
		Roll.needle = tip
		local function done()
			if balT > 0.35 then
				if tricks then
					add(skillName(if Roll.balance > 0 then "back" else "front"), 40 + 60 * balT)
				elseif balT > 1 then
					Net.ask("Trick", math.min(balT * 90, 4000), 1)
				end
			end
			Roll.balance, want = 0, 0
		end
		if tip > 1 then
			local b = Roll.balance
			done()
			fall(if b > 0 then "Leaned too far back." else "Tipped over the front.", fx * v * 0.7, 3, fz * v * 0.7, 3)
			return false
		elseif tip < -1 then
			done()
			Fx.sound("land")
		elseif want == 0 then
			done()
		end
	end

	-- jumping: in trick mode, hold to crouch and let go to pop
	local pop = 0
	if tricks then
		if Input.hit("jump") and has("jump") then
			load = 0.01
		end
		if load > 0 then
			load += dt
			if not Input.down("jump") then
				pop = 0.86 + 0.5 * clamp(load / 0.42, 0, 1)
				load = 0
			end
		end
		Body.mine.tuck = damp(Body.mine.tuck, if load > 0 then 1 else 0, 14, dt)
	elseif Input.hit("jump") and has("jump") then
		pop = 1
	end
	if pop > 0 and not Move.frozen then
		takeOff(pop, slide)
		return true
	end

	local h = Space.ground(Move.x, Move.z, Move.y, 0.9)
	if not h then
		return true -- this part of the island is still loading
	end
	local onRamp = ramp or wasRamp
	if h < Move.y - 0.22 - abs(v) * dt * 1.2 or (onRamp and vg > 1.8 and h - Move.y < vg * dt * 0.35) then
		-- the ground fell away, or a ramp ended
		vy = clamp(vg, if slide then -18 else -2, if slide then 11 else 9) + (if tricks and load > 0 then (if slide then 3.4 else 2.2) else 0) + (if tricks and slide and vg > 1.5 then 2 else 0)
		if tricks and Roll.balance ~= 0 and balT > 0.35 then
			add(skillName(if Roll.balance > 0 then "back" else "front"), 40 + 60 * balT)
		end
		local held = load
		Roll.airborne, airT, Roll.balance, want, spin, load = true, 0, 0, 0, 0, 0
		if tricks and onRamp and onRamp.pow > 1.5 and vg > 1 and v > 2 then
			-- off the lip of a quarter pipe: straight up, turn, and back down the same ramp
			local ry = math.atan2(onRamp.s, onRamp.c)
			local d = wrap(Move.yaw - ry)
			if abs(d) < 1.1 then
				local lx = (Move.x - onRamp.x) * onRamp.c - (Move.z - onRamp.z) * onRamp.s
				local lz = onRamp.hz - 0.12
				local cx = clamp(lx, -onRamp.hx + 0.5, onRamp.hx - 0.5)
				Move.x = onRamp.x + cx * onRamp.c + lz * onRamp.s
				Move.z = onRamp.z - cx * onRamp.s + lz * onRamp.c
				Move.y = onRamp.y1
				vy = clamp(v * 0.8 + (if held > 0 then 1.7 else 0), 3, 12)
				local bx, bz = onRamp.x + cx * onRamp.c + (onRamp.hz + 0.9) * onRamp.s, onRamp.z - cx * onRamp.s + (onRamp.hz + 0.9) * onRamp.c
				local back = Space.ramp(bx, bz, onRamp.y1)
				if back and back ~= onRamp and back.pow > 1.5 then -- two ramps back to back: over the top
					Roll.v = 2.9 * 11.5 / (2 * vy)
					spine = true
				else
					vert = 2 * vy / 11.5
					vertYaw = wrap(ry + math.pi - d - Move.yaw)
					vertX = -onRamp.s / vert + onRamp.c * sin(d) * v * 0.25
					vertZ = -onRamp.c / vert - onRamp.s * sin(d) * v * 0.25
				end
			end
		end
	else
		vg = damp(vg, clamp((h - lastY) / math.max(dt, 0.004), if slide then -18 else -14, 14), 22, dt)
		Move.y = h
	end
	wasRamp = ramp
	pitch = damp(pitch, math.atan(slope), 12, dt)
	spin = damp(spin, 0, 9, dt)
	return true
end

local function inAir(dt: number, g: any, fx: number, fz: number, tricks: boolean): boolean
	local slide = g.slide == true
	airT += dt
	vy -= (if tricks then (if slide then 10.4 else 11.5) else 13) * dt
	Move.y += vy * dt
	if vert > 0 then
		Move.x += vertX * dt
		Move.z += vertZ * dt
		Move.vx, Move.vz = vertX, vertZ
	else
		Move.x += fx * Roll.v * dt
		Move.z += fz * Roll.v * dt
		Move.vx, Move.vz = fx * Roll.v, fz * Roll.v
	end
	local spins = set() == nil or tricks
	spinV = damp(spinV, if spins and abs(Input.x) > 0.3 and not grab then -Input.x * (if tricks then (if slide then 8.4 else 7.8) else 6.2) elseif grab then spinV else 0, if grab then 0.5 else 6, dt)
	spin += spinV * dt
	if not spins then
		Move.yaw -= Input.x * 0.5 * dt
	end
	pitch = damp(pitch, clamp(vy * (if slide then 0.02 else 0.05), -0.4, 0.4), 4, dt)
	lean = damp(lean, 0, 4, dt)
	if tricks then
		startTrick()
		local t = trick
		if t then
			t.t += dt
			if t.t >= t.sec then
				finishTrick(t)
			end
		end
		hold(dt)
		if vy < 1.5 and has("grind") and vert <= 0 and not trick and catchRail(fx, fz) then
			return true
		end
	end
	local h = Space.ground(Move.x, Move.z, Move.y, 0.9 + math.max(0, -vy * dt))
	if not h then
		return true
	end
	local ahead = 0
	if Move.y < h + 2 then
		local hf, hb = Space.height(Move.x + fx * 0.6, Move.z + fz * 0.6, Move.y, 1) or h, Space.height(Move.x - fx * 0.6, Move.z - fz * 0.6, Move.y, 1) or h
		ahead = clamp((hf - hb) / 1.2, -1.2, 1.2)
	end
	if Move.y <= h and vy < (if vert > 0 then 0 else ahead * Roll.v) + 1 then
		local hit = (if slide then ahead * Roll.v else 0) - vy
		local turns = math.floor(abs(spin) / math.pi + 0.5)
		local off = abs(wrap(spin * 2)) / 2
		Move.y = h
		Roll.airborne = false
		vg = if slide then ahead * Roll.v else 0
		wasRamp = nil
		Fx.puff(Move.x, h, Move.z, if slide then 7 else 4, if slide then 2.2 else 1.3, if slide then 0.32 else 0.2, if slide then Color3.new(1, 1, 1) else nil)
		Fx.sound("land")
		if spine then
			spine = false
			Roll.v = math.max(4, -vy * 0.95)
			vg = -2
		end
		if vert > 0 then
			Move.yaw += vertYaw
			Roll.v = math.max(3, -vy * 0.95)
			vert, vg = 0, -2
		end
		fx, fz = Move.face()
		local t = trick
		if t then
			if t.t < t.sec * 0.84 then
				fall(`Landed halfway through a {t.name:lower()}.`, fx * Roll.v * 0.6, 3, fz * Roll.v * 0.6, 3)
				return false
			end
			finishTrick(t)
		end
		if slide and tricks and hit > 13 then
			Roll.v *= math.max(0.62, 1 - (hit - 13) * 0.03)
			Fx.kick(0.2)
		end
		if hit > (if slide then (if tricks then 27 else 15) else (if tricks then 14 else 12.8)) or (turns >= 1 and off > (if tricks then 1.2 else 1.05)) then
			fall(if turns > 0 then "Landed sideways." else "Hard landing.", fx * Roll.v * 0.6, 3, fz * Roll.v * 0.6, 4 + abs(Roll.v) * (if tricks then 0.2 else 0.8))
			return false
		end
		if grab then
			if grab.t > 0.16 then
				add(grab.name, (80 + 170 * grab.t) / 2)
			end
			grab = nil
		end
		if tricks then
			if turns > 0 then
				add(tostring(turns * 180), 100 * turns ^ 1.4)
			elseif airT > 1.1 and #Roll.combo == 0 then
				add("Big air", 80 * airT)
			end
			if #Roll.combo > 0 then
				Roll.link = 0.9
			end
			Roll.big = math.max(Roll.big, airT)
		elseif turns >= 1 then
			add(tostring(turns * 180) .. " spin", 100 * turns ^ 1.4)
		end
		spin = wrap(spin * 2) / 2
	elseif Move.y - h > (if slide and tricks then 60 else 22) and vy < -9 then
		Move.vx, Move.vy, Move.vz = fx * Roll.v, vy, fz * Roll.v
		clear()
		drop()
		Move.off()
		Move.set("fall")
		return false
	end
	return true
end

local function walls(dt: number, fx: number, fz: number): boolean
	local way = if Roll.v < 0 then -1 else 1
	local m, nx, nz, deep = Space.meet(Move.x, Move.y, Move.z, 0.45)
	if m then -- traffic, a rival or the train
		local theirs = (math.sin(m.yaw) * nx + math.cos(m.yaw) * nz) * m.v
		local into = -(nx * fx + nz * fz) * Roll.v + math.max(0, theirs)
		Move.x += nx * deep
		Move.z += nz * deep
		if theirs > 1 then
			m.stop = 2.5
		end
		if into > 6 then
			fall("Mind the traffic.", nx * 5, 3, nz * 5, 6 + into)
			return false
		elseif into > 0 then
			Roll.v *= math.max(0, 1 - into / math.max(abs(Roll.v), 0.1))
			Fx.sound("bump")
		end
	end
	local reach = 0.55 + abs(Roll.v) * dt
	local d, n = Space.wall(Move.x, Move.y + 0.75, Move.z, fx * way, fz * way, reach + 0.3, 0.25)
	if not d or not n or d > reach then
		return true
	end
	local flat = Vector3.new(n.X, 0, n.Z)
	if flat.Magnitude < 0.05 then
		return true
	end
	flat = flat.Unit
	local into = -(flat.X * fx + flat.Z * fz) * Roll.v
	local share = into / math.max(0.1, Roll.v)
	if
		Roll.airborne
		and Roll.tricking()
		and not gear().slide
		and not trick
		and not grab
		and Roll.v > 3.2
		and airT > 0.06
		and Move.t > walled
		and share > 0.05
		and share < 0.86
		and has("grind")
		and Space.wall(Move.x, Move.y + 1.6, Move.z, -flat.X, -flat.Z, reach + 0.5, 0.25) ~= nil
	then
		local tx, tz = -flat.Z, flat.X
		local side = if tx * fx + tz * fz < 0 then -1 else 1
		wall = { t = 0, nx = flat.X, nz = flat.Z, way = side }
		Move.yaw = math.atan2(tx * side, tz * side)
		vy = math.max(vy * 0.3, 0.6)
		Fx.sound("snap")
		return true
	end
	if into > 7 then
		fall("Ouch.", flat.X * 4, 3, flat.Z * 4, 3 + into * 0.9)
		return false
	end
	Move.x += flat.X * math.max(0, reach - d) * 0.8
	Move.z += flat.Z * math.max(0, reach - d) * 0.8
	if into > 0 then
		Roll.v *= math.max(0, 1 - into / math.max(abs(Roll.v), 0.1) * 1.1)
		if into > 2 then
			Fx.sound("bump")
		end
		local side = if -flat.Z * fx + flat.X * fz < 0 then -1 else 1 -- slide along it
		Move.yaw += wrap(math.atan2(-flat.Z * side, flat.X * side) - Move.yaw) * math.min(1, dt * 6)
	end
	return true
end

local function draw(dt: number, g: any)
	local me = Body.mine
	local lift = 0
	if Roll.balance ~= 0 then
		lift = Roll.balance * g.tilt * (0.75 + tip * 0.35)
	end
	local t = trick
	local over, turn, whip, rollOver = 0, 0, 0, 0
	if t then
		local p = Num.smooth(0, 1, clamp(t.t / t.sec, 0, 1)) * math.pi * 2
		over = (t.mv.over or 0) * p
		turn = (t.mv.turn or 0) * p
		whip = ((t.mv.whip or 0) + (t.mv.y or 0)) * p
		rollOver = (t.mv.z or 0) * p
		me.bar = (t.mv.bar or 0) * p
		me.grab = t.mv.pose
	else
		me.bar = damp(me.bar, 0, 20, dt)
		me.grab = if grab then grab.pose else nil
	end
	-- flips turn the whole rider about their middle, not their wheels
	local extra = CFrame.Angles(0, spin + turn, 0)
	if over ~= 0 then
		extra *= CFrame.new(0, 2.6, 0) * CFrame.Angles(-over, 0, 0) * CFrame.new(0, -2.6, 0)
	elseif lift ~= 0 then -- up on the back wheel or the front
		local z = (if lift > 0 then 1 else -1) * g.wb * 3
		extra *= CFrame.new(0, 0, z) * CFrame.Angles(lift, 0, 0) * CFrame.new(0, 0, -z)
	end
	me.speed = Roll.v
	me.steer = damp(me.steer, -Input.x * 0.45 / (1 + abs(Roll.v) * 0.12), 10, dt)
	Move.vy = if Roll.airborne then vy else 0
	Move.place(pitch, -lean, extra)
	-- the board or bike spins separately under you: turn its weld for everyone's eyes on this screen
	local character = Move.character
	local ride = character and character:FindFirstChild("Ride")
	local base = ride and ride:FindFirstChild("Base")
	local weld = base and base:FindFirstChild("Seat")
	if weld and weld:IsA("Weld") then
		if whip ~= 0 or rollOver ~= 0 then
			whipped = true
			local lifted = Move.offset:Inverse() * CFrame.new(0, 1.2, 0)
			weld.C0 = lifted * CFrame.Angles(0, whip, rollOver) * CFrame.new(0, -1.2, 0)
		elseif whipped then
			whipped = false
			weld.C0 = Move.offset:Inverse()
		end
	end
end

-- along a wall; jump to kick off it
local function walling(dt: number)
	local w = wall
	if not w then
		return
	end
	w.t += dt
	vy = 1.4 - 4.2 * w.t
	Move.y += vy * dt
	local fx, fz = Move.face()
	Move.x += (fx * Roll.v - w.nx * 0.6) * dt
	Move.z += (fz * Roll.v - w.nz * 0.6) * dt
	Move.vx, Move.vz = fx * Roll.v, fz * Roll.v
	lean = damp(lean, -w.way * 1.15, 14, dt)
	spin, spinV = 0, 0
	if math.random() < dt * 24 then
		Fx.puff(Move.x - w.nx * 0.3, Move.y, Move.z - w.nz * 0.3, 1, 0.8, 0.1)
	end
	local near = Space.wall(Move.x, Move.y + 0.75, Move.z, -w.nx, -w.nz, 1.2, 0.2) ~= nil
	local hop = Input.hit("jump") or Input.hit("flip")
	local floor = Space.height(Move.x, Move.z, Move.y, 0.5)
	if w.t > 0.95 or not near or hop or (floor and Move.y <= floor) then
		add("Wallride", 180 + 320 * w.t)
		if hop then
			add("Wall kick", 260)
			vy = 5.6
			Fx.sound("hop")
		end
		Move.yaw = math.atan2(fx + w.nx * 0.55, fz + w.nz * 0.55)
		Move.x += w.nx * 0.2
		Move.z += w.nz * 0.2
		wall, walled = nil, Move.t + 0.35
	end
end

local function step(dt: number): ()
	local g = gear()
	local tricks = Roll.tricking()
	if Roll.full > 0 then
		Roll.full -= dt
		if Roll.full <= 0 then
			Roll.full, Roll.rush = 0, 0
		end
	end
	if #Roll.combo > 0 and not Roll.airborne and not grind and Roll.balance == 0 then
		Roll.link -= dt
		if Roll.link <= 0 then
			bank()
		end
	end
	local fx, fz = Move.face()
	if grind then
		grinding(dt)
	elseif wall then
		walling(dt)
	elseif Roll.airborne then
		if not inAir(dt, g, fx, fz, tricks) then
			return
		end
	elseif not onGround(dt, g, fx, fz, tricks) then
		return
	end
	if Move.mode ~= "roll" then
		return
	end
	fx, fz = Move.face()
	if not grind and not wall and vert <= 0 and not walls(dt, fx, fz) then
		return
	end
	-- wheels and boards don't float
	if Move.y < SEA - 0.5 then
		local w = Space.water(Move.x, Move.z, Move.y)
		if w and w - Move.y > 0.7 then
			Fx.puff(Move.x, w, Move.z, 12, 4, 0.5, Color3.fromRGB(216, 244, 245))
			Fx.sound("splash")
			Move.say("That doesn’t float. It’s back in your bag.")
			Move.off()
			return
		end
	end
	lastY = Move.y
	Move.speed = abs(Roll.v)
	Fx.loop("wind", clamp((Move.speed - 9) / 40, 0, 0.35), 0.8 + Move.speed / 40)
	draw(dt, g)
end

Move.add({
	name = "roll",
	enter = function(from: string)
		clear()
		drop()
		local g = gear()
		Roll.v = if from == "tumble" then 0 else clamp(math.sqrt(Move.vx ^ 2 + Move.vz ^ 2), 0, 7)
		vy, vg, pitch, lean, lastY = 0, 0, 0, 0, Move.y
		wait = Move.t
		Roll.needle = 0
		if from == "foot" and Move.t - hinted > 60 then
			hinted = Move.t
			Move.say(if g.slide then "Push forward to go. Pull back to stop." elseif Roll.tricking() then "Trick mode. Hold Jump and let go to pop." else "Push forward to ride. The stick steers.")
		end
	end,
	step = step,
	moved = function()
		clear()
		Roll.v, vy, vg, lastY = 0, 0, 0, Move.y
	end,
	exit = function()
		bank()
		clear()
		Body.mine.grab, Body.mine.bar, Body.mine.tuck, Body.mine.push = nil, 0, 0, 0
		Fx.loop("wind", 0, 1)
	end,
	buttons = function()
		local id = Move.ride or "bike"
		local T = set()
		if Roll.tricking() then
			local list = {
				{ "jump", skillName("jump") },
				{ "flip", T.b[1] },
				{ "loop", T.c[1] },
				{ "grab", T.a[1] },
				{ "special", if gear().slide then "Boost" else "Special" },
				{ "back", "Back" },
				{ "front", "Front" },
				{ "trick", "Ride mode" },
			}
			return list
		end
		local list = { { "jump", "Jump" }, { "back", if id == "sled" then "Stand" else "Back" }, { "front", if id == "sled" then "Belly" else "Front" } }
		if id == "skate" then
			table.insert(list, 1, { "push", "Kick" })
		elseif id == "bike" or id == "bmx" then
			table.insert(list, 1, { "push", "Pedal" })
		end
		if T then
			table.insert(list, { "trick", "Trick mode" })
		end
		return list
	end,
})

function Roll.init()
	Input.onPress("trick", function()
		if Move.mode == "roll" and set() and not State.busy then
			Roll.tricks = not Roll.tricks
			Move.say(if Roll.tricks then "Trick mode: you keep rolling, and combos multiply." else "Ride mode: easier to steer and stop.")
			if Move.onMode then
				Move.onMode()
			end
		end
	end)
end

return Roll
