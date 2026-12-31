--!strict
-- Everything a player owns and has done. This is the only script that touches saved data.
-- Only one server at a time may hold a player's save, so nothing can be lost or copied by hopping between servers.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Net = require(ReplicatedStorage.Shared.Net)
local Options = require(ReplicatedStorage.Shared.Data.Options)

local PlayerData = {}

export type Profile = {
	version: number,
	money: number,
	own: { [string]: boolean }, -- "bike1", "bike2"...
	model: { [string]: number }, -- which one you're using
	xp: { [string]: number },
	tree: { [string]: { [string]: boolean } },
	lic: { [string]: boolean },
	jobs: { [string]: number },
	best: { [string]: number },
	won: { [string]: boolean },
	stat: { [string]: number },
	loot: { [string]: boolean },
	log: { [string]: { n: number, cm: number, kg: number } }, -- the biggest of everything you've caught
	bag: { [string]: number }, -- food you're carrying
	fit: { [string]: number }, -- stamina, muscle and fat, out of 100
	paint: { [string]: number }, -- colours you've bought
	opt: { [string]: any },
}
type Session = { profile: Profile, saving: boolean, ready: boolean }

local VERSION = 1
local STORE = "EverythingAlpha_Players_1"
local AUTOSAVE = 60
local STALE = AUTOSAVE * 3 -- a lock this old belongs to a server that has gone

local sessions: { [Player]: Session } = {}
local waiting: { (Player, Profile) -> () } = {}
local store: DataStore? = nil
local SERVER_ID = if game.JobId ~= "" then game.JobId else HttpService:GenerateGUID(false)

local function fresh(): Profile
	return {
		version = VERSION,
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
	}
end

-- changes to old saves go here: MIGRATE[1] turns a version 1 save into version 2, and so on
local MIGRATE: { [number]: (any) -> any } = {}

local function repair(data: any): Profile
	local p = if type(data) == "table" then data else {}
	while (p.version or VERSION) < VERSION do
		local step = assert(MIGRATE[p.version], "no way to update save version " .. tostring(p.version))
		p = step(p)
		p.version += 1
	end
	for key, value in fresh() :: any do
		if type(p[key]) ~= type(value) then
			p[key] = value
		end
	end
	p.money = if p.money == p.money and p.money >= 0 then math.floor(p.money) else 0
	return p
end

local function retry(times: number, fn: () -> any): (boolean, any)
	local pause = 1
	for i = 1, times do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn(`Saved data, try {i} of {times}: {result}`)
		if i < times then
			task.wait(pause)
			pause = math.min(pause * 2, 16)
		end
	end
	return false, nil
end

local function load(player: Player): (string, Profile?)
	local s = store
	if not s then
		return "ok", fresh()
	end
	for _ = 1, 6 do
		local held = false
		local ok, data = retry(4, function()
			held = false
			return s:UpdateAsync("p" .. player.UserId, function(old: any)
				local now = os.time()
				old = if type(old) == "table" then old else {}
				local lock = old.lock
				if lock and lock.id ~= SERVER_ID and now - (lock.at or 0) < STALE then
					held = true
					return nil :: any
				end
				return { profile = repair(old.profile), lock = { id = SERVER_ID, at = now } }
			end)
		end)
		if not ok then
			return "failed", nil
		end
		if not held then
			return "ok", repair(data and data.profile)
		end
		task.wait(6) -- the last server is still putting your things away
		if not player.Parent then
			return "left", nil
		end
	end
	return "held", nil
end

local function save(player: Player, session: Session, last: boolean)
	local s = store
	if not s then
		return
	end
	while session.saving do
		task.wait(0.1)
	end
	session.saving = true
	retry(if last then 5 else 2, function()
		return s:UpdateAsync("p" .. player.UserId, function(old: any)
			local lock = type(old) == "table" and old.lock
			if lock and lock.id ~= SERVER_ID then
				return nil :: any -- another server has this save now, so leave it alone
			end
			return {
				profile = session.profile,
				lock = if last then nil else { id = SERVER_ID, at = os.time() },
			}
		end)
	end)
	session.saving = false
end

local function begin(player: Player)
	if sessions[player] then
		return
	end
	local result, profile = load(player)
	if not player.Parent then
		if profile then
			save(player, { profile = profile, saving = false, ready = false }, true)
		end
		return
	end
	if not profile then
		-- never play on an empty save: the next save would wipe the real one
		player:Kick(
			if result == "held" then "Your progress is still being saved somewhere else. Please rejoin in a minute." else "Your progress couldn’t be loaded, so nothing was changed. Please rejoin."
		)
		return
	end
	local session: Session = { profile = profile, saving = false, ready = true }
	sessions[player] = session
	for _, fn in waiting do
		task.spawn(fn, player, profile)
	end
	task.spawn(function()
		task.wait(AUTOSAVE / 2 + player.UserId % (AUTOSAVE / 2)) -- so everyone doesn't save at once
		while sessions[player] == session do
			save(player, session, false)
			task.wait(AUTOSAVE)
		end
	end)
end

local function finish(player: Player)
	local session = sessions[player]
	sessions[player] = nil
	if session then
		save(player, session, true)
	end
end

-- nil until the save has loaded
function PlayerData.get(player: Player): Profile?
	local s = sessions[player]
	return s and s.profile
end

-- runs once for each player, as soon as their save is ready
function PlayerData.onReady(fn: (Player, Profile) -> ())
	table.insert(waiting, fn)
	for player, s in sessions do
		task.spawn(fn, player, s.profile)
	end
end

-- shows a player's own screen the parts that changed
function PlayerData.push(player: Player, ...: string)
	local p = PlayerData.get(player)
	if p then
		for _, key in { ... } do
			Net.tell(player, "Part", key, (p :: any)[key])
		end
	end
end

function PlayerData.pay(player: Player, amount: number, why: string?)
	local p = PlayerData.get(player)
	if not p or amount ~= amount then
		return
	end
	amount = math.floor(amount + 0.5)
	p.money = math.clamp(p.money + amount, 0, 1e9)
	if amount > 0 then
		p.stat.earned = (p.stat.earned or 0) + amount
		PlayerData.push(player, "stat")
	end
	Net.tell(player, "Cash", p.money, amount, why)
	local board = player:FindFirstChild("leaderstats")
	local money = board and board:FindFirstChild("Money")
	if money and money:IsA("IntValue") then
		money.Value = p.money
	end
end

function PlayerData.count(player: Player, stat: string, by: number?)
	local p = PlayerData.get(player)
	if p then
		p.stat[stat] = (p.stat[stat] or 0) + (by or 1)
		PlayerData.push(player, "stat")
	end
end

-- keeps the best score, or the best time when `low` is true. Says whether this one is a record.
function PlayerData.best(player: Player, key: string, value: number, low: boolean?): boolean
	local p = PlayerData.get(player)
	if not p then
		return false
	end
	local old = p.best[key]
	if old == nil or (if low then value < old else value > old) then
		p.best[key] = value
		PlayerData.push(player, "best")
		return old ~= nil
	end
	return false
end

function PlayerData.wipe(player: Player)
	local s = sessions[player]
	if s then
		local opt = s.profile.opt
		table.clear(s.profile :: any)
		for k, v in fresh() :: any do
			(s.profile :: any)[k] = v
		end
		for key in Options.list do -- your settings stay as they are
			(s.profile.opt :: any)[key] = (opt :: any)[key]
		end
		Net.tell(player, "State", s.profile)
		PlayerData.pay(player, 0)
	end
end

function PlayerData.saving(): boolean
	return store ~= nil
end

function PlayerData.init()
	-- an unpublished place, or Studio without access to saved data, plays normally but forgets
	local ok, result = pcall(function()
		local s = DataStoreService:GetDataStore(STORE)
		s:GetAsync("hello")
		return s
	end)
	if ok then
		store = result
	elseif RunService:IsStudio() or game.PlaceId == 0 then
		warn("Playing without saving. Publish the game and turn on API access in Game Settings, Security to test saves.")
	else
		store = DataStoreService:GetDataStore(STORE) -- live: keep trying, and turn players away rather than lose data
	end

	Net.on("Ready", function(player)
		local tries = 0
		while not PlayerData.get(player) and player.Parent and tries < 600 do
			tries += 1
			task.wait(0.1)
		end
		local p = PlayerData.get(player)
		if p then
			Net.tell(player, "State", p, store ~= nil)
		end
	end)
end

function PlayerData.start()
	PlayerData.onReady(function(player, p)
		local board = Instance.new("Folder")
		board.Name = "leaderstats"
		local money = Instance.new("IntValue")
		money.Name = "Money"
		money.Value = p.money
		money.Parent = board
		board.Parent = player
	end)
	Players.PlayerAdded:Connect(begin)
	Players.PlayerRemoving:Connect(finish)
	for _, player in Players:GetPlayers() do
		task.spawn(begin, player)
	end
	game:BindToClose(function()
		local left = 0
		for player, session in sessions do
			sessions[player] = nil
			left += 1
			task.spawn(function()
				save(player, session, true)
				left -= 1
			end)
		end
		local t = os.clock()
		while left > 0 and os.clock() - t < (if RunService:IsStudio() then 2 else 25) do
			task.wait(0.1)
		end
	end)
end

return PlayerData
