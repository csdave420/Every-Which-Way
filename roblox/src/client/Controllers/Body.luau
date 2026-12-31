--!strict
-- How everybody moves: the web game's own figure and its own poses, for walking, riding, climbing and everything else.
-- Runs on your device for every player nearby, so nothing has to be sent.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Fit = require(Shared.Data.Fit)
local Web = script.Parent.Parent.Web
local Models = require(Web.Games.Models) :: any
local Three = require(Web.Three) :: any

local Body = {}
local sin, clamp = math.sin, math.clamp
local HIP = 0.92 -- metres from the ground to the hips

type Rig = {
	character: Model,
	root: BasePart,
	humanoid: Humanoid?,
	joints: { [string]: any },
	hinges: { [string]: any },
	fig: any,
	ride: string?,
	phase: number,
	roll: number,
	steer: number,
	trail: number,
	yaw: number,
	hidden: boolean,
	speed: number,
	wait: number,
	off: number, -- how long your feet have been off the ground
	lay: number, -- how flat you're swimming
	side: number,
	extras: { [string]: { BasePart } },
	worn: { [string]: boolean },
}
local rigs: { [Model]: Rig } = {}

-- your own body gets extras from whatever you're doing
Body.mine = { steer = 0, speed = 0, phase = 0, spin = 0, lean = 0, tuck = 0, grab = nil :: string?, whip = 0, bar = 0, boom = 0, burn = false, power = 0, climb = 0, push = 0, hitch = 8 }

local function isJoint(d: Instance): boolean
	return d:IsA("Motor6D") or d:IsA("AnimationConstraint")
end

local function collect(rig: Rig)
	table.clear(rig.joints)
	table.clear(rig.hinges)
	for _, list in rig.extras do
		table.clear(list)
	end
	for _, d in rig.character:GetDescendants() do
		if isJoint(d) then
			local ride = d:FindFirstAncestor("Ride")
			if ride and ride.Parent == rig.character then
				rig.hinges[d.Name] = d
			else
				rig.joints[d.Name] = d
			end
		elseif d:IsA("BasePart") and rig.extras[d.Name] then
			table.insert(rig.extras[d.Name], d)
		end
	end
end

local function hang(rig: Rig, what: string)
	for _, p in rig.extras[what] do
		p.Transparency = if rig.worn[what] then 0 else 1
	end
end

local function add(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root or not root:IsA("BasePart") or rigs[character] then
		return
	end
	local rig: Rig = {
		character = character,
		root = root,
		humanoid = character:FindFirstChildOfClass("Humanoid"),
		joints = {},
		hinges = {},
		fig = Models.makeFigure(),
		ride = nil,
		phase = math.random() * 6,
		roll = 0,
		steer = 0,
		trail = 0,
		yaw = 0,
		hidden = false,
		speed = 0,
		wait = 0,
		off = 0,
		lay = 0,
		side = 1,
		extras = { Helmet = {}, Pack = {} },
		worn = { Helmet = false, Pack = true },
	}
	rigs[character] = rig
	collect(rig)
	character.DescendantAdded:Connect(function(d)
		if isJoint(d) or d.Name == "Ride" or rig.extras[d.Name] then
			rig.wait = 2 -- gather again once everything has arrived
		end
	end)
	character.DescendantRemoving:Connect(function(d)
		if d.Name == "Ride" then
			table.clear(rig.hinges)
		end
	end)
	character.AncestryChanged:Connect(function(_, parent)
		if not parent then
			rigs[character] = nil
		end
	end)
end

-- the figure faces the other way from a Roblox character, so each turn is seen from behind
Body.web = nil :: any -- the figure, while you're in one of Arcade's games
Body.unseen = false -- looking through your own eyes
Body.near = false -- the camera is so close that you'd fill the screen
local ABOUT = CFrame.Angles(0, math.pi, 0)
local LIMBS = { [0] = "Left", "Right" }
local read = Three.turned :: (any) -> CFrame
local function act(rig: Rig, fig: any, more: CFrame?)
	local function put(name: string, o: any)
		local joint = rig.joints[name]
		if joint then
			joint.Transform = ABOUT * read(o) * ABOUT
		end
	end
	local g, h = fig.g, fig.hip
	local lean = read(g)
	local up = lean * Vector3.new(h.position.x, h.position.y, h.position.z) + Vector3.new(g.position.x, g.position.y - HIP, g.position.z)
	local root = rig.joints.Root
	if root then
		local at = CFrame.new(-up.X * 3, up.Y * 3, -up.Z * 3) * ABOUT * lean * read(h) * ABOUT
		root.Transform = if more then more * at else at
	end
	put("Waist", fig.body)
	put("Neck", fig.head)
	for i = 0, 1 do
		local side, arm, leg = LIMBS[i], fig.arm[i], fig.leg[i]
		put(side .. "Shoulder", arm)
		put(side .. "Elbow", arm.e)
		put(side .. "Hip", leg)
		put(side .. "Knee", leg.k)
		put(side .. "Ankle", leg.f)
	end
end

local function ends(joint: any): (CFrame, CFrame)
	if joint:IsA("Motor6D") then
		return joint.C0, joint.C1
	end
	local a, b = joint.Attachment0, joint.Attachment1
	return if a then a.CFrame else CFrame.identity, if b then b.CFrame else CFrame.identity
end
-- where a joint of your own body is right now, in metres and facing the figure's way, so things can be held in your hands
function Body.joint(chain: { string }): CFrame?
	local c = Players.LocalPlayer.Character
	local rig = if c then rigs[c] else nil
	if not rig then
		return nil
	end
	local at = rig.root.CFrame
	for i, name in chain do
		local joint = rig.joints[name]
		if not joint then
			return nil
		end
		local c0, c1 = ends(joint)
		at = at * c0 * joint.Transform
		if i < #chain then
			at *= c1:Inverse()
		end
	end
	at *= ABOUT
	return at.Rotation + at.Position / 3
end

-- a helmet, or a bag on your back
local function wear(rig: Rig, what: string, on: boolean)
	if rig.worn[what] ~= on then
		rig.worn[what] = on
		hang(rig, what)
	end
end
Body.hideBag = false

-- somebody else in a game: a plain walk or run is enough to tell what they're up to
local GAMES = { sport = true, disc = true, archery = true, hunt = true, golf = true, putt = true, kite = true, bunch = true, fish = true, train = true }

----- having a bite
local MEALS: { [string]: { any } } = { -- its colour, and "cup" for anything you drink
	lemon = { Color3.fromRGB(247, 222, 98), "cup" },
	cocoa = { Color3.fromRGB(120, 78, 52), "cup" },
	coffee = { Color3.fromRGB(88, 60, 46), "cup" },
	soup = { Color3.fromRGB(214, 98, 62), "cup" },
	pop = { Color3.fromRGB(226, 72, 61), "cup" },
	fruit = { Color3.fromRGB(242, 116, 90), "cup" },
	ice = { Color3.fromRGB(255, 240, 246) },
	sorbet = { Color3.fromRGB(242, 140, 170) },
	salad = { Color3.fromRGB(116, 171, 71) },
	burger = { Color3.fromRGB(181, 118, 62) },
	fries = { Color3.fromRGB(247, 205, 88) },
}
local function eat(rig: Rig, id: any)
	local c = rig.character
	local bite = c:FindFirstChild("Meal")
	if id == nil then
		if bite then
			bite:Destroy()
		end
		return
	end
	local hand = c:FindFirstChild("RightHand")
	if not bite and hand and hand:IsA("BasePart") then
		local m = MEALS[id] or { Color3.fromRGB(214, 160, 96) }
		local p = Instance.new("Part")
		p.Name = "Meal"
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
		p.Material = Enum.Material.SmoothPlastic
		p.Color = m[1]
		p.Shape = if m[2] then Enum.PartType.Cylinder else Enum.PartType.Ball
		p.Size = if m[2] then Vector3.new(0.5, 0.34, 0.34) else Vector3.new(0.42, 0.42, 0.42)
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = hand, p
		w.C0 = CFrame.new(0, -0.18, -0.12) * (if m[2] then CFrame.Angles(0, 0, math.pi / 2) else CFrame.identity)
		w.Parent = p
		p.Parent = c
	end
	local up = math.max(0, sin(os.clock() * 5)) -- up to your mouth, and down again
	local arm = rig.fig.arm[1]
	arm.rotation.x, arm.rotation.z, arm.e.rotation.x = -0.75 - up * 0.55, 0.12 + up * 0.2, -1.2 - up * 0.95
end

local GRABS: { [string]: any } = { left = { hand = 0, x = -0.95, z = -0.12, e = -0.1 }, right = { hand = 1, x = -0.95, z = 0.12, e = -0.1 } }
local POSES = { nohand = true, superman = true, nofoot = true }

-- the wheels, propellers and sails of whatever you're on
local function turning(rig: Rig, dt: number, mine: boolean, ride: any, speed: number)
	local h, me = rig.hinges, Body.mine
	if not next(h) then
		return
	end
	local steer = if mine then me.steer else rig.steer
	if not mine then
		local _, yaw = rig.root.CFrame:ToOrientation()
		local turn = (yaw - rig.yaw + math.pi) % (math.pi * 2) - math.pi
		rig.yaw = yaw
		rig.steer = rig.steer + (clamp(turn / math.max(dt, 0.01) * 0.25, -0.5, 0.5) - rig.steer) * 0.2
	end
	local r = if ride == "bmx" then 0.28 elseif ride == "bike" then 0.36 elseif ride == "truck" then 0.5 else 0.34
	local spin = CFrame.Angles(-rig.roll / r, 0, 0)
	if h.back then
		h.back.Transform = spin
	end
	if h.front then
		h.front.Transform = spin
	end
	if h.fork then
		h.fork.Transform = CFrame.Angles(0, steer + (if mine then me.bar else 0), 0)
	end
	for i = 0, 5 do
		local w = h["w" .. i]
		if w then
			w.Transform = if i < 2 then CFrame.Angles(0, steer, 0) * spin else spin
		end
	end
	if h.prop then
		h.prop.Transform = CFrame.Angles(0, 0, rig.phase * 9 + os.clock() * (if mine then 4 + me.power * 40 else 40))
	end
	if h.trailer then
		local _, yaw = rig.root.CFrame:ToOrientation()
		rig.trail += sin(yaw - rig.trail) * speed / (if mine then me.hitch else 8) * dt -- it follows the hitch
		local off = (rig.trail - yaw + math.pi) % (math.pi * 2) - math.pi
		off = clamp(off, -1.3, 1.3)
		rig.trail = yaw + off
		h.trailer.Transform = CFrame.Angles(0, off, 0)
	end
	if h.rig then
		local boom = if mine then me.boom else 0.5
		h.rig.Transform = CFrame.Angles(0, boom, 0)
		if h.jib then
			h.jib.Transform = CFrame.Angles(0, boom * 0.6, 0)
		end
	end
end

local function dress(rig: Rig, dt: number, mine: boolean)
	local c = rig.character
	local mode, ride = c:GetAttribute("Mode"), c:GetAttribute("Ride")
	local fit = if type(ride) == "string" then Fit[ride] else nil
	local me, fig = Body.mine, rig.fig
	if rig.wait > 0 then
		rig.wait -= 1
		if rig.wait == 0 then
			collect(rig)
			for what in rig.worn do
				hang(rig, what)
			end
		end
	end
	-- hide anyone sitting inside a car, plane or submarine, and yourself when you're looking through your own eyes
	local game = mine and Body.web ~= nil
	local hide = if game then Body.unseen else fit ~= nil and fit.hidden == true and mode ~= "tumble" and c:FindFirstChild("Ride") ~= nil
	hide = hide or mine and Body.near
	if hide or rig.hidden then
		rig.hidden = hide
		for _, part in c:GetDescendants() do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and not part:FindFirstAncestor("Ride") then
				part.LocalTransparencyModifier = if hide then 1 else 0
			end
		end
	end
	local tank = if mine then c:FindFirstChild("Tank") else nil
	if tank then -- the one other people see. Yours is drawn with your mask and fins
		for _, part in tank:GetChildren() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end
	if game then
		act(rig, Body.web)
		local f = Body.web
		wear(rig, "Helmet", f.helmet.visible == true)
		wear(rig, "Pack", f.pack.visible ~= false)
		return
	end
	local v = rig.root.AssemblyLinearVelocity / 3
	local flat = Vector3.new(v.X, 0, v.Z)
	local speed = if mine and mode ~= "foot" then me.speed else flat.Magnitude
	if not mine and flat:Dot(rig.root.CFrame.LookVector) < 0 and fit then
		speed = -speed
	end
	rig.speed = speed
	rig.phase += dt * clamp(math.abs(speed), 0, 12) * 0.55
	rig.roll += speed * dt
	local on = fit ~= nil and (mode == fit.mode or mode ~= "foot" and mode ~= "tumble") and c:FindFirstChild("Ride") ~= nil
	local kind = if on and (fit :: Fit.Fit).mode == "roll" then ride :: string else ""
	if rig.ride ~= kind then
		rig.ride = kind
		fig.gear(kind)
		fig.g.position:set(0, 0, 0)
	end
	wear(rig, "Helmet", on and ((fit :: Fit.Fit).mode == "roll" or ride == "moto" or ride == "hang") or mode == "fall")
	wear(rig, "Pack", ride ~= "hang" and mode ~= "dive" and mode ~= "chute")

	local more: CFrame? = nil
	local g = fig.g
	if mode == "tumble" then
		fig.pose("tumble", dt, {})
		more = CFrame.Angles(-os.clock() * 7, 0, 0)
	elseif on then
		local f = fit :: Fit.Fit
		local pose = f.pose
		if pose == "bike" then
			local grab = if mine then me.grab else nil
			if grab and (POSES :: any)[grab] then
				fig.pose(grab, dt, { k = 16 })
			else
				local pedal = if mine then me.push > 0 else math.abs(speed) > 1
				fig.pose("bike", dt, { rate = if pedal then speed * 0.85 else 0, stand = if ride == "bmx" then 0.55 else 0 })
				if grab == "table" or grab == "xup" then
					fig.body.rotation.y, fig.body.rotation.z = 0.7, if grab == "table" then 0.35 else 0
				end
			end
		elseif pose == "stand" then
			local push = if mine then clamp(me.push, 0, 1) else 0
			rig.side += ((if push > 0 then 0.45 else 1) - rig.side) * (1 - math.exp(-8 * dt))
			g.rotation.y = -1.25 * rig.side
			local grab = if mine and me.grab then GRABS[me.grab] else nil
			fig.pose("stand", dt, {
				crouch = if grab then 1 else 0.12 + (if mine then clamp(me.tuck, 0, 1) * 0.75 else 0.1),
				wob = if mine then clamp(me.lean, -0.6, 0.6) * 0.5 else 0,
				push = if push > 0 then 1 else 0,
				rate = if push > 0 then 5.5 else 1,
				grab = grab,
			})
		elseif pose == "ski" then
			local grab = if mine and me.grab then GRABS[me.grab] else nil
			fig.pose("ski", dt, { tuck = if mine then clamp(me.tuck, 0, 1) else 0.3, steer = if mine then clamp(-me.steer * 2.4, -1, 1) else 0, push = if mine and me.push > 0 then 1 else 0, rate = 5, grab = grab })
		elseif pose == "skate" then
			fig.pose("skate", dt, { amp = if not mine and math.abs(speed) > 1 or me.push > 0 then 1 else 0.15, rate = 4.5 + math.abs(speed) * 0.15 })
		elseif pose == "walk" then -- in a balloon's basket
			fig.pose("walk", dt, { amp = 0 })
			if mine and me.burn then
				fig.arm[0].rotation.x = -2.8
			end
		elseif pose == "moto" then
			fig.pose("moto", dt, { tuck = clamp(math.abs(speed) / 50, 0, 1) * 0.4 })
		else
			fig.pose(pose, dt, { rate = 1.7 })
		end
	elseif mode == "climb" then
		fig.pose("climb", dt, { amp = if mine then me.climb else clamp(v.Magnitude / 1.5, 0, 1), rate = 7 })
	elseif mode == "fall" then
		fig.pose("fall", dt, { rate = 9 })
	elseif mode == "chute" then
		fig.pose("chute", dt, { rate = 1.7, x = 0 })
	elseif mode == "lift" then
		fig.pose("sit", dt, {})
	elseif mode == "swim" or mode == "dive" then
		local quick = flat.Magnitude > 0.6
		local lay = if mode == "dive" or quick then 1 else 0
		rig.lay += (lay - rig.lay) * (1 - math.exp(-4.5 * dt))
		if mode == "dive" then
			fig.pose("prone", dt, {})
			local kick = sin(os.clock() * (if quick then 7 else 2.2)) * (if quick then 0.21 else 0.08)
			fig.leg[0].rotation.x += kick
			fig.leg[1].rotation.x -= kick
		else
			rig.off += dt * (if quick then 5.2 else 3)
			fig.pose("swim", dt, { st = if quick then "crawl" else "tread", ph = rig.off, k = 12 })
		end
	else
		-- on foot. Feet count as off the ground only after a moment, so steps and kerbs don't make you jump
		local h = rig.humanoid
		local grounded = h == nil or h.FloorMaterial ~= Enum.Material.Air
		rig.off = if grounded then 0 else rig.off + dt
		if rig.off > 0.14 and not (not mine and GAMES[mode :: any]) then
			fig.pose("jump", dt, {})
		else
			fig.pose("walk", dt, { amp = clamp(speed / 7, 0, 1) * 0.95, rate = 4 + speed * 1.35 })
		end
	end
	if mode ~= "swim" and mode ~= "dive" then
		rig.lay = 0
	end
	g.position:set(0, rig.lay * 0.62, -0.85 * rig.lay)
	local meal = c:GetAttribute("Eating")
	if meal and not on then
		eat(rig, meal)
	elseif c:FindFirstChild("Meal") then
		eat(rig, nil)
	end
	act(rig, fig, more)
	turning(rig, dt, mine, ride, speed)
end

function Body.init()
	local function join(player: Player)
		player.CharacterAdded:Connect(add)
		if player.Character then
			task.spawn(add, player.Character)
		end
	end
	Players.PlayerAdded:Connect(join)
	for _, player in Players:GetPlayers() do
		task.spawn(join, player)
	end
	local camera = workspace.CurrentCamera
	-- before the world moves
	RunService.PreSimulation:Connect(function(dt: number)
		local me = Players.LocalPlayer.Character
		camera = workspace.CurrentCamera or camera
		for character, rig in rigs do
			if character == me then
				dress(rig, dt, true)
			elseif character.Parent and (rig.root.Position - camera.CFrame.Position).Magnitude < 500 then
				dress(rig, dt, false)
			end
		end
	end)
end

return Body
