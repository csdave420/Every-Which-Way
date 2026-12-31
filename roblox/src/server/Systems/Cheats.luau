--!strict
-- Shortcuts for testing. Only people listed in Config.TESTERS can use them in a live game; in Studio anyone can.
-- Type them in chat: /all, /money 5000, /xp car 900, /own, /licences, /go air, /heal. Settings has a button for /all.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Goods = require(Shared.Data.Shop) :: any
local Places = require(Shared.Data.Places) :: any
local Trees = require(Shared.Data.Trees) :: any
local TestList = require(Shared.Data.Tests)
local Net = require(Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Skills = require(script.Parent.Skills)
local Where = require(script.Parent.Where)

local Cheats = {}

local function trusted(player: Player): boolean
	return RunService:IsStudio() or table.find(Config.TESTERS, player.UserId) ~= nil
end

function Cheats.run(player: Player, text: string)
	if not trusted(player) then
		return
	end
	local p = PlayerData.get(player)
	local words = text:lower():split(" ")
	if not p then
		return
	end
	if words[1] == "/all" then
		for _, one in { "/own", "/licences", "/money 100000", "/heal" } do
			Cheats.run(player, one)
		end
		for id in Trees.trees do
			Skills.gain(player, id, 4000)
			p.tree[id] = p.tree[id] or {}
			for _, col in Trees.trees[id].cols do
				for _, s in col.skills do
					p.tree[id][s.id] = true
				end
			end
		end
		PlayerData.push(player, "tree")
		Net.tell(player, "Big", "Everything unlocked", "Every ride, skill and licence, and plenty of money. This only works for testers.")
	elseif words[1] == "/money" then
		PlayerData.pay(player, math.clamp(tonumber(words[2]) or 1000, -1e6, 1e6))
	elseif words[1] == "/xp" and Trees.trees[words[2] or ""] then
		Skills.gain(player, words[2], math.clamp(tonumber(words[3]) or 500, 1, 20000))
	elseif words[1] == "/own" then
		for id, item in Goods.able do
			for tier = 1, #item.models do
				p.own[id .. tier] = true
			end
		end
		PlayerData.push(player, "own")
	elseif words[1] == "/licences" then
		for id in TestList.tests do
			p.lic[id] = true
		end
		PlayerData.push(player, "lic")
	elseif words[1] == "/go" then
		for _, m in Places.map do
			if m.id == words[2] then
				Where.put(player, m.x, Where.ground(m.x, m.z) or 8, m.z, m.yaw)
			end
		end
	elseif words[1] == "/heal" then
		local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if h then
			h.Health = h.MaxHealth
		end
	end
end

function Cheats.init()
	-- Roblox's chat only passes on commands it has been told about
	for _, name in { "all", "own", "licences", "money", "xp", "go", "heal" } do
		local c = Instance.new("TextChatCommand")
		c.Name = "Test_" .. name
		c.PrimaryAlias = "/" .. name
		c.Triggered:Connect(function(source: TextSource, text: string)
			local player = Players:GetPlayerByUserId(source.UserId)
			if player then
				Cheats.run(player, text)
			end
		end)
		c.Parent = TextChatService
	end
	Net.on("Cheat", function(player, what: unknown)
		if type(what) == "string" and #what < 40 then
			Cheats.run(player, what)
		end
	end)
end

function Cheats.start()
	local function join(player: Player)
		player:SetAttribute("Tester", trusted(player))
	end
	Players.PlayerAdded:Connect(join)
	for _, player in Players:GetPlayers() do
		join(player)
	end
end

return Cheats
