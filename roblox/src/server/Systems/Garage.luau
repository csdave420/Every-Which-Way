--!strict
-- Puts things under you: bikes, boards, cars, boats and aircraft. Each is a light model joined to your own character,
-- so your device moves it smoothly and everybody else sees it. The server decides whether you may have it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Fit = require(Shared.Data.Fit)
local Goods = require(Shared.Data.Shop) :: any
local Net = require(Shared.Net)
local Paint = require(Shared.Data.Paint)
local Places = require(Shared.Data.Places) :: any
local Games = require(script.Parent.Games)
local PlayerData = require(script.Parent.PlayerData)
local Shop = require(script.Parent.Shop)
local Where = require(script.Parent.Where)

local Garage = {}
local S = Config.SCALE

-- which licence each vehicle needs
local LICENCE: { [string]: string } =
	{ car = "car", moto = "moto", truck = "truck", plane = "plane", boat = "boat", sail = "boat", sub = "sub", dive = "dive", train = "train", fish = "fish", hunt = "hunt", bungee = "bungee" }
Garage.LICENCE = LICENCE
-- ways of moving a device may report, and what each one needs
local MODES: { [string]: boolean } = {
	foot = true,
	climb = true,
	swim = true,
	dive = true,
	fall = true,
	chute = true,
	tumble = true,
	roll = true,
	drive = true,
	fly = true,
	balloon = true,
	hang = true,
	boat = true,
	sub = true,
	lift = true,
}
-- the games: each is a skill of its own, except "sport", which says which one it is
local GAMES: { [string]: boolean } = { sport = true, disc = true, archery = true, hunt = true, golf = true, putt = true, kite = true, bunch = true, fish = true, train = true }

local function colour(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function join(base: BasePart, to: BasePart, c0: CFrame)
	local weld = Instance.new("Weld")
	weld.Name = "Seat"
	weld.Part0 = to
	weld.Part1 = base
	weld.C0 = c0
	weld.Parent = base
end

-- where a model's base sits, seen from the middle of the rider, whose hips are `hip` studs above their feet
function Garage.seat(id: string, hip: number): CFrame
	return CFrame.new((Fit[id].at or Vector3.zero) * S + Vector3.new(0, hip, 0)):Inverse()
end

function Garage.remove(player: Player)
	local character = player.Character
	if character then
		local old = character:FindFirstChild("Ride")
		if old then
			old:Destroy()
		end
		character:SetAttribute("Ride", nil)
		character:SetAttribute("Tier", nil)
	end
end

function Garage.repaint(model: Instance?, hex: number?)
	if model and hex then
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") and part.Name == "Paint" then
				part.Color = colour(hex)
			end
		end
	end
end

function Garage.build(id: string, tier: number): Model?
	local template = (ReplicatedStorage :: any).Rides:FindFirstChild(id) :: Model?
	if not template then
		return nil
	end
	local model = template:Clone()
	Garage.repaint(model, Paint[id] and Paint[id][tier])
	return model
end

-- puts a ride on without asking whether it's allowed; races and jobs lend them out this way
function Garage.give(player: Player, id: string, tier: number): boolean
	local character = player.Character
	local root = character and character.PrimaryPart
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	Garage.remove(player)
	local model = Garage.build(id, tier)
	if not model then
		return false
	end
	model.Name = "Ride"
	local mine = PlayerData.get(player)
	Garage.repaint(model, mine and mine.paint[id])
	local hip = humanoid.HipHeight + root.Size.Y / 2
	if Fit[id].feet then
		for side, limb in { L = "LeftFoot", R = "RightFoot" } :: { [string]: string } do
			local base, foot = model:FindFirstChild("Base" .. side), character:FindFirstChild(limb)
			if base and base:IsA("BasePart") and foot and foot:IsA("BasePart") then
				local ankle = foot:FindFirstChildOfClass("Motor6D") -- the shoe hangs from here
				join(base, foot, if ankle then ankle.C1 else CFrame.identity)
			end
		end
	else
		join(model.PrimaryPart :: BasePart, root, Garage.seat(id, hip))
	end
	model.Parent = character
	character:SetAttribute("Tier", tier)
	character:SetAttribute("Ride", id)
	return true
end

local function deep(x: number, z: number): boolean
	local h = Where.ground(x, z)
	return h == nil or h < Config.SEA - 1.6
end

-- is this a sensible place for it? Gives back where to put you, or what to say.
local function place(player: Player, id: string): (boolean, string?, { number }?)
	local at = Where.at(player)
	if not at then
		return false, nil, nil
	end
	local mode = Fit[id].mode
	if mode == "boat" or mode == "sub" then
		for r = 0, 28, 4 do
			for k = 0, 11 do
				local a = k * math.pi / 6
				local x, z = at.X + math.sin(a) * r, at.Z + math.cos(a) * r
				if deep(x, z) and deep(x + math.sin(a) * 4, z + math.cos(a) * 4) then
					local best, yaw = math.huge, a -- point it at the deepest water nearby
					for j = 0, 11 do
						local b = j * math.pi / 6
						local h = Where.ground(x + math.sin(b) * 45, z + math.cos(b) * 45) or -60
						if h < best then
							best, yaw = h, b
						end
					end
					return true, nil, { x, Config.SEA, z, yaw }
				end
			end
		end
		return false, "You need deep water beside you. Try the pier at the harbour.", nil
	end
	local ground = Where.ground(at.X, at.Z, at.Y + 1)
	if not ground or at.Y - ground > 6 then
		return false, "Get your feet on the ground first.", nil
	elseif ground < Config.SEA - 0.4 and mode ~= "roll" then
		return false, "Not in the water.", nil
	end
	if mode == "fly" then
		local strip = Places.strip
		if math.abs(at.X - strip.x) < 170 and math.abs(at.Z - strip.z) < strip.hl + 90 then
			return true, nil, { strip.x, Config.BASE, 285, math.pi } -- the south end of the runway, facing down it
		elseif id == "glider" and at.Y > 170 then
			return true, nil, nil
		end
		return false, if id == "glider" then "Gliders launch from the airfield, or from the top of the mountain." else "Planes take off from the airfield. It’s on your map.", nil
	elseif mode ~= "roll" then -- cars, balloons and wings need room overhead
		if Where.covered(at.X, at.Y + 1.2, at.Z, 12) then
			return false, "There’s no room for that in here.", nil
		end
	end
	return true, nil, nil
end

function Garage.busy(player: Player): boolean -- a race or a job decides what you ride
	return player:GetAttribute("Busy") == true
end

function Garage.init()
	Net.on("Ride", function(player, what: unknown)
		local p, character = PlayerData.get(player), player.Character
		if not p or not character then
			return
		end
		if Garage.busy(player) then
			Net.tell(player, "Say", "Finish or quit what you’re doing first.")
			return
		end
		if what == nil then
			Garage.remove(player)
			return
		end
		local id = Check.key(what, Fit)
		if not id or id == "chute" or not Goods.able[id] then
			return
		end
		local tier = Shop.using(p, id)
		if tier < 1 then
			Net.tell(player, "Say", `You don’t have that yet. The {Goods.able[id].models[1].name:lower()} costs ${Goods.able[id].models[1].price}.`)
			return
		end
		if LICENCE[id] and not p.lic[LICENCE[id]] then
			Net.tell(player, "Fetch", "quiz", LICENCE[id])
			return
		end
		local mode = character:GetAttribute("Mode")
		if mode == "fall" or mode == "chute" or mode == "tumble" or mode == "climb" then
			return
		end
		local ok, why, spot = place(player, id)
		if not ok then
			if why then
				Net.tell(player, "Say", why)
			end
			return
		end
		if spot then
			Garage.remove(player)
			Where.put(player, spot[1], spot[2], spot[3], spot[4])
		end
		if Garage.give(player, id, tier) then
			if Fit[id].mode == "roll" or Fit[id].mode == "drive" then -- a tap on Ride brings back things that work anywhere
				p.opt.last = id
				PlayerData.push(player, "opt")
			end
		end
	end)

	Net.on("Mode", function(player, mode: unknown, which: unknown)
		local p, character = PlayerData.get(player), player.Character
		if not p or not character or type(mode) ~= "string" or not (MODES[mode] or GAMES[mode]) then
			return
		end
		if GAMES[mode] then
			if not Games.enter(player, if mode == "sport" then Check.word(which, 12) or "" else mode) then
				return
			end
			if character:FindFirstChild("Ride") then
				Garage.remove(player)
			end
		else
			Games.enter(player, nil)
		end
		if mode == "chute" and not p.own.chute1 and not Garage.busy(player) then
			return
		end
		character:SetAttribute("Mode", mode)
		if mode == "chute" then
			local canopy = Garage.build("chute", 1)
			local root = character.PrimaryPart
			if canopy and root and not character:FindFirstChild("Canopy") then
				canopy.Name = "Canopy"
				join(canopy.PrimaryPart :: BasePart, root, Garage.seat("chute", 2.76))
				canopy.Parent = character
			end
		else
			local canopy = character:FindFirstChild("Canopy")
			if canopy then
				canopy:Destroy()
			end
		end
		local tank = character:FindFirstChild("Tank")
		if mode == "dive" and not tank then
			local model, back = Garage.build("tank", 1), character:FindFirstChild("UpperTorso")
			if model and back and back:IsA("BasePart") then
				model.Name = "Tank"
				join(model.PrimaryPart :: BasePart, back, CFrame.new(0, 0, back.Size.Z / 2 + 0.3))
				model.Parent = character
			end
		elseif mode ~= "dive" and tank then
			tank:Destroy()
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			character:SetAttribute("Mode", "foot")
		end)
	end)
end

return Garage
