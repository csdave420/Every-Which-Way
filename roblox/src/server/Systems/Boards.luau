--!strict
-- The best scores from every player, everywhere.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerData = require(script.Parent.PlayerData)

local Boards = {}
-- key in your save, its title, and whether a lower number is better (times are kept in hundredths)
local LIST = {
	{ "street5", "Lamplighter street race", true },
	{ "thunder", "Thunder Run", true },
	{ "blue", "Blue Line", true },
	{ "town", "Town loop by bike", true },
	{ "run_yard", "The Yard trick run", false },
	{ "run_park", "Snow Park trick run", false },
	{ "drift", "Best drift", false },
}
local shown: { any } = {}
local sent: { [string]: number } = {}

function Boards.start()
	PlayerData.onReady(function(player)
		Net.tell(player, "Boards", shown)
	end)
	if not PlayerData.saving() then
		return
	end
	while true do
		local out = {}
		for i, b in LIST do
			local key, title, low = b[1] :: string, b[2] :: string, b[3] :: boolean
			local ok, rows = pcall(function()
				local store = DataStoreService:GetOrderedDataStore("EWW_Best_" .. key)
				for _, player in Players:GetPlayers() do
					local p = PlayerData.get(player)
					local best = p and p.best[key]
					local tag = player.UserId .. key
					if best and sent[tag] ~= best and player.UserId > 0 then
						store:SetAsync(tostring(player.UserId), math.floor(best * (if low then 100 else 1)))
						sent[tag] = best
					end
				end
				local list = {}
				for _, entry in store:GetSortedAsync(low, 10):GetCurrentPage() do
					local named, name = pcall(Players.GetNameFromUserIdAsync, Players, tonumber(entry.key) or 1)
					table.insert(list, { name = if named then name else "Someone", value = entry.value / (if low then 100 else 1) })
				end
				return list
			end)
			out[i] = { title = title, low = low, rows = if ok then rows else {} }
			task.wait(2)
		end
		shown = out
		Net.tellAll("Boards", shown)
		task.wait(150)
	end
end

return Boards
