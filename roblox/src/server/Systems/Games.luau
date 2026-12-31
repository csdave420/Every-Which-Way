--!strict
-- The server's side of the sports, golf, archery, hunting, fishing, bungee, kites and Comet Park. The games run on each
-- player's own device; this decides who may play, and keeps what they earn within what the games can really pay.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Goods = require(Shared.Data.Shop) :: any
local JobList = require(Shared.Data.Jobs)
local Net = require(Shared.Net)
local Trees = require(Shared.Data.Trees) :: any
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Skills = require(script.Parent.Skills)

local Games = {}
-- each game: the most one prize can be, the least time between prizes in seconds, how fast experience can come, and a licence
type Rule = { cash: number, every: number, xp: number, licence: string? }
local RULES: { [string]: Rule } = {
	soccer = { cash = 120, every = 40, xp = 0.7 },
	hoops = { cash = 90, every = 35, xp = 0.7 },
	football = { cash = 120, every = 25, xp = 0.7 },
	baseball = { cash = 90, every = 30, xp = 0.7 },
	disc = { cash = 160, every = 20, xp = 0.8 },
	golf = { cash = 160, every = 60, xp = 0.7 },
	putt = { cash = 110, every = 40, xp = 0.7 },
	archery = { cash = 90, every = 25, xp = 0.7 },
	hunt = { cash = 220, every = 6, xp = 0.8, licence = "hunt" },
	fair = { cash = 0, every = 60, xp = 0.6 },
	bungee = { cash = 60, every = 15, xp = 0.7 },
	fish = { cash = 160, every = 4, xp = 0.8, licence = "fish" },
	kite = { cash = 0, every = 60, xp = 0.75 },
	bunch = { cash = 0, every = 60, xp = 0.5 },
	train = { cash = 0, every = 60, xp = 1.1, licence = "train" },
}
Games.RULES = RULES
type Play = { id: string, since: number, paid: number, xp: number, xpAt: number }
local plays: { [Player]: Play } = {}
Games.testing = {} :: { [Player]: string } -- a practical test lends you what it needs

-- may this player play? Says why not.
function Games.may(player: Player, id: string): boolean
	local p, rule = PlayerData.get(player), RULES[id]
	if not p or not rule then
		return false
	end
	if Games.testing[player] == id then
		return true
	end
	if Goods.able[id] and Shop.owned(p, id) < 1 then
		return false
	end
	return rule.licence == nil or p.lic[rule.licence] == true
end

function Games.enter(player: Player, id: string?): boolean
	if not id then
		plays[player] = nil
		return true
	end
	if not Games.may(player, id) then
		return false
	end
	local now = os.clock()
	local old = plays[player]
	if old and old.id == id then
		return true
	end
	plays[player] = { id = id, since = now, paid = now - RULES[id].every + 5, xp = if old then math.min(old.xp, 40) else 40, xpAt = now }
	return true
end

----- records and counts the games keep: the highest value that's possible, or for times and golf scores the lowest
local BEST: { [string]: number } = {
	fetch = 260,
	toss = 260,
	threes = 30,
	threesM = 25,
	drill = 70,
	fieldgoal = 70,
	homer = 220,
	derby = 10,
	drive = 340,
	arrow = 320,
	arch12 = 120,
	arch3d = 176,
	bumper = 200,
	cans = 60,
	mole = 90,
	bungDrop = 400,
	bung_bridge = 100,
	bung_sky = 100,
	bung_gorge = 100,
	bung_crane = 100,
	bung_tower = 100,
	bung_own = 100,
	hang = 20000,
	kite = 400,
}
local LEAST: { [string]: number } = { golf9 = 18, golf3 = 6, putt9 = 9, disc9 = 9 }
-- the most each count can go up by at once
local COUNT: { [string]: number } = {
	goals = 12,
	wins = 1,
	tds = 9,
	homers = 10,
	aces = 1,
	bows = 1,
	hunts = 1,
	poach = 3,
	tix = 14,
	comet = 1,
	brass = 5,
	welcome = 1,
	bungee = 1,
	touch = 1,
	warn = 3,
	riders = 40,
}
local PARK = { "fop", "ftick", "fsnack", "fmech", "fclean", "fmasc", "dogs" }
local PROMOTED = { 3, 8, 15, 25 } -- shifts worked for each step up at Comet Park, worth $50 more each time
local PRIZES: { [string]: number } = {} -- filled from the shared list
for id, prize in JobList.prizes do
	PRIZES[id] = prize
end

local function keep(player: Player, p: any, kind: string, key: unknown, a: unknown, b: unknown)
	if kind == "best" then
		if type(key) ~= "string" then
			return
		end
		if BEST[key] then
			local v = Check.number(a, 0, BEST[key])
			if v then
				PlayerData.best(player, key, v)
			end
		elseif LEAST[key] then
			local v = Check.number(a, LEAST[key], 200)
			if v then
				PlayerData.best(player, key, v, true)
			end
		end
	elseif kind == "stat" then
		local id = Check.key(key, COUNT)
		local v = Check.whole(a, 1, if id then COUNT[id] else 1)
		if key == "fairRank" then
			local n = 0
			for _, job in PARK do
				n += p.jobs[job] or 0
			end
			local rank = p.stat.fairRank or 0
			if PROMOTED[rank + 1] and n >= PROMOTED[rank + 1] then
				p.stat.fairRank = rank + 1
				PlayerData.pay(player, (rank + 1) * 50, "Promotion")
			end
		elseif id and v then
			PlayerData.count(player, id, v)
		end
	elseif kind == "log" then
		local id, cm, kg = Check.word(key, 14), Check.number(a, 0, 1200), Check.number(b, 0, 1500)
		if id and cm and kg and JobList.logged[id] then
			local l = p.log[id] or { n = 0, cm = 0, kg = 0 }
			l.n += 1
			l.cm, l.kg = math.max(l.cm, cm), math.max(l.kg, kg)
			p.log[id] = l
			PlayerData.push(player, "log")
		end
	elseif kind == "prize" then
		local id = Check.key(key, PRIZES)
		if id and not p.own["pz_" .. id] and (p.stat.tix or 0) - (p.stat.tixUsed or 0) >= PRIZES[id] then
			p.stat.tixUsed = (p.stat.tixUsed or 0) + PRIZES[id]
			p.own["pz_" .. id] = true
			p.opt["wear_" .. id] = true
			PlayerData.push(player, "stat", "own", "opt")
		end
	elseif kind == "wear" then
		local id = Check.key(key, PRIZES)
		if id and p.own["pz_" .. id] and type(a) == "boolean" then
			p.opt["wear_" .. id] = a
			PlayerData.push(player, "opt")
		end
	elseif kind == "suspend" and (key == "fish" or key == "hunt") then -- three strikes
		p.lic[key :: string] = nil
		p.stat[if key == "fish" then "warn" else "poach"] = 0
		PlayerData.push(player, "lic", "stat")
	end
end

----- shifts at the park and on the bridge
type Shift = { id: string, began: number }
local shifts: { [Player]: Shift } = {}
local function shift(player: Player, what: unknown, id: unknown, q: unknown, tips: unknown)
	local p, job = PlayerData.get(player), Check.key(id, JobList.shifts)
	if not p or not job then
		return
	end
	local d = JobList.shifts[job]
	if what == "start" then
		if d.uses and Shop.owned(p, d.uses) < 1 or d.need and not p.lic[d.need] then
			return
		end
		shifts[player] = { id = job, began = os.clock() }
	elseif what == "end" then
		local run = shifts[player]
		shifts[player] = nil
		local how, extra = Check.number(q, 0, 1.2), Check.number(tips, 0, 1000)
		if not run or run.id ~= job or os.clock() - run.began < d.least or not how or not extra then
			return
		end
		how = math.clamp(how, 0, 1)
		local rank = math.min(5, (p.jobs[job] or 0) // 3)
		local n = 0
		for _, other in PARK do
			n += p.jobs[other] or 0
		end
		local title = if n >= 25 then 1.6 elseif n >= 15 then 1.45 elseif n >= 8 then 1.3 elseif n >= 3 then 1.15 else 1
		local wage = d.base * (1 + rank * 0.1) * (if d.park then title else 1)
		p.jobs[job] = (p.jobs[job] or 0) + 1
		PlayerData.pay(player, wage * (0.35 + 0.75 * how) + math.min(extra, d.base * 0.8), d.name)
		PlayerData.push(player, "jobs")
		Skills.gain(player, d.skill, 14 + 16 * how, d.name)
	end
end

function Games.init()
	Net.on("Earn", function(player, id: unknown, n: unknown)
		local play = plays[player]
		if not play or play.id ~= id then
			return
		end
		local rule = RULES[play.id]
		local amount, now = Check.number(n, 1, 5000), os.clock()
		if amount and now - play.paid >= rule.every then
			play.paid = now
			PlayerData.pay(player, math.min(amount, rule.cash), Trees.trees[play.id] and Trees.trees[play.id].name)
		end
	end)
	Net.on("Fee", function(player, _: unknown, n: unknown)
		local p, amount = PlayerData.get(player), Check.number(n, 1, 100)
		if p and amount then
			PlayerData.pay(player, -math.min(amount, p.money))
		end
	end)
	Net.on("Practise", function(player, id: unknown, n: unknown, why: unknown)
		local play = plays[player]
		local skill, amount = Check.key(id, RULES), Check.number(n, 0, 100)
		if not play or not skill or not amount or (skill ~= play.id and not Games.may(player, skill)) then
			return
		end
		local now = os.clock()
		play.xp = math.min(60, play.xp + (now - play.xpAt) * RULES[skill].xp)
		play.xpAt = now
		amount = math.min(amount, play.xp)
		if amount > 0 then
			play.xp -= amount
			Skills.gain(player, skill, amount, if why ~= nil then Check.word(why, 40) or nil else nil)
		end
	end)
	Net.on("Keep", function(player, kind: unknown, key: unknown, a: unknown, b: unknown)
		local p = PlayerData.get(player)
		if p and type(kind) == "string" then
			keep(player, p, kind, key, a, b)
		end
	end)
	Net.on("Shift", shift)
	Players.PlayerRemoving:Connect(function(player)
		plays[player], shifts[player], Games.testing[player] = nil, nil, nil
	end)
end

return Games
