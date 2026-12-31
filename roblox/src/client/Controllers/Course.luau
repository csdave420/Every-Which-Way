--!nonstrict
-- A practical licence test as you see it: gates, boxes and rings to follow, and the faults you pick up on the way.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local TestList = require(Shared.Data.Tests)
local Arcade = require(script.Parent.Arcade)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Menu = require(script.Parent.Menu)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local Tasks = require(script.Parent.Tasks)
local Ui = require(script.Parent.Ui)
local Work = require(script.Parent.Work)
local Foot = require(script.Parent.Parent.Modes.Foot)
local Web = script.Parent.Parent.Web
local Stage = require(Web.Stage)
local Paper = require(Web.Tests)
local World = require(Web.World)

local Course = {}
local S = Config.SCALE
local G = Stage.G
local AWAY = CFrame.new(0, 9000, 0)
type On = { id: string, t: TestList.Test, i: number, faults: { string }, ready: boolean, off: number, idle: number, at: number, cool: number, hold: number }
local on: On? = nil

----- markers
local gates: { { BasePart } } = {}
local box: { BasePart } = {}
local function build()
	for i = 1, 2 do -- the next gate, and the one after it
		local colour = if i == 1 then Ui.RED else Ui.GREY
		gates[i] = {
			Tasks.piece("Gate", Vector3.new(1, 10, 1), colour),
			Tasks.piece("Gate", Vector3.new(1, 10, 1), colour),
			Tasks.piece("Gate", Vector3.new(26, 2.1, 0.5), if i == 1 then Ui.GOLD else Ui.GREY),
		}
		for _, p in gates[i] do
			p.Transparency = if i == 1 then 0 else 0.45
		end
	end
	for _, size in { Vector3.new(12, 0.3, 0.8), Vector3.new(12, 0.3, 0.8), Vector3.new(0.8, 0.3, 22), Vector3.new(0.8, 0.3, 22) } do
		table.insert(box, Tasks.piece("Bay", size, Ui.GOLD, true))
	end
	table.insert(box, Tasks.piece("Stop", Vector3.new(0.4, 9, 0.4), Ui.DARK))
	local face = Tasks.piece("Stop", Vector3.new(0.4, 3.6, 3.6), Ui.RED);
	(face :: Part).Shape = Enum.PartType.Cylinder
	table.insert(box, face)
end
local function away(set: { BasePart })
	for _, p in set do
		p.CFrame = AWAY
	end
end
local function floor(s: TestList.Step): number
	return s.y or Space.height(s.x :: number, s.z :: number, 60) or World.groundAt(s.x, s.z)
end
local function clearMarks()
	away(gates[1])
	away(gates[2])
	away(box)
	Tasks.hide()
end
local function gate(set: { BasePart }, s: TestList.Step)
	local cf = CFrame.new(s.x :: number * S, floor(s) * S, s.z :: number * S) * CFrame.Angles(0, s.yaw or 0, 0)
	local half = math.max(2.2, (s.r or 5.5) * 0.78) * S
	set[1].CFrame, set[2].CFrame = cf * CFrame.new(-half, 5, 0), cf * CFrame.new(half, 5, 0)
	set[3].Size = Vector3.new(half * 2 + 1.6, 2.1, 0.5)
	set[3].CFrame = cf * CFrame.new(0, 10.5, 0)
end
local function setOut(o: On)
	clearMarks()
	local s, after = o.t.steps[o.i], o.t.steps[o.i + 1]
	if not s then
		return
	end
	if s.kind == "gate" then
		gate(gates[1], s)
	elseif s.kind == "stop" then
		local k = (s.r or 4.5) / 4.5
		local cf = CFrame.new(s.x :: number * S, (floor(s) + 0.06) * S, s.z :: number * S) * CFrame.Angles(0, s.yaw or 0, 0)
		local w, l = 6 * k, 11 * k
		box[1].Size, box[2].Size = Vector3.new(w * 2, 0.3, 0.8), Vector3.new(w * 2, 0.3, 0.8)
		box[3].Size, box[4].Size = Vector3.new(0.8, 0.3, l * 2), Vector3.new(0.8, 0.3, l * 2)
		box[1].CFrame, box[2].CFrame = cf * CFrame.new(0, 0, l), cf * CFrame.new(0, 0, -l)
		box[3].CFrame, box[4].CFrame = cf * CFrame.new(w, 0, 0), cf * CFrame.new(-w, 0, 0)
		box[5].CFrame = cf * CFrame.new(-w - 3, 4.5, l)
		box[6].CFrame = cf * CFrame.new(-w - 3, 9, l) * CFrame.Angles(0, math.pi / 2, 0)
	end
	if after and after.kind == "gate" then
		gate(gates[2], after)
	end
end

----- faults
-- what the games call a mistake, in words. `true` ends the test there and then.
local WHY: { [string]: { any } } = {
	crash = { "Crashed", true },
	fall = { "Fell off", true },
	water = { "Ended up in the water", true },
	air = { "Ran out of air", true },
	missed = { "Missed the station", true },
	hit = { "Hit something" },
	overspeed = { "Over the speed limit" },
	size = { "Broke the size rule" },
	safety = { "Drew with someone in front of you" },
	rig = { "That setup wasn’t right" },
	cord = { "Too far from the water" },
	loud = { "Too loud. Tap Sneak" },
	bends = { "Came up too fast" },
}
function Course.wrong(why: string)
	local o, w = on, WHY[why]
	if not o or not w or not o.ready then
		return
	end
	if w[2] then
		Net.ask("Do", "fail", w[1])
	elseif os.clock() > o.cool then
		o.cool = os.clock() + 2.5
		Net.ask("Do", "fault", w[1])
	end
end
function Course.bump(n: number)
	if n > 1.6 then
		Course.wrong("hit")
	end
end

----- every frame
local function words(s: TestList.Step): string
	return s.say or (if s.kind == "gate" then "Drive through the gate" elseif s.kind == "ring" then "Fly through the ring" else "")
end
local LOOK = { "✗", "·" }
local function step(dt: number)
	local o = on
	if not o then
		return
	end
	local s, t = o.t.steps[o.i], o.t
	local marks = {}
	for i = 1, 3 do
		marks[i] = if o.faults[i] then LOOK[1] else LOOK[2]
	end
	local line = words(s) .. `\nPart {o.i} of {#t.steps}   Faults {table.concat(marks, " ")}`
	if s.kind == "safe" then
		o.hold = if World.SEA - Move.y > 4 and World.SEA - Move.y < 6.2 then o.hold + dt else 0
		line = `{words(s)}\n{math.floor(o.hold)} of 5 seconds`
	end
	Tasks.panel(`{t.name} test`, if t.limit then `{math.floor(Move.speed * 3.6 + 0.5)} km/h` else "", line)
	if s.x and s.z then
		local y = s.y or floor(s)
		if s.kind == "ring" then
			Tasks.mark(s.x, y, s.z, s.r or 8, "ring", "")
		else
			Tasks.mark(s.x, y, s.z, 1.2, "stop", "")
		end
		Tasks.point(s.x, y, s.z)
	else
		Tasks.hide()
	end
	if not o.ready then
		return
	end
	-- leaving the road, or losing what you're on
	if t.ride and (t.limit and not t.water) then
		World.groundAt(Move.x, Move.z, Move.y + 1)
		local k = World.surf.k
		o.off = if k == 1 or k == 2 then 0 else o.off + dt
		if o.off > 1.3 and os.clock() > o.cool then
			o.cool, o.off = os.clock() + 5, 0
			Net.ask("Do", "fault", "Left the road")
		end
	end
	if Move.mode == "tumble" and t.ride then
		Course.wrong(if o.id == "plane" then "crash" else "fall")
		o.ready = false
	elseif Move.mode == "swim" and t.ride then
		Course.wrong("water")
		o.ready = false
	end
	if t.gear == "fish" or t.gear == "hunt" or t.gear == "train" then
		o.idle = if Move.mode ~= t.gear and not G.paused then o.idle + dt else 0
		if o.idle > 1.5 then
			o.ready = false
			Net.ask("Do", "fail", if t.gear == "train" then "Left the train" else "Put the gear away")
		end
	end
	if s.kind == "do" and not G.paused then
		if t.gear == "hunt" then
			G.huntTest(dt, s.key)
		elseif t.gear == "bungee" and G.mode ~= "sport" then
			G.bungeeTest(dt, s.key)
		end
	end
end

local function stop()
	if on then
		local gear = on.t.gear
		on = nil
		Paper.T.on, Paper.T.L = nil, nil
		Foot.testing = false
		clearMarks()
		Tasks.panel(nil)
		Tasks.other = nil
		if gear and Move.web then
			G.equip(nil)
			G.mode = "foot"
			Arcade.follow()
		end
	end
end
local function begin(info: any)
	stop()
	local t = TestList.tests[info.id]
	local o: On = { id = info.id, t = t, i = 1, faults = {}, ready = false, off = 0, idle = 0, at = os.clock(), cool = 0, hold = 0 }
	on = o
	Paper.T.on, Paper.T.L, Paper.T.cool, Paper.T.did = info.id, t, 0, nil
	Tasks.other = step
	Foot.testing = info.id == "dive"
	Hud.say(t.brief)
	setOut(o)
	local at = t.start :: { number }
	local until_ = os.clock() + 4
	repeat -- wait to arrive, and for your vehicle
		RunService.Heartbeat:Wait()
	until on ~= o or os.clock() > until_ or (math.abs(Move.x - at[1]) + math.abs(Move.z - at[3]) < 12 and (not t.ride or Move.ride ~= nil))
	task.wait(0.4)
	if on ~= o then
		return
	end
	if t.gear == "fish" or t.gear == "hunt" then
		Arcade.use(t.gear)
	elseif t.gear == "train" then
		G.mode = "foot"
		Arcade.games.train.take(0)
		Arcade.follow()
	elseif t.gear == "bungee" then
		G.bungeeStart()
	end
	o.ready = true
	setOut(o)
end

function Course.now(): On? -- the test you're on, if any
	return on
end

function Course.init()
	build()
	G.onHit = function(n, why)
		Fx.kick(math.min(0.5, n * 0.05))
		if why == "hit" then
			Course.bump(n)
			Work.knock(n)
		else
			Course.wrong(why)
		end
	end
	G.onDo = function(key)
		if on then
			Paper.T.did = key
			Net.ask("Do", key)
		elseif key == "station" then
			Work.station()
		end
	end
	Move.bumped = function(n)
		Course.bump(n)
		Work.knock(n)
	end
	Net.hear("Task", function(info: any)
		if info == nil then
			stop()
		elseif info.kind == "test" then
			begin(info)
		elseif info.kind == "at" and on then
			on.i, on.hold, on.cool = info.i, 0, os.clock() + 0.6
			Paper.T.did = nil
			Fx.sound("coin")
			setOut(on)
		elseif info.kind == "fault" and on then
			on.faults = info.faults
			Fx.sound("bad")
			Hud.say(`Fault: {info.why}`)
		elseif info.kind == "result" then
			stop()
			Fx.sound(if info.ok then "win" else "bad")
			Menu.result(info.id, info.ok, info.faults)
		end
	end)
end

return Course
