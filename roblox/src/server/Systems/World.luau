--!strict
-- Things in the world you can use, travel around the island, treasure, and landing on targets.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local EventList = require(Shared.Util.Events)
local Goods = require(Shared.Data.Shop) :: any
local Menu = require(Shared.Data.Food) :: any
local Net = require(Shared.Net)
local Places = require(Shared.Data.Places) :: any
local Progress = require(Shared.Util.Progress)
local Garage = require(script.Parent.Garage)
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Skills = require(script.Parent.Skills)
local Where = require(script.Parent.Where)

local World = {}
local S = Config.SCALE
local folder: Folder

-- a prompt that appears when you walk up. What it does is decided on the player's screen, and checked here if it matters.
local function prompt(x: number, y: number, z: number, action: string, object: string, what: string, which: any, reach: number?)
	local part = Instance.new("Part")
	part.Name = object
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.CFrame = CFrame.new(Vector3.new(x, y + 1.2, z) * S)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.MaxActivationDistance = (reach or 4.5) * S
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.GamepadKeyCode = Enum.KeyCode.ButtonX
	p:SetAttribute("Do", what)
	p:SetAttribute("Which", which)
	p.Parent = part
	part.Parent = folder
end

function World.init()
	folder = Instance.new("Folder")
	folder.Name = "Prompts"
	folder.Parent = workspace
	for i, s in Menu.stands do
		prompt(s.fx, s.y, s.fz, "Buy food", Menu.menus[s.kind].name, "food", i)
	end
	for _, a in Menu.aid do
		prompt(a[1], a[2], a[3], "Get patched up", "First aid", "aid", 0)
	end
	for id, s in Goods.stores do
		prompt(s.x + math.sin(s.yaw) * 3.8, Config.BASE - 0.5, s.z + math.cos(s.yaw) * 3.8, if #s.items > 0 then "Go shopping" else "Look inside", s.name, "store", id, 5.5)
	end
	for _, t in Places.tests do
		prompt(t[1], t[2], t[3], "Licence tests", "Licence Centre", "licences", 0)
	end
	prompt(-28, 8, 60, "See jobs", "Job board", "jobs", 0)
	prompt(62, 8, 90, "Street races", "The Lamplighters", "events", "street")
	prompt(-820, 8, 114, "Drift events", "Apron", "events", "drift")
	for id, e in EventList.byId do
		if e.kind == "tricks" then
			prompt(e.start[1], e.start[2], e.start[3], "Start a trick run", e.name:gsub(": .*", ""), "event", id)
		elseif id == "thunder1" or id == "blue1" then
			prompt(e.start[1], e.start[2], e.start[3], "Race", e.name:gsub(": .*", ""), "events", "slope")
		end
	end
	local tower = Places.tower
	prompt(tower.x, Config.BASE, tower.z + 15.5, "Take the lift up", "Skyline tower", "lift", "up")
	prompt(tower.x, tower.top, tower.z - 5, "Take the lift down", "Skyline tower", "lift", "down")

	Net.on("Tower", function(player, which: unknown)
		if Garage.busy(player) then
			return
		end
		if which == "up" and Where.flat(player, tower.x, tower.z + 15.5) < 9 then
			Garage.remove(player)
			Where.put(player, tower.x, tower.top, tower.z - 3, 0)
			Net.tell(player, "Say", "Walk off the diving board, then open your parachute.")
		elseif which == "down" and Where.flat(player, tower.x, tower.z - 5) < 9 then
			Where.put(player, tower.x, Config.BASE, tower.z + 17, 0)
		end
	end)

	Net.on("Travel", function(player, id: unknown)
		if Garage.busy(player) then
			Net.tell(player, "Say", "Finish or quit what you’re doing first.")
			return
		end
		for _, m in Places.map do
			if m.id == id then
				local character, p = player.Character, PlayerData.get(player)
				local mode = character and character:GetAttribute("Mode")
				if not p or mode == "fall" or mode == "chute" then
					return
				end
				if m.need and not p.own[m.need .. "1"] then
					Net.tell(player, "Say", "You need a parachute up there. You can buy one in the shop.")
					return
				end
				local was = character and character:GetAttribute("Ride")
				Garage.remove(player)
				Where.put(player, m.x, m.y or Where.ground(m.x, m.z) or Config.BASE, m.z, m.yaw)
				if m.gear then -- arrive ready to ride: whatever you were on, or the first of these you own
					local use = if table.find(m.gear, was) then was else nil
					for _, id in m.gear do
						use = use or (if Shop.using(p, id) > 0 then id else nil)
					end
					if use then
						if Garage.give(player, use, Shop.using(p, use)) then
							p.opt.last = use
							PlayerData.push(player, "opt")
						end
					end
				end
				return
			end
		end
	end)

	Net.on("Loot", function(player, which: unknown)
		local p, at = PlayerData.get(player), Where.at(player)
		local i = Check.whole(which, 1, #Places.loot)
		if not p or not at or not i or p.loot["t" .. i] then
			return
		end
		local t = Places.loot[i]
		local reach = if Progress.has(p :: any, "sub", "claw") then 12 else 7
		if (at - Vector3.new(t[1], t[2] + 1, t[3])).Magnitude > reach then
			return
		end
		p.loot["t" .. i] = true
		PlayerData.push(player, "loot")
		local worth = 60 + i * 15
		PlayerData.pay(player, worth, "Treasure")
		Net.tell(player, "Big", "Treasure!", `${worth} in old coins.`)
	end)

	-- a parachute landing: the server watched you come down, so it works out how close you were
	Net.on("Land", function(player)
		local p, at, character = PlayerData.get(player), Where.at(player), player.Character
		if not p or not at or not character or character:GetAttribute("Mode") ~= "chute" then
			return
		end
		local since = player:GetAttribute("Opened")
		if type(since) ~= "number" or os.clock() - since < 4 then
			return
		end
		player:SetAttribute("Opened", nil)
		local eye = if Progress.has(p :: any, "chute", "eye") then 1.4 else 1
		for _, t in Places.targets do
			local d = math.sqrt((at.X - t.x) ^ 2 + (at.Z - t.z) ^ 2)
			if d < t.r * eye then
				local points = math.max(10, math.floor((1 - d / (t.r * eye)) * 100 + 0.5))
				Skills.gain(player, "chute", points * 0.35, "Landing")
				PlayerData.pay(player, math.floor(points / 5), "Target")
				PlayerData.best(player, "land", points)
				Net.tell(player, "Big", if points > 80 then "Bullseye" else "On target", `{t.name}: {points} points. ${points // 5} earned.`)
				return
			end
		end
	end)

	Net.on("Reset", function(player)
		if not Garage.busy(player) then
			Garage.remove(player)
			PlayerData.wipe(player)
			player:LoadCharacterAsync()
		end
	end)
end

function World.start()
	PlayerData.onReady(function(player)
		local function spawned(character: Model)
			character:GetAttributeChangedSignal("Mode"):Connect(function()
				if character:GetAttribute("Mode") == "chute" then
					player:SetAttribute("Opened", os.clock())
				end
			end)
		end
		player.CharacterAdded:Connect(spawned)
		if player.Character then
			spawned(player.Character)
		end
	end)
	table.insert(Where.moved, Skills.jumped)
end

return World
