--!strict
-- Rivals. Each one's whole race is worked out from the course before it starts: how fast every bend can be taken, how
-- bold they are, and when they arrive. The server uses the finish times; screens use the same sums to draw them.
local Num = require(script.Parent.Num)
local Path = require(script.Parent.Path)

local Rival = {}
export type Rival = { name: string, lane: number, T: { number }, step: number, time: number, total: number }

-- top and pull are in metres a second (and a second again); grip decides how fast bends are; nerve is about 1
function Rival.plan(path: Path.Path, laps: number, name: string, lane: number, top: number, pull: number, grip: number, nerve: number, seed: number): Rival
	local step = 6
	local total = path.len * laps
	local n = math.ceil(total / step)
	local limit = {}
	local rng = Random.new(seed)
	local wobble = rng:NextNumber() * 6
	for i = 0, n do
		local s = i * step % path.len
		local _, a = path:at(math.max(0, s - 10))
		local _, b = path:at(math.min(path.len - 0.1, s + 10))
		local bend = math.abs(Num.wrap(b - a)) / 20
		local mood = 1 + 0.035 * math.sin(i * 0.11 + wobble) + 0.02 * math.sin(i * 0.31 + wobble * 2)
		limit[i + 1] = math.min(top * mood, math.sqrt(grip / math.max(0.0008, bend)) * nerve)
	end
	for i = n, 1, -1 do -- brake in time for the next bend
		limit[i] = math.min(limit[i], math.sqrt(limit[i + 1] ^ 2 + 2 * pull * 1.1 * step))
	end
	local T, v, t = { 0 }, 1, 0.25 + rng:NextNumber() * 0.35 -- nobody's off the line at once
	T[1] = t
	for i = 2, n + 1 do
		v = math.min(limit[i], math.sqrt(v * v + 2 * pull * math.max(0.12, 1 - v / (top * 1.08)) * step))
		t += step / math.max(1, v)
		T[i] = t
	end
	return { name = name, lane = lane, T = T, step = step, time = t, total = total }
end

-- how far along they are, in metres, `t` seconds after the start
function Rival.at(r: Rival, t: number): number
	local T = r.T
	if t <= T[1] then
		return 0
	elseif t >= r.time then
		return r.total + (t - r.time) * 12 -- roll on past the line
	end
	local lo, hi = 1, #T
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if T[mid] <= t then
			lo = mid
		else
			hi = mid
		end
	end
	return (lo - 1 + (t - T[lo]) / (T[hi] - T[lo])) * r.step
end

return Rival
