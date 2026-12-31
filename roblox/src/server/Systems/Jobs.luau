--!strict
-- Paid work. Each job is a list of places to reach; the server checks you really got there before it pays.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Goods = require(Shared.Data.Shop) :: any
local JobList = require(Shared.Data.Jobs)
local Fitness = require(Shared.Util.Fitness)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Places = require(Shared.Data.Places) :: any
local Games = require(script.Parent.Games)
local Garage = require(script.Parent.Garage)
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Skills = require(script.Parent.Skills)
local Where = require(script.Parent.Where)

local Jobs = {}
export type Step = { kind: string, x: number, y: number, z: number, r: number, say: string, slow: number?, fare: boolean? }
type Run = {
	id: string,
	steps: { Step },
	i: number,
	began: number,
	limit: number,
	wage: number,
	held: number,
	last: Vector3?,
	warned: boolean,
	knocks: number,
	cool: number,
	extra: number,
	did: number, -- when the train's doors last opened
}
local runs: { [Player]: Run } = {}
local rng = Random.new()
local BASE, SEA = Config.BASE, Config.SEA

local function some(list: { any }, n: number): { any }
	local pool = table.clone(list)
	rng:Shuffle(pool)
	return table.move(pool, 1, math.min(n, #pool), 1, {})
end
local function stop(p: { any }, say: string, r: number, slow: number?, y: number?): Step
	return { kind = "stop", x = p[1], y = y or Where.ground(p[1], p[2]) or BASE, z = p[2], r = r, say = say:gsub("%%", p[3] or ""), slow = slow }
end
local function ring(x: number, y: number, z: number, r: number, say: string): Step
	return { kind = "ring", x = x, y = y, z = z, r = r, say = say }
end

-- how each job is made. `done` is how many times you've finished it.
local STEPS: { [string]: (done: number) -> { Step } } = {
	round = function()
		local out = {}
		for i, d in some(Places.doors, 5) do
			out[i] = stop(d, "Drop the paper at %", 3.4)
		end
		return out
	end,
	courier = function()
		local out = {}
		for i, d in some(Places.doors, 5) do
			out[i] = stop(d, "Deliver to %", 4)
		end
		return out
	end,
	window = function(done)
		local sky = done >= 2
		local spots = if sky then { { -49, 17 }, { -33, 25 }, { -46, 36 }, { -31, 44 }, { -41, 56 } } else { { -56, 11.5 }, { -26, 13 }, { -50, 16.5 }, { -31, 17 }, { -23, 16 } }
		local out = {}
		for i, w in spots do
			out[i] = { kind = "touch", x = w[1], y = w[2], z = if sky then Places.tower.z + 13.05 else 47.15, r = 2.2, say = "Climb to the dirty window" }
		end
		return out
	end,
	taxi = function()
		local pool = table.clone(Places.stops)
		for _, f in Places.far do
			table.insert(pool, f)
		end
		local out = {}
		for i, p in some(pool, 6) do
			out[i] = stop(p, if i % 2 == 1 then "Pick up at %" else "Drop off at %", 7, 3)
			out[i].fare = i % 2 == 1
		end
		return out
	end,
	medic = function()
		local far = some(Places.far, 2)
		return { stop(some(Places.stops, 1)[1], "Collect the medicine at %", 6, 4), stop(far[1], "Rush it to %", 8, 5), stop(far[2], "Now the next one: %", 8, 5) }
	end,
	haul = function()
		local out = {}
		for i, f in some(Places.far, 2) do
			out[i] = stop(f, if i == 1 then "Deliver to %" else "Second load: deliver to %", 11, 3)
		end
		return out
	end,
	mail = function()
		return {
			ring(750, 62, -760, 30, "Fly low over Frozen Lake"),
			ring(912, 62, 335, 30, "Drop over Balloon Meadow"),
			ring(300, 48, 1090, 30, "Drop over the Harbour"),
			{ kind = "land", x = Places.strip.x, y = BASE, z = 0, r = 0, say = "Land on the runway and stop" },
		}
	end,
	pots = function()
		local out = {}
		for i, p in some(Places.pots, 5) do
			out[i] = stop({ p[1], p[2], "the buoy" }, "Stop beside the buoy and haul the pot", 8, 2.5, SEA)
		end
		table.insert(out, stop({ Places.pier.x + 12, 1150, "the pier" }, "Bring the crabs back to %", 9, 2.5, SEA))
		return out
	end,
	salvage = function()
		local out = {}
		for i, c in some(Places.crates, 4) do
			out[i] = { kind = "touch", x = c[1] :: number, y = (Where.ground(c[1], c[2]) or -14) + 0.7, z = c[2] :: number, r = 3.6, say = "Dive down and grab the crate" }
		end
		return out
	end,
	rail = function()
		local out = {}
		for i, name in { "Meadow", "Lakeside", "Airfield Halt", "Town Central" } do
			local at = ({ { 800, 120 }, { 500, -470 }, { -650, -80 }, { 0, 235 } })[i]
			out[i] = { kind = "station", x = at[1], y = 12, z = at[2], r = 90, say = `Stop at {name} and open the doors` }
		end
		return out
	end,
	survey = function()
		local out = {}
		for i, p in some(Places.scans, 4) do
			out[i] = ring(p[1], p[2], p[3], 13, "Scan inside the ring")
		end
		table.insert(out, stop({ 360, 1290, "" }, "Surface in the ring and stop", 12, 2, SEA))
		return out
	end,
}

function Jobs.rank(p: PlayerData.Profile, id: string): number
	return math.min(5, (p.jobs[id] or 0) // 3)
end

local function clear(player: Player)
	runs[player] = nil
	player:SetAttribute("Busy", nil)
	Garage.remove(player)
	Net.tell(player, "Task", nil)
end

local function begin(player: Player, id: string)
	local p, job = PlayerData.get(player), JobList.jobs[id]
	local character = player.Character
	if not p or not character or runs[player] or Garage.busy(player) then
		return
	end
	local tier = 1
	if job.uses then
		tier = Shop.using(p, job.uses)
		if tier < 1 then
			local item = Goods.able[job.uses]
			Net.tell(player, "Say", `This job needs {item.name:lower()}: ${item.models[1].price} in the shop.`)
			return
		end
		local licence = Garage.LICENCE[job.uses]
		if licence and not p.lic[licence] then
			Net.tell(player, "Fetch", "quiz", licence)
			return
		end
	end
	local steps = STEPS[id](p.jobs[id] or 0)
	player:SetAttribute("Busy", true)
	Garage.remove(player)
	local at = job.start
	if id == "window" and (p.jobs.window or 0) >= 2 then
		at = { Places.tower.x, BASE, Places.tower.z + 20, math.pi }
	end
	Where.put(player, at[1], at[2], at[3], at[4])
	if player.Character ~= character then
		player:SetAttribute("Busy", nil)
		return
	end
	if job.ride then
		Garage.give(player, job.uses :: string, tier)
	end
	local far, x, z = 0, at[1], at[3]
	for _, s in steps do
		far += math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2)
		x, z = s.x, s.z
	end
	local bonus = if id == "window" and (p.jobs.window or 0) >= 2 then 1.8 else 1
	local run: Run = {
		id = id,
		steps = steps,
		i = 1,
		began = workspace:GetServerTimeNow(),
		held = 0,
		warned = false,
		knocks = 0,
		cool = 0,
		extra = 0,
		did = -99,
		limit = job.limit or math.floor(far * 1.38 / job.speed + #steps * 7 + 18),
		wage = math.floor(job.base * bonus * (1 + Jobs.rank(p, id) * 0.1) * Fitness.fame(p)),
	}
	runs[player] = run
	Net.tell(player, "Task", { kind = "job", id = id, steps = steps, i = 1, ends = run.began + run.limit, wage = run.wage })
end

local function finish(player: Player, run: Run)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local left = math.clamp(1 - (workspace:GetServerTimeNow() - run.began) / run.limit, 0, 1)
	local late = left <= 0
	local tip = math.floor(run.wage * left * 0.55 * Fitness.charm(p))
	local cut = run.knocks * 3
	local total = math.max(math.floor(run.wage * 0.4), math.floor(run.wage * (if late then 0.7 else 1)) + tip + run.extra - cut)
	local before = Jobs.rank(p, run.id)
	p.jobs[run.id] = (p.jobs[run.id] or 0) + 1
	PlayerData.pay(player, total, JobList.jobs[run.id].name)
	PlayerData.push(player, "jobs")
	local job = JobList.jobs[run.id]
	if job.uses then
		Skills.gain(player, job.uses, 24, job.name)
	end
	Net.tell(
		player,
		"Big",
		`{Num.cash(total)} earned`,
		`{job.name}: {Num.cash(run.wage)}`
			.. (if late then ", cut for being late" elseif tip > 0 then `, {Num.cash(tip)} for speed` else "")
			.. (if run.extra > 0 then `, {Num.cash(run.extra)} extra` else "")
			.. (if cut > 0 then `, {Num.cash(cut)} off for damage` else "")
			.. "."
			.. (if Jobs.rank(p, run.id) > before then " You got a pay rise!" else "")
	)
	clear(player)
end

local WORDS = { car = "car", moto = "saddle", truck = "truck", plane = "plane", boat = "boat", sub = "submarine" }
local THANKS = { "Thanks! Smooth and steady, please.", "Lovely day for it.", "I’m a bit late, sorry.", "Mind the potholes!" }
local function there(player: Player, run: Run, step: Step, dt: number): boolean
	local at, uses = Where.at(player), JobList.jobs[run.id].uses
	if not at then
		return false
	elseif uses and WORDS[uses] and player.Character and player.Character:GetAttribute("Ride") ~= uses then
		return false -- you've left your vehicle somewhere
	end
	local v = if run.last then (at - run.last).Magnitude / dt else 99
	run.last = at
	local flat = math.sqrt((at.X - step.x) ^ 2 + (at.Z - step.z) ^ 2)
	if step.kind == "station" then
		if os.clock() - run.did < 4 and flat < step.r and v < 2 then
			run.did = -99
			return true
		end
		return false
	end
	if step.kind == "land" then
		local strip = Places.strip
		return math.abs(at.X - strip.x) < strip.hw + 6 and math.abs(at.Z) < strip.hl and at.Y < BASE + 3.5 and v < 2
	elseif step.kind == "stop" then
		if flat > step.r or math.abs(at.Y - step.y) > 6 then
			run.held = 0
			return false
		end
		if step.slow then
			run.held = if v < step.slow then run.held + dt else 0
			return run.held > 0.5
		end
		return true
	end
	return (at - Vector3.new(step.x, step.y, step.z)).Magnitude < step.r + 0.6
end

function Jobs.init()
	Net.on("Job", function(player, id: unknown)
		local name = Check.key(id, JobList.jobs)
		if name then
			begin(player, name)
		end
	end)
	Net.on("Quit", function(player)
		if runs[player] then
			clear(player)
			Net.tell(player, "Say", "Job called off. No pay for this one.")
		end
	end)
	Net.on("Do", function(player, what: unknown, off: unknown) -- knocks come out of your pay; a tidy stop adds to it
		local run = runs[player]
		if not run then
			return
		elseif what == "knock" and os.clock() > run.cool then
			run.cool = os.clock() + 2
			run.knocks += 1
			Net.tell(player, "Say", "Careful! That comes out of your pay.")
		elseif what == "station" and run.id == "rail" then
			local d = Check.number(off, 0, 30) or 30
			run.did = os.clock()
			run.extra = math.min(32, run.extra + (if d < 2 then 8 elseif d < 5 then 4 else 0))
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
		Games.testing[player] = nil
	end)
end

function Jobs.start()
	PlayerData.onReady(function(player)
		player.CharacterRemoving:Connect(function()
			if runs[player] then
				clear(player)
				Net.tell(player, "Say", "You’ll have to start that job again.")
			end
		end)
	end)
	while true do
		local dt = task.wait(0.1)
		for player, run in runs do
			if there(player, run, run.steps[run.i], dt) then
				if run.id == "pots" and run.i < #run.steps then
					local n = rng:NextInteger(1, 6)
					run.extra += n * 2
					Net.tell(player, "Say", `{n} {if n == 1 then "crab" else "crabs"} in the pot.`)
				elseif run.steps[run.i].fare then
					Net.tell(player, "Say", THANKS[rng:NextInteger(1, #THANKS)])
				end
				run.i += 1
				run.held = 0
				if run.i > #run.steps then
					finish(player, run)
				else
					Net.tell(player, "Task", { kind = "step", i = run.i })
				end
			end
		end
	end
end

return Jobs
