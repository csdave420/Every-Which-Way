--!strict
-- A copy of your save, kept up to date by the server. Nothing here can be changed by the player; it's only for showing.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Fitness = require(Shared.Util.Fitness)
local Net = require(Shared.Net)
local Progress = require(Shared.Util.Progress)
local Rides = require(Shared.Data.Rides) :: any

local State = {}
State.player = Players.LocalPlayer
State.p = {
	money = 0,
	own = {},
	model = {},
	xp = {},
	tree = {},
	lic = {},
	jobs = {},
	best = {},
	won = {},
	stat = {},
	loot = {},
	log = {},
	bag = {},
	fit = {},
	paint = {},
	opt = { pace = "Normal", invert = true },
} :: any
State.ready = false
State.saving = true
State.busy = false

local watchers: { (string?) -> () } = {}
function State.watch(fn: (string?) -> ())
	table.insert(watchers, fn)
end
local function changed(key: string?)
	for _, fn in watchers do
		task.spawn(fn, key)
	end
end

function State.has(id: string, skill: string): boolean
	return Progress.has(State.p, id, skill)
end

-- a number that depends on a skill
function State.k(id: string, skill: string, yes: number, no: number?): number
	return if Progress.has(State.p, id, skill) then yes else no or 1
end

function State.owns(id: string): boolean
	local o = State.p.own
	return o[id .. "1"] == true or o[id .. "2"] == true or o[id .. "3"] == true
end

function State.tier(id: string): number
	local o, t = State.p.own, State.p.model[id]
	if t and o[id .. t] then
		return t
	end
	return if o[id .. "3"] then 3 elseif o[id .. "2"] then 2 elseif o[id .. "1"] then 1 else 0
end

function State.staminaMax(): number
	local n = 1 + State.k("climb", "sta1", 1, 0) + State.k("climb", "sta2", 1, 0) + State.k("climb", "sta3", 1, 0)
	local pep = State.player:GetAttribute("Pep")
	return Config.STAMINA[n] * Fitness.lungs(State.p)
		+ 50 * (State.k("swim", "sta1", 1, 0) + State.k("swim", "sta2", 1, 0))
		+ (if type(pep) == "number" and pep > workspace:GetServerTimeNow() then 15 else 0)
end

-- a ride's numbers, adjusted for which model you have. Kept, so nothing new is made each frame.
local memo: { [string]: any } = {}
function State.spec(kind: string, id: string, tier: number): any
	local key = kind .. id .. tier
	local s = memo[key]
	if not s then
		s = table.clone(Rides[kind][id])
		for k, by in (Rides.tiers[id] or Rides.tiers[kind])[tier] or {} do
			if type(s[k]) == "number" then
				s[k] *= by
			end
		end
		memo[key] = s
	end
	return s
end

function State.init()
	Net.hear("State", function(p, saving)
		State.p = p
		State.ready = true
		if saving ~= nil then
			State.saving = saving
		end
		changed(nil)
	end)
	Net.hear("Part", function(key, value)
		State.p[key] = value
		changed(key)
	end)
	Net.hear("Cash", function(money, amount, why)
		State.p.money = money
		changed("money")
	end)
	Net.hear("Xp", function(id, total)
		State.p.xp[id] = total
		changed("xp")
	end)
	State.player:GetAttributeChangedSignal("Busy"):Connect(function()
		State.busy = State.player:GetAttribute("Busy") == true
		changed("busy")
	end)
end

function State.start()
	Net.ask("Ready")
end

return State
