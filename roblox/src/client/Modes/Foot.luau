--!strict
-- On foot: walking, sprinting on stamina, swimming, long falls, and grabbing hold of anything you walk into.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Fitness = require(Shared.Util.Fitness)
local Net = require(Shared.Net)
local C = script.Parent.Parent.Controllers
local Body = require(C.Body)
local Fx = require(C.Fx)
local Input = require(C.Input)
local Move = require(C.Move)
local Space = require(C.Space)
local State = require(C.State)
local Water = require(script.Parent.Water)

local Foot = {}
Foot.air = 20 -- breath left, in seconds
Foot.under = false
Foot.sprinting = false
Foot.swimming = false
Foot.ledge = false -- there's something here to climb out onto
Foot.diver = false
Foot.testing = false -- taking the diving test, so the tank is on loan

local press, top, falling, told, wetTold, dry = 0, 0, 0, 0, -99, Vector3.zero
local peak = -1e9
local lastMode = "foot"
local SEA = Config.SEA
-- Roblox bodies fall about three times harder than real ones, so speeds are eased before deciding what a landing does
local function eased(v: number): number
	return v * math.sqrt(21 / (workspace.Gravity / 3))
end

function Foot.airMax(): number
	if State.owns("dive") and (State.p.lic.dive or Foot.testing) then
		return 300 * (1 + 0.4 * (State.k("dive", "tank1", 1, 0) + State.k("dive", "tank2", 1, 0)))
	end
	return 20 * State.k("swim", "under", 1.5) * State.k("swim", "lungs", 1.6)
end

local function report(mode: string)
	if mode ~= lastMode then
		lastMode = mode
		Net.ask("Mode", mode)
		if Move.onMode then
			Move.onMode()
		end
	end
end

local function swim(dt: number, h: Humanoid, root: BasePart)
	if not State.owns("swim") then
		if Move.t - wetTold > 12 then
			wetTold = Move.t
			Move.say("That’s too deep. You can’t swim yet, but lessons are only $20 in the shop.")
		end
		root.CFrame = CFrame.new(dry)
		root.AssemblyLinearVelocity = Vector3.zero
		return
	end
	local head = root.Position.Y / 3 + 0.5
	Foot.under = head < SEA - 0.35
	local depth = SEA - root.Position.Y / 3
	Foot.diver = Foot.under and State.owns("dive") and (State.p.lic.dive == true or Foot.testing)
	report(if Foot.diver then "dive" else "swim")
	if Foot.under then
		Water.loot(dt, 5)
	end
	local moving = math.abs(Input.x) + math.abs(Input.y) > 0.2 or math.abs(root.AssemblyLinearVelocity.Y) > 3
	local v = 9 * State.k("swim", "breast", 1.3)
	if Foot.under then
		v *= State.k("swim", "dolphin", 1.5) * (if Foot.diver then State.k("dive", "fins", 1.3) else 1)
		Foot.air -= dt * (if Foot.diver then State.k("dive", "calm", 0.75) * (1 + math.max(0, depth - 10) / 40) else 1)
	else
		v *= State.k("swim", "crawl", 1.25)
		Foot.air = math.min(Foot.airMax(), Foot.air + dt * Foot.airMax() / 3)
	end
	local fast = if Foot.diver then State.has("dive", "kick") else State.has("swim", "fly")
	if fast and Input.down("sprint") and not Move.puffed and moving then
		v *= 1.7
		Move.tire(6 * dt)
	elseif moving and not Foot.diver then
		Move.tire(1.1 * dt)
	elseif not Foot.under and State.has("swim", "float") then
		Move.stamina = math.min(State.staminaMax(), Move.stamina + 6 * dt)
	end
	h.WalkSpeed = if Move.puffed then v * 0.55 else v
	-- straight up and down, without having to look that way
	local flow = root.AssemblyLinearVelocity
	if Input.down("less") then
		root.AssemblyLinearVelocity = Vector3.new(flow.X, -math.max(7, v * 0.8), flow.Z)
	elseif Foot.under and Input.down("jump") then
		root.AssemblyLinearVelocity = Vector3.new(flow.X, math.max(7, v * 0.8), flow.Z)
	end
	-- a dock or a bank just ahead that you could pull yourself onto
	local fx, fz = Move.face()
	local ledge: Vector3? = nil
	if not Foot.under then
		for _, d in { 0.7, 1.1, 1.5 } do
			local x, z = Move.x + fx * d, Move.z + fz * d
			local top = Space.height(x, z, SEA + 2.4, 0)
			if top and top > SEA + 0.1 and top < SEA + 2.3 then
				ledge = Vector3.new(x + fx * 0.45, top, z + fz * 0.45)
				break
			end
		end
	end
	if (ledge ~= nil) ~= Foot.ledge then
		Foot.ledge = ledge ~= nil
		if Move.onMode then
			Move.onMode()
		end
	end
	if ledge and Input.hit("out") then
		root.CFrame = CFrame.new(ledge * 3 + Vector3.new(0, Move.hip + 0.2, 0)) * root.CFrame.Rotation
		root.AssemblyLinearVelocity = Vector3.zero
		Fx.sound("land")
		Fx.puff(ledge.X, ledge.Y, ledge.Z, 7, 1, 0.12, Color3.fromRGB(216, 244, 245))
	end
	if Foot.air <= 0 then
		Foot.air = 0
		falling += dt
		if falling > 0.5 then
			falling = 0
			Move.hurt(6)
			Move.say("No air left. Get to the surface.")
		end
	end
	if Foot.diver and depth > State.k("dive", "deep", 50, 22) then
		falling += dt
		if falling > 1 then
			falling = 0
			Move.hurt(5)
			Move.say("Too deep for your suit. Go up a little.")
		end
	end
end

local function tryClimb(dt: number): boolean
	if Move.puffed or Move.stamina < 5 or Move.ride then
		press = 0
		return false
	end
	local move = (Move.humanoid :: Humanoid).MoveDirection
	if move.Magnitude < 0.3 then
		press = 0
		return false
	end
	move = move.Unit
	local chest = Vector3.new(Move.x, Move.y + 0.95, Move.z)
	local hit = Space.ray(chest, move * 0.95)
	if not hit or hit.Normal.Y > 0.5 or hit.Normal.Y < -0.4 or -hit.Normal:Dot(move) < 0.5 then
		press = 0
		return false
	end
	press += dt
	if press < 0.16 then
		return false
	end
	press = 0
	if not State.owns("climb") then
		if Move.t - told > 25 then
			told = Move.t
			Move.say("You can’t climb yet. Lessons are $25 in the shop.")
		end
		press = -1
		return false
	end
	Move.set("climb", hit)
	return true
end

local function step(dt: number)
	local h, root = Move.humanoid :: Humanoid, Move.root :: BasePart
	local state = h:GetState()
	Move.speed = math.sqrt(Move.vx ^ 2 + Move.vz ^ 2)
	Body.mine.speed = Move.speed
	if state == Enum.HumanoidStateType.Swimming then
		if not Foot.swimming then
			Foot.swimming = true
			Foot.air = math.min(Foot.airMax(), math.max(Foot.air, Foot.airMax() * 0.9))
			Fx.sound("splash")
		end
		peak = Move.y
		swim(dt, h, root)
		return
	elseif Foot.swimming then
		if Move.y < SEA - 2 and state == Enum.HumanoidStateType.Freefall then
			return -- a blink between strokes
		end
		Foot.swimming, Foot.under, Foot.diver = false, false, false
		report("foot")
	end
	Foot.air = Foot.airMax()
	local m, nx, nz, deep = Space.meet(Move.x, Move.y, Move.z, 0.36)
	if m then
		if m.v > 3 then
			m.stop = 2.5
			Move.vx, Move.vy, Move.vz = nx * 5, 3, nz * 5
			Move.hurt(10 + m.v * 1.5)
			Fx.sound("bump")
			Move.set("tumble", { why = "Mind the traffic." })
			return
		end
		root.CFrame += Vector3.new(nx, 0, nz) * deep * Config.SCALE
	end
	local move = h.MoveDirection.Magnitude
	local sprint = Input.down("sprint") and move > 0.4 and not Move.puffed and Move.stamina > 0
	Foot.sprinting = sprint
	h.WalkSpeed = if Move.frozen then 0 else (if sprint then Config.SPRINT else Config.WALK) * Fitness.legs(State.p)
	if sprint and h.FloorMaterial ~= Enum.Material.Air then
		if not Move.tire(5 * dt) then
			Move.say("Out of breath. Walk for a moment to get it back.")
			Fx.sound("bad")
		end
	end
	local grounded = h.FloorMaterial ~= Enum.Material.Air
	if grounded then
		if peak - Move.y > 4 and top < -13.5 then
			local fell = -top
			if fell > 17 then
				Move.hurt(16 + (fell - 17) * 4)
				Move.set("tumble", { why = "That was a long way down." })
			else
				Move.hurt((fell - 13.5) * 4)
			end
			Fx.sound("bump")
		end
		peak, top = Move.y, 0
		if Move.y > SEA - 0.5 then
			dry = root.Position
		end
	else
		top = math.min(top * (1 - dt), eased(Move.vy))
		local g = Space.height(Move.x, Move.z, Move.y)
		if eased(Move.vy) < -8 and g and Move.y - math.max(g, SEA) > 14 then
			Move.vy = eased(Move.vy)
			Move.set("fall")
			return
		end
	end
	tryClimb(dt)
end

Move.add({
	name = "foot",
	enter = function()
		peak, top, press = Move.y, 0, -0.3
		lastMode = "foot"
		Body.mine.steer, Body.mine.lean = 0, 0
	end,
	step = step,
	buttons = function()
		local list = { { "sprint", "Sprint" } }
		if Foot.swimming then
			list = { { "less", "Down" }, { "sprint", "Fast" } }
			if Foot.ledge then
				table.insert(list, 1, { "out", "Climb out" })
			end
		end
		return list
	end,
})

return Foot
