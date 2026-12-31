--!strict
-- Health, food and first aid. Knocks and falls hurt; food from any stand puts it right.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Menu = require(Shared.Data.Food) :: any
local Net = require(Shared.Net)
local Fitness = require(Shared.Util.Fitness)
local PlayerData = require(script.Parent.PlayerData)
local Where = require(script.Parent.Where)

local Health = {}
local calm: { [Player]: number } = {}
local REACH = 9

local function humanoid(player: Player): Humanoid?
	local character = player.Character
	local h = character and character:FindFirstChildOfClass("Humanoid")
	return if h and h.Health > 0 then h else nil
end

local function mend(player: Player, n: number): number
	local h = humanoid(player)
	if not h then
		return 0
	end
	local was = h.Health
	h.Health = math.min(h.MaxHealth, was + n)
	return math.floor(h.Health - was + 0.5)
end

Health.mend = mend
Health.shape = function(_: Player, _: string, _: number) end -- filled in by Person

-- eats something you already have. False if you can't right now.
function Health.eat(player: Player, id: string): boolean
	local food = Menu.food[id]
	if not humanoid(player) then
		return false
	end
	if id ~= "aid" then
		PlayerData.count(player, "ate")
		local character = player.Character
		if character then -- everyone sees you eat it
			character:SetAttribute("Eating", id)
			local before = character:GetAttribute("Bite")
			local mine = (if type(before) == "number" then before else 0) + 1
			character:SetAttribute("Bite", mine)
			task.delay(2.4, function()
				if character:GetAttribute("Bite") == mine then
					character:SetAttribute("Eating", nil)
				end
			end)
		end
	end
	local got = mend(player, food.health)
	if food.pep > 0 then
		player:SetAttribute("Pep", workspace:GetServerTimeNow() + food.pep)
	end
	if food.fat > 0 then
		Health.shape(player, "fat", food.fat)
	end
	Net.tell(
		player,
		"Say",
		`{food.name}: ` .. (if got > 0 then `{got} health back.` else "tasty, but you were already in full health.") .. (if food.pep > 0 then ` 15 more stamina for {food.pep // 60} minutes.` else "")
	)
	return true
end

function Health.init()
	-- your own device reports knocks. It can only ever hurt you, so there is nothing to gain by lying.
	Net.on("Hurt", function(player, amount: unknown)
		local h, n = humanoid(player), Check.number(amount, 1, 200)
		local p = PlayerData.get(player)
		if not h or not n or not p or p.opt.hurt == false then
			return
		end
		n *= (if p.opt.pace == "Easy" then 0.6 elseif p.opt.pace == "Hard" then 1.35 else 1) * Fitness.pad(p)
		if player:GetAttribute("Busy") then
			n = math.min(n * 0.4, math.max(0, h.Health - 5)) -- races and jobs bruise, but don't end you
		end
		calm[player] = os.clock()
		h:TakeDamage(n)
	end)

	Net.on("Eat", function(player, stand: unknown, what: unknown)
		local p = PlayerData.get(player)
		local i, id = Check.whole(stand, 1, #Menu.stands), Check.key(what, Menu.food)
		if not p or not i or not id then
			return
		end
		local s, food = Menu.stands[i], Menu.food[id]
		if not table.find(Menu.menus[s.kind].menu, id) or Where.flat(player, s.x, s.z) > REACH then
			return
		end
		if p.money < food.price then
			Net.tell(player, "Say", `That’s ${food.price}, and you have ${p.money}.`)
			return
		end
		PlayerData.pay(player, -food.price)
		Health.eat(player, id)
	end)

	Net.on("Aid", function(player)
		for _, a in Menu.aid do
			if Where.flat(player, a[1], a[3]) < REACH then
				Net.tell(player, "Say", if mend(player, 100) > 0 then "All patched up. Mind how you go." else "You’re in perfect health.")
				return
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		calm[player] = nil
	end)
end

function Health.start()
	PlayerData.onReady(function(player)
		local function spawned(character: Model)
			local h = character:WaitForChild("Humanoid", 10)
			if h and h:IsA("Humanoid") then
				h.Died:Connect(function()
					PlayerData.count(player, "faints")
					local p = PlayerData.get(player)
					if p and p.money > 0 then
						PlayerData.pay(player, -math.min(p.money, Config.RESPAWN_FEE), "First aid")
					end
				end)
			end
		end
		player.CharacterAdded:Connect(spawned)
		if player.Character then
			spawned(player.Character)
		end
	end)
	while true do -- a little comes back by itself, up to half
		task.wait(1)
		local now = os.clock()
		for _, player in Players:GetPlayers() do
			local h = humanoid(player)
			if h and h.Health < 50 and now - (calm[player] or 0) > 8 then
				h.Health = math.min(50, h.Health + 1.5)
			end
		end
	end
end

return Health
