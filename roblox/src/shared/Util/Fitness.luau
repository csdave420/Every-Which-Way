--!strict
-- Your overall stats: stamina, muscle and fat come from what you eat and do; respect and style from what you've done and own.
local Homes = require(script.Parent.Parent.Data.Homes)
local Progress = require(script.Parent.Progress)

local Fitness = {}
local START: { [string]: number } = { sta = 5, mus = 5, fat = 17 }

function Fitness.get(p: any, k: string): number
	return math.clamp(p.fit[k] or START[k], 0, 100)
end

local function sum(list: { [string]: number }): number
	local n = 0
	for _, v in list do
		n += v
	end
	return n
end
local function count(list: { [string]: any }): number
	local n = 0
	for _, v in list do
		if v then
			n += 1
		end
	end
	return n
end

-- licences, jobs, skill points, wins, records and treasure
function Fitness.respect(p: any): number
	local s = p.stat
	local points = 0
	for id in Progress.skills do
		points += Progress.earned(id, p.xp[id] or 0)
	end
	local wins = (s.wins or 0) + (s.aces or 0) + (s.homers or 0) * 0.3 + (s.goals or 0) * 0.3 + (s.tds or 0) * 0.5 + (s.hunts or 0)
	return 100 * (1 - math.exp(-(sum(p.jobs) * 1.5 + count(p.lic) * 4 + points + wins + count(p.best) * 1.2 + count(p.loot) * 3) / 150))
end

-- colours, prizes, the best models and homes
function Fitness.style(p: any): number
	local n = 0
	for _ in p.paint do
		n += 6
	end
	for thing in p.own do
		if thing:sub(1, 3) == "pz_" then
			if p.opt["wear_" .. thing:sub(4)] ~= false then
				n += if thing == "pz_teddy" then 8 else 5
			end
		elseif Homes.homes[thing] then
			n += Homes.homes[thing].style
		elseif thing:sub(-1) == "3" then
			n += 6
		elseif thing:sub(-1) == "2" then
			n += 2
		end
	end
	return math.clamp(n, 0, 100)
end

function Fitness.rank(respect: number): string
	return if respect < 6
		then "Newcomer"
		elseif respect < 20 then "Familiar face"
		elseif respect < 40 then "Local"
		elseif respect < 60 then "Well known"
		elseif respect < 80 then "Big name"
		else "Island legend"
end

-- what each does for you, as something to multiply by
function Fitness.lungs(p: any): number
	return 1 + 0.5 * math.clamp((Fitness.get(p, "sta") - 5) / 95, 0, 1)
end
local function heavy(p: any): number
	return math.clamp((Fitness.get(p, "fat") - 30) / 70, 0, 1)
end
function Fitness.legs(p: any): number
	return 1 + 0.07 * math.clamp((Fitness.get(p, "sta") - 5) / 95, 0, 1) - 0.12 * heavy(p)
end
function Fitness.arms(p: any): number
	return 1 + 0.2 * math.clamp((Fitness.get(p, "mus") - 5) / 95, 0, 1)
end
function Fitness.pad(p: any): number
	return 1 - 0.25 * heavy(p)
end
function Fitness.fame(p: any): number
	return 1 + 0.2 * Fitness.respect(p) / 100
end
function Fitness.charm(p: any): number
	return 1 + 0.4 * Fitness.style(p) / 100
end

-- the change after gaining or losing some. The fitter you are, the harder it is to get fitter.
function Fitness.change(now: number, k: string, by: number, pace: number): number
	local up = by > 0 and k ~= "fat"
	return math.clamp(now + (if up then by * pace * (1 - now / 110) else by), 0, 100)
end

return Fitness
