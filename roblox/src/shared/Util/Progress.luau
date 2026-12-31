--!strict
-- Experience, levels and skill points. The same sums run on the server, which decides, and on screens, which only show.
local Trees = require(script.Parent.Parent.Data.Trees) :: any

local Progress = {}
export type Skill = { id: string, name: string, text: string, up: string? }
export type Profile = {
	xp: { [string]: number },
	tree: { [string]: { [string]: boolean } },
	[string]: any,
}

local NEED: { number } = Trees.need
local skills: { [string]: { Skill } } = {}
local byId: { [string]: { [string]: Skill } } = {}
for id, tree in Trees.trees do
	skills[id], byId[id] = {}, {}
	for _, col in tree.cols do
		for _, s in col.skills do
			table.insert(skills[id], s)
			byId[id][s.id] = s
		end
	end
end
Progress.skills = skills

function Progress.earned(id: string, xp: number): number
	local n = 0
	for i = 1, math.min(#NEED, #skills[id]) do
		if xp >= NEED[i] then
			n = i
		end
	end
	return n
end

function Progress.level(id: string, xp: number): number
	return Progress.earned(id, xp) + 1
end

-- how far to the next level, from 0 to 1, and the experience still needed
function Progress.toward(id: string, xp: number): (number, number)
	local e = Progress.earned(id, xp)
	if e >= #skills[id] then
		return 1, 0
	end
	local from = if e > 0 then NEED[e] else 0
	return (xp - from) / (NEED[e + 1] - from), math.ceil(NEED[e + 1] - xp)
end

function Progress.most(id: string): number
	return NEED[math.max(#skills[id], 10)]
end

function Progress.spent(p: Profile, id: string): number
	local n = 0
	for _ in p.tree[id] or {} do
		n += 1
	end
	return n
end

function Progress.points(p: Profile, id: string): number
	return math.max(0, Progress.earned(id, p.xp[id] or 0) - Progress.spent(p, id))
end

function Progress.has(p: Profile, id: string, skill: string): boolean
	local t = p.tree[id]
	return t ~= nil and t[skill] == true
end

function Progress.canLearn(p: Profile, id: string, skill: string): boolean
	local s = byId[id] and byId[id][skill]
	if not s or Progress.has(p, id, skill) or Progress.points(p, id) < 1 then
		return false
	end
	return s.up == nil or Progress.has(p, id, s.up)
end

return Progress
