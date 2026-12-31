--!strict
-- Races and jobs as you see them: where to go next, the clock, gates, rivals, and boosts on the course.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local RideModels = game:GetService("ReplicatedStorage"):WaitForChild("Rides")
local Config = require(Shared.Config)
local Events = require(Shared.Util.Events)
local JobList = require(Shared.Data.Jobs)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Rival = require(Shared.Util.Rival)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Look = require(script.Parent.Look)
local Menu = require(script.Parent.Menu)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local State = require(script.Parent.State)
local Ui = require(script.Parent.Ui)
local Drive = require(script.Parent.Parent.Modes.Drive)
local Roll = require(script.Parent.Parent.Modes.Roll)

local Models = require(script.Parent.Parent.Web.Games.Models) :: any
local Three = require(script.Parent.Parent.Web.Three) :: any

local Tasks = {}
local S = Config.SCALE
local make, text = Ui.make, Ui.text
type Rig = { r: Rival.Rival, model: Model, base: BasePart, side: number, y: number, tag: Instance?, solid: Space.Mover? }
type Run = {
	e: Events.Event,
	go: number,
	ride: string,
	rigs: { Rig },
	gate: number,
	lap: number,
	s: number,
	score: number,
	count: number,
	done: boolean,
	missed: number,
	letters: { [number]: Instance },
	cash: { [number]: Instance },
	extras: { { kind: string, x: number, y: number, z: number, n: number, part: BasePart?, used: number } },
}
local run: Run? = nil
local job: any = nil

local folder: Folder
local flag: BasePart, pillar: BasePart, ring: { BasePart }, post: { BasePart }, sign: BillboardGui, signText: TextLabel
local panel: Frame, panelTitle: TextLabel, panelText: TextLabel, panelBig: TextLabel
local pointer: Frame, pointerText: ImageLabel, countText: TextLabel

local function now(): number
	return workspace:GetServerTimeNow()
end

local function piece(name: string, size: Vector3, colour: Color3, glow: boolean?): BasePart
	return make("Part", {
		Name = name,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Size = size,
		Color = colour,
		Material = if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic,
		CFrame = CFrame.new(0, 9000, 0),
		Parent = folder,
	})
end
local AWAY = CFrame.new(0, 9000, 0)

Tasks.quit = nil :: (() -> boolean)? -- what the panel's Quit button does, if it isn't a race, job or test
Tasks.other = nil :: ((dt: number) -> ())? -- something else that's using the panel and markers
local function hide()
	pillar.CFrame = AWAY
	for _, p in ring do
		p.CFrame = AWAY
	end
	for _, p in post do
		p.CFrame = AWAY
	end
	sign.Enabled = false
	pointer.Visible = false
end

-- a glowing marker on the ground, or a ring in the air
local function mark(x: number, y: number, z: number, r: number, kind: string, words: string)
	if kind == "ring" then
		pillar.CFrame = AWAY
		local yaw = math.atan2(x - Move.x, z - Move.z)
		local centre = CFrame.new(x * S, y * S, z * S) * CFrame.Angles(0, yaw, 0)
		for i, p in ring do
			local a = i / #ring * math.pi * 2
			p.Size = Vector3.new(1.6, r * S * 2 * math.pi / #ring * 0.9, 1.6)
			p.CFrame = centre * CFrame.Angles(0, 0, a) * CFrame.new(r * S, 0, 0)
		end
	else
		for _, p in ring do
			p.CFrame = AWAY
		end
		local tall = if kind == "touch" then 0.6 else 26
		pillar.Size = if kind == "touch" then Vector3.new(r * 3, r * 3, r * 3) else Vector3.new(tall * S, r * 2 * S, r * 2 * S);
		(pillar :: Part).Shape = if kind == "touch" then Enum.PartType.Ball else Enum.PartType.Cylinder
		pillar.CFrame = if kind == "touch" then CFrame.new(x * S, y * S, z * S) else CFrame.new(x * S, (y + tall / 2) * S, z * S) * CFrame.Angles(0, 0, math.pi / 2)
	end
	sign.Enabled = true
	flag.CFrame = CFrame.new(x * S, (y + (if kind == "ring" then r + 2 else 3.4)) * S, z * S)
	signText.Text = `{words}  {math.floor(math.sqrt((x - Move.x) ^ 2 + (z - Move.z) ^ 2))} m`
end

Tasks.mark, Tasks.hide = mark, hide

local aimed = 0 -- how long since anything was pointed out
-- an arrow round the edge of the screen when what you want isn't in view
local function point(x: number, y: number, z: number)
	Hud.target, aimed = Vector3.new(x, y, z), 0
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local spot = Vector3.new(x, y + 2, z) * S
	local at, seen = camera:WorldToViewportPoint(spot)
	local size = camera.ViewportSize
	if seen and at.X > size.X * 0.06 and at.X < size.X * 0.94 and at.Y > 40 and at.Y < size.Y * 0.95 then
		pointer.Visible = false
		return
	end
	local rel = camera.CFrame:PointToObjectSpace(spot)
	local a = math.atan2(rel.X, -rel.Z)
	pointer.Visible = true
	pointer.Position = UDim2.fromScale(0.5 + math.sin(a) * 0.3, 0.48 - math.cos(a) * 0.24)
	pointerText.Rotation = math.deg(a)
end

Tasks.point = point
function Tasks.panel(name: string?, big: string?, words: string?)
	panel.Visible = name ~= nil
	if name then
		panelTitle.Text, panelBig.Text, panelText.Text = name, big or "", words or ""
		panelBig.Visible = panelBig.Text ~= ""
		panelBig.TextColor3 = Ui.CREAM
	end
end
Tasks.piece = piece
function Tasks.bottom(): number -- how far down the screen the panel reaches, so another can go below it
	if not panel or not panel.Visible then
		return 0
	end
	local size = panel.AbsoluteSize.Y
	return if size > 1 then panel.AbsolutePosition.Y + size else Hud.under() + 132 * Ui.scale
end

----- rivals
local LIMB = { [0] = "Left", "Right" }
local ABOUT = CFrame.Angles(0, math.pi, 0)
local function rider(base: BasePart, colour: Color3, seat: boolean)
	local fig = Models.makeFigure()
	if not seat then
		fig.g.rotation.y = -1.25
	end
	fig.pose(if seat then "moto" else "stand", 1, if seat then {} else { crouch = 0.55 })
	local body = (game:GetService("ReplicatedStorage"):WaitForChild("Figure") :: Model):Clone()
	body.Name = "Rider"
	for _, o in body:GetChildren() do
		if o:IsA("Humanoid") or o:IsA("LuaSourceContainer") then
			o:Destroy()
		end
	end
	local turn = Three.turned :: (any) -> CFrame
	local g, h = fig.g, fig.hip
	local up = turn(g) * Vector3.new(h.position.x, h.position.y, h.position.z)
	local pose: { [string]: CFrame } = {
		Root = CFrame.new(-up.X * 3, (up.Y - 0.92) * 3, -up.Z * 3) * ABOUT * turn(g) * ABOUT,
		Waist = ABOUT * turn(fig.body) * ABOUT,
		Neck = ABOUT * turn(fig.head) * ABOUT,
	}
	for i = 0, 1 do
		local arm, leg = fig.arm[i], fig.leg[i]
		for name, o in { Shoulder = arm, Elbow = arm.e, Hip = leg, Knee = leg.k, Ankle = leg.f } :: { [string]: any } do
			pose[LIMB[i] .. name] = ABOUT * turn(o) * ABOUT
		end
	end
	for _, o in body:GetDescendants() do
		if o:IsA("Motor6D") and pose[o.Name] then
			o.C0 *= pose[o.Name]
		elseif o:IsA("BasePart") then
			o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch, o.Massless = false, false, false, false, true
			if o.Name == "UpperTorso" or o.Name:sub(-8) == "UpperArm" then
				o.Color = colour
			elseif o.Name == "Helmet" then
				o.Transparency = 0
			end
		end
	end
	local root = body:FindFirstChild("HumanoidRootPart") :: BasePart
	root.CFrame = base.CFrame * CFrame.new(0, 2.76, 0)
	make("WeldConstraint", { Part0 = base, Part1 = root, Parent = root })
	body.Parent = base.Parent
end
local COLOURS = { Color3.fromRGB(124, 76, 125), Color3.fromRGB(54, 163, 152), Color3.fromRGB(242, 181, 59), Color3.fromRGB(214, 62, 52), Color3.fromRGB(63, 127, 208) }

-- a stand-in vehicle that only this screen can see
function Tasks.dummy(id: string, colour: Color3, parent: Instance, ridden: boolean?): (Model?, BasePart?)
	local template = RideModels:FindFirstChild(id)
	if not template or not template:IsA("Model") then
		return nil, nil
	end
	local model = template:Clone()
	local base = model.PrimaryPart
	if not base then
		return nil, nil
	end
	base.Anchored = true
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Name == "Paint" then
			p.Color = colour
		end
	end
	if ridden and (id == "moto" or id == "board") then
		rider(base, colour, id == "moto")
	end
	model.Parent = parent
	return model, base
end

local function clear()
	local r = run
	if r then
		for _, g in r.rigs do
			g.model:Destroy()
			local i = if g.solid then table.find(Space.movers, g.solid) else nil
			if i then
				table.remove(Space.movers, i)
			end
		end
		for _, set in { r.letters, r.cash } :: { any } do
			for _, o in set do
				o:Destroy()
			end
		end
		for _, x in r.extras do
			if x.part then
				x.part:Destroy()
			end
		end
	end
	run, job = nil, nil
	Drive.nitro = 0
	Move.frozen = false
	Look.dark = false
	countText.Visible = false
	panel.Visible = false
	hide()
end

local function begin(info: any)
	clear()
	local e = Events.byId[info.id]
	if not e then
		return
	end
	local r: Run = { e = e, go = info.go, ride = info.ride, rigs = {}, gate = 1, lap = 1, s = 0, score = 0, count = 9, done = false, missed = 0, letters = {}, cash = {}, extras = {} }
	run = r
	Move.frozen = true
	if e.kind == "tricks" or e.kind == "slope" then
		Roll.tricks = true
		Roll.rush, Roll.full, Roll.big = 0, 0, 0
	end
	for i, plan in Events.rivals(e, info.seed) do
		local kind = if e.kind == "slope" then "board" elseif info.ride == "moto" then "moto" else "car"
		local model, base = Tasks.dummy(kind, COLOURS[i], folder, true)
		if model and base then
			local tag = make("BillboardGui", { Size = UDim2.fromOffset(110, 24), StudsOffset = Vector3.new(0, 9, 0), AlwaysOnTop = true, MaxDistance = 900, Adornee = base, Parent = model })
			make("UIStroke", {
				Color = Ui.INK,
				Thickness = 2,
				Parent = text(
					plan.name,
					15,
					{ AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(1, 1), TextColor3 = Ui.CREAM, TextXAlignment = Enum.TextXAlignment.Center, Parent = tag }
				),
			})
			table.insert(r.rigs, {
				r = plan,
				model = model,
				base = base,
				side = plan.lane,
				y = e.start[2],
				solid = if kind == "board" then nil else Space.mover(if kind == "moto" then 0.5 else 1.1, if kind == "moto" then 0.6 else 1),
			})
		end
	end
	Look.dark = e.kind == "street"
	if e.kind == "street" then
		Drive.nitro = 3
	end
	local d = e.data
	if e.kind == "tricks" and d.word then
		for i, w in d.word do
			local p = piece("Letter", Vector3.new(3.4, 3.4, 0.6), Ui.GOLD, true)
			p.CFrame = CFrame.new(w[1] * S, w[2] * S, w[3] * S)
			for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
				local g = make("SurfaceGui", { Face = face, Parent = p })
				text(("TRICK"):sub(i, i), 1, { TextScaled = true, AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = g })
			end
			r.letters[i] = p
		end
		for i, c in d.cash do
			local p = piece("Cash", Vector3.new(0.3, 1.9, 1.9), Ui.GREEN, true);
			(p :: Part).Shape = Enum.PartType.Cylinder
			p.CFrame = CFrame.new(c[1] * S, c[2] * S, c[3] * S)
			r.cash[i] = p
		end
	end
	if e.path and (e.kind == "slope" or e.kind == "tricks") then -- speed strips, boost orbs and score rings on the snow
		for _, q in d.pads or {} do
			local p = piece("Strip", Vector3.new(11, 0.3, 14), Ui.GOLD, true)
			local h = Space.height(q[1], q[3], q[2] + 3, 6) or q[2]
			p.CFrame = CFrame.new(q[1] * S, h * S + 0.1, q[3] * S) * CFrame.Angles(0, q[4], 0) * CFrame.Angles(0.35, 0, 0)
			table.insert(r.extras, { kind = "pad", x = q[1], y = q[2], z = q[3], n = 1, part = p, used = -9 })
		end
		for _, q in d.orbs or {} do
			local p = piece("Orb", Vector3.new(2.6, 2.6, 2.6), Color3.fromRGB(95, 195, 232), true);
			(p :: Part).Shape = Enum.PartType.Ball
			local h = Space.height(q[1], q[3], q[2] + 3, 6) or q[2]
			p.CFrame = CFrame.new(q[1] * S, (h + 1.2) * S, q[3] * S)
			table.insert(r.extras, { kind = "orb", x = q[1], y = h + 1.2, z = q[3], n = 1, part = p, used = -9 })
		end
	end
	panel.Visible, panelBig.Visible = true, true
	panelTitle.Text = e.name
	panelText.Text, panelBig.Text = "", ""
end

local function startJob(info: any)
	clear()
	job = info
	panel.Visible, panelBig.Visible = true, true
	panelTitle.Text = JobList.jobs[info.id].name
	Hud.say(`{JobList.jobs[info.id].name}: {Num.cash(info.wage)}, more if you’re quick.`)
	Fx.sound("chime")
end

local function onTask(info: any)
	if info == nil then
		clear()
	elseif info.kind == "test" or info.kind == "result" or info.kind == "at" or info.kind == "fault" then
		return -- a licence test: see Course
	elseif info.kind == "event" then
		begin(info)
	elseif info.kind == "job" then
		startJob(info)
	elseif info.kind == "step" and job then
		job.i = info.i
		job.changed = true
		Fx.sound("coin")
	elseif run then
		local r = run
		if info.kind == "gate" then
			r.gate = info.gate
			if info.missed then
				r.missed += 1
				Fx.sound("bad")
				Hud.say("Missed a gate. Two seconds added.")
			else
				Fx.sound("chime")
			end
		elseif info.kind == "lap" then
			r.lap = info.lap
			r.s = 0
			Hud.say(`Lap {info.lap} of {r.e.laps}`)
		elseif info.kind == "bank" then
			r.done = true
			Roll.bank()
			Drive.bank()
		elseif info.kind == "score" then
			r.score = info.score
			for set, key in { letters = info.letter, cash = info.cash } :: { [string]: any } do
				local o = key and (r :: any)[set][key]
				if o then
					(r :: any)[set][key] = nil
					o:Destroy()
					Fx.sound("coin")
				end
			end
		end
	end
end

local function place(g: Rig, t: number, r: Run, dt: number)
	local path = r.e.path
	if not path then
		return
	end
	local s = Rival.at(g.r, t)
	local at, yaw = path:at(if s >= g.r.total then path.len - 0.1 else s % path.len)
	local over = math.max(0, s - g.r.total)
	local _, soon = path:at(math.min(path.len - 0.1, s % path.len + 8))
	yaw = Num.dampAngle(yaw, soon, 1, 0.5)
	local x = at.X + math.cos(yaw) * g.side + math.sin(yaw) * over
	local z = at.Z - math.sin(yaw) * g.side + math.cos(yaw) * over
	-- only feel for the ground when they're close enough to see
	local far = (x - Move.x) ^ 2 + (z - Move.z) ^ 2
	local h = if far < 250 * 250 then Space.height(x, z, at.Y + 1.5, 3) else nil
	g.y = if h then Num.damp(g.y, h, 14, dt) else at.Y
	if math.abs(g.y - (h or at.Y)) > 6 then
		g.y = h or at.Y
	end
	local solid = g.solid
	if solid then
		solid.x, solid.y, solid.z, solid.yaw, solid.v = x, g.y, z, yaw, if t > 0 then 12 else 0
	end
	local ahead = path:at(math.min(path.len, s % path.len + 4))
	local pitch = math.atan2(ahead.Y - at.Y, 4)
	g.base.CFrame = CFrame.new(x * S, g.y * S, z * S) * CFrame.Angles(0, yaw + math.pi, 0) * CFrame.Angles(math.clamp(pitch, -0.8, 0.8), 0, Num.wrap(soon - yaw) * 1.2)
end

local function racing(r: Run, dt: number)
	local e = r.e
	local t = now() - r.go
	-- the count, then go
	if t < 0 then
		Move.frozen = true
		local n = math.ceil(-t)
		countText.Visible = n <= 3
		countText.Text = tostring(n)
		if n ~= r.count then
			r.count = n
			if n <= 3 then
				Fx.sound("tick")
				Ui.pop(countText)
			end
		end
	elseif r.count ~= 0 then
		r.count = 0
		Move.frozen = false
		countText.Text = "Go!"
		Ui.pop(countText)
		Fx.sound("win")
		task.delay(0.9, function()
			countText.Visible = false
		end)
	end
	for _, g in r.rigs do
		place(g, t, r, dt)
	end
	if r.done then
		return
	end
	local clock = Num.clock(math.max(0, t))
	local gates = if e.id == "slalom" then e.data.gates else e.gates
	if gates then
		local g = gates[math.min(r.gate, #gates)]
		mark(
			g[1],
			g[2],
			g[3],
			if e.id == "slalom" then 0.7 else math.max(1, g[4]),
			"stop",
			if e.id == "swim" then (if r.gate == 1 then "The red float" else "Back to the dock") else `Gate {math.min(r.gate, #gates)}`
		)
		point(g[1], g[2], g[3])
		panelText.Text = (if t < 0 then `Starts in {math.ceil(-t)}` else `Gate {math.min(r.gate, #gates)} of {#gates}`)
			.. (if r.missed > 0 then `\n{r.missed} missed, {r.missed * 2} seconds added` else "")
		panelBig.Text = clock
	elseif e.path and e.kind ~= "tricks" then
		local path = e.path
		local s, off = path:near(Move.x, Move.z, r.s, 70)
		if off < e.width then
			r.s = math.max(r.s, s)
		end
		-- a gate a little way ahead, to show the line
		local gap = if e.kind == "slope" then 45 elseif e.kind == "drift" then 30 else 90
		local next = math.min(path.len - 1, (r.s // gap + 1) * gap)
		local at, yaw = path:at(next)
		local wide = math.min(e.width, if e.kind == "drift" then e.width - 2 else 9)
		for i, p in post do
			local side = if i % 2 == 0 then 1 else -1
			local a, w = at, yaw
			if i > 2 then -- and the one after it
				a, w = path:at(math.min(path.len - 1, next + gap))
			end
			local x, z = a.X + math.cos(w) * wide * side, a.Z - math.sin(w) * wide * side
			local h = Space.height(x, z, a.Y + 2, 4) or a.Y
			p.CFrame = CFrame.new(x * S, (h + 1.6) * S, z * S)
		end
		if off > e.width - 2 or r.s < 1 then
			point(at.X, at.Y, at.Z)
		else
			pointer.Visible = false
		end
		if e.kind == "drift" then
			panelBig.Text = Num.comma(r.score)
			panelText.Text = `Lap {r.lap} of {e.laps}   {clock}\n{Num.comma(e.marks[3][1])} · {Num.comma(e.marks[2][1])} · {Num.comma(e.marks[1][1])}`
		else
			local mine = (r.lap - 1) * path.len + r.s
			local place = 1
			for _, g in r.rigs do
				if Rival.at(g.r, t) > mine then
					place += 1
				end
			end
			panelBig.Text = `{place}/{#r.rigs + 1}   {clock}`
			panelText.Text = (if e.laps > 1 then `Lap {r.lap} of {e.laps}   ` else "") .. `{math.floor(mine / (path.len * e.laps) * 100)}%` .. (if off > e.width then "   Off the course!" else "")
		end
	else
		panelBig.Text = Num.comma(r.score)
		panelText.Text = `{Num.clock(math.max(0, e.limit - math.max(0, t)))} left\n{Num.comma(e.marks[3][1])} · {Num.comma(e.marks[2][1])} · {Num.comma(e.marks[1][1])}`
	end
	for _, p in r.letters do
		if p:IsA("BasePart") then
			p.CFrame *= CFrame.Angles(0, dt * 1.6, 0)
		end
	end
	for _, p in r.cash do
		if p:IsA("BasePart") then
			p.CFrame *= CFrame.Angles(0, dt * 2, 0)
		end
	end
	if Move.mode == "roll" then
		for _, x in r.extras do
			if Move.t - x.used > 3 and (x.x - Move.x) ^ 2 + (x.z - Move.z) ^ 2 < (if x.kind == "pad" then 9 else 6) and math.abs(x.y - Move.y) < 4 then
				x.used = Move.t
				if x.kind == "pad" then
					Roll.v = math.min(Roll.v + 7, 42)
					Fx.sound("whoosh")
				else
					Roll.rushUp(0.22)
					Fx.sound("coin")
				end
			end
		end
	end
end

function Tasks.work(): any -- the job you're on, if any
	return job
end
Tasks.lost = nil :: { any }? -- where your vehicle for the job is, and what to call it, once you've left it
local function working()
	local j = job
	local step = j.steps[j.i]
	local left = j.ends - now()
	local lost = Tasks.lost
	panelText.Text = (if lost then `Get back in the {lost[4]}` else step.say) .. "\n" .. `{j.i} of {#j.steps}`
	panelBig.Text = if left > 0 then Num.clock(left) else "Late"
	panelBig.TextColor3 = if left < 15 then Ui.CORAL else Ui.CREAM
	if lost then
		if lost[1] then
			mark(lost[1], lost[2], lost[3], 4, "stop", "")
			point(lost[1], lost[2], lost[3])
		else
			hide()
		end
		return
	end
	local kind = if step.kind == "land" or step.kind == "station" then "stop" else step.kind
	mark(step.x, step.y, step.z, if step.kind == "station" then 5 else step.r, kind, if step.kind == "land" then "Land here" else "")
	point(step.x, step.y, step.z)
end

function Tasks.init()
	folder = make("Folder", { Name = "Markers", Parent = workspace })
	flag = piece("Flag", Vector3.one, Ui.GOLD)
	flag.Transparency = 1
	pillar = piece("Marker", Vector3.new(60, 20, 20), Ui.GOLD, true)
	pillar.Transparency = 0.72
	ring, post = {}, {}
	for i = 1, 20 do
		ring[i] = piece("Ring", Vector3.one, Ui.GOLD, true)
	end
	for i = 1, 4 do
		post[i] = piece("Post", Vector3.new(1, 10, 1), if i <= 2 then Ui.CORAL else Ui.GOLD, true)
	end
	local gui = Hud.gui :: ScreenGui
	sign = make(
		"BillboardGui",
		{ Name = "Marker", Size = UDim2.fromOffset(260, 30), AlwaysOnTop = true, Adornee = flag, Enabled = false, ResetOnSpawn = false, Parent = State.player:WaitForChild("PlayerGui") }
	)
	signText = text("", 17, { AutomaticSize = Enum.AutomaticSize.None, Size = UDim2.fromScale(1, 1), TextColor3 = Ui.CREAM, TextXAlignment = Enum.TextXAlignment.Center, Parent = sign })
	make("UIStroke", { Color = Ui.INK, Thickness = 2, Parent = signText })
	panel = make("Frame", {
		BackgroundColor3 = Ui.INK,
		BackgroundTransparency = 0.16,
		Position = UDim2.new(0, 12, 0, 150),
		Size = UDim2.fromOffset(236, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = gui,
	}, { Ui.round(14), Ui.pad(14, 10), Ui.list(4) })
	panelTitle = text("", 17, { TextColor3 = Ui.GOLD, LayoutOrder = 1, Parent = panel })
	panelBig = text("", 26, { TextColor3 = Ui.CREAM, LayoutOrder = 2, Parent = panel })
	panelText = text("", 15, { TextColor3 = Ui.CREAM, LayoutOrder = 3, Parent = panel }, false)
	Ui.button("Quit", Ui.DARK, { Size = UDim2.fromOffset(84, 32), TextSize = 15, LayoutOrder = 4, Parent = panel }, function()
		if Tasks.quit and Tasks.quit() then
			return
		end
		Net.ask("Quit")
	end)
	Ui.fit(panel)
	pointer = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(60, 60), Visible = false, Parent = gui })
	pointerText = Ui.icon("me", 56, Ui.WHITE, { Parent = pointer })
	countText = text("", 96, {
		AutomaticSize = Enum.AutomaticSize.None,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(400, 140),
		TextColor3 = Ui.WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = gui,
	})
	make("UIStroke", { Color = Ui.INK, Thickness = 5, Parent = countText })
	hide()
	Roll.onBank = function(total, _, names)
		if total > 1500 and not run then
			Hud.big(`{Num.comma(total)} points`, names)
		end
	end
	Net.hear("Task", onTask)
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		if panel.Visible then
			panel.Position = UDim2.fromOffset(12, Hud.under() - (Hud.gui :: ScreenGui).AbsolutePosition.Y)
		end
		aimed += dt
		if aimed > 0.5 then
			Hud.target = nil
		end
		local r = run
		if r then
			racing(r, dt)
		elseif job then
			working()
		elseif Tasks.other then
			Tasks.other(dt)
		elseif Menu.target then
			local t = Menu.target
			if (t.X - Move.x) ^ 2 + (t.Z - Move.z) ^ 2 < 12 * 12 then
				Menu.target = nil
				hide()
				Hud.say("Here you are.")
			else
				mark(t.X, t.Y, t.Z, 4, "stop", "")
				point(t.X, t.Y, t.Z)
			end
		end
	end)
end

return Tasks
