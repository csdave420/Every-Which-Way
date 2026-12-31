--!strict
-- Smaller things that make the island livelier: poles and gates on the ski hill, things to find on a trick run, treasure
-- markers, wisps of wind, falling leaves, tracks in the snow, messages over people's heads, race invitations and controller rumble.
local HapticService = game:GetService("HapticService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Courses = require(Shared.Data.Courses) :: any
local FoodList = require(Shared.Data.Food) :: any
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Places = require(Shared.Data.Places) :: any
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Input = require(script.Parent.Input)
local Look = require(script.Parent.Look)
local Menu = require(script.Parent.Menu)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local Prefs = require(script.Parent.Prefs)
local State = require(script.Parent.State)
local Tasks = require(script.Parent.Tasks)
local Ui = require(script.Parent.Ui)
local Foot = require(script.Parent.Parent.Modes.Foot)
local Roll = require(script.Parent.Parent.Modes.Roll)
local Water = require(script.Parent.Parent.Modes.Water)

local Extras = {}
local S = Config.SCALE
local wrap, sin, cos, abs = Num.wrap, math.sin, math.cos, math.abs
local make, text = Ui.make, Ui.text
local AWAY = CFrame.new(0, 9000, 0)

----- the ski hill: every gate and every pole you curve around pays a little, race or no race
local SLIDES: { [string]: boolean } = { ski = true, board = true, sled = true }
type Pole = { x: number, z: number, on: boolean, a: number, yaw: number, swept: number, turned: number, near: number, at: number }
local poles: { Pole } = {}
for _, q in Courses.slalom.poles do
	table.insert(poles, { x = q[1], z = q[2], on = false, a = 0, yaw = 0, swept = 0, turned = 0, near = 99, at = -99 })
end
local passed: { [number]: number } = {}
local row, rowAt, poleAt, px, pz = 0, 0, -9, 0, 0
local hill = Places.ski
local function snow()
	local now = Move.t
	local jump = abs(Move.x - px) + abs(Move.z - pz) > 5
	if Move.mode ~= "roll" or not SLIDES[Move.ride or ""] or (Move.x - hill.x) ^ 2 + (Move.z - hill.z) ^ 2 > 520 ^ 2 then
		px, pz = Move.x, Move.z
		return
	end
	if jump or now - rowAt > 9 then
		row = 0
	end
	if not jump then
		for i, g in Courses.slalom.gates do -- did this step cross the line between two poles?
			local f0 = (px - g[1]) * g[4] + (pz - g[3]) * g[5]
			local f1 = (Move.x - g[1]) * g[4] + (Move.z - g[3]) * g[5]
			if (f0 < 0) == (f1 < 0) then
				continue
			end
			local side = abs((Move.x - g[1]) * g[5] - (Move.z - g[3]) * g[4])
			if side < (if g[6] == 1 then 6.2 else 3.2) then
				if now - (passed[i] or -99) > 3 then
					passed[i] = now
					row += 1
					rowAt = now
					Net.ask("Gate", g[1], g[3], "gate", row)
					Fx.sound("tick", 1.4)
				end
			elseif side < 11 then
				row = 0
			end
		end
	end
	for _, q in poles do -- curving around a pole: it has to stay on the inside of your turn
		local dx, dz = Move.x - q.x, Move.z - q.z
		local d2 = dx * dx + dz * dz
		if d2 > 50 or jump then
			q.on = false
			continue
		end
		local a = math.atan2(dx, dz)
		if not q.on then
			q.on, q.a, q.yaw, q.swept, q.turned, q.near = true, a, Move.yaw, 0, 0, 99
			continue
		end
		q.swept += wrap(a - q.a)
		q.turned += wrap(Move.yaw - q.yaw)
		q.a, q.yaw, q.near = a, Move.yaw, math.min(q.near, d2)
		if not Roll.airborne and Roll.v > 2.5 and q.near < 20 and abs(q.swept) > 1.3 and abs(q.turned) > 0.6 and q.swept * q.turned > 0 and now - poleAt > 0.9 and now - q.at > 5 then
			q.at, poleAt, q.on = now, now, false
			Net.ask("Gate", q.x, q.z, "pole", abs(q.turned) > 1.35 or q.near < 2.6)
			Fx.sound("tick", 1.4)
		end
	end
	px, pz = Move.x, Move.z
end

----- trick parks: named gaps count any time you're in trick mode; crates and the wheel come out for a run
type Gap = { park: string, g: any, up: boolean, far: boolean, top: number, last: boolean }
local gaps: { Gap } = {}
for name, p in Courses.parks do
	for i, g in p.gaps do
		table.insert(gaps, { park = name, g = g, up = false, far = false, top = 0, last = i == #p.gaps })
	end
end
local function near(p: { number }, r: number): boolean
	return (Move.x - p[1]) ^ 2 + (Move.z - p[3]) ^ 2 < r * r
end
local flew = false
local ground = 0
local running: string? = nil -- the park you're on a run in
local grind = 0
local function parks()
	if Move.mode ~= "roll" then
		for _, q in gaps do
			q.up = false
		end
		flew = false
		return
	end
	local fresh = Roll.airborne and not flew -- just left the ground
	flew = Roll.airborne
	if not Roll.tricking() then
		return
	end
	for _, q in gaps do
		local g = q.g
		if fresh and near(g.a, g.ra + 0.6) then
			q.up, q.far, q.top = true, false, Move.y
		end
		if q.up then
			q.top = math.max(q.top, Move.y)
			q.far = q.far or near(g.b, g.rb)
			if not Roll.airborne then
				q.up = false
				if q.far and not near(g.a, 3) and (not g.tall or q.top - g.a[2] > g.tall) then
					Roll.add(g.name, g.pts)
					Fx.sound("chime")
					if running == q.park and q.last then
						Net.ask("Goal", "gap")
					end
				end
			end
		end
	end
end
local crates: { Model } = {}
local wheel: BasePart? = nil
local folder: Folder
local function clearRun()
	for _, m in crates do
		m:Destroy()
	end
	table.clear(crates)
	if wheel then
		wheel:Destroy()
		wheel = nil
	end
	running = nil
end
local function solid(size: Vector3, colour: Color3, at: CFrame, parent: Instance): BasePart
	return make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = size, Color = colour, Material = Enum.Material.SmoothPlastic, CFrame = at, Parent = parent })
end
local function beginRun(id: string)
	clearRun()
	local park = Courses.parks[id:sub(5)]
	if not park or id:sub(1, 4) ~= "run_" then
		return
	end
	running, grind = id:sub(5), 0
	for i, c in park.crates do
		local m = make("Model", { Name = "Crate", Parent = folder })
		local at = CFrame.new(c[1] * S, c[2] * S, c[3] * S)
		solid(Vector3.new(3.3, 3.3, 3.3), Color3.fromRGB(201, 145, 96), at * CFrame.new(0, 1.65, 0), m)
		solid(Vector3.new(3.45, 0.5, 3.45), Color3.fromRGB(138, 95, 56), at * CFrame.new(0, 3, 0), m)
		solid(Vector3.new(3.45, 0.5, 3.45), Color3.fromRGB(138, 95, 56), at * CFrame.new(0, 0.3, 0), m)
		crates[i] = m
	end
	if not State.p.won[id .. "_wheel"] then
		local w = park.wheel
		local p = solid(Vector3.new(0.9, 3.3, 3.3), Ui.GOLD, CFrame.new(w[1] * S, w[2] * S, w[3] * S), folder);
		(p :: Part).Shape = Enum.PartType.Cylinder
		p.Material = Enum.Material.Neon
		wheel = p
	end
end

----- treasure close by, for those who can sense it
local mark: any, markText: TextLabel, markPart: BasePart
local function treasure()
	local at: Vector3? = nil
	if Move.mode == "sub" and Water.found and Move.t - Water.foundAt < 20 then
		at = Water.found
	else
		local reach = if Foot.diver and State.has("dive", "sense") then 90 elseif Move.mode == "boat" and State.has(Move.ride or "boat", "finder") then 200 elseif Move.mode == "sub" then 60 else 0
		local best = reach * reach
		if reach > 0 then
			for i, t in Places.loot do
				local d = (t[1] - Move.x) ^ 2 + (t[3] - Move.z) ^ 2
				if d < best and not State.p.loot["t" .. i] then
					best, at = d, Vector3.new(t[1], t[2], t[3])
				end
			end
		end
	end
	mark.Enabled = at ~= nil
	if at then
		markPart.CFrame = CFrame.new((at + Vector3.new(0, 1.5, 0)) * S)
		markText.Text = `◆ {math.floor((at - Vector3.new(Move.x, Move.y, Move.z)).Magnitude + 0.5)} m`
	end
end

----- wisps of wind while you're in the air
type Wisp = { part: BasePart, at: Vector3, life: number, long: number }
local wisps: { Wisp } = {}
local flying = 0
local AIR: { [string]: boolean } = { fly = true, hang = true, balloon = true, chute = true, fall = true, bunch = true, kite = true }
local function blow(dt: number)
	local up = AIR[Move.mode] and Move.y > 12
	flying = math.clamp(flying + (if up then dt else -dt) * 1.5, 0, 1)
	if flying <= 0 and wisps[1] and wisps[1].life <= 0 then
		return
	end
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame.Position / S
	for i, w in wisps do
		w.life -= dt * 0.42
		if w.life <= 0 then
			if flying <= 0 then
				w.part.CFrame = AWAY
				continue
			end
			local a, r = math.random() * 6.283, 8 + math.random() * 42
			w.at = eye + camera.CFrame.LookVector * 22 + Vector3.new(cos(a) * r, (math.random() - 0.5) * 26, sin(a) * r)
			w.life, w.long = 1, 1.6 + math.random() * 2.4
		end
		local wind = Space.wind(w.at.X, w.at.Y, w.at.Z)
		local v = Vector3.new(wind.x, (wind :: any).up or 0, wind.z)
		w.at += v * dt
		local speed = v.Magnitude
		if speed > 0.3 then
			local mid = w.at + Vector3.new(0, sin(Move.t * 1.7 + i) * 0.25, 0)
			w.part.Size = Vector3.new(0.09, 0.09, math.clamp(speed * 0.16 * w.long, 0.6, 5) * S)
			w.part.CFrame = CFrame.lookAt(mid * S, (mid + v) * S)
			w.part.Transparency = 1 - 0.55 * flying * math.min(1, (1 - w.life) * 5, w.life * 3)
		end
	end
end

----- petals in spring, and leaves in autumn
local leaves: { { part: BasePart, at: Vector3, spin: number, hue: number } } = {}
local thick, leafSeason = 0, 0
local FALL = { Color3.fromRGB(227, 82, 43), Color3.fromRGB(240, 140, 41), Color3.fromRGB(242, 191, 64) }
local SPRING = { Color3.fromRGB(250, 194, 217), Color3.fromRGB(255, 237, 242), Color3.fromRGB(250, 194, 217) }
local SAY = {
	"Spring is here, and the trees are in blossom.",
	"It’s summer. Warm air makes for better gliding.",
	"It’s autumn. The leaves are turning and the wind is picking up.",
	"It’s winter. Snow is on its way, so get the skis out.",
}
local function drift(dt: number)
	local season = Look.season
	local eye = workspace.CurrentCamera.CFrame.Position / S
	local ground = Space.land(eye.X, eye.Z)
	local want = if season == 3 then 1 elseif season == 1 then 0.35 else 0
	if eye.Y - math.max(ground, 2) > 45 or eye.Y > 150 or ground < 3 or (eye.X + 640) ^ 2 + (eye.Z + 1010) ^ 2 < 440 ^ 2 or Space.winter then
		want = 0
	end
	thick += math.clamp(want - thick, -dt * 0.6, dt * 0.6)
	if season ~= leafSeason then
		if leafSeason ~= 0 and Look.pick == nil then
			Hud.say(SAY[season])
			Fx.sound("chime")
		end
		leafSeason = season
		for i, l in leaves do
			l.part.Color = (if season == 3 then FALL else SPRING)[i % 3 + 1]
		end
	end
	local n = math.floor(#leaves * thick + 0.5)
	if n == 0 and leaves[1] and leaves[1].hue == 0 then
		return
	end
	local wind = Space.wind(eye.X, eye.Y, eye.Z)
	for i, l in leaves do
		if i > n then
			l.part.CFrame, l.hue = AWAY, 0
			continue
		end
		local d = l.at - eye
		if l.hue == 0 or abs(d.X) > 20 or abs(d.Z) > 20 or d.Y < -10 or d.Y > 14 then -- round you go again
			l.at = eye + Vector3.new((math.random() - 0.5) * 38, math.random() * 16 - 4, (math.random() - 0.5) * 38)
			l.hue = 1
		end
		l.spin += dt * (1.2 + i % 5 * 0.5)
		l.at += Vector3.new(wind.x * 0.55 + sin(l.spin) * 0.8, -1.25, wind.z * 0.55 + cos(l.spin * 0.9) * 0.8) * dt
		l.part.CFrame = CFrame.new(l.at * S) * CFrame.Angles(l.spin, l.spin * 0.7, l.spin * 1.3)
	end
end

----- tracks behind skis, snowboards and sleds
local trails: { any } = {}
local function tracks()
	local root = Move.root
	local on = Move.mode == "roll" and SLIDES[Move.ride or ""] and not Roll.airborne and Space.kind == Space.SNOW and Roll.v > 0.4
	for i, t in trails do
		if root and t.a.Parent ~= root then
			t.a.Parent, t.b.Parent = root, root
		end
		local side = if Move.ride == "board" then 0 else (if i == 1 then -0.36 else 0.36)
		local down = -Move.hip + 0.08
		t.a.Position, t.b.Position = Vector3.new(side - 0.17, down, 0.6), Vector3.new(side + 0.17, down, 0.6)
		t.trail.Enabled = on == true and (i == 1 or Move.ride ~= "board")
	end
end

----- messages over people's heads
local function said(id: number, which: number)
	local who = Players:GetPlayerByUserId(id)
	local head = who and who.Character and who.Character:FindFirstChild("Head")
	local words = Menu.phrases[which]
	if not head or not words then
		return
	end
	local old = head:FindFirstChild("Said")
	if old then
		old:Destroy()
	end
	local g = make("BillboardGui", { Name = "Said", Size = UDim2.fromOffset(170, 40), StudsOffset = Vector3.new(0, 3.4, 0), AlwaysOnTop = true, MaxDistance = 300, Parent = head })
	local label = text(words, 18, {
		AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 34),
		TextWrapped = false,
		BackgroundTransparency = 0,
		BackgroundColor3 = Ui.CREAM,
		Parent = g,
	})
	Ui.round(17).Parent = label
	Ui.pad(14, 0).Parent = label
	Fx.sound("chime", 1.3)
	task.delay(4.5, function()
		g:Destroy()
	end)
end

----- "race me": a card with a button, for as long as you can still join
local card: any = nil
local function invited(key: string, who: string, race: string, secs: number)
	if card then
		card:Destroy()
	end
	local f = make(
		"Frame",
		{ BackgroundColor3 = Ui.INK, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 96), Size = UDim2.fromOffset(330, 92), Parent = Hud.gui },
		{ Ui.round(14), Ui.line(Ui.GOLD, 2) }
	)
	card = f
	Ui.fit(f)
	text(`{who} is starting a race: {race}.`, 16, { AutomaticSize = Enum.AutomaticSize.None, Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 40), TextColor3 = Ui.CREAM, Parent = f })
	local join = Ui.button("Join race", Ui.CORAL, { Position = UDim2.fromOffset(14, 48), Size = UDim2.fromOffset(150, 36), Parent = f }, function()
		Net.ask("Join", key)
		f:Destroy()
	end)
	Ui.button("No thanks", Ui.DARK, { Position = UDim2.fromOffset(172, 48), Size = UDim2.fromOffset(144, 36), Parent = f }, function()
		f:Destroy()
	end)
	Fx.sound("chime", 2)
	for left = secs, 1, -1 do
		if f.Parent == nil then
			return
		end
		join.Text = `Join race ({left})`
		task.wait(1)
	end
	f:Destroy()
end

----- the best thing in your bag for how hurt you are
function Extras.heal()
	local h = Move.humanoid
	if not h then
		return
	end
	local need = h.MaxHealth - h.Health
	local best, most: string? = nil, nil
	for id, n in State.p.bag do
		local v = FoodList.food[id].health
		if n > 0 and v >= 10 then
			if v >= need and (not best or v < FoodList.food[best].health) then
				best = id
			end
			if not most or v > FoodList.food[most].health then
				most = id
			end
		end
	end
	local pick = best or most
	if need < 2 then
		Hud.say("You’re in perfect health.")
	elseif pick then
		Net.ask("Snack", pick)
	else
		Hud.say("No food in your bag. Every food stand sells some to go, and first aid is free.")
	end
end

----- rumble
local shaken = 0
local function rumble()
	if Input.kind ~= "pad" then
		return
	end
	local v = if Prefs.get("rumble") then math.clamp(Fx.shake * 1.6, 0, 1) else 0
	if abs(v - shaken) > 0.04 or (v == 0 and shaken ~= 0) then
		shaken = v
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Large, v)
		HapticService:SetMotor(Enum.UserInputType.Gamepad1, Enum.VibrationMotor.Small, v * 0.6)
	end
end

function Extras.init()
	folder = make("Folder", { Name = "Extras", Parent = workspace })
	markPart = solid(Vector3.one, Ui.GOLD, AWAY, folder)
	markPart.Transparency = 1
	mark = make(
		"BillboardGui",
		{ Name = "Treasure", Size = UDim2.fromOffset(120, 28), AlwaysOnTop = true, Adornee = markPart, Enabled = false, ResetOnSpawn = false, Parent = State.player:WaitForChild("PlayerGui") }
	)
	markText = text("", 17, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(1, 1), TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Center, Parent = mark })
	make("UIStroke", { Color = Ui.INK, Thickness = 2, Parent = markText })
	for i = 1, 46 do
		local p = solid(Vector3.new(0.85, 0.06, 0.5), FALL[i % 3 + 1], AWAY, folder)
		p.CastShadow = false
		leaves[i] = { part = p, at = Vector3.zero, spin = i, hue = 0 }
	end
	for i = 1, 26 do
		local p = solid(Vector3.new(0.09, 0.09, 3), Ui.WHITE, AWAY, folder)
		p.Material, p.CastShadow = Enum.Material.Neon, false
		p.Transparency = 1
		wisps[i] = { part = p, at = Vector3.zero, life = 0, long = 1 }
	end
	for i = 1, 2 do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		local t = make("Trail", {
			Attachment0 = a,
			Attachment1 = b,
			Color = ColorSequence.new(Color3.fromRGB(178, 196, 224)),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.8, 0.3), NumberSequenceKeypoint.new(1, 1) }),
			Lifetime = 14,
			MinLength = 0.8,
			FaceCamera = false,
			LightInfluence = 1,
			Enabled = false,
			Parent = folder,
		})
		trails[i] = { a = a, b = b, trail = t }
	end
	Net.hear("Said", said)
	Net.hear("Invite", invited)
	Net.hear("Task", function(info: any)
		if info == nil then
			clearRun()
		elseif info.kind == "event" then
			beginRun(info.id)
		elseif info.kind == "score" then
			local m = if info.crate then crates[info.crate] else nil
			if m then
				m:Destroy()
				crates[info.crate] = nil
				Fx.puff(Move.x, Move.y + 0.6, Move.z, 14, 4, 0.4, Color3.fromRGB(201, 145, 96))
				Fx.sound("snap", 0.7)
				Hud.say(`Crate {info.crates} of 5`)
			end
			if info.wheel and wheel then
				wheel:Destroy()
				wheel = nil
				Fx.sound("win")
			end
		end
	end)
	Roll.onGrind = function(m: number)
		if running then
			grind += m
			if Courses.parks[running].grind > 0 and grind >= Courses.parks[running].grind then
				Net.ask("Goal", "grind")
			end
		end
	end
	Roll.onSpecial = function()
		if running then
			Net.ask("Goal", "special")
		end
	end
	Water.onPing = function()
		if Tasks.other then
			Net.ask("Do", "ping")
		end
	end
	Input.onPress("heal", Extras.heal)
end

function Extras.start()
	while not State.ready or not Move.root do
		task.wait(0.5)
	end
	-- footsteps and splashes come from Roblox, and the sound switch covers them too
	local function hush(character: Model)
		for _, o in character:GetDescendants() do
			if o:IsA("Sound") then
				Fx.join(o)
				Fx.learn(o)
			end
		end
		character.DescendantAdded:Connect(function(o)
			if o:IsA("Sound") then
				Fx.join(o)
				Fx.learn(o)
			end
		end)
	end
	if State.player.Character then
		hush(State.player.Character)
	end
	State.player.CharacterAdded:Connect(hush)
	local slow = 0
	RunService.Heartbeat:Connect(function(dt)
		snow()
		parks()
		blow(dt)
		tracks()
		drift(dt)
		rumble()
		if wheel then
			wheel.CFrame *= CFrame.Angles(dt * 2, 0, 0)
		end
		slow += dt
		if slow > 0.25 then
			slow = 0
			treasure()
			Fx.mute(not Prefs.get("sound"))
		end
	end)
end

return Extras
