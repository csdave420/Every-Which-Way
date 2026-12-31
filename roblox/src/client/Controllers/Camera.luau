--!strict
-- The camera. On foot it's Roblox's own. On anything else it follows behind, lets you look around, and swings back.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Num = require(Shared.Util.Num)
local Body = require(script.Parent.Body)
local Fx = require(script.Parent.Fx)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Prefs = require(script.Parent.Prefs)
local Space = require(script.Parent.Space)
local Air = require(script.Parent.Parent.Modes.Air)
local Drive = require(script.Parent.Parent.Modes.Drive)
local Roll = require(script.Parent.Parent.Modes.Roll)

local Camera = {}
-- how far back and how high, in metres
local FAR: { [string]: { number } } = {
	bike = { 5, 1.9 },
	bmx = { 5.4, 2 },
	skate = { 5.2, 2 },
	quad = { 5, 2 },
	inline = { 5, 2 },
	ice = { 5.2, 2 },
	ski = { 6, 2.3 },
	board = { 6, 2.3 },
	sled = { 5.4, 2 },
	car = { 7.5, 2.7 },
	moto = { 5.6, 2.3 },
	truck = { 19, 7.5 },
	boat = { 10, 3.6 },
	sail = { 15, 6.4 },
	sub = { 14, 4.4 },
	plane = { 14, 4.2 },
	glider = { 13, 3.6 },
	hang = { 9, 3 },
	balloon = { 9, 4 },
}
local yaw, high, zoom, free = math.pi, 0.22, 1, 0 -- free: seconds since you last moved the camera yourself
local dist, on, fov, ease = 6, false, 70, 0
local touch: InputObject? = nil
local was = Vector3.zero -- where you stood last frame

-- Arcade's games have cameras of their own; these are filled in there
Camera.web = nil :: ((number, Camera) -> boolean)?
Camera.look = nil :: ((number, number) -> boolean)?
Camera.pinch = nil :: ((number) -> ())?

local function look(dx: number, dy: number)
	if Camera.look and Camera.look(dx, dy) then
		return
	end
	free = 0
	yaw -= dx
	high = math.clamp(high + dy, -0.5, 1.3)
end

-- trees between you and the camera go see-through, instead of filling the screen
local CELL = 200 -- metres: the trees come in squares this big
local faded: { [BasePart]: boolean } = {}
local sinceTrees = 0
local function thin(dt: number, at: Vector3)
	sinceTrees += dt
	if sinceTrees < 0.1 then
		return
	end
	sinceTrees = 0
	local map = workspace:FindFirstChild("Map")
	local trees = map and map:FindFirstChild("Trees")
	local now: { [BasePart]: boolean } = {}
	if trees then
		local to = Vector3.new(Move.x, Move.y + 1, Move.z)
		local way = to - at
		local long = way.Magnitude
		if long > 0.1 and long < 40 then
			for i = math.floor((math.min(at.X, to.X) - 5) / CELL), math.floor((math.max(at.X, to.X) + 5) / CELL) do
				for j = math.floor((math.min(at.Z, to.Z) - 5) / CELL), math.floor((math.max(at.Z, to.Z) + 5) / CELL) do
					local group = trees:FindFirstChild(`Trees {i} {j}`)
					for _, p in if group then group:GetChildren() else {} do
						if p:IsA("BasePart") then
							local c, s = p.Position / 3 - at, p.Size / 3
							local along = math.clamp(c:Dot(way) / (long * long), 0, 0.85)
							local off = c - way * along
							if math.sqrt(off.X * off.X + off.Z * off.Z) < s.X * 0.46 and math.abs(off.Y) < s.Y * 0.5 then
								now[p] = true
							end
						end
					end
				end
			end
		end
	end
	for p in faded do
		if not now[p] then
			p.LocalTransparencyModifier = 0
		end
	end
	for p in now do
		p.LocalTransparencyModifier = 0.75
	end
	faded = now
end

local function step(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	thin(dt, camera.CFrame.Position / 3)
	local mode = Move.mode
	if mode == "foot" or mode == "dead" or not Move.root then
		Body.near = false
		if on then
			on = false
			camera.CameraType = Enum.CameraType.Custom
			camera.FieldOfView = 70
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		local l = camera.CFrame.LookVector
		yaw = math.atan2(l.X, l.Z)
		Air.look = yaw
		-- keep it on this side of walls. The walls you see are drawings; the solid ones can't be seen, so Roblox looks straight through them
		local root = Move.root
		if root then -- set down somewhere new: look the way you're facing
			local here = root.Position
			if (here - was).Magnitude > 60 and camera.CameraType == Enum.CameraType.Custom and mode == "foot" then
				local back = math.clamp((camera.CFrame.Position - camera.Focus.Position).Magnitude, 8, 20)
				local face = root.CFrame.LookVector * Vector3.new(1, 0, 1)
				if face.Magnitude > 0.1 then
					local at = here + Vector3.new(0, 2, 0)
					camera.CFrame = CFrame.lookAt(at - face.Unit * back + Vector3.new(0, back * 0.25, 0), at)
				end
			end
			was = here
		end
		if root and camera.CameraType == Enum.CameraType.Custom then
			local from = root.Position / 3 + Vector3.new(0, 0.75, 0)
			local way = camera.CFrame.Position / 3 - from
			if way.Magnitude > 0.6 then
				local hit = Space.ray(from, way + way.Unit * 0.35)
				if hit then
					camera.CFrame = camera.CFrame.Rotation + (from + way.Unit * math.max(0.5, hit.Distance / 3 - 0.35)) * 3
				end
			end
		end
		return
	end
	if not on then
		on = true
		camera.CameraType = Enum.CameraType.Scriptable
		dist, ease, high = (camera.CFrame.Position - camera.Focus.Position).Magnitude / 3, 0, 0.22
	end
	dt = math.min(dt, 0.05)
	free += dt
	ease = math.min(1, ease + dt * 2)
	if Input.lookX ~= 0 or Input.lookY ~= 0 then
		local quick = Prefs.get("look")
		look(Input.lookX * 2.8 * quick * dt, Input.lookY * (if Prefs.get("flip") then 1.8 else -1.8) * quick * dt)
	end
	if Camera.web and Camera.web(dt, camera) then
		local l = camera.CFrame.LookVector
		yaw, free, ease = math.atan2(l.X, l.Z), 0, 1
		Body.near = false
		return
	end
	local want = FAR[Move.ride or ""] or (if mode == "climb" then { 4.6, 1.6 } elseif mode == "chute" then { 10, 3 } else { 7, 2.4 })
	-- swing back behind you once you've stopped looking around
	local behind = Move.yaw
	if mode == "roll" and Roll.airborne then
		behind = yaw -- hold still while you spin
	elseif mode == "drive" and Drive.drift ~= 0 then
		behind = Move.yaw - Drive.drift * math.rad(Drive.angle) * 0.6
	elseif mode == "balloon" or mode == "fall" or mode == "tumble" then
		behind = yaw
	end
	if free > 1.4 then
		yaw = Num.dampAngle(yaw, behind, (if mode == "climb" then 2 else 3.4) * math.min(1, (free - 1.4) * 2), dt)
		high = Num.damp(high, 0.2, 1.2, dt)
	end
	Air.look = yaw
	local d = want[1] * zoom * (1 + math.clamp(Move.speed / 90, 0, 0.25))
	dist = Num.damp(dist, d, 6, dt)
	local focus = Vector3.new(Move.x, Move.y + want[2] * 0.55 + 0.3, Move.z)
	local dir = Vector3.new(-math.sin(yaw) * math.cos(high), math.sin(high), -math.cos(yaw) * math.cos(high))
	local reach = dist
	local hit = Space.ray(focus, dir * (dist + 0.4))
	if hit then
		reach = math.max(1.2, hit.Distance / 3 - 0.4)
		if mode == "climb" and reach < 2.6 then -- squeezed under something: look from wherever there's the most room
			local best, room = high, reach
			for _, h in { 0.7, 1.15, -0.35 } do
				local d2 = Vector3.new(-math.sin(yaw) * math.cos(h), math.sin(h), -math.cos(yaw) * math.cos(h))
				local h2 = Space.ray(focus, d2 * (dist + 0.4))
				local r = if h2 then h2.Distance / 3 else dist
				if r > room + 0.5 then
					best, room = h, r
				end
			end
			high = Num.damp(high, best, 5, dt)
		end
	end
	Body.near = reach < 1.7 -- too close to see past yourself
	local at = focus + dir * reach
	local shake = Fx.shake
	if shake > 0.01 then
		at += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * shake
	end
	local goal = CFrame.lookAt(at * 3, focus * 3)
	camera.CFrame = if ease < 1 then camera.CFrame:Lerp(goal, ease) else goal
	camera.Focus = CFrame.new(focus * 3)
	fov = Num.damp(fov, 70 + math.clamp((Move.speed - 12) * 0.5, 0, 18) + (if Drive.boost > 0 and mode == "drive" then 6 else 0), 4, dt)
	camera.FieldOfView = fov
end

function Camera.behind(to: number)
	yaw = to
	free = 5
end

function Camera.init()
	RunService:BindToRenderStep("EWWCamera", Enum.RenderPriority.Camera.Value + 1, step)
	UserInputService.InputBegan:Connect(function(input: InputObject, used: boolean)
		if not on or used then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		elseif input.UserInputType == Enum.UserInputType.Touch and not touch then
			local camera = workspace.CurrentCamera
			if camera and input.Position.X > camera.ViewportSize.X * 0.4 then
				touch = input
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		elseif input == touch then
			touch = nil
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject, used: boolean)
		if not on then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			look(input.Delta.X * 0.005, input.Delta.Y * (if Move.web then 0.005 else 0.004))
		elseif input == touch then
			look(input.Delta.X * (if Move.web then 0.0052 else 0.008), input.Delta.Y * (if Move.web then 0.0052 else 0.006))
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not used then
			zoom = math.clamp(zoom - input.Position.Z * 0.12, 0.5, 2.2)
			if Camera.pinch then
				Camera.pinch(1 - input.Position.Z * 0.1)
			end
		end
	end)
	UserInputService.TouchPinch:Connect(function(_, scale: number, _, state: Enum.UserInputState, used: boolean)
		if on and not used and state == Enum.UserInputState.Change then
			zoom = math.clamp(zoom / (1 + (scale - 1) * 0.06), 0.5, 2.2)
			if Camera.pinch then
				Camera.pinch(1 / (1 + (scale - 1) * 0.06))
			end
		end
	end)
end

return Camera
