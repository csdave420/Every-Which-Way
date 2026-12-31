--!strict
-- Experience and skill points. The server watches how far and how fast each player really moves, and pays for that.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Progress = require(Shared.Util.Progress)
local Trees = require(Shared.Data.Trees) :: any
local PlayerData = require(script.Parent.PlayerData)

local Skills = {}

-- experience for each metre you travel, and the fastest speed that still counts, in metres a second
local TRAVEL: { [string]: { number } } = {
	bike = { 0.065, 10 },
	bmx = { 0.065, 10 },
	skate = { 0.065, 10 },
	quad = { 0.065, 10 },
	inline = { 0.065, 10 },
	ice = { 0.065, 10 },
	ski = { 0.11, 22 },
	board = { 0.11, 22 },
	sled = { 0.11, 22 },
	car = { 0.028, 30 },
	moto = { 0.028, 30 },
	truck = { 0.045, 25 },
	boat = { 0.034, 24 },
	sail = { 0.062, 17 },
	sub = { 0.05, 17 },
	plane = { 0.012, 45 },
	glider = { 0.016, 40 },
	hang = { 0.03, 20 },
}
-- experience for each second, once you're off the ground
local ALOFT: { [string]: number } = { balloon = 0.38, chute = 0.4, fall = 0.9 }

function Skills.gain(player: Player, id: string, amount: number, why: string?)
	local p = PlayerData.get(player)
	if not p or not Trees.trees[id] or not (amount > 0) then
		return
	end
	local before = p.xp[id] or 0
	local was = Progress.earned(id, before)
	p.xp[id] = math.min(before + amount * (Config.PACE[p.opt.pace] or 1), Progress.most(id))
	local got = p.xp[id] - before
	if got <= 0 then
		return
	end
	Net.tell(player, "Xp", id, p.xp[id], got, why)
	if Progress.earned(id, p.xp[id]) > was and Progress.points(p :: any, id) > 0 then
		local n = Progress.points(p :: any, id)
		Net.tell(player, "Big", Trees.trees[id].name .. ": skill point", if n > 1 then `You have {n} to spend in the skill tree.` else "Spend it in the skill tree.")
	end
end

type Track = { pos: Vector3, high: number, bank: { [string]: number } }
local tracks: { [Player]: Track } = {}

function Skills.jumped(player: Player) -- the server moved you, so the next step doesn't count
	tracks[player] = nil
end

-- what moving like this for `dt` seconds is worth, and in which skill
local function earning(mode: any, ride: any, rise: number, flat: number, y: number, dt: number): (string?, number)
	if mode == "climb" then
		return "climb", math.clamp(rise, 0, 8 * dt)
	elseif mode == "fall" or mode == "chute" then
		return "chute", ALOFT[mode] * dt
	elseif mode == "swim" then
		return "swim", math.min(flat, 6 * dt) * 0.16
	elseif mode == "dive" then
		return "dive", dt * 0.35
	elseif type(ride) == "string" then
		local travel = TRAVEL[ride]
		if travel then
			return ride, math.min(flat, travel[2] * dt) * travel[1]
		elseif ride == "balloon" and y > Config.BASE + 6 then
			return ride, ALOFT.balloon * dt
		end
	end
	return nil, 0
end

local function watch(player: Player, dt: number)
	local character = player.Character
	local root = character and character.PrimaryPart
	if not character or not root or not PlayerData.get(player) then
		return
	end
	local pos = root.Position / Config.SCALE
	local track = tracks[player]
	if not track then
		tracks[player] = { pos = pos, high = pos.Y, bank = {} }
		return
	end
	local d = pos - track.pos
	track.pos = pos
	local flat = Vector3.new(d.X, 0, d.Z).Magnitude
	if d.Magnitude / dt > 130 then
		return -- a teleport, not travel
	end
	local id, amount = earning(character:GetAttribute("Mode"), character:GetAttribute("Ride"), d.Y, flat, pos.Y, dt)
	if id and amount > 0 then -- saved up and sent every so often, not every half second
		local sum = (track.bank[id] or 0) + amount
		if sum >= 2 then
			Skills.gain(player, id, sum)
			sum = 0
		end
		track.bank[id] = sum
	end
end

function Skills.init()
	Net.on("Learn", function(player, id: unknown, skill: unknown)
		local p = PlayerData.get(player)
		local tree, name = Check.key(id, Trees.trees), Check.word(skill, 20)
		if not p or not tree or not name or not Progress.canLearn(p :: any, tree, name) then
			return
		end
		p.tree[tree] = p.tree[tree] or {}
		p.tree[tree][name] = true
		PlayerData.push(player, "tree")
	end)
	Net.on("Refund", function(player, id: unknown)
		local p, tree = PlayerData.get(player), Check.key(id, Trees.trees)
		if p and tree then
			p.tree[tree] = nil
			PlayerData.push(player, "tree")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		tracks[player] = nil
	end)
end

function Skills.start()
	while true do
		local dt = task.wait(0.5)
		for _, player in Players:GetPlayers() do
			watch(player, dt)
		end
	end
end

return Skills
