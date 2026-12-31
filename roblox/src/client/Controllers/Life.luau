--!strict
-- A little life around you, drawn only on your own screen: cars on the roads and birds riding the warm air.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Events = require(Shared.Util.Events)
local Net = require(Shared.Net)
local Path = require(Shared.Util.Path)
local Places = require(Shared.Data.Places) :: any
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local State = require(script.Parent.State)
local Tasks = require(script.Parent.Tasks)
local Ui = require(script.Parent.Ui)

local Life = {}
local S = 3
type Car = { solid: Space.Mover, base: BasePart, path: Path.Path, s: number, v: number, y: number, back: boolean }
local cars: { Car } = {}
local birds: { { wing: BasePart, other: BasePart, t: any, a: number, r: number, h: number } } = {}
local paths: { Path.Path } = {}
local COLOURS = { 0x3f7fd0, 0xf2b53b, 0x36a398, 0xf8e6c6, 0x7c4c7d, 0xe2483d }

-- puts a car somewhere near you, but out of sight
local function settle(c: Car): boolean
	for _ = 1, 8 do
		local p = paths[math.random(1, #paths)]
		local s = math.random() * p.len
		local at = p:at(s)
		local d = math.sqrt((at.X - Move.x) ^ 2 + (at.Z - Move.z) ^ 2)
		if d > 120 and d < 330 then
			c.path, c.s, c.v, c.back = p, s, 9 + math.random() * 5, math.random() < 0.5
			c.y = Space.height(at.X, at.Z, 260, 1) or 8
			return true
		end
	end
	return false
end

local function step(dt: number)
	for _, c in cars do
		local at, yaw = c.path:at(c.s)
		local d = math.sqrt((at.X - Move.x) ^ 2 + (at.Z - Move.z) ^ 2)
		if d > 380 or State.busy or (not c.path.closed and (c.s < 1 or c.s > c.path.len - 1)) then
			if State.busy or not settle(c) then
				c.base.CFrame = CFrame.new(0, 9000, 0)
				c.solid.y = -999
			end
			continue
		end
		local way = if c.back then -1 else 1
		local fx, fz = math.sin(yaw) * way, math.cos(yaw) * way
		-- stop for people
		local ahead = (Move.x - at.X) * fx + (Move.z - at.Z) * fz
		local aside = math.abs((Move.x - at.X) * fz - (Move.z - at.Z) * fx)
		local want = if ahead > 1 and ahead < 6 + c.v * 1.3 and aside < 2.2 and math.abs(Move.y - c.y) < 4 then 0 else 12
		local m = c.solid
		if m.stop > 0 then -- it has just hit someone
			m.stop -= dt
			want = 0
		end
		c.v += math.clamp(want - c.v, -14 * dt, 4 * dt)
		c.s += c.v * way * dt
		local x, z = at.X + fz * -2.6, at.Z - fx * -2.6 -- keep to the right
		local h = Space.height(x, z, c.y + 0.6, 1.4)
		if h then
			c.y = h
		end
		m.x, m.y, m.z, m.yaw, m.v = x, c.y, z, math.atan2(fx, fz), c.v
		c.base.CFrame = CFrame.new(x * S, c.y * S, z * S) * CFrame.Angles(0, m.yaw + math.pi, 0)
	end
	for _, b in birds do
		b.a += dt * 0.5
		local x, z = b.t.x + math.cos(b.a) * b.r, b.t.z + math.sin(b.a) * b.r
		local cf = CFrame.new(x * S, b.h * S, z * S) * CFrame.Angles(0, -b.a, 0) * CFrame.Angles(0, 0, 0.35)
		local flap = math.sin(b.a * 9) * 0.25
		b.wing.CFrame = cf * CFrame.Angles(0, 0, 0.25 + flap) * CFrame.new(1.6, 0, 0)
		b.other.CFrame = cf * CFrame.Angles(0, 0, -0.25 - flap) * CFrame.new(-1.6, 0, 0)
	end
end

----- Nell, who drives the ring road all day looking for a race
local nell: { base: BasePart, solid: Space.Mover, path: Path.Path, s: number, v: number, y: number, tag: any }? = nil
local Drive = require(script.Parent.Parent.Modes.Drive)
local function cruise(dt: number)
	local n = nell
	if not n then
		return
	end
	local want, m = if State.busy then 0 else 13, n.solid
	local at, yaw = n.path:at(n.s % n.path.len)
	local fx, fz = math.sin(yaw), math.cos(yaw)
	local dx, dz = Move.x - at.X, Move.z - at.Z
	local far = math.sqrt(dx * dx + dz * dz)
	local ahead, aside = dx * fx + dz * fz, math.abs(dx * fz - dz * fx)
	if ahead > 1 and ahead < 6 + n.v * 1.3 and aside < 2.2 or m.stop > 0 then
		m.stop -= dt
		want = 0
	end
	n.v += math.clamp(want - n.v, -14 * dt, 4 * dt)
	n.s += n.v * dt
	if State.busy or far > 420 then
		n.base.CFrame, m.y = CFrame.new(0, 9000, 0), -999
	else
		local x, z = at.X - fz * 2.7, at.Z + fx * 2.7
		n.y = Space.height(x, z, n.y + 0.6, 1.4) or Space.height(x, z, 260, 1) or n.y
		if math.abs(n.y - at.Y) > 40 then
			n.y = at.Y
		end
		m.x, m.y, m.z, m.yaw, m.v = x, n.y, z, yaw, n.v
		n.base.CFrame = CFrame.new(x * S, n.y * S, z * S) * CFrame.Angles(0, yaw + math.pi, 0)
	end
	n.tag.Enabled = far < 90 and not State.busy
	local near = far < 26 and not State.busy and (Move.ride == "car" or Move.ride == "moto")
	if near ~= Drive.dare then
		Drive.dare = near
		Hud.buttons()
	end
end
-- the next street race you haven't won, or the last one again
local function challenge()
	if not Drive.dare or Input.blocked then
		return
	end
	local pick: string? = nil
	for _, e in Events.list do
		if e.kind == "street" and (e.after == nil or State.p.won[e.after .. "_1"]) then
			pick = e.id
			if not State.p.won[e.id .. "_1"] then
				break
			end
		end
	end
	if pick then
		Fx.horn(1)
		Net.ask("Race", pick)
	end
end

function Life.start()
	for _, r in Places.roads do
		if #r.P > 1 and r.name ~= "mountain" and r.name ~= "lake" then
			local P = {}
			for i, q in r.P do
				P[i] = { q[1], 8, q[2] }
			end
			table.insert(paths, Path.new(P, r.closed))
		end
	end
	while not State.ready or not Move.root do
		task.wait(0.5)
	end
	local folder = Ui.make("Folder", { Name = "Life", Parent = workspace })
	for i = 1, 8 do
		local hex = COLOURS[i % #COLOURS + 1]
		local _, base = Tasks.dummy("car", Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256), folder)
		if base then
			base.CFrame = CFrame.new(0, 9000, 0)
			table.insert(cars, { solid = Space.mover(1.1, 1), base = base, path = paths[1], s = -100, v = 10, y = 8, back = false })
		end
		task.wait()
	end
	for _, r in Places.roads do
		if r.name == "ring" then
			local P = {}
			for k, q in r.P do
				P[k] = { q[1], 8, q[2] }
			end
			local path = Path.new(P, r.closed)
			local _, base = Tasks.dummy("car", Color3.fromRGB(124, 76, 125), folder)
			if base then
				local tag = Ui.make("BillboardGui", { Size = UDim2.fromOffset(170, 24), StudsOffset = Vector3.new(0, 9, 0), AlwaysOnTop = true, Enabled = false, Adornee = base, Parent = base })
				Ui.make("UIStroke", {
					Color = Ui.INK,
					Thickness = 2,
					Parent = Ui.text(
						"Nell, street racer",
						15,
						{ AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(1, 1), TextColor3 = Ui.CREAM, TextXAlignment = Enum.TextXAlignment.Center, Parent = tag }
					),
				})
				nell = { base = base, solid = Space.mover(1.1, 1), path = path, s = (path:near(700, -565)), v = 10, y = 8, tag = tag }
			end
		end
	end
	Input.onPress("dare", challenge)
	for _, t in Places.thermals do
		for i = 1, 3 do
			local function wing(): BasePart
				return Ui.make("Part", {
					Anchored = true,
					CanCollide = false,
					CanQuery = false,
					CanTouch = false,
					CastShadow = false,
					Size = Vector3.new(3.2, 0.15, 1.1),
					Color = Ui.INK,
					Material = Enum.Material.SmoothPlastic,
					Parent = folder,
				})
			end
			table.insert(birds, { wing = wing(), other = wing(), t = t, a = i * 2.1, r = 16 + i * 7, h = 70 + i * 22 })
		end
	end
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		step(dt)
		cruise(dt)
	end)
end

return Life
