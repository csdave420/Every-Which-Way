--!strict
-- Buying abilities and better models. You can buy your first of anything anywhere; better ones are sold at the store itself.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Options = require(Shared.Data.Options)
local Goods = require(Shared.Data.Shop) :: any
local PlayerData = require(script.Parent.PlayerData)
local Where = require(script.Parent.Where)

local Shop = {}
local STORE_REACH = 22 -- metres from the middle of the store

function Shop.owned(p: PlayerData.Profile, id: string): number -- the best one you have, or 0
	for tier = #Goods.able[id].models, 1, -1 do
		if p.own[id .. tier] then
			return tier
		end
	end
	return 0
end

function Shop.using(p: PlayerData.Profile, id: string): number
	local tier = p.model[id]
	return if tier and p.own[id .. tier] then tier else Shop.owned(p, id)
end

function Shop.init()
	Net.on("Buy", function(player, what: unknown, which: unknown)
		local p, id = PlayerData.get(player), Check.key(what, Goods.able)
		if not p or not id then
			return
		end
		local item = Goods.able[id]
		local tier = Check.whole(which, 1, #item.models)
		if not tier or p.own[id .. tier] then
			return
		end
		local model = item.models[tier]
		if p.money < model.price then
			Net.tell(player, "Say", `You need ${model.price - p.money} more for that.`)
			return
		end
		if tier > 1 then
			local store = Goods.stores[item.store]
			if Where.flat(player, store.x, store.z) > STORE_REACH then
				Net.tell(player, "Say", `Better models are sold at {store.name}. It’s on your map.`)
				return
			end
		end
		p.own[id .. tier] = true
		p.model[id] = tier
		PlayerData.pay(player, -model.price)
		PlayerData.push(player, "own", "model")
		Net.tell(player, "Big", model.name, if tier > 1 then "It’s yours, and it’s the one you’ll use now." else `{item.name}: {item.what}.`)
	end)
	Net.on("Model", function(player, what: unknown, which: unknown)
		local p, id = PlayerData.get(player), Check.key(what, Goods.able)
		local tier = Check.whole(which, 1, 3)
		if p and id and tier and p.own[id .. tier] then
			p.model[id] = tier
			PlayerData.push(player, "model")
		end
	end)
	Net.on("Option", function(player, key: unknown, value: unknown)
		local p = PlayerData.get(player)
		if not p then
			return
		end
		if key == "last" and Check.key(value, Goods.able) then
			p.opt.last = value
		elseif Options.ok(key, value) then
			p.opt[key :: string] = if type(value) == "number" then math.floor(value * 100 + 0.5) / 100 else value
		else
			return
		end
		PlayerData.push(player, "opt")
	end)
end

return Shop
