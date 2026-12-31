--!strict
-- The practical half of a licence. The server watches you reach each part of the course; your own device reports knocks
-- and other faults, and it can only ever tell on you.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Places = require(Shared.Data.Places) :: any
local TestList = require(Shared.Data.Tests)
local Games = require(script.Parent.Games)
local Garage = require(script.Parent.Garage)
local Licences = require(script.Parent.Licences)
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Skills = require(script.Parent.Skills)
local Where = require(script.Parent.Where)

local Tests = {}
local SEA, BASE = Config.SEA, Config.BASE
type Run = {
	id: string,
	t: TestList.Test,
	i: number,
	faults: { string },
	began: number,
	stepped: number, -- when the last part was done
	cool: number,
	slow: number,
	zone: number,
	held: number,
	near: number,
	did: string?,
	didAt: number,
}
local runs: { [Player]: Run } = {}

local function clear(player: Player)
	runs[player] = nil
	Games.testing[player] = nil
	player:SetAttribute("Busy", nil)
end

local function finish(player: Player, ok: boolean)
	local run, p = runs[player], PlayerData.get(player)
	if not run or not p then
		return
	end
	clear(player)
	local first = ok and not p.lic[run.id]
	if ok then
		p.lic[run.id] = true
		PlayerData.push(player, "lic")
		if first then
			Skills.gain(player, run.id, 20, "Licence")
		end
	else
		Garage.remove(player)
	end
	Net.tell(player, "Task", { kind = "result", id = run.id, ok = ok, faults = run.faults })
end

local function fault(player: Player, run: Run, why: string)
	table.insert(run.faults, why)
	if #run.faults >= 3 then
		finish(player, false)
	else
		Net.tell(player, "Task", { kind = "fault", faults = run.faults, why = why })
	end
end

local function begin(player: Player, id: string)
	local p, t = PlayerData.get(player), TestList.tests[id]
	local character = player.Character
	if not p or not t or not character or runs[player] or Garage.busy(player) then
		return
	end
	local passed = Licences.passed[player]
	if not p.lic[id] and not (passed and passed[id]) then
		Net.tell(player, "Say", "Pass the written test first.")
		return
	end
	local ride = t.ride
	if ride and Shop.owned(p, ride) < 1 and id == "boat" then
		ride = "sail"
	end
	local tier = if ride then Shop.using(p, ride) else 1
	if ride and tier < 1 then
		return
	end
	player:SetAttribute("Busy", true)
	Garage.remove(player)
	Games.testing[player] = t.gear
	local at = t.start :: { number }
	local y = at[2]
	if y == BASE and t.gear ~= "train" then -- on the ground, wherever that is
		y = Where.ground(at[1], at[3]) or y
	end
	Where.put(player, at[1], y, at[3], at[4])
	if player.Character ~= character then
		clear(player)
		return
	end
	if ride then
		Garage.give(player, ride, tier)
	end
	local now = os.clock()
	runs[player] = { id = id, t = t, i = 1, faults = {}, began = now, stepped = now, cool = now + 1, slow = 0, zone = 0, held = 0, near = math.huge, didAt = 0 }
	Net.tell(player, "Task", { kind = "test", id = id, i = 1 })
end

-- has this part been done?
local function done(player: Player, run: Run, s: TestList.Step, at: Vector3, v: number, dt: number): boolean
	local kind, now = s.kind, os.clock()
	local x, y, z, r = s.x or at.X, s.y or at.Y, s.z or at.Z, s.r or 0
	local d = math.sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2)
	if kind == "gate" then
		return d < r
	elseif kind == "ring" then
		return (at - Vector3.new(x, y, z)).Magnitude < r + 0.6
	elseif kind == "speed" then
		return v >= (s.v or 0)
	elseif kind == "alt" then
		return at.Y - BASE > (s.v or 0)
	elseif kind == "depth" then
		return SEA - at.Y > (s.v or 0)
	elseif kind == "surface" then
		return at.Y > SEA - 1.2
	elseif kind == "safe" then
		local deep = SEA - at.Y
		run.held = if deep > 3.2 and deep < 7 then run.held + dt else 0
		return run.held >= 5
	elseif kind == "land" then
		local strip = Places.strip
		return v < 1.5 and at.Y < BASE + 3.5 and math.abs(at.X - strip.x) < 24 and math.abs(at.Z) < strip.hl + 15
	elseif kind == "station" then
		return run.did == "station" and d < 90 and v < 2
	elseif kind == "do" then
		return run.did == s.key and now - run.stepped > 0.6
	elseif kind == "stop" then
		local slow = if run.t.water then 0.9 else 0.5
		if d < r and v < slow and (not s.up or at.Y > SEA - 1.8) then
			return true
		end
		run.near = math.min(run.near, d)
		if run.near < r + 2 and d > r + 11 then -- drove straight past
			fault(player, run, "Didn’t stop")
			return runs[player] == run
		end
	end
	return false
end

local function step(player: Player, run: Run, dt: number)
	local at, root = Where.at(player), Where.root(player)
	if not at or not root then
		return
	end
	local v, now = root.AssemblyLinearVelocity.Magnitude / Config.SCALE, os.clock()
	local s, t = run.t.steps[run.i], run.t
	if t.ride and now - run.began > 3 then
		local character = player.Character
		local on = character and character:GetAttribute("Ride")
		if on ~= t.ride and not (run.id == "boat" and on == "sail") then
			table.insert(run.faults, "Left the vehicle")
			return finish(player, false)
		end
	end
	if t.limit then
		run.slow = if v * 3.6 > t.limit * 1.1 then run.slow + dt else 0
		if run.slow > 1.6 and now > run.cool then
			run.cool, run.slow = now + 5, 0
			fault(player, run, `Over {t.limit} km/h`)
			if runs[player] ~= run then
				return
			end
		end
	end
	if s.max then
		run.zone = if v * 3.6 > s.max * 1.15 then run.zone + dt else 0
		if run.zone > 1.2 and now > run.cool then
			run.cool, run.zone = now + 5, 0
			fault(player, run, `Over {s.max} km/h in the harbour`)
			if runs[player] ~= run then
				return
			end
		end
	end
	local ok = done(player, run, s, at, v, dt)
	if ok or now - run.didAt > 1.5 then
		run.did = nil
	end
	if ok and runs[player] == run then
		run.i += 1
		run.near, run.held, run.stepped = math.huge, 0, now
		if run.i > #t.steps then
			finish(player, true)
		else
			Net.tell(player, "Task", { kind = "at", i = run.i })
		end
	end
	return
end

function Tests.init()
	Net.on("Practical", function(player, id: unknown)
		local which = Check.key(id, TestList.tests)
		if which then
			begin(player, which)
		end
	end)
	Net.on("Do", function(player, what: unknown, why: unknown)
		local run, key = runs[player], Check.word(what, 12)
		if not run or not key then
			return
		end
		local words = Check.word(why, 60) or "Made a mistake"
		if key == "fail" then
			table.insert(run.faults, words)
			finish(player, false)
		elseif key == "fault" then
			if os.clock() > run.cool then
				run.cool = os.clock() + 2.5
				if words == "Broke the size rule" then -- back to the start for another fish
					run.i = 1
					Net.tell(player, "Task", { kind = "at", i = 1 })
				end
				fault(player, run, words)
			end
		else
			run.did, run.didAt = key, os.clock()
		end
	end)
	Net.on("Quit", function(player)
		if runs[player] then
			clear(player)
			Garage.remove(player)
			Net.tell(player, "Task", nil)
			Net.tell(player, "Say", "Test called off. Take it again whenever you like.")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
	end)
end

function Tests.start()
	PlayerData.onReady(function(player)
		player.CharacterRemoving:Connect(function()
			if runs[player] then
				clear(player)
				Net.tell(player, "Task", nil)
				Net.tell(player, "Say", "You’ll have to start that test again.")
			end
		end)
	end)
	while true do
		local dt = task.wait(0.1)
		for player, run in runs do
			step(player, run, dt)
		end
	end
end

return Tests
