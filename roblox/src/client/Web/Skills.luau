--!nonstrict
-- Skills and experience. The server keeps the score; this gathers small gains and sends them on.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Progress = require(Shared.Util.Progress)
local State = require(script.Parent.Parent.Controllers.State)
local Stage = require(script.Parent.Stage)
local Skills = {}
Skills.save = Stage.save
Skills.PACE = Config.PACE
Skills.hook = {}

function Skills.mode()
	return State.p.opt.pace or "Normal"
end
function Skills.has(id, skill)
	return State.has(id, skill)
end
function Skills.k(id, skill, yes, no)
	return if State.has(id, skill) then yes else if no == nil then 1 else no
end
function Skills.points(id)
	return Progress.points(State.p, id)
end
function Skills.toNext(id)
	local _, left = Progress.toward(id, State.p.xp[id] or 0)
	return left
end
function Skills.progress(id)
	return (Progress.toward(id, State.p.xp[id] or 0))
end

local bank: { [string]: number } = {}
local wait = 0
function Skills.gain(id, n, why)
	if not (n > 0) or not Progress.skills[id] then
		return
	end
	if why ~= nil then
		Net.ask("Practise", id, n, if type(why) == "table" then `{why[0]}{why[1] or ""}` else nil)
		return
	end
	bank[id] = (bank[id] or 0) + n
end
function Skills.step(dt)
	wait += dt
	if wait > 1.5 then
		wait = 0
		for id, n in bank do
			if n > 0.05 then
				Net.ask("Practise", id, n)
			end
			bank[id] = nil
		end
	end
end

return Skills
