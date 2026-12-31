--!strict
-- Small sums used everywhere. Angles are in radians; a heading of 0 faces +Z and turns toward +X.
local Num = {}
local PI, TAU = math.pi, math.pi * 2

function Num.damp(a: number, b: number, k: number, dt: number): number
	return b + (a - b) * math.exp(-k * dt)
end

function Num.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Num.wrap(a: number): number
	return (a + PI) % TAU - PI
end

function Num.dampAngle(a: number, b: number, k: number, dt: number): number
	return a + Num.wrap(b - a) * (1 - math.exp(-k * dt))
end

function Num.smooth(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

function Num.comma(n: number): string
	local s = tostring(math.floor(math.abs(n) + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return if n < 0 then "-" .. out else out
end

function Num.cash(n: number): string
	return (if n < 0 then "-$" else "$") .. Num.comma(math.abs(n))
end

function Num.clock(t: number): string
	return string.format("%d:%04.1f", math.floor(t / 60), t % 60)
end

return Num
