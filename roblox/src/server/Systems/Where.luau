--!strict
-- Where players are, and moving them safely.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local Where = {}
Where.moved = {} :: { (Player) -> () } -- told whenever the server moves someone

function Where.root(player: Player): BasePart?
	local character = player.Character
	return character and character.PrimaryPart
end

-- the middle of the player, in metres
function Where.at(player: Player): Vector3?
	local root = Where.root(player)
	return root and root.Position / Config.SCALE
end

function Where.flat(player: Player, x: number, z: number): number
	local p = Where.at(player)
	return if p then math.sqrt((p.X - x) ^ 2 + (p.Z - z) ^ 2) else math.huge
end

local look = RaycastParams.new()
look.FilterType = Enum.RaycastFilterType.Include
look.IgnoreWater = true
local listed = false

-- the top of the ground or a floor at a place, in metres
function Where.ground(x: number, z: number, from: number?): number?
	if not listed then
		listed = true
		look.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Map") or workspace.Terrain }
	end
	local S = Config.SCALE
	local hit = workspace:Raycast(Vector3.new(x, from or 400, z) * S, Vector3.new(0, -520 * S, 0), look)
	return hit and hit.Position.Y / S
end

-- is there a roof or a tree trunk just above?
function Where.covered(x: number, y: number, z: number, reach: number): boolean
	Where.ground(x, z)
	return workspace:Raycast(Vector3.new(x, y, z) * Config.SCALE, Vector3.new(0, reach * Config.SCALE, 0), look) ~= nil
end

-- puts a player somewhere, in metres, facing `yaw`. Loads the place first so nobody falls through it.
function Where.put(player: Player, x: number, y: number, z: number, yaw: number)
	local character = player.Character
	if not character or not character.PrimaryPart then
		return
	end
	local S = Config.SCALE
	local spot = Vector3.new(x, y, z) * S
	pcall(function()
		player:RequestStreamAroundAsync(spot, 3)
	end)
	if player.Character ~= character or not character.PrimaryPart then
		return
	end
	for _, fn in Where.moved do
		fn(player)
	end
	character:PivotTo(CFrame.new(spot + Vector3.new(0, 3.2, 0)) * CFrame.Angles(0, yaw + math.pi, 0))
	local root = character.PrimaryPart :: BasePart
	root.AssemblyLinearVelocity = Vector3.zero
end

return Where
