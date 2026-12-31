--!nonstrict
-- The bits of JavaScript the web game's code leans on, so the translated modules in Play behave exactly as they did there.
-- Lists count from 0, as in the original: { [0] = "a", "b" }.
local Js = {}
type List = { [number]: any }

-- true for anything JavaScript counts as true
function Js.T(v: any): boolean
	return v ~= nil and v ~= false and v ~= 0 and v ~= "" and v == v
end
function Js.LEN(a: any): number
	if type(a) == "string" then
		return utf8.len(a) or #a
	end
	return if a[0] == nil then #a else #a + 1
end
local LEN = Js.LEN

-- a value as words
function Js.S(v: any): string
	if type(v) == "number" then
		if v == math.floor(v) and math.abs(v) < 1e15 then
			return string.format("%d", v)
		end
		return tostring(v)
	elseif v == nil then
		return "undefined"
	elseif type(v) == "table" and rawget(v, 0) ~= nil then
		return Js.join(v, ",")
	end
	return tostring(v)
end
local S = Js.S

function Js.HYP(a: number?, b: number?, c: number?): number
	if a == nil then
		return 0 / 0 -- something without a number: nothing is nearer or further than that
	end
	return math.sqrt(a * a + (b or 0) * (b or 0) + (c or 0) * (c or 0))
end

----- maps and sets, which remember the order things went in
local Bag = {}
Bag.__index = Bag
local function bag(from: any, pairs: boolean): any
	local b = setmetatable({ ks = {}, vs = {}, at = {}, n = 0, size = 0, pairs = pairs }, Bag) :: any
	if from then
		for _, v in Js.OF(from) do
			if pairs then
				b:set(v[0], v[1])
			else
				b:add(v)
			end
		end
	end
	return b
end
local GONE = {}
function Bag.set(b: any, k: any, v: any): any
	local i = b.at[k]
	if not i then
		b.n += 1
		b.size += 1
		i = b.n
		b.at[k] = i
		b.ks[i] = k
	end
	b.vs[i] = if v == nil then GONE else v
	return b
end
function Bag.add(b: any, k: any): any
	return Bag.set(b, k, k)
end
function Bag.get(b: any, k: any): any
	local i = b.at[k]
	local v = if i then b.vs[i] else nil
	return if v == GONE then nil else v
end
function Bag.has(b: any, k: any): boolean
	return b.at[k] ~= nil
end
function Bag.delete(b: any, k: any): boolean
	local i = b.at[k]
	if i then
		b.at[k], b.ks[i], b.vs[i] = nil, GONE, GONE
		b.size -= 1
	end
	return i ~= nil
end
function Bag.clear(b: any)
	table.clear(b.ks)
	table.clear(b.vs)
	table.clear(b.at)
	b.n, b.size = 0, 0
end
Js.Set = {
	new = function(from: any): any
		return bag(from, false)
	end,
}
Js.Map = {
	new = function(from: any): any
		return bag(from, true)
	end,
}

----- going through things in order
local function step(a: List, i: number): (number?, any)
	i += 1
	local v = a[i]
	if v == nil then
		return nil, nil
	end
	return i, v
end
local function stepBag(b: any, i: number): (number?, any)
	repeat
		i += 1
		if i > b.n then
			return nil, nil
		end
	until b.ks[i] ~= GONE
	return i, if b.pairs then { [0] = b.ks[i], b.vs[i] } else b.ks[i]
end
function Js.OF(a: any): (any, any, number)
	if type(a) == "string" then
		a = Js.split(a, "")
	elseif getmetatable(a) == Bag then
		return stepBag, a, 0
	end
	return step, a, -1
end
local OF = Js.OF

----- lists
function Js.pack(...: any): List
	local n = select("#", ...)
	local a: List = {}
	for i = 1, n do
		a[i - 1] = (select(i, ...))
	end
	return a
end
function Js.unpack(a: any): ...any
	if getmetatable(a) == Bag then
		a = Js.Array.from(a)
	end
	if a[0] == nil then
		return
	end
	return table.unpack(a, 0, #a)
end
function Js.cat(...: any): List
	local out: List, n = {}, 0
	for i = 1, select("#", ...) do
		for _, v in OF((select(i, ...))) do
			out[n] = v
			n += 1
		end
	end
	return out
end
function Js.push(a: List, ...: any): number
	local n = LEN(a)
	for i = 1, select("#", ...) do
		a[n] = (select(i, ...))
		n += 1
	end
	return n
end
function Js.pop(a: List): any
	local n = LEN(a)
	if n == 0 then
		return nil
	end
	local v = a[n - 1]
	a[n - 1] = nil
	return v
end
function Js.shift(a: List): any
	local v = a[0]
	if v ~= nil then
		a[0] = a[1]
		if a[1] ~= nil then
			table.remove(a, 1)
		end
	end
	return v
end
function Js.unshift(a: List, v: any)
	if a[0] ~= nil then
		table.insert(a, 1, a[0])
	end
	a[0] = v
end
function Js.cut(a: List, n: number) -- a.length = n
	for i = LEN(a) - 1, n, -1 do
		a[i] = nil
	end
end
function Js.map(a: List, f: (any, number, List) -> any): List
	local out: List = {}
	for i = 0, LEN(a) - 1 do
		out[i] = f(a[i], i, a)
	end
	return out
end
function Js.forEach(a: any, f: (any, any, any) -> ())
	if getmetatable(a) == Bag then
		for i = 1, a.n do
			if a.ks[i] ~= GONE then
				f(a.vs[i], a.ks[i], a)
			end
		end
		return
	end
	for i = 0, LEN(a) - 1 do
		f(a[i], i, a)
	end
end
function Js.filter(a: List, f: any): List
	local out: List, n = {}, 0
	for i = 0, LEN(a) - 1 do
		local v = a[i]
		if f == Js.Boolean and Js.T(v) or f ~= Js.Boolean and Js.T(f(v, i, a)) then
			out[n] = v
			n += 1
		end
	end
	return out
end
function Js.find(a: List, f: (any, number, List) -> any): any
	for i = 0, LEN(a) - 1 do
		if Js.T(f(a[i], i, a)) then
			return a[i]
		end
	end
	return nil
end
function Js.findIndex(a: List, f: (any, number, List) -> any): number
	for i = 0, LEN(a) - 1 do
		if Js.T(f(a[i], i, a)) then
			return i
		end
	end
	return -1
end
function Js.some(a: List, f: (any, number, List) -> any): boolean
	return Js.findIndex(a, f) >= 0
end
function Js.every(a: List, f: (any, number, List) -> any): boolean
	for i = 0, LEN(a) - 1 do
		if not Js.T(f(a[i], i, a)) then
			return false
		end
	end
	return true
end
function Js.reduce(a: List, f: (any, any, number, List) -> any, from: any): any
	local at = 0
	if from == nil then
		from, at = a[0], 1
	end
	for i = at, LEN(a) - 1 do
		from = f(from, a[i], i, a)
	end
	return from
end
-- steady, like JavaScript's, and happy with a comparison that changes its mind (the games shuffle that way)
function Js.sort(a: List, f: ((any, any) -> number)?): List
	local n = LEN(a)
	local from, to = table.create(n), table.create(n)
	for i = 1, n do
		from[i] = a[i - 1]
	end
	local function after(p: any, q: any): boolean
		if f then
			return f(p, q) > 0
		end
		return S(p) > S(q)
	end
	local wide = 1
	while wide < n do
		for low = 1, n, wide * 2 do
			local mid, high = math.min(low + wide, n + 1), math.min(low + wide * 2, n + 1)
			local i, j = low, mid
			for k = low, high - 1 do
				if i < mid and (j >= high or not after(from[i], from[j])) then
					to[k] = from[i]
					i += 1
				else
					to[k] = from[j]
					j += 1
				end
			end
		end
		from, to = to, from
		wide *= 2
	end
	for i = 1, n do
		a[i - 1] = from[i]
	end
	return a
end
local function span(n: number, from: number?, to: number?): (number, number)
	local a, b = from or 0, to or n
	if a < 0 then
		a = math.max(0, n + a)
	end
	if b < 0 then
		b = n + b
	end
	return a, math.min(n, b)
end
function Js.slice(a: any, from: number?, to: number?): any
	local lo, hi = span(LEN(a), from, to)
	if type(a) == "string" then
		if lo >= hi then
			return ""
		end
		local stop = utf8.offset(a, hi + 1)
		return a:sub(utf8.offset(a, lo + 1) or 1, (stop or #a + 1) - 1)
	end
	local out: List = {}
	for i = lo, hi - 1 do
		out[i - lo] = a[i]
	end
	return out
end
function Js.splice(a: List, at: number, cut: number?, ...: any): List
	local n = LEN(a)
	if at < 0 then
		at = math.max(0, n + at)
	end
	local drop = math.clamp(cut or n - at, 0, math.max(0, n - at))
	local tail, out = Js.slice(a, at + drop), Js.slice(a, at, at + drop)
	Js.cut(a, at)
	Js.push(a, ...)
	for _, v in OF(tail) do
		a[LEN(a)] = v
	end
	return out
end
function Js.concat(a: any, ...: any): any
	if type(a) == "string" then
		return a .. S(...)
	end
	local out = Js.slice(a)
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) == "table" and (v[0] ~= nil or next(v) == nil) then
			for _, q in OF(v) do
				out[LEN(out)] = q
			end
		else
			out[LEN(out)] = v
		end
	end
	return out
end
function Js.join(a: List, by: string?): string
	local t = {}
	for i = 0, LEN(a) - 1 do
		t[i + 1] = S(a[i])
	end
	return table.concat(t, by or ",")
end
function Js.indexOf(a: any, v: any): number
	if type(a) == "string" then
		local at = a:find(v, 1, true)
		return if at then at - 1 else -1
	end
	for i = 0, LEN(a) - 1 do
		if a[i] == v then
			return i
		end
	end
	return -1
end
function Js.includes(a: any, v: any): boolean
	return v ~= nil and Js.indexOf(a, v) >= 0
end
function Js.reverse(a: List): List
	local n = LEN(a)
	for i = 0, math.floor(n / 2) - 1 do
		a[i], a[n - 1 - i] = a[n - 1 - i], a[i]
	end
	return a
end
function Js.flat(a: List): List
	return Js.concat({}, Js.unpack(a))
end
function Js.flatMap(a: List, f: (any, number, List) -> any): List
	return Js.flat(Js.map(a, f))
end
function Js.fill(a: List, v: any): List
	for i = 0, ((a :: any).n or LEN(a)) - 1 do
		a[i] = v
	end
	return a
end
Js.NAN = 0 / 0 -- what's left when a number is missing: every comparison with it is false
function Js.at(a: List, i: number, o: any?): any
	if a.P then -- a point along a path, not an item in a list
		return a:at(i, o)
	end
	return a[if i < 0 then LEN(a) + i else i]
end
function Js.keys(a: any): List
	local out: List, n = {}, 0
	if not a.ks then -- a plain list: its places
		for i = 0, LEN(a) - 1 do
			out[i] = i
		end
		return out
	end
	for i = 1, a.n do
		if a.ks[i] ~= GONE then
			out[n] = a.ks[i]
			n += 1
		end
	end
	return out
end
function Js.values(a: any): List
	local out: List, n = {}, 0
	for i = 1, a.n do
		if a.ks[i] ~= GONE then
			out[n] = a.vs[i]
			n += 1
		end
	end
	return out
end
function Js.entries(a: any): List
	if getmetatable(a) == Bag then
		return Js.Array.from(a)
	end
	return Js.map(a, function(v, i)
		return { [0] = i, v }
	end)
end

----- words
function Js.toFixed(v: number, n: number?): string
	return string.format("%." .. (n or 0) .. "f", v)
end
function Js.toUpperCase(s: string): string
	return s:upper()
end
function Js.toLowerCase(s: string): string
	return s:lower()
end
function Js.padStart(s: any, n: number, with: string?): string
	s = S(s)
	return string.rep(with or " ", n - #s) .. s
end
function Js.split(s: string, by: string): List
	local out: List, n = {}, 0
	if by == "" then
		for _, c in utf8.codes(s) do
			out[n] = utf8.char(c)
			n += 1
		end
		return out
	end
	for _, part in string.split(s, by) do
		out[n] = part
		n += 1
	end
	return out
end
function Js.startsWith(s: string, with: string): boolean
	return s:sub(1, #with) == with
end
function Js.endsWith(s: string, with: string): boolean
	return with == "" or s:sub(-#with) == with
end
function Js.trim(s: string): string
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
function Js.charAt(s: string, i: number): string
	return Js.slice(s, i, i + 1)
end
function Js.rep(s: string, n: number): string
	return string.rep(s, n)
end
function Js.toString(v: any): string
	return S(v)
end
function Js.toLocaleString(v: number): string
	local s = string.format("%d", math.abs(v))
	s = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
	return (if v < 0 then "-" else "") .. s
end
Js.regex = function(p: string, _: string): any -- only the patterns the game uses
	return {
		p = if p == "^." then "first" else p,
		test = function(s: string): boolean
			return s:match("^[AEIOU]") ~= nil
		end,
	}
end
function Js.replace(s: string, what: any, with: any): string
	if type(what) == "table" then -- the first letter
		return with(Js.slice(s, 0, 1)) .. Js.slice(s, 1)
	end
	local a, b = s:find(what, 1, true)
	if not a or not b then
		return s
	end
	return s:sub(1, a - 1) .. (if type(with) == "function" then with(what) else with) .. s:sub(b + 1)
end

----- numbers
function Js.num(v: any): number
	if type(v) == "boolean" then
		return if v then 1 else 0
	end
	return tonumber(v) or 0
end
function Js.int(v: number): number -- v | 0
	return if v < 0 then math.ceil(v) else math.floor(v)
end
local function signed(v: number): number
	return if v >= 2 ^ 31 then v - 2 ^ 32 else v
end
function Js.bit(op: string, a: number, b: number): number
	a, b = a % 2 ^ 32, b % 2 ^ 32
	if op == "|" then
		return signed(bit32.bor(a, b))
	elseif op == "&" then
		return signed(bit32.band(a, b))
	elseif op == "^" then
		return signed(bit32.bxor(a, b))
	elseif op == "<<" then
		return signed(bit32.lshift(a, b))
	elseif op == ">>" then
		return signed(bit32.arshift(a, b))
	end
	return bit32.rshift(a, b)
end
local M = {}
Js.Math = M
for k, v in math :: any do
	M[k] = v
end
M.PI = math.pi
M.hypot = Js.HYP
M.random = function(): number
	return math.random()
end
M.round = function(v: number): number
	return math.floor(v + 0.5)
end
M.trunc = Js.int
M.log2 = function(v: number): number
	return math.log(v, 2)
end
M.cbrt = function(v: number): number
	return math.sign(v) * math.abs(v) ^ (1 / 3)
end
M.SQRT1_2, M.SQRT2 = math.sqrt(0.5), math.sqrt(2)
M.imul = function(a: number, b: number): number
	a, b = a % 2 ^ 32, b % 2 ^ 32
	local hi, lo = math.floor(a / 65536), a % 65536
	return signed(((hi * b) % 65536 * 65536 + lo * b) % 2 ^ 32)
end
M.pow = function(a: number, b: number): number
	return a ^ b
end

----- tables with names
local orders: { [any]: { string } } = setmetatable({}, { __mode = "k" }) :: any
function Js.ordered(t: any, names: string): any -- remembers which order a table was written in
	orders[t] = string.split(names, " ")
	return t
end
Js.Object = {}
function Js.Object.keys(t: any): List
	local out: List, n, seen = {}, 0, {}
	for _, k in orders[t] or {} do
		local key: any = k
		if t[key] == nil then
			key = tonumber(k) or k
		end
		if t[key] ~= nil then
			out[n], seen[key] = key, true
			n += 1
		end
	end
	local rest = {}
	for k in t do
		if not seen[k] then
			table.insert(rest, k)
		end
	end
	table.sort(rest, function(a, b)
		if type(a) == "number" and type(b) == "number" then
			return a < b
		end
		return tostring(a) < tostring(b)
	end)
	for _, k in rest do
		out[n] = k
		n += 1
	end
	return out
end
function Js.Object.values(t: any): List
	return Js.map(Js.Object.keys(t), function(k)
		return t[k]
	end)
end
function Js.Object.entries(t: any): List
	return Js.map(Js.Object.keys(t), function(k)
		return { [0] = k, t[k] }
	end)
end
function Js.Object.assign(t: any, ...: any): any
	for i = 1, select("#", ...) do
		local from = select(i, ...)
		if from then
			for k, v in from do
				t[k] = v
			end
		end
	end
	return t
end
function Js.Object.fromEntries(a: List): any
	local t = {}
	for _, e in OF(a) do
		t[e[0]] = e[1]
	end
	return t
end
function Js.getters(t: any, gets: { [string]: () -> any }): any -- values worked out when they're asked for
	return setmetatable(t, {
		__index = function(_, k)
			local f = gets[k]
			return if f then f() else nil
		end,
	})
end
-- notes pinned to functions, which Luau functions can't hold themselves
Js.on = setmetatable({}, {
	__mode = "k",
	__index = function(t, f)
		local notes = {}
		t[f] = notes
		return notes
	end,
})
Js.Array = {}
function Js.Array.from(a: any, f: ((any, number) -> any)?): List
	local out: List, n = {}, 0
	if type(a) == "table" and a.length and getmetatable(a) ~= Bag then
		for i = 0, a.length - 1 do
			out[i] = if f then f(nil, i) else false
		end
		return out
	end
	for _, v in OF(a) do
		out[n] = if f then f(v, n) else v
		n += 1
	end
	return out
end
function Js.Array.isArray(a: any): boolean
	return type(a) == "table" and (a[0] ~= nil or next(a) == nil)
end
function Js.Array.new(n: number): any
	return { n = n }
end
setmetatable(Js.Array, {
	__call = function(_, n)
		return Js.Array.new(n)
	end,
})
local function numbers(n: any): any
	if type(n) == "table" then
		return Js.slice(n)
	end
	local a: List = table.create(n, 0)
	a[0] = 0
	a[n] = nil
	return a
end
Js.Float32Array = { new = numbers }
Js.Uint8Array = { new = numbers }
Js.Boolean = function(v: any): boolean
	return Js.T(v)
end
Js.Number = {
	isFinite = function(v: any): boolean
		return type(v) == "number" and math.abs(v) < math.huge
	end,
}
Js.JSON = {}
Js.typeof = function(v: any): string
	local t = type(v)
	return if t == "nil" then "undefined" elseif t == "table" then "object" else t
end
Js.performance = {
	now = function(): number
		return os.clock() * 1000
	end,
}
Js.Date = {
	now = function(): number
		return DateTime.now().UnixTimestampMillis
	end,
}
Js.setTimeout = function(f: () -> (), ms: number?): thread
	return task.delay((ms or 0) / 1000, f)
end
Js.clearTimeout = function(t: thread?)
	if type(t) == "thread" and coroutine.status(t) == "suspended" then
		pcall(task.cancel, t)
	end
end

return Js
