--!nonstrict
-- Everything the web games import from the module that moved the player there.
local Moves = require(script.Parent.Moves)
local Stage = require(script.Parent.Stage)
local Walk = require(script.Parent.Games.Walk)
local Player = {}
for _, from in { Stage, Moves, Walk } :: { any } do
	for k, v in from do
		Player[k] = v
	end
end
local function nothing() end
Player.CB = { list = {}, pts = 0 }
Player.multi, Player.tricking = nothing, nothing
function Player.addV(kind, obj, x, z, yaw, y) -- boats and cars are Roblox models here, so these stay in the box
	return { type = kind, obj = obj, x = x, y = y or 0, z = z, yaw = yaw, v = 0, home = { x = x, z = z, yaw = yaw, y = y }, spec = {} }
end
function Player.first()
	return nil
end
function Player.board(v) -- back into the boat you were fishing from
	if Stage.G.board then
		Stage.G.board(v)
	end
end
Player.put, Player.reset, Player.exit, Player.hitCars, Player.putTrain = nothing, nothing, nothing, nothing, nothing
function Player.leave()
	Stage.G.veh = nil
end
return Player
