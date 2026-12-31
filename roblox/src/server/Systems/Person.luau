--!strict
-- You: how fit you are, what's in your bag, what colour things are, and where you live.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Fitness = require(Shared.Util.Fitness)
local FoodList = require(Shared.Data.Food) :: any
local Homes = require(Shared.Data.Homes)
local Net = require(Shared.Net)
local Garage = require(script.Parent.Garage)
local Health = require(script.Parent.Health)
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Where = require(script.Parent.Where)

local Person = {}
local NAMES = { sta = "Stamina", mus = "Muscle", fat = "Fat" }
-- how much riding each thing is worth as exercise
local PEDAL: { [string]: number } = { bike = 1, bmx = 1, skate = 0.7, quad = 1, inline = 1, ice = 1, ski = 0.35, board = 0.3 }

----- fitness
function Person.shape(player: Player, k: string, by: number)
	local p = PlayerData.get(player)
	if not p or by == 0 then
		return
	end
	local was = Fitness.get(p, k)
	local now = Fitness.change(was, k, by, Config.PACE[p.opt.pace] or 1)
	p.fit[k] = now
	if now // 5 ~= was // 5 then
		PlayerData.push(player, "fit")
		local mark = if now > was then now // 5 * 5 else math.ceil(now / 5) * 5
		Net.tell(player, "Say", `{(NAMES :: any)[k]} {if now > was then "up" else "down"} to {mark}%.`)
		Person.dress(player)
	end
end

type Track = { last: Vector3, tally: { [string]: number } }
local tracks: { [Player]: Track } = {}
local function exercise(player: Player, dt: number)
	local at = Where.at(player)
	local character, p = player.Character, PlayerData.get(player)
	if not at or not character or not p then
		tracks[player] = nil
		return
	end
	local t = tracks[player]
	if not t then
		tracks[player] = { last = at, tally = {} }
		return
	end
	local move = at - t.last
	t.last = at
	local d, up = math.sqrt(move.X ^ 2 + move.Z ^ 2), math.max(0, move.Y)
	if d > 12 * dt + 6 * dt and character:GetAttribute("Ride") == nil or d > 60 * dt or up > 9 * dt then
		return -- a lift, a bus or a fall isn't exercise
	end
	local mode, ride = character:GetAttribute("Mode"), character:GetAttribute("Ride")
	local function did(stat: string?, much: number, sta: number, mus: number, fat: number)
		if stat and much > 0 then
			p.stat[stat] = (p.stat[stat] or 0) + much
		end
		Person.shape(player, "sta", sta)
		Person.shape(player, "mus", mus)
		Person.shape(player, "fat", -fat)
	end
	if mode == "foot" and d > 0.05 then
		local fast = d / dt > Config.WALK / Config.SCALE * 1.15
		did("ran", d, if fast then d * 0.011 else 0, 0, d * (if fast then 0.006 else 0.002))
	elseif mode == "roll" and type(ride) == "string" and d > 0.05 then
		local k = PEDAL[ride] or 0
		did("rode", d, d * 0.002 * k, 0, d * 0.0012 * k)
	elseif mode == "climb" and up > 0 then
		did("climb", up, up * 0.012, up * 0.05, up * 0.012)
	elseif mode == "swim" and d > 0.05 then
		did("swam", d, d * 0.012, d * 0.012, d * 0.007)
	elseif mode == "dive" and d > 0.05 then
		did("swam", d, d * 0.004, d * 0.004, d * 0.003)
	elseif mode == "sport" and d / dt > 6 then
		did(nil, 0, dt * 0.035, 0, dt * 0.02)
	end
end

----- how it shows: a heavier or stronger build, and painted clothes
local CLOTHES: { [string]: { string } } = { top = { "UpperTorso", "LeftUpperArm", "RightUpperArm" }, legs = { "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" } }
function Person.dress(player: Player)
	local character, p = player.Character, PlayerData.get(player)
	local h = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not h or not p then
		return
	end
	-- a rounder middle, thicker arms
	local fat, mus = Fitness.get(p, "fat") / 100, Fitness.get(p, "mus") / 100
	for _, name in { "UpperTorso", "LeftUpperArm", "RightUpperArm" } do
		local limb = character:FindFirstChild(name)
		for _, o in if limb then limb:GetChildren() else {} do
			if o:IsA("BasePart") and o.Name == "Belly" then
				local was = (o:GetAttribute("Size") or o.Size) :: Vector3
				o:SetAttribute("Size", was)
				o.Size = was * Vector3.new(0.8 + fat * 0.42, 0.85 + fat * 0.25, 0.62 + fat * 0.78)
				o.Transparency = if fat > 0.2 then 0 else 1
			end
		end
		if limb and limb:IsA("BasePart") and name ~= "UpperTorso" then
			local was = (limb:GetAttribute("Size") or limb.Size) :: Vector3
			limb:SetAttribute("Size", was)
			limb.Size = was * Vector3.new(1 + mus * 0.5, 1, 1 + mus * 0.5)
			local line = limb:FindFirstChild("Ink")
			if line and line:IsA("BasePart") then
				line.Size = limb.Size + Vector3.new(0.1, 0.1, 0.1)
			end
		end
	end
	for part, limbs in CLOTHES do
		local hex = p.paint[part]
		if hex then
			for _, name in limbs do
				local limb = character:FindFirstChild(name)
				if limb and limb:IsA("BasePart") then
					limb.Color = Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
				end
			end
			local torso = character:FindFirstChild("UpperTorso")
			for _, o in if torso and part == "top" then torso:GetChildren() else {} do
				if o:IsA("BasePart") and o.Name == "Belly" and o.Color ~= Color3.fromRGB(42, 30, 61) then
					o.Color = Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
				end
			end
		end
	end
end

function Person.init()
	Health.shape = Person.shape
	-- food to go
	Net.on("Stock", function(player, stand: unknown, what: unknown)
		local p = PlayerData.get(player)
		local id = Check.key(what, FoodList.food)
		if not p or not id then
			return
		end
		local food = FoodList.food[id]
		if id == "aid" then
			local near = false
			for _, a in FoodList.aid do
				near = near or Where.flat(player, a[1], a[3]) < 9
			end
			if not near then
				return
			end
		else
			local i = Check.whole(stand, 1, #FoodList.stands)
			local s = i and FoodList.stands[i]
			if not s or not table.find(FoodList.menus[s.kind].menu, id) or Where.flat(player, s.x, s.z) > 9 then
				return
			end
		end
		local n = 0
		for _, v in p.bag do
			n += v
		end
		if n >= Homes.BAG then
			Net.tell(player, "Say", "Your bag is full. Eat something first.")
		elseif p.money < food.price then
			Net.tell(player, "Say", `That’s ${food.price}, and you have ${p.money}.`)
		else
			PlayerData.pay(player, -food.price)
			p.bag[id] = (p.bag[id] or 0) + 1
			PlayerData.push(player, "bag")
			Net.tell(player, "Say", `{food.name} in your bag. {n + 1} of {Homes.BAG}.`)
		end
	end)
	Net.on("Snack", function(player, what: unknown)
		local p, id = PlayerData.get(player), Check.key(what, FoodList.food)
		if p and id and (p.bag[id] or 0) > 0 and Health.eat(player, id) then
			p.bag[id] = if p.bag[id] > 1 then p.bag[id] - 1 else nil :: any
			PlayerData.push(player, "bag")
		end
	end)

	-- colours
	Net.on("Dye", function(player, part: unknown, which: unknown)
		local p, id = PlayerData.get(player), Check.key(part, Homes.paint)
		local i = Check.whole(which, 1, #Homes.colours)
		if not p or not id or not i then
			return
		end
		local price, hex = Homes.paint[id][2], Homes.colours[i][2]
		if id ~= "top" and id ~= "legs" and Shop.owned(p, id) < 1 or p.paint[id] == hex then
			return
		elseif p.money < price then
			Net.tell(player, "Say", `That’s ${price}, and you have ${p.money}.`)
			return
		end
		PlayerData.pay(player, -price)
		p.paint[id] = hex
		PlayerData.push(player, "paint")
		Person.dress(player)
		local character = player.Character
		if character and character:GetAttribute("Ride") == id then
			Garage.repaint(character:FindFirstChild("Ride"), hex)
		end
	end)

	-- homes
	Net.on("House", function(player, what: unknown, which: unknown)
		local p, id = PlayerData.get(player), Check.key(which, Homes.homes)
		if not p or not id then
			return
		end
		local home = Homes.homes[id]
		if what == "buy" and not p.own[id] then
			if p.money < home.price then
				Net.tell(player, "Say", `You need ${home.price - p.money} more.`)
				return
			end
			PlayerData.pay(player, -home.price)
			p.own[id] = true
			p.opt.home = id
			PlayerData.push(player, "own", "opt")
			Net.tell(player, "Big", home.name, "It’s yours. Go home from the Shop whenever you like, and you’ll be back in full health.")
		elseif what == "go" and p.own[id] then
			if Garage.busy(player) then
				Net.tell(player, "Say", "Finish or quit what you’re doing first.")
				return
			end
			p.opt.home = id
			Garage.remove(player)
			Where.put(player, home.x, home.y or Where.ground(home.x, home.z) or Config.BASE, home.z, home.yaw)
			if Health.mend(player, 100) > 0 then
				Net.tell(player, "Say", "Home sweet home. You feel much better.")
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		tracks[player] = nil
	end)
end

function Person.start()
	PlayerData.onReady(function(player)
		local function spawned(character: Model)
			if not character:FindFirstChildOfClass("Humanoid") then
				character:WaitForChild("Humanoid", 10)
			end
			task.wait(0.2)
			if player.Character == character then
				Person.dress(player)
			end
		end
		player.CharacterAdded:Connect(spawned)
		if player.Character then
			spawned(player.Character)
		end
	end)
	local slow = 0
	while true do
		local dt = task.wait(0.5)
		for _, player in Players:GetPlayers() do
			exercise(player, dt)
		end
		slow += dt
		if slow > 20 then
			slow = 0
			for _, player in Players:GetPlayers() do
				PlayerData.push(player, "fit", "stat")
			end
		end
	end
end

return Person
