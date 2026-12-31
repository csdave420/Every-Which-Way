--!nonstrict
-- The food stands: where each one is and who's serving, for the hot dog cart job and so nobody's cart is left unattended.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Food = require(Shared.Data.Food) :: any
local Js = require(script.Parent.Js)
local Stage = require(script.Parent.Stage)
local BACK = { dog = { 0.95, 0 }, ice = { 0.95, 0 } } -- how far behind the middle the seller stands, and how high
local list = {}
for i, s in Food.stands do
	local dx, dz = s.fx - s.x, s.fz - s.z
	local yaw = math.atan2(dx, dz)
	local back = BACK[s.kind] or { 0.05, 0.42 }
	local x, z = s.x - math.sin(yaw) * back[1], s.z - math.cos(yaw) * back[1]
	local man = { st = -1, x = x, z = z, y = s.y + back[2], yaw = yaw, show = 1 }
	Js.push(Stage.people, man)
	list[i - 1] = { id = s.id, kind = s.kind, x = s.x, z = s.z, y = s.y, fx = s.fx, fz = s.fz, yaw = yaw, man = man, behind = { [0] = x, z } }
end
return { STANDS = list }
