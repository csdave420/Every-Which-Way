--!nocheck
-- Comet Park jobs done out in the park
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local LEN, S, T, NAN, HYP, OF = Js.LEN, Js.S, Js.T, Js.NAN, Js.HYP, Js.OF
local W_core = require(Web.Core)
local W_play = require(Web.Player)
local W_jobs = require(Web.Jobs)
local J, G, clamp, JOBS, wage, cash, shift = W_jobs.J, W_play.G, W_core.clamp, W_jobs.JOBS, W_jobs.wage, W_jobs.cash, W_jobs.shift
local M = {}
local len, stop, begin, jobTick
function begin(id)
	local D
	D = JOBS[id]
	J.on = id
	J.D = D
	J.i = 0
	J.t = 0
	J.late = false
	J.wage = wage(id)
	D.start()
	J.steps = D.steps()
	J.limit = math.floor(len(J.steps) * 1.38 / D.speed + LEN(J.steps) * 7 + 18 + 0.5)
	G.say(S(D.name) .. ": " .. S(cash(J.wage)) .. ", more if you’re quick.")
	G.sfx("chime")
end
M.begin = begin
function stop(why)
	J.on = nil
	G.target = nil
	if T(why) then
		G.say(why)
	end
end
M.stop = stop
function jobTick(dt)
	local a, v, d, ok
	if not T(J.on) then
		return
	end
	J.t += dt
	if not T(J.late) and (J.t or NAN) > (J.limit or NAN) then
		J.late = true
		G.say("You’re late. Finish anyway for part of the pay.")
		G.sfx("bad")
	end
	a = J.steps[J.i]
	v = G.p
	d = HYP(v.x - a.x, v.z - a.z)
	J.say = a.say
	G.target = a
	ok = if a.t == "stop" then d < (a.r or NAN) and (not T(a.y) or math.abs(v.y - a.y) < 5) else HYP(d, v.y - a.y) < (a.r or NAN)
	if T(a.hold) and ok then
		local n = math.floor((if a.h ~= nil then a.h else 0) / 0.42)
		a.h = (if a.h ~= nil then a.h else 0) + dt
		if math.floor(a.h / 0.42) > n then
			G.sfx("clicker")
		end
		ok = (a.h or NAN) >= (a.hold or NAN)
	end
	if not ok then
		return
	end
	G.sfx("tick2")
	do
		if a.done ~= nil then
			a.done()
		end
	end
	do
		J.i += 1
		local _1 = J.i
		if _1 >= LEN(J.steps) then
			local id = J.on
			local left = clamp(1 - J.t / J.limit)
			local n = LEN(J.steps)
			stop()
			shift(id, if T(J.late) then 0.3 else clamp(0.6 + left * 0.6), 0, S(n) .. " steps done" .. (if T(J.late) then ", a little late" else "") .. ".")
		end
	end
end
M.jobTick = jobTick
len = function(L)
	local d = 0
	local p = G.p
	for _, s in OF(L) do
		if s.x == nil then
			continue
		end
		d += HYP(s.x - p.x, s.z - p.z)
		p = s
	end
	return d
end
return M
