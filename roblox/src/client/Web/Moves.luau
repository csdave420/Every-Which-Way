--!nonstrict
-- Changes of what you're doing that the web games ask for: putting things away, falling over, being moved.
-- Arcade fills in what really happens to your character.
local Fx = require(script.Parent.Parent.Controllers.Fx)
local Stage = require(script.Parent.Stage)
local Three = require(script.Parent.Three)
local Moves = {}
local G = Stage.G
Moves.leave = function(_: string, _: any) end -- to a Roblox way of moving: "foot", "fall" or "tumble"

function Moves.wear(gear)
	G.gear, G.veh = nil, nil
	if gear == nil then
		G.mode = "foot"
	end
end
function Moves.tumble(x, y, z, why, sore)
	G.onHurt(sore or 7)
	if why then
		G.say(why)
	end
	G.vel:set(x, y, z)
	G.mode = "tumble"
end
function Moves.startFall()
	G.mode = "fall"
	G.say("Steer with the stick, then open your parachute.")
end
function Moves.teleport(x, z, yaw, y)
	if not Stage.LIGHT:has(G.mode) then
		Moves.wear(nil)
	end
	G.onTeleport()
	G.ground = true
	G.p:set(x, y or require(script.Parent.World).groundAt(x, z), z)
	G.yaw = yaw or G.yaw
	G.cam.yaw = G.yaw
	G.vel:set(0, 0, 0)
	G.moved = true
end
function Moves.puff(x, y, z, n, speed, size, colour)
	Fx.puff(x, y, z, n or 6, speed or 2, size or 0.4, if colour then Three.hex(colour) else nil)
end
return Moves
