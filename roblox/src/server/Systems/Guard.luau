--!strict
-- A gentle check on impossible movement. Nothing valuable depends on it: prizes are checked where they're won.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Where = require(script.Parent.Where)

local Guard = {}
type Watch = { pos: Vector3, strikes: number, free: number }
local seen: { [Player]: Watch } = {}
local FASTEST = 125 * Config.SCALE -- quicker than anything in the game, even a plane in a dive

function Guard.start()
	table.insert(Where.moved, function(player)
		local w = seen[player]
		if w then
			w.free = os.clock() + 2.5
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		seen[player] = nil
	end)
	while true do
		local dt = task.wait(0.5)
		for _, player in Players:GetPlayers() do
			local root = Where.root(player)
			if not root then
				seen[player] = nil
				continue
			end
			local w = seen[player]
			if not w then
				seen[player] = { pos = root.Position, strikes = 0, free = os.clock() + 4 }
				continue
			end
			local moved = (root.Position - w.pos).Magnitude
			if os.clock() < w.free or moved < FASTEST * dt + 30 then
				w.strikes = math.max(0, w.strikes - 0.1)
				w.pos = root.Position
			else
				w.strikes += 1
				if w.strikes > 2 then -- more than bad luck: put them back where they were
					(root.Parent :: Model):PivotTo(CFrame.new(w.pos))
					w.strikes = 1
				else
					w.pos = root.Position
				end
			end
		end
	end
end

return Guard
