--!strict
-- A line through points, measured along its length. Races, the downhill courses and drift events all follow one.
local Path = {}
Path.__index = Path

export type Path = typeof(setmetatable({} :: { P: { Vector3 }, L: { number }, len: number, closed: boolean }, Path))

function Path.new(points: { { number } }, closed: boolean?): Path
	local P, L, len = {}, {}, 0
	for i, q in points do
		P[i] = Vector3.new(q[1], q[2], q[3])
		if i > 1 then
			len += (Vector3.new(P[i].X, 0, P[i].Z) - Vector3.new(P[i - 1].X, 0, P[i - 1].Z)).Magnitude
		end
		L[i] = len
	end
	return setmetatable({ P = P, L = L, len = len, closed = closed == true }, Path)
end

-- where you are `s` metres along, and which way the line runs there
function Path.at(self: Path, s: number): (Vector3, number)
	local P, L = self.P, self.L
	if self.closed then
		s = s % self.len
	end
	s = math.clamp(s, 0, self.len)
	local lo, hi = 1, #L
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if L[mid] <= s then
			lo = mid
		else
			hi = mid
		end
	end
	local a, b = P[lo], P[hi]
	local t = (s - L[lo]) / math.max(1e-6, L[hi] - L[lo])
	return a:Lerp(b, t), math.atan2(b.X - a.X, b.Z - a.Z)
end

-- the nearest point on the line, searched near `hint` when you have one
function Path.near(self: Path, x: number, z: number, hint: number?, reach: number?): (number, number)
	local best, at = math.huge, 0
	local P, L = self.P, self.L
	for i = 1, #P - 1 do
		if hint and reach and (L[i + 1] < hint - reach or L[i] > hint + reach) then
			continue
		end
		local a, b = P[i], P[i + 1]
		local dx, dz = b.X - a.X, b.Z - a.Z
		local t = math.clamp(((x - a.X) * dx + (z - a.Z) * dz) / math.max(1e-6, dx * dx + dz * dz), 0, 1)
		local ex, ez = x - a.X - dx * t, z - a.Z - dz * t
		local d = ex * ex + ez * ez
		if d < best then
			best, at = d, L[i] + (L[i + 1] - L[i]) * t
		end
	end
	return at, math.sqrt(best)
end

return Path
