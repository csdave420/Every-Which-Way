--!strict
-- The wind, the same for everybody: it wanders over minutes, strengthens and turns as you climb, and rises over hills.
local Places = require(script.Parent.Parent.Data.Places) :: any
local Config = require(script.Parent.Parent.Config)

local Wind = {}
local sin, cos, clamp = math.sin, math.cos, math.clamp
export type Air = { x: number, z: number, up: number, a: number, s: number }

function Wind.base(t: number, power: number): (number, number) -- which way it blows, and how hard in metres a second
	return 0.9 + t / 900 + 0.8 * sin(t / 240) + 0.25 * sin(t / 95), (6.5 + 1.9 * sin(t / 71 + 1) + sin(t / 29)) * power
end

-- height(x, z) gives the ground, all in metres. `out` is filled in and returned, so nothing is allocated each frame.
function Wind.at(t: number, power: number, x: number, y: number, z: number, height: (number, number) -> number, out: Air): Air
	local a, s = Wind.base(t, power)
	local g = height(x, z)
	local h = math.max(0, y - g)
	local gust = sin(x / 130 + t * 0.5 + sin(z / 90)) * sin(z / 110 - t * 0.37)
	s *= (0.36 + 0.5 * math.sqrt(clamp(h / 90, 0, 1)) + math.min(math.max(y, 0), 800) / 1300) * (1 + 0.32 * gust)
	if y < Config.BASE + 32 and x * x + z * z < 230 * 230 then
		s *= 0.6
	end
	a += math.min(math.max(y - Config.BASE, 0), 600) / 450 * 4.7 + 0.2 * sin(x / 170 + z / 140 + t * 0.23)
	out.a, out.s, out.x, out.z, out.up = a, s, sin(a) * s, cos(a) * s, 0
	if h < 320 then
		local e = 32
		local d = (out.x * (height(x + e, z) - height(x - e, z)) + out.z * (height(x, z + e) - height(x, z - e))) / (2 * e)
		out.up = clamp(d * (if d > 0 then 0.95 else 0.5) * math.exp(-h / 90), -3, 5)
	end
	return out
end

-- columns of warm rising air, which lean with the wind
function Wind.lift(t: number, power: number, x: number, y: number, z: number, top: number): number
	if y >= top then
		return 0
	end
	local a, s = Wind.base(t, power)
	local k = math.min(75, s * 9) * clamp(y / 470, 0, 1.4)
	local lx, lz = sin(a + 2.4) * k, cos(a + 2.4) * k
	local best = 0
	for _, c in Places.thermals do
		local dx, dz = x - c.x - lx, z - c.z - lz
		local d2 = (dx * dx + dz * dz) / (c.r * c.r)
		if d2 < 1 then
			best = math.max(best, 6.5 * (1 - d2) * (1 - clamp((y - top + 40) / 40, 0, 1)))
		end
	end
	return best
end

return Wind
