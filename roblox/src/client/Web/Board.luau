--!nonstrict
-- What you see while you play one of the games: the score panel, the power meter, labels floating in the world.
local Client = script.Parent.Parent
local Hud = require(Client.Controllers.Hud)
local Input = require(Client.Controllers.Input)
local Move = require(Client.Controllers.Move)
local State = require(Client.Controllers.State)
local Tasks = require(Client.Controllers.Tasks)
local Ui = require(Client.Controllers.Ui)
local Js = require(script.Parent.Js)
local Skills = require(script.Parent.Skills)
local Stage = require(script.Parent.Stage)
local Wind = require(script.Parent.Wind)
local World = require(script.Parent.World)
local Board = {}
local make, text, S = Ui.make, Ui.text, Js.S
local G = Stage.G
local M: any = {} -- the games, once they've loaded

local gui, box, name, big, unit, small, rows, bar, fill, meter, zone, level, pin, mark, gauge, needle
local tags = {}
local line = {}

local function build()
	gui = make("ScreenGui", {
		Name = "Games",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Enabled = false,
		Parent = State.player:WaitForChild("PlayerGui"),
	})
	box = make("Frame", {
		BackgroundColor3 = Ui.INK,
		BackgroundTransparency = 0.2,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(12, 74),
		Size = UDim2.fromOffset(212, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = gui,
	}, { Ui.round(14), Ui.pad(14, 10), Ui.list(2) })
	name = text("", 15, { TextColor3 = Ui.GOLD, LayoutOrder = 1, Parent = box })
	local top = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 2, Parent = box }, { Ui.list(6, true) })
	big = text("", 32, { TextColor3 = Ui.WHITE, TextWrapped = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 1, Parent = top })
	unit = text("", 15, { TextColor3 = Ui.CREAM, TextWrapped = false, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2, Parent = top })
	small = text("", 14, { TextColor3 = Ui.CREAM, LayoutOrder = 3, Parent = box }, false)
	bar = make("Frame", { BackgroundColor3 = Ui.WHITE, BackgroundTransparency = 0.8, Size = UDim2.new(1, 0, 0, 6), LayoutOrder = 4, Parent = box }, { Ui.round(3) })
	fill = make("Frame", { BackgroundColor3 = Ui.GOLD, Size = UDim2.fromScale(0, 1), Parent = bar }, { Ui.round(3) })
	rows = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 5, Parent = box }, { Ui.list(1) })
	for i = 1, 9 do
		line[i] = text("", 15, { TextColor3 = Ui.CREAM, LayoutOrder = i, Visible = false, Parent = rows }, false)
	end

	meter = make("Frame", {
		BackgroundColor3 = Ui.INK,
		BackgroundTransparency = 0.2,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -26),
		Size = UDim2.fromOffset(330, 26),
		Visible = false,
		Parent = gui,
	}, { Ui.round(13), Ui.line(Ui.CREAM, 2) })
	level = make("Frame", { BackgroundColor3 = Ui.CORAL, Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(0, 1), Parent = meter }, { Ui.round(13) })
	zone = make("Frame", { BackgroundColor3 = Ui.GREEN, Size = UDim2.fromScale(0, 1), Parent = meter }, { Ui.round(6) })
	pin = make("Frame", { BackgroundColor3 = Ui.GOLD, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 4, 1, 0), Parent = meter })
	mark = make(
		"Frame",
		{ BackgroundColor3 = Ui.WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 6, 1, 12), Parent = meter },
		{ Ui.round(3), Ui.line(Ui.INK, 1.5) }
	)

	gauge = make("Frame", {
		BackgroundColor3 = Ui.INK,
		BackgroundTransparency = 0.2,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -30),
		Size = UDim2.fromOffset(300, 30),
		Visible = false,
		Parent = gui,
	}, { Ui.round(15) })
	make("Frame", { BackgroundColor3 = Ui.GREEN, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.44, 0, 1, -8), Parent = gauge }, { Ui.round(10) })
	text("slack", 13, { TextColor3 = Ui.CREAM, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromScale(0.3, 1), AutomaticSize = Enum.AutomaticSize.None, Parent = gauge })
	text("snap", 13, {
		TextColor3 = Ui.CREAM,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromScale(0.3, 1),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = gauge,
	})
	needle = make("Frame", { BackgroundColor3 = Ui.WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 6, 1, 10), Parent = gauge }, { Ui.round(3) })
	for _, o in { box, meter, gauge } do
		Ui.fit(o)
	end
	Board.gui = gui
end

-- which way the wind blows, seen from where you're looking
local ARROWS = { "↑", "↗", "→", "↘", "↓", "↙", "←", "↖" }
local function windRow(y): string
	local w = Wind.windAt(G.p.x, y, G.p.z)
	local a = (G.cam.yaw - w.a) % (2 * math.pi)
	return `Wind {math.floor(w.s * 3.6 + 0.5)} km/h {ARROWS[math.floor(a / (math.pi / 4) + 0.5) % 8 + 1]}`
end
local function kmh(v: number): number
	return math.floor(math.abs(v) * 3.6 + 0.5)
end
local function round(v: number): number
	return math.floor(v + 0.5)
end

type Shown = { a: string, n: any, u: any, s: string?, rows: { string }, bar: number? }
local SHOW: { [string]: () -> Shown } = {
	sport = function()
		local SP = M.sport.SP
		local r = {}
		for i = 0, Js.LEN(SP.rows) - 1 do
			r[i + 1] = S(SP.rows[i]):gsub("<[^>]+>", "")
		end
		if SP.wind then
			local a = (G.cam.yaw - SP.wind.a) % (2 * math.pi)
			table.insert(r, `Wind {round(SP.wind.s * 3.6)} km/h {ARROWS[math.floor(a / (math.pi / 4) + 0.5) % 8 + 1]}`)
		end
		return { a = SP.name, n = SP.num, u = SP.unit, s = SP.sub, rows = r, bar = Skills.progress(SP.skill) }
	end,
	disc = function()
		local D = M.disc.D
		local flying = D.st == "fly"
		return {
			a = "Frisbee",
			n = if flying then round(Js.HYP(D.d.x - D.x0, D.d.z - D.z0)) else State.p.best.fetch or 0,
			u = if flying then "m" else "m best",
			rows = {
				if Js.T(D.streak) then `{D.streak} caught in a row` else "Fetch with Biscuit",
				windRow(G.p.y + 6),
				if State.has("disc", "forehand") then (if D.hand > 0 then "Backhand" else "Forehand") else "",
			},
			bar = Skills.progress("disc"),
		}
	end,
	archery = function()
		return { a = "Bow and arrows", n = State.p.best.arrow or 0, u = "m longest shot", rows = { windRow(G.p.y + 3) }, bar = Skills.progress("archery") }
	end,
	hunt = function()
		local H = M.hunt.H
		local n = 0
		for _, v in H.tags do
			n += v
		end
		local season = M.hunt.SEASON[H.season]
		local r = {}
		for _, v in Js.OF(M.hunt.rows()) do
			table.insert(r, S(v))
		end
		table.insert(r, windRow(G.p.y + 1.2))
		if Js.T(H.sneak) then
			table.insert(r, if Js.T(H.cover) then "Hidden" else "Sneaking")
		elseif Js.T(H.cover) then
			table.insert(r, "In cover")
		end
		return { a = if season then season.name .. " season" else "Hunting", n = n, u = if n == 1 then "tag left" else "tags left", rows = r, bar = Skills.progress("hunt") }
	end,
	fish = function()
		local F = M.water.F
		local s: Shown = { a = "Fishing rod", n = "", u = "", rows = { windRow(G.p.y + 3) }, bar = Skills.progress("fish") }
		if F.st == "fight" then
			s.n, s.u = Js.toFixed(F.dist, 0), "m to go"
		elseif F.st == "charge" then
			s.n, s.u = round(F.pow * 100), "% power"
		end
		return s
	end,
	kite = function()
		local T = M.sky.T
		return { a = "Kite", n = math.max(0, round(T.h)), u = "m up", rows = { windRow(T.p.y), `Line {round(T.L)} of {M.sky.lineMax()} m` }, bar = Skills.progress("kite") }
	end,
	bunch = function()
		local B = M.sky.B
		local up = G.p.y - math.max(World.groundAt(G.p.x, G.p.z, G.p.y), World.SEA)
		return {
			a = "Party balloons",
			n = B.n,
			u = if B.n == 1 then "balloon" else "balloons",
			rows = { windRow(G.p.y + 2), if B.air then `{round(up)} m up` elseif B.n > 6 then "Lifting off" else "Over 6 lifts you" },
			bar = Skills.progress("bunch"),
		}
	end,
	train = function()
		local T, st = M.train.train, World.stations[M.train.train.next]
		local r = {
			st.name,
			if T.open then "Boarding" elseif T.ready then "Open the doors" elseif T.dist > 30 then `{round(T.dist / 10) * 10} m` else `{Js.toFixed(T.dist, 1)} m`,
			`Limit {M.train.limitAt(T.s)} km/h`,
		}
		local ahead = M.train.nextLimit()
		if ahead then
			table.insert(r, `{ahead.l} km/h in {round(ahead.d / 10) * 10} m`)
		end
		if Js.T(T.hint) then
			table.insert(r, if T.hint == 2 then "Brake now" else "Get ready to brake")
		end
		return {
			a = "Train",
			n = kmh(T.v),
			u = "km/h",
			s = if T.notch > 0 then `Power {T.notch}` elseif T.notch < 0 then `Brake {-T.notch}` else "Coasting",
			rows = r,
			bar = math.abs(T.notch) / 4,
		}
	end,
}
local function golf(): Shown
	local N = M.golf
	local GF = N.GF
	local mini = G.mode == "putt"
	local h, d = N.hole(), N.toPin()
	local s: Shown = { a = if mini then "Mini putt" elseif N.putting() then "Putter" else N.club().name, n = "", u = "", rows = {}, bar = Skills.progress(if mini then "putt" else "golf") }
	if mini then
		s.n, s.s = `Par {GF.lane.par}`, GF.lane.name
	else
		s.n, s.u, s.s = N.clubReach(), "m", N.lieName()
	end
	if GF.kind == "round" or GF.kind == "mini" then
		local which = GF.list[GF.i] + 1
		table.insert(s.rows, if GF.kind == "mini" then `Lane {which}` else `Hole {which}, par {h.par}`)
		local now = GF.st == "aim" or GF.st == "up" or GF.st == "down" or GF.st == "strike"
		table.insert(s.rows, `{if GF.kind == "mini" then "Putt" else "Shot"} {GF.shots + (if now then 1 else 0)}`)
	end
	if d then
		table.insert(s.rows, `{if d < 10 then Js.toFixed(d, 1) else round(d)} m to the {if GF.kind == "mini" then "cup" else "pin"}`)
	end
	if GF.kind == "round" and N.putting() and math.abs(GF.pin.y - GF.b.y) > 0.06 then
		table.insert(s.rows, `{if GF.pin.y > GF.b.y then "Uphill" else "Downhill"} {math.abs(round((GF.pin.y - GF.b.y) * 100))} cm`)
	end
	if not mini and not N.putting() then
		table.insert(s.rows, windRow(G.p.y + 25))
	end
	if Js.LEN(GF.card) > 0 then
		table.insert(s.rows, N.parText(N.toPar()))
	end
	if GF.kind == "range" and Js.T(GF.best) then
		table.insert(s.rows, `Longest {GF.best} m`)
	end
	return s
end
SHOW.golf, SHOW.putt = golf, golf

local function meters()
	local mode = G.mode
	local show = false
	local function at(o, u: number)
		o.Position = UDim2.new(u, 0, o.Position.Y.Scale, 0)
	end
	if mode == "sport" and M.sport.SP.meter or mode == "disc" and M.disc.D.st == "aim" then
		show = true
		local q = if mode == "disc" then { v = M.disc.D.pw } else M.sport.SP.meter
		local function u(v)
			return math.clamp(v / 1.2, 0, 1)
		end
		zone.Visible = q.zone ~= nil
		if q.zone then
			at(zone, u(q.zone[0]))
			zone.Size = UDim2.fromScale((q.zone[1] - q.zone[0]) / 1.2, 1)
		end
		at(level, 0)
		level.Size = UDim2.fromScale(if Js.T(q.line) then 0 else u(q.v), 1)
		pin.Visible = q.pin ~= nil
		if q.pin then
			at(pin, u(q.pin))
		end
		mark.Visible = true
		at(mark, u(q.v))
	elseif (mode == "golf" or mode == "putt") and Js.T(M.golf.GF.on) then
		local GF = M.golf.GF
		if GF.st == "aim" or GF.st == "up" or GF.st == "down" then
			show = true
			local function u(v)
				return math.clamp((v + 0.16) / 1.16, 0, 1)
			end
			local two = M.golf.putting() or Skills.mode() == "Easy"
			local z, pm = M.golf.zone(), M.golf.pinMark()
			zone.Visible = not two
			at(zone, u(-z))
			zone.Size = UDim2.fromScale(z * 2 / 1.16, 1)
			at(level, u(0))
			level.Size = UDim2.fromScale(math.clamp((if GF.st == "up" then GF.m elseif GF.st == "down" then GF.pow else 0) / 1.16, 0, 1), 1)
			pin.Visible = pm ~= nil
			if pm then
				at(pin, u(pm))
			end
			mark.Visible = GF.st ~= "aim"
			at(mark, u(GF.m))
		end
	end
	meter.Visible = show
	gauge.Visible = mode == "fish" and M.water.F.st == "fight"
	if gauge.Visible then
		needle.Position = UDim2.fromScale(math.clamp(M.water.F.ten, 0, 1), 0.5)
	end
end

----- the bow's sight: a ring, a pin for each distance, and how much you're shaking
local scope: any = nil
local function sight()
	local q = if M.archery then M.archery.SIGHT else nil
	local on = q ~= nil and q.on and (G.mode == "archery" or G.mode == "hunt" or G.mode == "sport")
	if not on then
		if scope then
			scope.all.Visible = false
		end
		return
	end
	if not scope then
		local all = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = gui })
		local function ring(colour: Color3, thick: number)
			local line = Ui.line(colour, thick)
			return make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = all }, { Ui.round(999), line }), line
		end
		scope = { all = all, outer = ring(Ui.INK, 7), inner = ring(Ui.WHITE, 2), pins = {} }
		scope.shake, scope.shakeLine = ring(Ui.WHITE, 3)
		for i = 1, 3 do
			local bar = make("Frame", { BackgroundColor3 = Ui.INK, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Parent = all })
			local dot = make("Frame", { BackgroundColor3 = Ui.GOLD, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(9, 9), Parent = all }, { Ui.round(5), Ui.line(Ui.INK, 2) })
			local words = text("", 13, {
				TextColor3 = Ui.WHITE,
				TextStrokeTransparency = 0.3,
				AnchorPoint = Vector2.new(1, 1),
				Size = UDim2.fromOffset(60, 16),
				AutomaticSize = Enum.AutomaticSize.None,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = all,
			})
			scope.pins[i] = { bar = bar, dot = dot, words = words }
		end
		scope.wind = text("×", 30, {
			TextColor3 = Color3.fromRGB(127, 212, 255),
			TextStrokeTransparency = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(30, 30),
			AutomaticSize = Enum.AutomaticSize.None,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = all,
		})
		scope.far = text("", 18, {
			TextColor3 = Ui.WHITE,
			TextStrokeTransparency = 0.2,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -12),
			Size = UDim2.fromOffset(90, 22),
			AutomaticSize = Enum.AutomaticSize.None,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = all,
		})
	end
	local camera = workspace.CurrentCamera
	local high = camera.ViewportSize.Y
	local ppr = high / 2 / math.tan(math.rad(camera.FieldOfView) / 2) -- pixels for each unit of slope
	local r = high * 0.36
	scope.all.Visible = true
	scope.all.Size = UDim2.fromOffset(r * 2, r * 2)
	scope.outer.Size, scope.inner.Size = UDim2.fromScale(1, 1), UDim2.fromScale(1, 1)
	local s = math.max(5, q.size * ppr) * 2
	scope.shake.Size = UDim2.fromOffset(s, s)
	scope.shakeLine.Color = if Js.T(q.tired) then Ui.CORAL elseif q.steady then Ui.GREEN else Ui.WHITE
	scope.shakeLine.Transparency = if q.full then 0 else 0.5
	for i, p in scope.pins do
		local v = q.pins[i - 1]
		local y = if v then v.up * ppr else 0
		local seen = v ~= nil and math.abs(y) < r - 8
		p.bar.Visible, p.dot.Visible, p.words.Visible = seen, seen, seen
		if seen then
			p.dot.Position = UDim2.new(0.5, 0, 0.5, y)
			p.dot.BackgroundColor3 = Ui.hex and Ui.hex(v.c) or Color3.fromRGB(v.c // 65536, v.c // 256 % 256, v.c % 256)
			p.bar.Position, p.bar.Size = UDim2.new(0.5, 4, 0.5, y), UDim2.fromOffset(math.max(0, math.sqrt(r * r - y * y) - 4), 2)
			p.words.Position, p.words.Text = UDim2.new(1, -8, 0.5, y - 3), v.t
		end
	end
	local x = q.wind * ppr
	scope.wind.Visible = math.abs(x) > 3
	scope.wind.Position = UDim2.new(0.5, math.clamp(x, -r + 10, r - 10), 0.5, 0)
	scope.far.Text = if q.far > 0 then `{q.far} m` else ""
end

----- labels that sit on things in the world, some of which you can tap
local held = {}
local function labels(list: { any })
	local camera = workspace.CurrentCamera
	for i = 1, math.max(#list, #tags) do
		local t, o = list[i], tags[i]
		if not t then
			o.Visible = false
			continue
		end
		if not o then
			o = make("TextButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutoButtonColor = false,
				TextSize = 15,
				FontFace = Ui.BOLD,
				TextColor3 = Ui.WHITE,
				BackgroundColor3 = Ui.INK,
				BackgroundTransparency = 0.25,
				AutomaticSize = Enum.AutomaticSize.XY,
				Selectable = false,
				Parent = gui,
			}, { Ui.round(12), Ui.pad(10, 5) })
			local mine = o
			o.InputBegan:Connect(function(input)
				local k = held[mine]
				if k and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
					Input.press("@" .. k)
					local gone
					gone = input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							Input.release("@" .. k)
							gone:Disconnect()
						end
					end)
				end
			end)
			tags[i] = o
		end
		local p, seen = camera:WorldToScreenPoint(Vector3.new(t.x, t.y, t.z) * 3)
		o.Visible = seen
		if seen then
			o.Position = UDim2.fromOffset(p.X, p.Y)
			o.Text = S(t.t)
			held[o] = if Js.T(t.k) then t.k else nil
			o.BackgroundColor3 = if Js.T(t.k) then Ui.CORAL else Ui.INK
		end
	end
end

function Board.setup(games)
	M = games
	build()
end
local slow = 0
function Board.step(dt: number)
	local show = Move.web and SHOW[G.mode] ~= nil
	gui.Enabled = show and not G.paused
	if not gui.Enabled then
		return
	end
	meters()
	sight()
	local list = {}
	local from = if G.mode == "sport" then M.sport.SP.tags elseif G.mode == "hunt" then M.hunt.H.marks else nil
	if from then
		for _, t in Js.OF(from) do
			table.insert(list, t)
		end
	end
	labels(list)
	slow += dt
	if slow < 0.08 then
		return
	end
	slow = 0
	box.Position = UDim2.fromOffset(12, math.max(Hud.under(), Tasks.bottom() + 8) - gui.AbsolutePosition.Y) -- under a job's panel, if there is one
	local s = SHOW[G.mode]()
	name.Text = S(s.a or "")
	big.Text, unit.Text = S(s.n or ""), S(s.u or "")
	big.Parent.Visible = big.Text ~= ""
	small.Text = if s.s then (S(s.s):gsub("<[^>]+>", "")) else ""
	small.Visible = small.Text ~= ""
	bar.Visible = s.bar ~= nil
	if s.bar then
		fill.Size = UDim2.fromScale(math.clamp(s.bar, 0, 1), 1)
	end
	local n = 0
	for _, words in s.rows do
		if words ~= "" and n < #line then
			n += 1
			line[n].Text = words
			line[n].Visible = true
			line[n].TextColor3 = if n == 1 then Ui.WHITE else Ui.CREAM
		end
	end
	for i = n + 1, #line do
		line[i].Visible = false
	end
end

return Board
