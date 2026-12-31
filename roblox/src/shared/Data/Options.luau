--!strict
-- Every setting a player can change, what it may be, and what it starts as. Both sides check against this list.
export type Option = { kind: string, start: any, low: number?, high: number?, step: number?, list: { string }? }
local Options: { [string]: Option } = {
	-- how the game looks
	line = { kind = "number", start = 1, low = 0, high = 3, step = 1 }, -- ink outlines: none, you, everyone, everything
	depth = { kind = "number", start = 0.55, low = 0.1, high = 0.95, step = 0.05 }, -- how dark shadows are
	soft = { kind = "number", start = 0.06, low = 0, high = 1, step = 0.05 }, -- how soft their edges are
	punch = { kind = "number", start = 0.05, low = 0, high = 0.4, step = 0.05 }, -- contrast
	sat = { kind = "number", start = 1.05, low = 0, high = 1.8, step = 0.05 }, -- how strong the colours are
	shadow = { kind = "switch", start = true },
	-- the game
	pace = { kind = "choice", start = "Normal", list = { "Easy", "Normal", "Hard" } },
	hurt = { kind = "switch", start = true },
	invert = { kind = "switch", start = true }, -- pull back to climb
	sound = { kind = "switch", start = true },
	-- the weather, on your own screen
	wind = { kind = "number", start = 1, low = 0.2, high = 2, step = 0.1 },
	time = { kind = "choice", start = "Day", list = { "Changing", "Day", "Night" } },
	year = { kind = "choice", start = "Changing", list = { "Changing", "Spring", "Summer", "Autumn", "Winter" } },
	snow = { kind = "choice", start = "Winter", list = { "Never", "Winter", "Always" } },
	-- controllers
	look = { kind = "number", start = 1, low = 0.4, high = 2, step = 0.1 },
	flip = { kind = "switch", start = false },
	rumble = { kind = "switch", start = true },
}

local All = { list = Options }

function All.ok(key: unknown, value: unknown): boolean -- would this be a proper value for that setting?
	local o = if type(key) == "string" then Options[key] else nil
	if not o then
		return false
	elseif o.kind == "switch" then
		return type(value) == "boolean"
	elseif o.kind == "choice" then
		return type(value) == "string" and table.find(o.list :: { string }, value) ~= nil
	end
	return type(value) == "number" and value == value and value >= (o.low :: number) - 0.001 and value <= (o.high :: number) + 0.001
end

function All.get(opt: { [string]: any }?, key: string): any
	local v = opt and opt[key]
	return if All.ok(key, v) then v else Options[key].start
end

-- ready-made looks
All.looks = {
	{ "Comic", { line = 1, depth = 0.55, soft = 0.05, punch = 0.05, sat = 1.05 } },
	{ "Poster", { line = 3, depth = 0.7, soft = 0, punch = 0.25, sat = 1.3 } },
	{ "Soft", { line = 1, depth = 0.45, soft = 0.5, punch = 0, sat = 0.95 } },
	{ "Flat", { line = 2, depth = 0.35, soft = 0, punch = 0.1, sat = 1.1 } },
	{ "Off", { line = 0, depth = 0.6, soft = 1, punch = 0, sat = 1 } },
} :: { { any } }

return All
