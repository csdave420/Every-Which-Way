--!strict
-- Quick messages over your head, and going to a friend.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Net = require(Shared.Net)
local Garage = require(script.Parent.Garage)
local Where = require(script.Parent.Where)
local Config = require(Shared.Config)

local Social = {}
local PHRASES = 8

function Social.init()
	Net.on("Phrase", function(player, which: unknown)
		local i = Check.whole(which, 1, PHRASES)
		if i then
			Net.tellAll("Said", player.UserId, i)
		end
	end)
	Net.on("Visit", function(player, who: unknown)
		local id = Check.whole(who, -1e13, 1e13)
		local friend = id and Players:GetPlayerByUserId(id)
		local at = friend and Where.at(friend)
		if not friend or friend == player or not at then
			return
		elseif Garage.busy(player) then
			Net.tell(player, "Say", "Finish or quit what you’re doing first.")
			return
		end
		local x, z = at.X + 2.4, at.Z
		local ground = Where.ground(x, z, at.Y + 2)
		if not ground or ground < Config.SEA - 0.4 or at.Y - ground > 8 then
			Net.tell(player, "Say", `{friend.DisplayName} isn’t on solid ground right now.`)
			return
		end
		Garage.remove(player)
		Where.put(player, x, ground, z, -math.pi / 2)
	end)
	-- a game has just moved you a long way: load that place
	Net.on("Near", function(player, x: unknown, y: unknown, z: unknown)
		local a, b, c = Check.number(x, -2000, 2000), Check.number(y, -100, 1200), Check.number(z, -2000, 2000)
		if a and b and c then
			pcall(function()
				player:RequestStreamAroundAsync(Vector3.new(a, b, c) * Config.SCALE, 4)
			end)
		end
	end)
end

return Social
