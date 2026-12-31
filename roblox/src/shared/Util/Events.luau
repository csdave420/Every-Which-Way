--!strict
-- Every race, run and drift event as one list, with its course and its rivals, built the same way on both sides.
local Courses = require(script.Parent.Parent.Data.Courses) :: any
local Path = require(script.Parent.Path)
local Rival = require(script.Parent.Rival)

local Events = {}

export type Event = {
	id: string,
	kind: string, -- "clock", "street", "slope", "drift", "tricks"
	name: string,
	text: string,
	rides: { string }, -- what you may use; "foot" means none
	licence: string?,
	skill: string?, -- something you have to be able to do first
	path: Path.Path?,
	gates: { { number } }?, -- clock races go through gates in order
	laps: number,
	width: number, -- how far from the line still counts, in metres
	start: { number }, -- x, y, z, heading
	limit: number, -- seconds before it's called off
	marks: { { number } }, -- { score or seconds, dollars } from hardest to easiest, or by place
	after: string?, -- the event you have to win first
	data: any,
}

local list: { Event } = {}
local byId: { [string]: Event } = {}
local function add(e: Event)
	table.insert(list, e)
	byId[e.id] = e
end

for _, k in { "dash", "town", "ring", "ski" } do
	local c = Courses.clock[k]
	local y = c.gates[1][2]
	add({
		id = k,
		kind = "clock",
		name = c.name,
		text = c.text,
		rides = { if c.how == "foot" then "foot" else c.how },
		licence = c.need,
		gates = c.gates,
		laps = 1,
		width = 0,
		start = { c.start[1], if k == "ski" then 128 else y, c.start[2], c.start[3] },
		limit = 300,
		marks = c.medals,
		data = c,
	})
end

do -- the slalom: between each pair of poles, two seconds added for every one you miss
	local c = Courses.slalom
	add({
		id = "slalom",
		kind = "clock",
		name = "Slalom",
		text = "Pass between each pair of poles. Two seconds are added for every gate you miss.",
		rides = { "ski", "board", "sled" },
		laps = 1,
		width = 0,
		start = c.start,
		limit = 180,
		marks = { { 25, 150 }, { 30, 100 }, { 40, 50 } },
		data = c,
	})
	add({
		id = "swim",
		kind = "clock",
		name = "100 m swim",
		text = "From the beach dock to the red float, touch it, and come back.",
		rides = { "foot" },
		skill = "swim",
		gates = { { -56.4, 2, 1137.5, 0.6 }, { -8.2, 2, 1137.5, 0.6 } },
		laps = 1,
		width = 0,
		start = { -6.3, 3.4, 1137.5, -math.pi / 2 },
		limit = 240,
		marks = { { 28, 100 }, { 38, 60 }, { 56, 30 } },
		data = c,
	})
end

local TOPS = { { 28, 6.4, 0.9 }, { 33, 7.4, 0.97 }, { 43, 8.2, 1.02 }, { 50, 9.4, 1.1 }, { 51, 9.8, 1.1 } } -- each street race's top speed, pull and nerve
for i, c in Courses.street do
	local path = Path.new(c.P)
	local at, yaw = path:at(4)
	add({
		id = "street" .. i,
		kind = "street",
		name = c.name,
		text = c.text,
		rides = { "car", "moto" },
		licence = "ride",
		path = path,
		laps = c.laps,
		width = 15,
		start = { at.X, at.Y, at.Z, yaw },
		limit = 420,
		marks = { { 1, c.pay }, { 2, c.pay * 0.4 }, { 3, c.pay * 0.2 } },
		after = if i > 1 then "street" .. (i - 1) else nil,
		data = { boss = c.boss, top = TOPS[i] },
	})
end

for _, k in { "blue", "thunder" } do
	local c = Courses.slope[k]
	local path = Path.new(c.P)
	local at, yaw = path:at(5)
	for cup = 1, 3 do
		local pay = ({ 40, 90, 200 })[cup] * (if k == "thunder" then 1.3 else 1)
		add({
			id = k .. cup,
			kind = "slope",
			name = c.name .. ": " .. ({ "Bronze", "Silver", "Gold" })[cup] .. " Cup",
			text = c.text,
			rides = { "ski", "board" },
			path = path,
			laps = 1,
			width = 26,
			start = { at.X, at.Y, at.Z, yaw },
			limit = 240,
			marks = { { 1, pay }, { 2, pay * 0.4 }, { 3, pay * 0.2 } },
			after = if cup > 1 then k .. (cup - 1) else nil,
			data = { speed = if k == "thunder" then ({ 15.6, 19, 23.4 })[cup] else c.speeds[cup], pads = c.pads, orbs = c.orbs, rings = c.rings },
		})
	end
end

for _, c in Courses.drift do
	local path = Path.new(c.P)
	local at, yaw = path:at(3)
	add({
		id = "drift_" .. c.id,
		kind = "drift",
		name = c.name,
		text = c.text,
		rides = { "car" },
		licence = "car",
		path = path,
		laps = c.laps,
		width = c.w + 3,
		start = { at.X, at.Y, at.Z, yaw },
		limit = 240,
		marks = { { c.marks[3][1], c.marks[3][3] }, { c.marks[2][1], c.marks[2][3] }, { c.marks[1][1], c.marks[1][3] } },
		data = c,
	})
end

for _, k in { "yard", "dirt" } do
	local c = Courses.parks[k]
	add({
		id = "run_" .. k,
		kind = "tricks",
		name = c.name .. ": trick run",
		text = "Two minutes to score as much as you can.",
		rides = c.gear,
		laps = 1,
		width = 0,
		start = c.start,
		limit = 120,
		marks = { { c.marks[3], 200 }, { c.marks[2], 90 }, { c.marks[1], 40 } },
		data = c,
	})
end
do
	local c = Courses.slope.park
	local path = Path.new(c.P)
	local at, yaw = path:at(4)
	add({
		id = "run_park",
		kind = "tricks",
		name = "Snow Park: trick run",
		text = c.text,
		rides = { "ski", "board" },
		path = path,
		laps = 1,
		width = 40,
		start = { at.X, at.Y, at.Z, yaw },
		limit = 120,
		marks = { { c.marks[3], 200 }, { c.marks[2], 90 }, { c.marks[1], 40 } },
		data = { word = {}, cash = {}, pads = c.pads, orbs = c.orbs, rings = c.rings },
	})
end

-- things to do on a trick run, each paid once: { id, what to do, dollars }
Events.goals = {} :: { [string]: { { any } } }
local function commas(n: number): string
	return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end
for _, k in { "yard", "dirt" } do
	local c = Courses.parks[k]
	Events.goals["run_" .. k] = {
		{ "word", "Collect T-R-I-C-K", 50 },
		{ "crates", "Smash 5 crates", 40 },
		{ "wheel", "Find the golden wheel", 70 },
		{ "combo", `A {commas(c.combo)} point combo`, 80 },
		{ "gap", `Land the “{c.gaps[#c.gaps].name}” gap`, 50 },
		if c.grind > 0 then { "grind", `Grind {c.grind} m in one run`, 50 } else { "clean", "A full run without a bail", 60 },
		{ "special", "Land a special", 60 },
	}
end

Events.list = list
Events.byId = byId

local STREET = { "Nell", "Ozzie", "Duke" }
local SNOW = { "Juno", "Kai", "Bram", "Tess", "Olly" }

function Events.rivals(e: Event, seed: number): { Rival.Rival }
	local out = {}
	local path = e.path
	if not path then
		return out
	end
	if e.kind == "street" then
		local top, pull, nerve = unpack(e.data.top)
		for i = 1, 3 do
			local boss = i == 3
			out[i] = Rival.plan(path, e.laps, if boss then e.data.boss else STREET[i], (i - 2) * 2.6, top * (0.9 + i * 0.035), pull * (0.92 + i * 0.03), 13, nerve * (0.94 + i * 0.03), seed + i)
		end
	elseif e.kind == "slope" then
		for i = 1, 5 do
			out[i] = Rival.plan(path, 1, SNOW[i], (i - 3) * 2.4, e.data.speed * (0.84 + i * 0.034), 5, 22, 1, seed + i)
		end
	end
	return out
end

return Events
