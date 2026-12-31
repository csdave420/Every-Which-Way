--!strict
-- Tests for anything a player's device sends. A changed game client can send any value at all, so nothing is trusted.
local Check = {}

function Check.number(v: unknown, low: number, high: number): number?
	if type(v) ~= "number" or v ~= v or v < low or v > high then
		return nil
	end
	return v
end

function Check.whole(v: unknown, low: number, high: number): number?
	local n = Check.number(v, low, high)
	return if n and n % 1 == 0 then n else nil
end

function Check.word(v: unknown, longest: number): string?
	return if type(v) == "string" and #v > 0 and #v <= longest then v else nil
end

function Check.key(v: unknown, set: { [string]: any }): string?
	return if type(v) == "string" and #v <= 40 and set[v] ~= nil then v else nil
end

return Check
