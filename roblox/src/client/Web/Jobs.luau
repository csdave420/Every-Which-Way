--!nonstrict
-- Shifts at Comet Park and on the bungee bridge. They're played here; the server works out what they pay.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local JobList = require(Shared.Data.Jobs)
local Net = require(Shared.Net)
local Num = require(Shared.Util.Num)
local State = require(script.Parent.Parent.Controllers.State)
local Js = require(script.Parent.Js)
local Stage = require(script.Parent.Stage)
local Jobs = {}
local G = Stage.G
Jobs.J = { on = nil }
Jobs.JOBS = {}

function Jobs.cash(n)
	return Num.cash(n)
end
function Jobs.rank(id)
	return math.min(5, (State.p.jobs[id] or 0) // 3)
end
function Jobs.wage(id)
	local d = Jobs.JOBS[id]
	local extra = if d.bonus then d.bonus() else nil
	return math.floor(d.base * (if Js.T(extra) then extra else 1) * (1 + Jobs.rank(id) * 0.1) + 0.5)
end
function Jobs.startJob(id)
	local d = Jobs.JOBS[id]
	if id == "jumpm" and G.locked("bungee") then
		return G.onNeed("bungee")
	elseif d.need and not State.p.lic[d.need] then
		return G.askLicence(d.need)
	end
	Net.ask("Shift", "start", id)
	if d.run then
		d.run()
	else
		require(script.Parent.Games.Steps).begin(id) -- a job done out in the park, a step at a time
	end
	return nil
end
function Jobs.shift(id, q, tips, words)
	tips = tips or 0
	local before, base = Jobs.rank(id), math.floor(Jobs.wage(id) * (0.35 + 0.75 * math.clamp(q, 0, 1)) + 0.5)
	State.p.jobs[id] = (State.p.jobs[id] or 0) + 1
	Net.ask("Shift", "end", id, q, tips)
	G.sfx("win")
	G.onShift({
		id = id,
		title = `{Num.cash(base + math.floor(tips + 0.5))} earned`,
		text = `{words or ""} {Num.cash(base)} pay{if tips >= 1 then ` and {Num.cash(tips)} in tips` else ""}.{if Jobs.rank(id) > before then " You got a pay rise!" else ""}`,
	})
end
Jobs.list = JobList
return Jobs
