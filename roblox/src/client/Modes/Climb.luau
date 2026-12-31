--!strict
-- Climbing: any wall, trunk or cliff, for as long as your stamina lasts.
local C = script.Parent.Parent.Controllers
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Fitness = require(Shared.Util.Fitness)
local Num = require(Shared.Util.Num)
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)

local GAP = 0.42 -- metres between your middle and the wall
local n = Vector3.zAxis -- the way the wall faces
local leap, gasp, told, lost = 0, false, false, 0
local UP = Vector3.yAxis

local function letGo(push: number, up: number)
	Move.vx, Move.vy, Move.vz = n.X * push, up, n.Z * push
	Move.x += n.X * 0.3
	Move.z += n.Z * 0.3
	Move.set("foot")
end

local function step(dt: number): ()
	local k = State.k
	local ix, iy = Input.x, Input.y
	local mv = math.min(1, math.sqrt(ix * ix + iy * iy))
	Move.rest = 0
	Move.stamina -= dt * (if mv > 0.1 then 4.3 * k("climb", "light", 0.75) else k("climb", "hold", 0, 1.8))
	if Input.hit("jump") then
		if iy < -0.3 then
			Fx.sound("hop")
			return letGo(5, 4.5)
		elseif leap <= 0 and Move.stamina > 10 then
			Move.stamina -= 9
			leap = k("climb", "leap", 0.51, 0.34)
			Fx.sound("hop")
		end
	end
	if Input.hit("drop") then
		return letGo(1.6, 0)
	end
	if Move.stamina <= 0 and gasp then
		gasp = false
		Move.stamina = 15
		Move.say("Last gasp. Get to a ledge.")
	end
	if Move.stamina <= 0 then
		Move.stamina, Move.puffed = 0, true
		Move.say("Out of stamina.")
		Fx.sound("bad")
		return letGo(1.6, 0)
	end
	local v = iy * 1.9 * k("climb", "fast", 1.3) * Fitness.arms(State.p) + (if leap > 0 then 5.4 else 0)
	leap -= dt

	local up = (UP - n * n.Y).Unit -- up the wall
	local right = up:Cross(n).Unit -- to your right as you face it
	local at = Vector3.new(Move.x, Move.y + 0.95, Move.z)
	local go = up * v * dt + right * ix * 1.6 * dt
	local way = right * math.sign(ix)
	-- something in the way: a corner to turn into, or a ledge overhead
	if go.Magnitude > 0 then
		local hit = Space.ray(at, go.Unit * (go.Magnitude + 0.35))
		if hit then
			if hit.Normal.Y < 0.5 and hit.Normal.Y > -0.5 then
				n = hit.Normal
			end
			go = Vector3.zero
		end
	end
	at += go
	local hit = Space.ray(at + n * 0.25, -n * 1.35)
	if hit then
		lost = 0
		n = n:Lerp(hit.Normal, 1 - math.exp(-16 * dt)).Unit
		at = hit.Position / 3 + hit.Normal * GAP
		if hit.Normal.Y > 0.68 then -- it's flattened out enough to walk
			Move.x, Move.y, Move.z = at.X, at.Y + 0.2, at.Z
			Move.vx, Move.vy, Move.vz = 0, 0, 0
			return Move.set("foot")
		end
	else
		-- over the top?
		local over = Space.ray(at - n * 0.95 + UP * 1.1, -UP * 2.4)
		if over and over.Normal.Y > 0.6 and over.Distance > 0.05 then
			local p = over.Position / 3
			Move.x, Move.y, Move.z = p.X, p.Y + 0.05, p.Z
			Move.vx, Move.vy, Move.vz = -n.X * 1.5, 0, -n.Z * 1.5
			Fx.sound("land")
			return Move.set("foot")
		end
		-- round a corner?
		if ix ~= 0 then
			local round = Space.ray(at - n * 0.75, -way * 1.4)
			if round and math.abs(round.Normal.Y) < 0.5 then
				n = round.Normal
				at = round.Position / 3 + n * GAP
				hit = round
				lost = 0
			end
		end
		if not hit then
			lost += dt
			if lost > 0.25 then
				return letGo(0.4, 0)
			end
		end
	end
	-- back down to the ground
	if iy < -0.1 then
		local g = Space.height(at.X + n.X * 0.2, at.Z + n.Z * 0.2, at.Y - 0.9, 0.6)
		if g and at.Y - 0.95 <= g + 0.05 then
			Move.x, Move.y, Move.z = at.X, g, at.Z
			Move.vx, Move.vy, Move.vz = 0, 0, 0
			return Move.set("foot")
		end
	end
	Move.x, Move.y, Move.z = at.X, at.Y - 0.95, at.Z
	Move.vx, Move.vy, Move.vz = 0, 0, 0
	Move.yaw = Num.dampAngle(Move.yaw, math.atan2(-n.X, -n.Z), 14, dt)
	Move.speed = math.abs(v)
	Body.mine.climb = math.clamp(mv + (if leap > 0 then 1 else 0), 0, 1)
	Move.place(-math.asin(math.clamp(n.Y, -0.9, 0.9)) * 0.8, 0)
end

Move.add({
	name = "climb",
	enter = function(_, hit: RaycastResult)
		n = hit.Normal
		leap, lost = 0, 0
		gasp = State.has("climb", "gasp")
		Move.seat(nil)
		if not told then
			told = true
			Move.say("Climbing. Watch your stamina, and rest on a ledge before it runs out.")
		end
	end,
	step = step,
	buttons = function()
		return { { "jump", "Leap" }, { "drop", "Let go" } }
	end,
})

return {}
