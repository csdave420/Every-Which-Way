--!strict
-- Written licence tests. Questions are picked and marked here, so the answers never leave the server.
-- Passing one opens the practical test, which the Tests system runs.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Check = require(Shared.Util.Check)
local Net = require(Shared.Net)
local TestList = require(Shared.Data.Tests)
local Questions = require(script.Parent.Parent.Data.Questions) :: any
local PlayerData = require(script.Parent.PlayerData)

local Licences = {}
type Question = { q: string, sign: string?, a: { string }, why: string }
type Paper = { id: string, right: { number }, asked: { Question }, need: number, given: number }
local papers: { [Player]: Paper } = {}
local rng = Random.new()

-- what you'd be learning to use; any one of them will do
local NEEDS: { [string]: { string } } = { boat = { "boat", "sail" } }
Licences.passed = {} :: { [Player]: { [string]: boolean } } -- written papers passed this visit: the practical comes next

local function draw(from: { Question }, n: number, into: { Question })
	local pool = table.clone(from)
	rng:Shuffle(pool)
	for i = 1, math.min(n, #pool) do
		table.insert(into, pool[i])
	end
end

function Licences.init()
	Net.on("Quiz", function(player, what: unknown)
		local p, id = PlayerData.get(player), Check.key(what, Questions.bank)
		if not p or not id or p.lic[id] then
			return
		end
		local own = false
		for _, thing in NEEDS[id] or { id } do
			own = own or p.own[thing .. "1"] or p.own[thing .. "2"] or p.own[thing .. "3"] or false
		end
		if not own then
			Net.tell(player, "Say", "Buy one first, then take the test.")
			return
		end
		local first = TestList.tests[id].needs
		if first and not p.lic[first] then
			Net.tell(player, "Say", `You need a {TestList.tests[first].name:lower()} licence before you can take the {TestList.tests[id].name:lower()} test.`)
			return
		elseif player:GetAttribute("Busy") then
			Net.tell(player, "Say", "Finish or quit what you’re doing first.")
			return
		elseif Licences.passed[player] and Licences.passed[player][id] then -- straight on to the driving
			Net.tell(player, "Marked", id, true, 0, {})
			return
		end
		local rule = Questions.paper[p.opt.pace] or Questions.paper.Normal
		local asked: { Question } = {}
		draw(Questions.bank[id].hard, rule.hard, asked)
		draw(Questions.bank[id].easy, rule.n - #asked, asked)
		rng:Shuffle(asked)
		local right, send = {}, {}
		for i, q in asked do
			local order = { 1, 2, 3 }
			rng:Shuffle(order)
			local words = {}
			for k, from in order do
				words[k] = q.a[from]
				if from == 1 then
					right[i] = k
				end
			end
			send[i] = { q = q.q, sign = q.sign, a = words }
		end
		papers[player] = { id = id, right = right, asked = asked, need = rule.need, given = os.clock() }
		Net.tell(player, "Quiz", id, send, rule.need)
	end)

	Net.on("Answer", function(player, answers: unknown)
		local paper, p = papers[player], PlayerData.get(player)
		papers[player] = nil
		if not paper or not p or type(answers) ~= "table" then
			return
		end
		if os.clock() - paper.given < #paper.right * 0.8 then
			return -- nobody reads that fast
		end
		local score, notes = 0, {}
		for i, right in paper.right do
			local good = (answers :: any)[i] == right
			if good then
				score += 1
			end
			notes[i] = { right = right, why = paper.asked[i].why, good = good }
		end
		local pass = score >= paper.need
		if pass then
			Licences.passed[player] = Licences.passed[player] or {}
			Licences.passed[player][paper.id] = true
		end
		Net.tell(player, "Marked", paper.id, pass, score, notes)
	end)

	Players.PlayerRemoving:Connect(function(player)
		papers[player], Licences.passed[player] = nil, nil
	end)
end

return Licences
