--!strict
-- Who's in charge of moving you. On foot that's Roblox's own character; on anything else, one of the modes here works out
-- where you are each frame and puts your body there. Positions are in metres, at your feet or wheels.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Fit = require(Shared.Data.Fit)
local Net = require(Shared.Net)
local Fx = require(script.Parent.Fx)
local Input = require(script.Parent.Input)
local Space = require(script.Parent.Space)
local State = require(script.Parent.State)

local Move = {}
local S = Config.SCALE

export type Mode = {
	name: string,
	enter: ((from: string, info: any) -> ())?,
	step: (dt: number) -> (),
	exit: (() -> ())?,
	buttons: (() -> { { string } })?,
	moved: (() -> ())?, -- the server put you somewhere else: start from a standstill
	web: boolean?, -- one of the games carried over from the web version, run by Arcade
}
local modes: { [string]: Mode } = {}

Move.mode = "foot"
Move.ride = nil :: string? -- what you're on
Move.tier = 1
Move.x, Move.y, Move.z = 0, 0, 0 -- where you are
Move.vx, Move.vy, Move.vz = 0, 0, 0
Move.yaw = math.pi
Move.speed = 0 -- along the ground, for the dial
Move.t = 0
Move.stamina, Move.puffed, Move.rest = 30, false, 0
Move.frozen = false -- held at a start line
Move.web = false -- in one of Arcade's games
Move.character = nil :: Model?
Move.root = nil :: BasePart?
Move.humanoid = nil :: Humanoid?
Move.hip = 3
Move.offset = CFrame.identity -- from the ride's base to the middle of your body
Move.say = function(_: string) end
Move.bumped = function(_: number) end -- told how hard you just hit something
Move.onMode = nil :: (() -> ())?

function Move.add(mode: Mode)
	modes[mode.name] = mode
end

function Move.face(yaw: number?): (number, number)
	local a = yaw or Move.yaw
	return math.sin(a), math.cos(a)
end

function Move.hurt(amount: number)
	if amount >= 1 then
		Net.ask("Hurt", math.min(amount, 200))
	end
end

local putAt: Vector3? = nil -- where the current mode last put your body

-- draws your body with the ride's base at (x, y, z), turned, pitched up and leaned
function Move.place(pitch: number, lean: number, extra: CFrame?)
	local root = Move.root
	if not root then
		return
	end
	local base = CFrame.new(Move.x * S, Move.y * S, Move.z * S) * CFrame.Angles(0, Move.yaw + math.pi, 0) * CFrame.Angles(pitch, 0, lean)
	if extra then
		base *= extra
	end
	local at = base * Move.offset
	putAt = at.Position
	root.CFrame = at
	root.AssemblyLinearVelocity = Vector3.new(Move.vx, Move.vy, Move.vz) * S
	root.AssemblyAngularVelocity = Vector3.zero
end

-- the same, for a body placed by a game: `at` is where the feet are, in metres
function Move.stand(at: CFrame, v: Vector3)
	local root = Move.root
	if root then
		local cf = (at.Rotation + at.Position * S) * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, Move.hip, 0)
		putAt = cf.Position
		root.CFrame = cf
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = v * S, Vector3.zero
	end
end

local function seat(id: string?)
	local fit = if id then Fit[id] else nil
	Move.offset = CFrame.new((if fit and fit.at then fit.at * S else Vector3.zero) + Vector3.new(0, Move.hip, 0))
end
Move.seat = seat

local function sync() -- read where the body really is, when Roblox is moving it
	local root = Move.root
	if root then
		local p, v = root.Position, root.AssemblyLinearVelocity
		Move.x, Move.y, Move.z = p.X / S, (p.Y - Move.hip) / S, p.Z / S
		Move.vx, Move.vy, Move.vz = v.X / S, v.Y / S, v.Z / S
		local look = root.CFrame.LookVector
		Move.yaw = math.atan2(look.X, look.Z)
	end
end
Move.sync = sync

-- if your body isn't where the current mode last put it, the server has moved you: carry on from there
local function follow()
	local root = Move.root
	if root and putAt and Move.mode ~= "foot" then
		local speed = math.sqrt(Move.vx ^ 2 + Move.vy ^ 2 + Move.vz ^ 2)
		if (root.Position - putAt).Magnitude > 8 + speed * S * 0.15 then
			sync()
			Move.vx, Move.vy, Move.vz = 0, 0, 0
			putAt = nil
			local m = modes[Move.mode]
			if m and m.moved then
				m.moved()
			end
		end
	end
end

function Move.set(name: string, info: any?)
	follow()
	local old, new = modes[Move.mode], modes[name]
	if not new or name == Move.mode then
		return
	end
	local h, root = Move.humanoid, Move.root
	if old and old.exit then
		old.exit()
	end
	local from = Move.mode
	Move.mode = name
	Move.web = new.web == true
	putAt = nil
	local mine = name ~= "foot"
	if h and root then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, not mine)
		if mine then
			h.PlatformStand = true
			h.AutoRotate = false
		else
			local x, z = Move.x * S, Move.z * S
			root.CFrame = CFrame.new(x, Move.y * S + Move.hip + 0.1, z) * CFrame.Angles(0, Move.yaw + math.pi, 0)
			root.AssemblyLinearVelocity = Vector3.new(Move.vx, Move.vy, Move.vz) * S
			root.AssemblyAngularVelocity = Vector3.zero
			h.PlatformStand = false
			h.AutoRotate = true
			h:ChangeState(if Move.vy < -4 then Enum.HumanoidStateType.Freefall else Enum.HumanoidStateType.Running)
		end
	end
	if new.enter then
		new.enter(from, info)
	end
	if not new.web then -- Arcade says which game it is itself
		Net.ask("Mode", name)
	end
	if Move.onMode then
		Move.onMode()
	end
end

function Move.buttons(): { { string } }
	local m = modes[Move.mode]
	return if m and m.buttons then m.buttons() else {}
end

-- get off whatever you're on
function Move.off()
	if Move.ride then
		Net.ask("Ride", nil)
	end
end

local function rideChanged()
	local c = Move.character
	if not c then
		return
	end
	local id = c:GetAttribute("Ride")
	Move.tier = (c:GetAttribute("Tier") or 1) :: number
	if id == Move.ride then
		return
	end
	Move.ride = if type(id) == "string" then id else nil
	seat(Move.ride)
	local fit = if Move.ride then Fit[Move.ride] else nil
	if fit then
		if Move.mode ~= "foot" then
			Move.set("foot")
		end
		-- the server may have just moved you (to the runway, or beside a pier), so give that a moment to arrive
		task.wait(if fit.mode == "fly" or fit.mode == "boat" or fit.mode == "sub" then 0.25 else 0)
		if Move.ride == id and Move.character == c then
			sync()
			Move.set(fit.mode)
		end
	elseif Move.mode ~= "foot" and not Move.web and Move.mode ~= "fall" and Move.mode ~= "chute" and Move.mode ~= "tumble" and Move.mode ~= "climb" then
		Move.set("foot")
	end
end

local limbs: { BasePart } = {}
local function spawned(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 20) :: BasePart?
	local h = character:WaitForChild("Humanoid", 20) :: Humanoid?
	if not root or not h then
		return
	end
	Move.character, Move.root, Move.humanoid = character, root, h
	Move.hip = h.HipHeight + root.Size.Y / 2
	Move.ride, Move.mode, Move.web = nil, "foot", false
	Move.stamina, Move.puffed = State.staminaMax(), false
	seat(nil)
	table.clear(limbs)
	local function limb(d: Instance)
		if d:IsA("BasePart") then
			table.insert(limbs, d)
		end
	end
	for _, d in character:GetDescendants() do
		limb(d)
	end
	character.DescendantAdded:Connect(limb)
	h:GetPropertyChangedSignal("HipHeight"):Connect(function()
		Move.hip = h.HipHeight + root.Size.Y / 2
		seat(Move.ride)
	end)
	character:GetAttributeChangedSignal("Ride"):Connect(rideChanged)
	h.Died:Connect(function()
		if Move.mode ~= "foot" then
			h.PlatformStand = false
			local m = modes[Move.mode]
			if m and m.exit then
				m.exit()
			end
			Move.mode = "dead"
			if Move.onMode then
				Move.onMode()
			end
		end
	end)
	if Move.onMode then
		Move.onMode()
	end
	rideChanged()
end

local function frame(dt: number)
	dt = math.min(dt, 0.05)
	Move.t += dt
	Input.frame()
	Fx.step(dt)
	local root, h = Move.root, Move.humanoid
	if not root or not h or h.Health <= 0 or not root.Parent then
		return
	end
	if Move.mode == "foot" then
		sync()
	else
		follow()
	end
	local m = modes[Move.mode]
	if m then
		m.step(dt)
	end
	if Move.y < -75 then -- under the island somehow: back up to the top of it
		local top = Space.height(Move.x, Move.z, 320)
		if top then
			Move.y, Move.vy = math.max(top, Config.SEA) + 0.5, 0
			root.CFrame = CFrame.new(Move.x * S, Move.y * S + Move.hip, Move.z * S)
		end
	end
	-- stamina comes back when you're not using it
	local top = State.staminaMax()
	Move.rest += dt
	if Move.rest > 0.35 and Move.mode ~= "climb" then
		Move.stamina = math.min(top, Move.stamina + top / 5 * State.k("climb", "wind", 2) * dt)
	end
	if Move.puffed and Move.stamina > top * 0.35 then
		Move.puffed = false
	end
end

function Move.tire(amount: number): boolean -- uses stamina; false once there's none left
	Move.rest = 0
	Move.stamina = math.max(0, Move.stamina - amount)
	if Move.stamina <= 0 then
		Move.puffed = true
	end
	return Move.stamina > 0
end

function Move.init()
	local player = State.player
	player.CharacterAdded:Connect(spawned)
	if player.Character then
		task.spawn(spawned, player.Character)
	end
	RunService:BindToRenderStep("EWWMove", Enum.RenderPriority.Input.Value + 10, frame)
	RunService.PreSimulation:Connect(function()
		if Move.mode ~= "foot" and Move.mode ~= "dead" then -- your body passes through things; the mode does the bumping
			for _, part in limbs do
				if part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end)
end

return Move
