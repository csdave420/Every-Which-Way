--!nonstrict
-- The same wind as everything else on the island, under the names the web game used.
local Space = require(script.Parent.Parent.Controllers.Space)
local Wind = {}
Wind.air = setmetatable({ power = 1, season = 1, heat = 1 }, {
	__index = function(_, k)
		if k == "s" then
			return Space.wind(0, 60, 0).s
		elseif k == "a" then
			return Space.wind(0, 60, 0).a
		elseif k == "t" then
			return Space.time()
		end
		return nil
	end,
})
function Wind.windAt(x, y, z, o)
	local w = Space.wind(x, y, z)
	o = o or {}
	o.x, o.z, o.up, o.a, o.s = w.x, w.z, w.up, w.a, w.s
	return o
end
function Wind.thermalAt(x, y, z, top)
	return Space.lift(x, y, z, top)
end
function Wind.lean(y, o)
	local w = Space.wind(0, 60, 0)
	local k = math.min(75, w.s * 9) * math.clamp(y / 470, 0, 1.4)
	o.x, o.z = math.sin(w.a + 2.4) * k, math.cos(w.a + 2.4) * k
	return o
end
return Wind
