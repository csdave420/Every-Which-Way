--!nonstrict
-- Runs the games carried over from the web version: sports, golf, archery, hunting, fishing, bungee, kites, the train and
-- Comet Park. They think in the web game's terms (see the Web folder); this keeps your real character, camera, buttons
-- and save in step with them. Nothing here decides what you earn: the server does.
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Goods = require(Shared.Data.Shop) :: any
local Net = require(Shared.Net)
local Body = require(script.Parent.Body)
local Camera = require(script.Parent.Camera)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Input = require(script.Parent.Input)
local Look = require(script.Parent.Look)
local Menu = require(script.Parent.Menu)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local State = require(script.Parent.State)
local Foot = require(script.Parent.Parent.Modes.Foot)
local Water = require(script.Parent.Parent.Modes.Water)
local Web = script.Parent.Parent.Web
local Js = require(Web.Js)
local Three = require(Web.Three)
local Core = require(Web.Core)
local World = require(Web.World)
local Stage = require(Web.Stage)
local Skills = require(Web.Skills)
local Season = require(Web.Season)
local Audio = require(Web.Audio)
local Page = require(Web.Page)
local Board = require(Web.Board)
local Tests = require(Web.Tests)
local Shifts = require(Web.Jobs)
local Tasks = require(script.Parent.Tasks)

local Arcade = {}
local G = Stage.G
local K = Enum.KeyCode
local S = Config.SCALE
local M: { [string]: any } = {} -- the games, by name
Arcade.games = M
Arcade.ready = false
local KEYS: { [string]: Enum.KeyCode } = {
	Space = K.Space,
	ShiftLeft = K.LeftShift,
	Digit1 = K.One,
	Digit2 = K.Two,
	Digit3 = K.Three,
	Digit4 = K.Four,
	Digit5 = K.Five,
}
for _, c in { "W", "S", "Q", "E", "R", "T", "F", "C", "V", "G", "H" } do
	KEYS["Key" .. c] = K[c]
end
-- which controller button does what: the first of these that's on offer gets the button
local PADS: { [string]: { [string]: { string } } } = {
	fish = { ButtonA = { "cast" }, ButtonR2 = { "cast" }, ButtonY = { "use" } },
	golf = { ButtonA = { "swing" }, ButtonL1 = { "clubDn" }, ButtonR1 = { "clubUp" }, ButtonX = { "again" }, ButtonY = { "use" } },
	putt = { ButtonA = { "swing" }, ButtonX = { "again" }, ButtonY = { "use" } },
	disc = { ButtonA = { "throw" }, ButtonR2 = { "throw" }, ButtonX = { "flip" }, ButtonY = { "use" } },
	hunt = { ButtonR2 = { "draw" }, ButtonA = { "draw" }, ButtonB = { "letdown", "sneak" }, ButtonX = { "call" }, ButtonY = { "use" }, ButtonL3 = { "sneak" } },
	archery = { ButtonR2 = { "draw" }, ButtonA = { "draw" }, ButtonB = { "letdown" }, ButtonY = { "use" } },
	kite = { ButtonR2 = { "out" }, ButtonL2 = { "reel" }, ButtonA = { "jump" }, ButtonX = { "loop" }, ButtonB = { "dive" }, ButtonR1 = { "eight" }, ButtonY = { "use" } },
	bunch = { ButtonR2 = { "blow" }, ButtonL2 = { "popone" }, ButtonA = { "jump", "dash" }, ButtonY = { "use" } },
	lift = { ButtonA = { "skip" } },
	train = { ButtonR2 = { "power" }, ButtonL2 = { "brakeN" }, ButtonA = { "doors" }, ButtonL3 = { "horn" }, ButtonY = { "use" } },
	sport = {
		ButtonA = { "pass", "call", "hike", "t1", "dive", "kick", "now", "tuck", "m2", "hop", "slow", "p_fast", "go", "swing", "jump", "shoot", "tackle", "draw", "out", "throw" },
		ButtonB = { "letdown", "out", "m3", "b2", "hug", "cross", "steal", "t2", "p2", "juke", "p_curve", "shoot", "tackle" },
		ButtonX = { "t3", "p0", "spread", "m1", "b0", "wave", "skip", "p_change", "shoot", "tackle", "flip" },
		ButtonY = { "p1", "p_slider", "b1", "spin" },
		ButtonR2 = { "sprint", "draw", "slow" },
		ButtonR1 = { "step", "more", "m4", "b3" },
		ButtonL1 = { "sprint", "less", "eyes", "m0", "gates" },
		DPadDown = { "use" },
	},
}
local MODES = { "sport", "disc", "archery", "hunt", "golf", "putt", "kite", "bunch", "fish", "train", "lift" }
Arcade.BAG = { "kite", "bunch", "fish", "disc", "archery", "golf", "hunt" }

----- the buttons on offer right now
type Button = { k: string, words: string, key: Enum.KeyCode?, main: boolean }
local offered: { Button } = {}
Arcade.offered = offered
local function add(k: string, words: string, code: string?, class: string?)
	table.insert(offered, { k = k, words = words, key = if code then KEYS[code] else nil, main = class ~= nil and class:find("main", 1, true) ~= nil })
end
local function offer()
	table.clear(offered)
	local mode = G.mode
	if mode == "sport" then
		local SP = M.sport.SP
		if SP.cur then
			SP.cur.pads(add)
			add("use", "Quit", "KeyF")
		end
	elseif mode == "disc" then
		local D = M.disc.D
		add("throw", if D.st == "aim" then "Let go" else "Throw", "Space", if D.st == "carry" or D.st == "aim" then "main" else "")
		if State.has("disc", "forehand") and D.st ~= "aim" then
			add("flip", if D.hand > 0 then "Forehand" else "Backhand", "KeyE")
		end
		add("use", "Put away", "KeyF")
	elseif mode == "archery" or mode == "hunt" then
		local drawn = M.archery.B.st == "draw"
		add("draw", if drawn then "Let go" else "Draw", "Space", "main")
		if drawn then
			add("letdown", "Let down", "KeyQ")
		elseif mode == "archery" then
			add("use", "Put away", "KeyF")
		else
			add("sneak", if Js.T(M.hunt.H.sneak) then "Stand" else "Sneak", "KeyC")
			if State.has("hunt", "call") then
				add("call", "Call", "KeyE")
			end
			add("use", if Js.T(M.hunt.downed()) then "Tag it" else "Put away", "KeyF")
		end
	elseif mode == "kite" then
		add("out", "Let out", "KeyE", "main")
		add("reel", "Reel in", "KeyQ")
		add("jump", "Jump", "Space")
		for id, b in { loop = { "Loop", "KeyR" }, eight = { "Eight", "KeyT" }, dive = { "Dive", "KeyC" } } do
			if State.has("kite", id) then
				add(id, b[1], b[2])
			end
		end
		add("use", "Put away", "KeyF")
	elseif mode == "bunch" then
		add("blow", "Blow up", "KeyE", "main")
		add("popone", "Pop", "KeyQ")
		if not M.sky.B.air then
			add("jump", "Jump", "Space")
		elseif State.has("bunch", "dash") then
			add("dash", "Dash", "Space")
		end
		add("use", "Let go", "KeyF")
	elseif mode == "fish" then
		local st = M.water.F.st
		add("cast", if st == "fight" then "Reel" elseif st == "bite" then "Hook!" elseif st == "wait" then "Reel in" elseif st == "charge" then "Let go" else "Cast", "Space", "main")
		if st == "idle" then
			add("use", "Put away", "KeyF")
		end
	elseif mode == "golf" or mode == "putt" then
		local GF = M.golf.GF
		local st = GF.st
		local going = st == "up" or st == "down"
		if st == "aim" or going then
			add("swing", if going then "Now" elseif M.golf.putting() then "Putt" else "Swing", "Space", "main")
		elseif st == "fly" or st == "next" then
			add("swing", "Skip", "Space", "main")
		end
		if st == "aim" then
			if mode == "golf" then
				add("clubDn", "Shorter", "KeyQ")
				add("clubUp", "Longer", "KeyE")
			end
			if Js.T(GF.again) and Js.T(GF.undo) then
				add("again", "Again", "KeyR")
			end
		end
		add("use", if GF.kind == "free" then "Put away" elseif GF.kind == "range" then "Finish" else "Quit", "KeyF")
	elseif mode == "lift" then
		add("skip", "Skip", "Space", "main")
	elseif mode == "train" then
		add("power", "Power", "KeyW", "main")
		add("brakeN", "Brake", "KeyS", "main")
		add("doors", "Doors", "Space")
		add("horn", "Horn", "KeyH")
		add("use", "Get off", "KeyF")
	end
end
local signature = ""
local function buttons(): { { string } }
	if G.paused then
		return {}
	end
	offer()
	local out, key = {}, G.mode
	for _, first in { true, false } do -- the big ones first, so they get the big places on a phone
		for _, b in offered do
			if b.main == first then
				table.insert(out, { "@" .. b.k, b.words })
				key ..= b.k
			end
		end
	end
	if key ~= signature then -- what each key does has changed
		signature = key
		local pads, list = {}, {}
		for button, wants in PADS[G.mode] or {} do
			for _, k in wants do
				local on = false
				for _, b in offered do
					on = on or b.k == k
				end
				if on then
					pads[k] = pads[k] or K[button]
					break
				end
			end
		end
		for _, b in offered do
			table.insert(list, { "@" .. b.k, b.key or false, pads[b.k] or false })
		end
		Input.bind(list)
	end
	return out
end

----- where your body goes
local last = Vector3.zero
local function show(dt: number)
	local rider = Stage.rider
	rider:updateMatrixWorld(true)
	local cf = rider.matrixWorld.cf
	local at = cf.Position
	if G.ground and G.mode ~= "train" and G.mode ~= "lift" and M.fair and not (G.mode == "sport" and M.sport.SP.skill == "fair") then
		-- the real ground can differ from the sums by a few centimetres: stand on what you can see
		local h = Space.height(at.X, at.Z, at.Y + 0.6, 0)
		if h and math.abs(h - at.Y) < 0.45 then
			cf += Vector3.new(0, h - at.Y, 0)
		end
	end
	local v = (at - last) / math.max(dt, 1 / 240)
	last = at
	Move.x, Move.y, Move.z = G.p.x, G.p.y, G.p.z
	Move.yaw = G.yaw
	Move.speed = math.sqrt(v.X * v.X + v.Z * v.Z)
	if v.Magnitude > 90 then
		v = Vector3.zero
	end
	Move.vx, Move.vy, Move.vz = v.X, v.Y, v.Z
	Move.stand(cf, v)
	local av = Arcade.eyes()
	Body.unseen = rider.visible == false or av ~= nil and Js.T(av.hide)
end

local function read() -- what you're pressing, in the web game's words
	local I = G.inp
	I.x, I.y = Input.x, Input.y
	table.clear(I.b)
	table.clear(I.hit)
	for _, b in offered do
		local action = "@" .. b.k
		I.b[b.k] = Input.down(action)
		I.hit[b.k] = Input.hit(action)
	end
	I.hit.up, I.hit.down = I.hit.power, I.hit.brakeN
end

-- games change what you're doing by naming it; this makes your character follow
local function follow()
	local want = G.mode
	if want == Move.mode or want == "dive" then
		return
	end
	local games = Stage.MODES[want] ~= nil and table.find(MODES, want) ~= nil
	if games then
		Move.set(want)
	elseif Move.web then
		Move.x, Move.y, Move.z, Move.yaw = G.p.x, G.p.y, G.p.z, G.yaw -- where the game left you
		Move.vx, Move.vy, Move.vz = G.vel.x, G.vel.y, G.vel.z
		if want == "fall" or want == "tumble" then
			Move.set(want)
		else
			Move.set("foot")
		end
	end
end
Arcade.follow = follow

local function step(dt: number)
	if G.paused then
		read()
		show(dt)
		return
	end
	read()
	local mode = Stage.MODES[G.mode]
	local n = if dt > 0.024 then 2 else 1
	for i = 1, n do
		if mode and not G.paused then
			mode(dt / n)
		end
		if G.mode ~= Move.mode then
			break
		end
		if i < n then
			table.clear(G.inp.hit) -- one press, one action
		end
		mode = Stage.MODES[G.mode]
	end
	if G.mode ~= Move.mode then
		follow()
	else
		show(dt)
	end
end

----- the camera
local dist, fov = 6, 58
function Arcade.eyes(): any
	if G.mode == "archery" or G.mode == "hunt" then
		return M.archery.B.view
	elseif G.mode == "sport" then
		local SP = M.sport.SP
		return if SP.skill == "archery" then M.archery.B.view elseif SP.skill == "bungee" then M.bungee.B.view else SP.cam
	end
	return nil
end
local function camera(dt: number, cam: Camera): boolean
	if not Move.web then
		dist = 6
		return false
	end
	local c, mode = G.cam, G.mode
	local av = Arcade.eyes()
	c.free = math.max(0, c.free - dt)
	if av and av.eye then
		local at = Vector3.new(av.eye.x, av.eye.y, av.eye.z)
		local s = G.shake
		at += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * s
		if av.dir then
			cam.CFrame = CFrame.lookAt(at * S, (at + Three.real(av.dir)) * S, Three.real(av.up))
		else
			local q = math.cos(av.el)
			cam.CFrame = CFrame.lookAt(at * S, (at + Vector3.new(math.sin(av.yaw) * q, math.sin(av.el), math.cos(av.yaw) * q)) * S)
		end
		fov = av.fov or 58
		cam.FieldOfView = fov
		cam.Focus = cam.CFrame * CFrame.new(0, 0, -20)
		return true
	end
	local gv = if (mode == "golf" or mode == "putt") and Js.T(M.golf.GF.on) then M.golf.GF.view elseif mode == "sport" then M.sport.SP.view elseif mode == "disc" then M.disc.D.view else nil
	local d, h, pit, k, yaw, focus = 5, 1.55, 0, 0, G.yaw, G.p
	if gv then
		d, h, pit, k, yaw, focus = gv.d or 5, gv.h or 1, gv.pit or 0, gv.k or 3, gv.yaw, gv
	elseif mode == "lift" then
		d, h, yaw, k = 7, 1.2, G.yaw, 1.5
	elseif mode == "train" then
		d, h, pit, k, yaw = 27, 4.4, 0.1, 4, G.yaw + 0.4
	end
	if c.free <= 0 then
		if k ~= 0 then
			c.yaw = Core.dampAngle(c.yaw, yaw, k, dt)
		end
		c.pitch = Core.damp(c.pitch, 0.2, 1.6, dt)
	end
	local p = math.clamp(c.pitch + pit, -0.5, 1.4)
	local D = d * c.zoom
	local to = Vector3.new(focus.x, focus.y + h, focus.z)
	local dir = Vector3.new(-math.sin(c.yaw) * math.cos(p), math.sin(p), -math.cos(c.yaw) * math.cos(p))
	local free = D
	for i = 1, 14 do -- come closer rather than look through a wall
		local t = D * i / 14
		local q = to + dir * t
		if t > 0.6 and World.inside(q.X, q.Y, q.Z) then
			free = math.max(0.7, t - D / 14 - 0.15)
			break
		end
	end
	dist = Core.damp(dist, free, if free < dist then 22 else 3, dt)
	local at = to + dir * dist
	at += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * G.shake
	at = Vector3.new(at.X, math.max(at.Y, World.heightAt(at.X, at.Z) + 0.5, Config.SEA + 0.5), at.Z)
	local look = to - dir * 4 + Vector3.new(0, 0.1, 0)
	if mode == "kite" then
		local u = math.clamp(M.sky.T.E * 0.47, 0, 0.5) - (c.pitch - 0.2)
		look = at + Vector3.new(math.sin(c.yaw) * math.cos(u), math.sin(u), math.cos(c.yaw) * math.cos(u))
	end
	local set = gv and gv.fov
	fov = Core.damp(fov, set or (if mode == "kite" then 78 else 58), if set then 6 else 3, dt)
	cam.FieldOfView = fov
	cam.CFrame = CFrame.lookAt(at * S, look * S)
	cam.Focus = CFrame.new(to * S)
	return true
end

----- your save: the games write to a copy; anything that changed is sent to the server, which has the last word
local seen: { [string]: { [string]: any } } = { best = {}, stat = {}, log = {}, own = {}, opt = {} }
local function brief(v: any): any -- something that can be compared
	return if type(v) == "table" then `{v.n}/{v.cm or 0}/{v.kg or 0}` else v
end
local function remember(key: string?)
	for name, copy in seen do
		if key == nil or key == name then
			table.clear(copy)
			for k, v in State.p[name] or {} do
				copy[k] = brief(v)
			end
		end
	end
end
local function keep()
	for name, copy in seen do
		if name == "best" and G.party then
			continue -- other players' turns aren't your records
		end
		for k, v in State.p[name] or {} do
			local now, was = brief(v), copy[k]
			if was == now then
				continue
			end
			copy[k] = now
			if name == "stat" then
				if k ~= "tixUsed" then -- the server takes your tickets itself
					Net.ask("Keep", "stat", k, now - (was or 0))
				end
			elseif name == "log" then
				Net.ask("Keep", "log", k, v.cm or 0, v.kg or 0)
			elseif name == "best" then
				Net.ask("Keep", "best", k, now)
			elseif name == "own" and k:sub(1, 3) == "pz_" then
				Net.ask("Keep", "prize", k:sub(4))
			elseif name == "opt" and k:sub(1, 5) == "wear_" then
				Net.ask("Keep", "wear", k:sub(6), now)
			end
		end
	end
	for _, id in { "fish", "hunt" } do -- a licence the game has just taken away
		if State.p.lic[id] == false then
			State.p.lic[id] = nil
			Net.ask("Keep", "suspend", id)
		end
	end
end

----- things to walk up to
local prompts: { { spot: any, prompt: ProximityPrompt, said: string } } = {}
local function prompt(spot: any)
	local part = Instance.new("Part")
	part.Name = "Spot"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
	part.Transparency = 1
	part.Size = Vector3.one
	part.CFrame = CFrame.new(spot.x * S, (spot.y + 1.4) * S, spot.z * S)
	local p = Instance.new("ProximityPrompt")
	p.RequiresLineOfSight = false
	p.MaxActivationDistance = math.max(4, spot.r) * S
	p.ActionText = "Open"
	p.ObjectText = ""
	p.Style = Enum.ProximityPromptStyle.Default
	p.Parent = part
	part.Parent = Arcade.folder
	p.Triggered:Connect(function()
		if not State.busy or Tests.T.on then
			spot.go()
			follow()
		end
	end)
	table.insert(prompts, { spot = spot, prompt = p, said = "" })
end
local function refresh()
	for _, q in prompts do
		local on = (Move.mode == "foot" or Move.web or q.spot.roll and Move.mode == "roll" and Move.speed < 3) and not G.paused and (q.spot.on == nil or Js.T(q.spot.on()))
		if q.prompt.Enabled ~= on then
			q.prompt.Enabled = on
		end
		if on then
			local words = Js.S(if type(q.spot.label) == "function" then q.spot.label() else q.spot.label)
			if words ~= q.said then
				q.said = words
				q.prompt.ActionText = words
			end
		end
	end
end

-- take something out of your bag, or put it away
function Arcade.use(id: string)
	if not Arcade.ready then
		return Hud.say("One moment: still unpacking.")
	end
	if Move.mode == id then
		G.equip(nil)
		return follow()
	end
	if State.busy and not Tests.T.on then
		return Hud.say("You’re busy. Finish or quit that first.")
	elseif Move.ride then
		return Hud.say("Get off first.")
	elseif not Move.web and Move.mode ~= "foot" then
		return Hud.say("Stand on your own two feet first.")
	elseif G.mode == "sport" or G.mode == "bunch" and M.sky.B.air then
		return Hud.say(if G.mode == "sport" then "Quit your game first." else "Land first.")
	elseif G.locked(id) then
		return G.onNeed(id)
	elseif (id == "fish" or id == "hunt") and not State.p.lic[id] and Tests.T.on ~= id then
		return G.askLicence(id)
	end
	Menu.close()
	G.p:set(Move.x, Move.y, Move.z)
	G.yaw, G.cam.yaw = Move.yaw, Move.yaw
	G.equip(id)
	follow()
	return nil
end

-- are you free to start something new? Says why not.
function Arcade.free(): boolean
	local why = if not Arcade.ready
		then "One moment: still unpacking."
		elseif State.busy or Shifts.J.on then "Finish or quit what you’re doing first."
		elseif Move.ride then "Get off first."
		elseif G.mode == "sport" then "Quit your game first."
		elseif Move.web then "Put that away first."
		elseif Move.mode ~= "foot" then "Stand on your own two feet first."
		else nil
	if why then
		Hud.say(why)
	end
	return why == nil
end
-- a shift at the park, the hot dog cart or the bridge
function Arcade.work(id: string)
	if Arcade.free() then
		Shifts.startJob(id)
		follow()
	end
end
function Arcade.log()
	if Arcade.ready then
		M.screens.catchLog()
	end
end
function Arcade.party()
	if Arcade.free() then
		M.party.set()
	end
end
function Arcade.away() -- put away whatever you're holding, or leave the game you're in
	if table.find(Arcade.BAG, G.mode) and not (G.mode == "bunch" and M.sky.B.air) then
		G.equip(nil)
		follow()
	else
		Input.press("@use")
		task.delay(0.1, Input.release, "@use")
	end
end

-- shifts done out in the park: the panel, and where to go next
local working = false
local function shift(dt: number)
	local J = Shifts.J
	if J.on and M.steps then
		if not working then
			working = true
			Tasks.quit = function()
				M.steps.stop("You left your shift early, so there’s no pay.")
				return true
			end
		end
		if not Move.ride then
			M.steps.jobTick(dt)
		end
		Tasks.other = Tasks.other or function() end
		if J.on then
			local left = J.limit - J.t
			Tasks.panel(J.D.name, if left > 0 then `{left // 60}:{string.format("%02d", left % 60)}` else "Late", `{J.say or ""}\n{J.i + 1} of {Js.LEN(J.steps)}`)
			local t = G.target
			if t and t.x then
				local y = t.y or World.groundAt(t.x, t.z)
				Tasks.mark(t.x, y, t.z, math.min(t.r or 1.5, 1.5), "stop", "")
				Tasks.point(t.x, y, t.z)
			end
		end
	end
	if working and not J.on then
		working = false
		Tasks.other, Tasks.quit = nil, nil
		Tasks.panel(nil)
		Tasks.hide()
	end
end

-- fishing from a boat: it stays where it is while you stand in the back of it
local boat: Instance? = nil
function Arcade.rod()
	local id = Move.ride
	if not Arcade.ready or not id then
		return
	elseif math.abs(Move.speed) > 3 then
		return Hud.say("Slow the boat right down first.")
	elseif G.locked("fish") then
		return G.onNeed("fish")
	elseif not State.p.lic.fish then
		return G.askLicence("fish")
	end
	local model, base = Tasks.dummy(id, Color3.fromRGB(242, 116, 90), Arcade.folder)
	if model and base then
		base.CFrame = CFrame.new(Move.x * S, Move.y * S, Move.z * S) * CFrame.Angles(0, Move.yaw + math.pi, 0)
	end
	boat = model
	G.p:set(Move.x, Move.y, Move.z)
	G.yaw, G.cam.yaw = Move.yaw, Move.yaw
	M.water.startFish({ x = Move.x, y = Move.y, z = Move.z, yaw = Move.yaw, v = 0, type = id })
	follow()
	return nil
end

----- starting up
local function connect()
	G.say = Hud.say
	G.big = Hud.big
	G.sfx = Audio.play
	G.note = function(f, v)
		if v > 0.004 then
			Fx.sound("chime", f / 784, math.min(1, v * 14))
		end
	end
	G.pay = function(n)
		if n < 0 then
			State.p.money = math.max(0, State.p.money + n)
			Net.ask("Fee", G.what(), -n)
		elseif n > 0 then
			Net.ask("Earn", G.what(), n)
		end
	end
	G.what = function() -- which skill this is
		return if G.mode == "sport" then M.sport.SP.skill else G.mode
	end
	G.locked = function(id)
		return Goods.able[id] ~= nil and not State.owns(id)
	end
	G.tag = function(id)
		local a = Goods.able[id]
		return `{a.name}, ${a.models[1].price}`
	end
	G.onNeed = function(id)
		local a = Goods.able[id]
		Hud.say(`You need {a.name:lower()} first: ${a.models[1].price} in the shop.`)
		Menu.show("shop", a.store)
	end
	G.askLicence = function(id)
		Net.ask("Quiz", id)
	end
	G.perk = function(id)
		return ({ 0.84, 1, 1.28 })[math.max(1, State.tier(id))]
	end
	G.onHurt = function(n)
		Move.hurt(n)
	end
	G.waterAt = function(x, z)
		local p = World.pondAt(x, z)
		return if p then p.y else nil
	end
	G.toSeason = function(name)
		Look.pick = ({ spring = 1, summer = 2, fall = 3, winter = 4 })[name]
	end
	G.board = function(v)
		if boat then
			boat:Destroy()
			boat = nil
		end
		task.delay(0.3, Net.ask, "Ride", v.type)
	end
	G.leaveShift = function()
		if M.sport.SP.on then
			M.sport.finish()
		end
		follow()
	end
	-- what a fish is worth
	local function price(f): number
		local rare = M.water.FISH[f.id][6] < 1
		return math.max(2, math.floor(4 * f.kg ^ 0.75 * (if rare then 2.2 else 1) + 0.5))
	end
	G.sellText = function(f)
		return if Tests.T.on then "Keep it" elseif f.cm < f.min then "Keep it anyway" else `Keep and sell, ${price(f)}`
	end
	G.onSell = function(f)
		G.pay(price(f))
		Hud.say(`Sold for ${price(f)}.`)
	end
	G.jump = nil
	-- the ski hill: what you're on, and getting on something
	G.gearNow = function()
		return Move.ride
	end
	G.riding = function()
		local id = Move.ride
		if id then
			Net.ask("Ride", nil)
		end
		return if id == "ski" or id == "board" or id == "sled" then id else nil
	end
	G.ride = function(id)
		if State.owns(id) then
			task.delay(0.4, Net.ask, "Ride", id)
		else
			G.onNeed(id)
		end
	end
	G.busy = function()
		return State.busy
	end
	G.onRace = function(id)
		Net.ask("Race", id)
	end
	Page.trees = function(id)
		Menu.show("skills", id)
	end
	Page.theory = function(id)
		Net.ask("Quiz", id)
	end
	Page.onClose = function()
		Input.letGo("@")
		follow()
	end
	-- things you hold or wear go where your real body is, whatever it's doing
	local fig = Stage.fig
	local function on(group: any, ...: string)
		local chain = { ... }
		group.bind = function()
			return Body.joint(chain)
		end
	end
	on(fig.hip, "Root")
	on(fig.body, "Root", "Waist")
	on(fig.head, "Root", "Waist", "Neck")
	for i, side in { [0] = "Left", "Right" } do
		local arm, leg = fig.arm[i], fig.leg[i]
		on(arm, "Root", "Waist", side .. "Shoulder")
		on(arm.e, "Root", "Waist", side .. "Shoulder", side .. "Elbow")
		on(leg, "Root", side .. "Hip")
		on(leg.k, "Root", side .. "Hip", side .. "Knee")
		on(leg.f, "Root", side .. "Hip", side .. "Knee", side .. "Ankle")
	end
end

-- somewhere to lean things that need your body when you aren't in a game: prizes you wear
local function wearing()
	if not Move.web then
		G.mode = if Foot.diver then "dive" else Move.mode
		G.p:set(Move.x, Move.y, Move.z)
		G.yaw = Move.yaw
		G.vel:set(Move.vx, Move.vy, Move.vz)
		local l = workspace.CurrentCamera.CFrame.LookVector
		G.cam.yaw = math.atan2(l.X, l.Z)
		Stage.rider.position:set(Move.x, Move.y, Move.z)
		Stage.rider.rotation:set(0, Move.yaw, 0)
		Stage.rider.visible = Move.ride == nil and not Body.near
	end
end

local NAMES = {
	"Sport",
	"Soccer",
	"Hoops",
	"Gridiron",
	"Baseball",
	"Sky",
	"Disc",
	"Water",
	"Golf",
	"Archery",
	"Hunt",
	"Fair",
	"Midway",
	"Crew",
	"Bungee",
	"Train",
	"Park",
	"Counter",
	"Steps",
	"Screens",
	"Party",
	"Hill",
}
local eye = Three.Vector3.new()
local view = { position = eye }
local slow, sending = 0, 0
local near = Vector3.zero
-- trains: other people's run on the same rails, and all of them are solid
local drivers = { [0] = nil } :: { [number]: any }
local solids: { Space.Mover } = {}
local function trains()
	table.clear(drivers)
	local n = 0
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local root = c and c.PrimaryPart
		if p ~= State.player and c and root and c:GetAttribute("Mode") == "train" then
			local at = root.Position / S
			drivers[n] = { x = at.X, z = at.Z }
			n += 1
		end
	end
	M.train.ghosts(drivers)
	local count = 0
	local function add(cars, v: number)
		for i = 0, #cars do
			local c = cars[i]
			if c and c.visible ~= false then
				count += 1
				local m = solids[count]
				if not m then
					m = Space.mover(7, 1.5)
					solids[count] = m
				end
				m.x, m.y, m.z, m.yaw, m.v = c.position.x, c.position.y, c.position.z, c.rotation.y, v
			end
		end
	end
	if Move.mode ~= "train" then
		add(M.train.train.cars, 0)
	end
	for i = 0, n - 1 do
		add(M.train.others[i].cars, 6)
	end
	for i = count + 1, #solids do
		solids[i].y = -999
	end
end

local function tick(dt: number)
	if not Arcade.ready then
		return
	end
	dt = math.min(dt, 0.05)
	local cam = workspace.CurrentCamera
	local at = cam.CFrame.Position / S
	eye:set(at.X, at.Y, at.Z)
	if Move.web and (G.p.x - near.X) ^ 2 + (G.p.z - near.Z) ^ 2 > 80 ^ 2 then -- somewhere new: ask for it to be loaded
		near = Three.real(G.p)
		Net.ask("Near", near.X, near.Y, near.Z)
	end
	Three.eye(at)
	M.sport.eye:copy(eye)
	Season.YR.k = Look.season - 1
	Core.cover.value = if Look.season == 4 then 1 else 0
	follow() -- a card may have just started something
	if Look.pick and G.mode ~= "hunt" and not G.paused then
		Look.pick = nil
	end
	if boat and G.mode ~= "fish" then
		boat:Destroy()
		boat = nil
	end
	wearing()
	if not G.paused then
		G.t += dt
		G.shake = math.max(0, G.shake - dt * 1.4)
		M.hunt.huntTick(dt)
		M.fair.fairTick(dt)
		M.crew.crewTick(dt)
		M.train.trainTick(dt)
		trains()
		shift(dt)
		M.walk.crowds(dt, if Move.ride then Move.speed else 0)
	end
	M.party.partyTick(dt)
	M.hill.folkTick(dt)
	M.sky.skyTick(dt, eye)
	M.water.seaTick(dt, nil, view, function() end)
	M.golf.golfTick(dt)
	Three.draw(Stage.scene)
	Board.step(dt)
	Skills.step(dt)
	follow()
	slow += dt
	if slow > 0.2 then
		slow = 0
		refresh()
		sending += 1
		if sending > 5 then
			sending = 0
			keep()
		end
	end
end
Arcade.tick = tick

function Arcade.init()
	for _, name in MODES do
		Move.add({
			name = name,
			web = true,
			enter = function()
				Body.web = Stage.fig
				last = Three.real(G.p)
				signature = ""
				Net.ask("Mode", name, G.what())
				Hud.buttons()
			end,
			step = step,
			exit = function()
				Body.web, Body.unseen = nil, false
				Input.bind({})
				if M.sport.SP.on then
					M.sport.finish(false)
				end
				if table.find(MODES, G.mode) and G.mode == Move.mode then -- something else took over
					G.mode = "foot"
				end
			end,
			buttons = buttons,
			moved = function()
				G.p:set(Move.x, Move.y, Move.z)
				G.vel:set(0, 0, 0)
				last = Three.real(G.p)
			end,
		})
	end
	Camera.web = camera
	Camera.look = function(dx, dy)
		if Move.web then
			local c = G.cam
			c.yaw -= dx
			c.pitch = math.clamp(c.pitch + dy, -0.35, 1.35)
			c.free = 2.6
			return true
		end
		return false
	end
	Camera.pinch = function(by)
		G.cam.zoom = math.clamp(G.cam.zoom * by, 0.5, 2.4)
	end
	State.watch(remember)
	Net.hear("Raced", function(id, t)
		G.scored("race_" .. id, t)
	end)
	Menu.bag = Arcade
	Water.onRod = Arcade.rod
end

function Arcade.start()
	local folder = Instance.new("Folder")
	folder.Name = "Spots"
	folder.Parent = workspace
	Arcade.folder = folder
	connect()
	M.walk = require(Web.Games.Walk)
	for _, name in NAMES do -- a few at a time, so the game doesn't stall while they load
		M[name:lower()] = require(Web.Games[name])
		RunService.Heartbeat:Wait()
	end
	Board.setup(M)
	for _, spot in Js.OF(Stage.spots) do
		prompt(spot)
	end
	ProximityPromptService.MaxPromptsVisible = 2
	Arcade.ready = true
	RunService:BindToRenderStep("EWWArcade", Enum.RenderPriority.Camera.Value + 2, tick)
end

return Arcade
