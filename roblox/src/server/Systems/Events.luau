--!strict
-- Races, drift events and trick runs. The server starts the clock, follows you round the course and works out where you
-- came, so a changed game client can't simply announce that it won.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Courses = require(Shared.Data.Courses) :: any
local Goods = require(Shared.Data.Shop) :: any
local List = require(Shared.Util.Events)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local Garage = require(script.Parent.Garage)
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Skills = require(script.Parent.Skills)
local Where = require(script.Parent.Where)

local Events = {}
type Group = { id: string, e: any, host: string, go: number, players: { Player }, done: number } -- friends racing together
type Run = {
	e: List.Event,
	ride: string,
	go: number,
	seed: number,
	rivals: { any },
	s: number,
	lap: number,
	gate: number,
	score: number,
	bankedAt: number,
	letters: { [number]: boolean },
	cash: { [number]: boolean },
	top: number,
	over: boolean,
	judged: boolean,
	missed: number,
	crates: { [number]: boolean },
	bails: number,
	bailing: boolean,
	group: Group?,
}
local PLACE = { "1st", "2nd", "3rd", "4th", "5th", "6th" }
local runs: { [Player]: Run } = {}
local groups: { [string]: Group } = {}
local poled: { [Player]: number } = {}
local posts: { [string]: boolean } = {} -- where each gate and pole stands
for _, set in { Courses.slalom.gates, Courses.slalom.poles } do
	for _, q in set do
		posts[`{math.floor(q[1] + 0.5)},{math.floor(q[if #q > 2 then 3 else 2] + 0.5)}`] = true
	end
end
local COUNTDOWN = 4.5
local now = function(): number
	return workspace:GetServerTimeNow()
end

function Events.running(player: Player): boolean
	return runs[player] ~= nil
end

local function stop(player: Player, keepRide: boolean?)
	runs[player] = nil
	player:SetAttribute("Busy", nil)
	if not keepRide then
		Garage.remove(player)
	end
	Net.tell(player, "Task", nil)
end

-- a goal on a trick run: paid the first time
local function goal(player: Player, run: Run, id: string)
	local p, list = PlayerData.get(player), List.goals[run.e.id]
	if not p or not list then
		return
	end
	for _, g in list do
		local key = `{run.e.id}_{id}`
		if g[1] == id and not p.won[key] then
			p.won[key] = true
			PlayerData.pay(player, g[3], "Goal")
			local all = true
			for _, o in list do
				all = all and p.won[`{run.e.id}_{o[1]}`] == true
			end
			if all then
				PlayerData.pay(player, 400, run.e.name)
				Net.tell(player, "Big", "Every goal done", "$400 and a lot of respect.")
			else
				Net.tell(player, "Big", "Goal!", `{g[2]}. {Num.cash(g[3])} earned.`)
			end
			PlayerData.push(player, "won")
		end
	end
end

local function reward(player: Player, run: Run, mark: number?, title: string, detail: string)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local e = run.e
	local pay = 0
	if mark then
		local key = e.id .. "_" .. mark
		local first = not p.won[key]
		pay = e.marks[mark][2]
		if not first then
			pay = math.max(5, pay * 0.35) -- the full prize once; a smaller one every time after
		end
		for m = mark, #e.marks do -- a gold counts as the silver and bronze too
			p.won[e.id .. "_" .. m] = true
		end
		PlayerData.push(player, "won")
		PlayerData.pay(player, pay, e.name)
	end
	if run.ride ~= "foot" or e.skill then
		Skills.gain(player, e.skill or run.ride, if mark == 1 then 40 elseif mark then 25 else 10, e.name)
	end
	Net.tell(player, "Big", title, detail .. (if pay > 0 then ` {Num.cash(pay)} earned.` else ""))
end

local function finish(player: Player, run: Run)
	if run.over then
		return
	end
	run.over = true
	local e, t = run.e, now() - run.go + run.missed * 2
	if e.kind == "drift" or e.kind == "tricks" then -- a moment for the last combo to arrive
		Net.tell(player, "Task", { kind = "bank" })
		task.wait(1.2)
	end
	run.judged = true
	if e.kind == "clock" then
		local mark = nil
		for m = #e.marks, 1, -1 do
			if t <= e.marks[m][1] then
				mark = m
			end
		end
		local record = PlayerData.best(player, e.id, math.floor(t * 100) / 100, true)
		Net.tell(player, "Raced", e.id, math.floor(t * 10) / 10)
		local group = run.group
		if group and #group.players > 1 then -- against friends: paid by place
			group.done += 1
			local place = group.done
			local pay = ({ 30, 18, 10 })[place] or 5
			PlayerData.count(player, if place == 1 then "wins" else "races")
			PlayerData.pay(player, pay, e.name)
			for _, other in group.players do
				if other ~= player and other.Parent then
					Net.tell(other, "Say", `{player.DisplayName} finished {PLACE[place] or place .. "th"} in {Num.clock(t)}.`)
				end
			end
			mark = nil
			reward(player, run, nil, `{PLACE[place] or place .. "th"} place`, `{e.name} in {Num.clock(t)}. {Num.cash(pay)} earned.`)
		else
			reward(
				player,
				run,
				mark,
				Num.clock(t),
				(if mark then ({ "Gold", "Silver", "Bronze" })[mark] .. " time. " else "")
					.. (if record then "Your best yet." else e.name .. ".")
					.. (if run.missed > 0 then ` {run.missed} missed.` else "")
			)
		end
	elseif e.kind == "street" or e.kind == "slope" then
		local place = 1
		for _, r in run.rivals do
			if r.time < t then
				place += 1
			end
		end
		PlayerData.best(player, if e.kind == "slope" then e.id:sub(1, -2) else e.id, math.floor(t * 100) / 100, true)
		PlayerData.count(player, if place == 1 then "wins" else "races")
		reward(player, run, if place <= 3 then place else nil, `{PLACE[place]} place`, `{e.name} in {Num.clock(t)}.`)
	else
		local mark = nil
		for m = #e.marks, 1, -1 do
			if run.score >= e.marks[m][1] then
				mark = m
			end
		end
		local record = PlayerData.best(player, e.id, run.score)
		if e.kind == "tricks" and run.bails == 0 then
			goal(player, run, "clean")
		end
		reward(player, run, mark, Num.comma(run.score) .. " points", if record then "Your best yet." elseif mark then e.name .. "." else `{Num.comma(e.marks[#e.marks][1])} earns a prize.`)
	end
	task.delay(2.5, function()
		if runs[player] == run then
			stop(player)
		end
	end)
end

local function start(player: Player, id: string, want: string?, group: Group?)
	local e, p = List.byId[id], PlayerData.get(player)
	local character = player.Character
	if not e or not p or not character or not character.PrimaryPart or runs[player] or Garage.busy(player) then
		return
	end
	if e.after and not p.won[e.after .. "_1"] then
		Net.tell(player, "Say", "Win the one before it first.")
		return
	end
	if e.skill and Shop.owned(p, e.skill) < 1 then
		Net.tell(player, "Say", `You need {Goods.able[e.skill].name:lower()} for this. See Shop in the menu.`)
		return
	end
	local ride, tier = "foot", 1
	if e.rides[1] ~= "foot" then
		local best = 0
		for _, r in e.rides do
			local t = Shop.using(p, r)
			if t > 0 and (best == 0 or r == want or (want == nil and r == p.opt.last)) then
				ride, best = r, t
			end
		end
		if best == 0 then
			local names = {}
			for i, r in e.rides do
				names[i] = "a " .. Goods.able[r].name:lower()
			end
			Net.tell(player, "Say", `You need {table.concat(names, " or "):gsub("a skis", "skis")} for this. See Shop in the menu.`)
			return
		end
		tier = best
		local licence = Garage.LICENCE[ride]
		if licence and not p.lic[licence] then
			Net.tell(player, "Fetch", "quiz", licence)
			return
		end
	end
	player:SetAttribute("Busy", true)
	Garage.remove(player)
	local slot = if group then #group.players else 0
	if group then
		table.insert(group.players, player)
	end
	local aside = (if slot % 2 == 1 then -1 else 1) * math.ceil(slot / 2) * (if ride == "car" then 3.4 else 1.7) -- friends line up side by side
	Where.put(player, e.start[1] + math.cos(e.start[4]) * aside, e.start[2], e.start[3] - math.sin(e.start[4]) * aside, e.start[4])
	if player.Character ~= character then
		player:SetAttribute("Busy", nil)
		return
	end
	if ride ~= "foot" then
		Garage.give(player, ride, tier)
	end
	local seed = math.random(1, 1e6)
	local run: Run = {
		e = e,
		ride = ride,
		go = if group then group.go else now() + COUNTDOWN,
		seed = seed,
		rivals = List.rivals(e, seed),
		s = 0,
		lap = 1,
		gate = 1,
		score = 0,
		bankedAt = now() + COUNTDOWN,
		letters = {},
		cash = {},
		top = 0,
		over = false,
		judged = false,
		missed = 0,
		crates = {},
		bails = 0,
		bailing = false,
		group = group,
	}
	runs[player] = run
	Net.tell(player, "Task", { kind = "event", id = id, go = run.go, seed = seed, ride = ride, friends = group ~= nil })
end

-- a trick combo or a finished drift. Scores come from the player's device, so they're held to what's possible in the time.
local function score(player: Player, run: Run, points: number, most: number)
	local t = now()
	if run.judged or t < run.go then
		return
	end
	local fair = math.min(points, most * (t - run.bankedAt + 1.5))
	run.bankedAt = t
	run.score += math.floor(fair)
	if run.e.kind == "tricks" and run.e.data.combo and fair >= run.e.data.combo then
		goal(player, run, "combo")
	end
	run.top = math.max(run.top, fair)
	Net.tell(player, "Task", { kind = "score", score = run.score })
end

local function pickups(player: Player, run: Run, at: Vector3)
	local d = run.e.data
	for i, w in d.word do
		if not run.letters[i] and (Vector3.new(w[1], w[2] - 1, w[3]) - at).Magnitude < 3.4 then
			run.letters[i] = true
			local n = 0
			for _ in run.letters do
				n += 1
			end
			run.score += 500
			Net.tell(player, "Task", { kind = "score", score = run.score, letter = i })
			if n == #d.word then
				run.score += 5000
				Net.tell(player, "Task", { kind = "score", score = run.score })
				goal(player, run, "word")
			end
		end
	end
	for i, c in d.crates or {} do
		if not run.crates[i] and math.sqrt((c[1] - at.X) ^ 2 + (c[3] - at.Z) ^ 2) < 2 and math.abs(at.Y - 1 - c[2]) < 2.2 then
			run.crates[i] = true
			local n = 0
			for _ in run.crates do
				n += 1
			end
			run.score += 250
			Net.tell(player, "Task", { kind = "score", score = run.score, crate = i, crates = n })
			if n == #d.crates then
				goal(player, run, "crates")
			end
		end
	end
	if d.wheel and (Vector3.new(d.wheel[1], d.wheel[2], d.wheel[3]) - at).Magnitude < 2.6 then
		local p = PlayerData.get(player)
		if p and not p.won[run.e.id .. "_wheel"] then
			Net.tell(player, "Task", { kind = "score", score = run.score, wheel = true })
			goal(player, run, "wheel")
		end
	end
	for i, c in d.cash do
		if not run.cash[i] and (Vector3.new(c[1], c[2] - 1, c[3]) - at).Magnitude < 3 then
			run.cash[i] = true
			PlayerData.pay(player, 2)
			Net.tell(player, "Task", { kind = "score", score = run.score, cash = i })
		end
	end
end

local function follow(player: Player, run: Run, dt: number)
	local e, t = run.e, now() - run.go
	if t > e.limit then
		if e.kind == "tricks" then
			task.spawn(finish, player, run)
		else
			Net.tell(player, "Say", "Out of time.")
			stop(player)
		end
		return
	end
	local at = Where.at(player)
	if not at or t < 0 then
		return
	end
	if e.kind == "tricks" then
		local tumbling = player.Character and player.Character:GetAttribute("Mode") == "tumble"
		if tumbling and not run.bailing then
			run.bails += 1
		end
		run.bailing = tumbling == true
		if e.data.word then
			pickups(player, run, at)
		end
		if e.path and e.path:near(at.X, at.Z) > e.path.len - 12 then
			task.spawn(finish, player, run)
		end
	elseif e.id == "slalom" then
		local g = e.data.gates[run.gate]
		local dx, dz = at.X - g[1], at.Z - g[3]
		local along, across = dx * g[4] + dz * g[5], math.abs(dx * g[5] - dz * g[4])
		if along >= 0 and along < 30 then
			local made = across < (if g[6] == 1 then 14 else 3.9)
			if not made then
				run.missed += 1
			end
			run.gate += 1
			if run.gate > #e.data.gates then
				task.spawn(finish, player, run)
			else
				Net.tell(player, "Task", { kind = "gate", gate = run.gate, missed = not made })
			end
		end
	elseif e.gates then
		local g = e.gates[run.gate]
		local near = math.sqrt((at.X - g[1]) ^ 2 + (at.Z - g[3]) ^ 2)
		if near < g[4] + 1.5 and math.abs(at.Y - g[2]) < 14 then
			run.gate += 1
			if run.gate > #e.gates then
				finish(player, run)
			else
				Net.tell(player, "Task", { kind = "gate", gate = run.gate })
			end
		end
	elseif e.path then
		local s, off = e.path:near(at.X, at.Z, run.s, 70) -- only the stretch around you counts, so no short cuts across the map
		if off < e.width and s > run.s then
			run.s = s
		end
		if run.s > e.path.len - 5 then
			if run.lap >= e.laps then
				task.spawn(finish, player, run)
			else
				run.lap += 1
				run.s = 0
				Net.tell(player, "Task", { kind = "lap", lap = run.lap })
			end
		end
	end
end

function Events.init()
	Net.on("Race", function(player, id: unknown, want: unknown)
		local name = Check.key(id, List.byId)
		if name and want == "friends" and List.byId[name].kind == "clock" then
			local group: Group = { id = tostring(math.random(1, 1e9)), e = List.byId[name], host = player.DisplayName, go = now() + 14, players = {}, done = 0 }
			start(player, name, nil, group)
			if runs[player] and runs[player].group == group then
				groups[group.id] = group
				for _, other in Players:GetPlayers() do
					if other ~= player and not Garage.busy(other) then
						Net.tell(other, "Invite", group.id, group.host, group.e.name, 12)
					end
				end
				Net.tell(player, "Say", `Waiting for friends to join. {group.e.name} starts soon.`)
				task.delay(12, function()
					groups[group.id] = nil
				end)
			end
			return
		end
		if name then
			start(player, name, Check.key(want, Goods.able))
		end
	end)
	Net.on("Join", function(player, which: unknown)
		local key = Check.key(which, groups)
		if key then
			start(player, groups[key].e.id, nil, groups[key])
		end
	end)
	-- goals your own device can see happen, on a run that's going
	Net.on("Goal", function(player, what: unknown)
		local run = runs[player]
		if run and run.e.kind == "tricks" and not run.over and now() - run.go > 4 and (what == "gap" or what == "grind" or what == "special") then
			goal(player, run, what)
		end
	end)
	-- gates and poles on the ski hill pay a little experience on every run, race or no race
	Net.on("Gate", function(player, x: unknown, z: unknown, what: unknown, tight: unknown)
		local at, character = Where.at(player), player.Character
		local ride = character and character:GetAttribute("Ride")
		local px, pz = Check.number(x, -1600, 1600), Check.number(z, -1600, 1600)
		if not at or not px or not pz or (ride ~= "ski" and ride ~= "board" and ride ~= "sled") or os.clock() - (poled[player] or 0) < 0.35 then
			return
		end
		if (at.X - px) ^ 2 + (at.Z - pz) ^ 2 > 25 ^ 2 or not posts[`{math.floor(px + 0.5)},{math.floor(pz + 0.5)}`] then
			return
		end
		poled[player] = os.clock()
		if what == "pole" then
			Skills.gain(player, ride, if tight == true then 2 else 1, if tight == true then "Tight turn!" else "Around the pole!")
		else
			local n = Check.whole(tight, 1, 200) or 1
			Skills.gain(player, ride, if n > 2 then 2 else 1, if n > 1 then `Gate! {n} in a row` else "Gate!")
		end
	end)
	Net.on("Quit", function(player)
		if runs[player] and not runs[player].over then
			stop(player)
			Net.tell(player, "Say", "Race called off.")
		end
	end)
	Net.on("Trick", function(player, points: unknown, count: unknown)
		local p, character = PlayerData.get(player), player.Character
		local n, k = Check.number(points, 1, 2e6), Check.whole(count, 1, 400)
		local ride = character and character:GetAttribute("Ride")
		if not p or not n or not k or type(ride) ~= "string" then
			return
		end
		Skills.gain(player, ride, math.min(n / 90, 45), "Combo")
		PlayerData.count(player, "combos")
		PlayerData.best(player, "combo_" .. ride, math.min(math.floor(n), 400000))
		local run = runs[player]
		if run and run.e.kind == "tricks" then
			score(player, run, n, 6000)
		end
	end)
	Net.on("Drift", function(player, points: unknown)
		local character = player.Character
		local n = Check.number(points, 1, 3e6)
		if not n or not character or character:GetAttribute("Ride") ~= "car" then
			return
		end
		Skills.gain(player, "car", math.min(40, n / 140), "Drift")
		PlayerData.best(player, "drift", math.min(math.floor(n), 600000))
		local run = runs[player]
		if run and run.e.kind == "drift" then
			score(player, run, n, 5000)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		runs[player], poled[player] = nil, nil
	end)
end

function Events.start()
	PlayerData.onReady(function(player)
		player.CharacterRemoving:Connect(function()
			if runs[player] then
				stop(player)
			end
		end)
	end)
	while true do
		local dt = task.wait(1 / 15)
		for player, run in runs do
			if not run.over then
				follow(player, run, dt)
			end
		end
	end
end

return Events
