-- A stand-in for the Roblox engine, big enough to run the whole game here: objects, events, time, remotes, saved data,
-- rays against the real island, and a simple walking character. Property names and types are checked against Roblox's own list.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local rb = require("@lune/roblox")
local serde = require("@lune/serde")
local Vector3, CFrame, Color3, Enum = rb.Vector3, rb.CFrame, rb.Color3, rb.Enum
local db = rb.getReflectionDatabase()
local ROOT = process.cwd
if ROOT:sub(-1) ~= "/" then ROOT ..= "/" end

local M = { problems = {}, warnings = {}, rays = 0 }
local clock, EPOCH = 0, 1798700000
local function problem(s) if not M.problems[s] then M.problems[s] = 0 end M.problems[s] += 1 end
M.problem = problem

----- time and threads
local queue, serial = {}, 0
local function wake(at, co, ...)
	serial += 1
	table.insert(queue, { at = at, n = serial, co = co, side = M.side, args = table.pack(...) })
end
local function run(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then problem("ERROR " .. tostring(err) .. "\n" .. debug.traceback(co):sub(1, 700)) end
end
local tasklib = {}
function tasklib.wait(t) local from = clock wake(clock + math.max(t or 0, 1e-4), coroutine.running()) coroutine.yield() return clock - from end
function tasklib.spawn(f, ...) local co = if type(f) == "thread" then f else coroutine.create(f) run(co, ...) return co end
function tasklib.defer(f, ...) local co = coroutine.create(f) wake(clock, co, ...) return co end
function tasklib.delay(t, f, ...) local co = coroutine.create(f) wake(clock + t, co, ...) return co end
function tasklib.cancel() end
local function pump()
	while true do
		local best
		for i, q in queue do if q.at <= clock and (not best or q.at < queue[best].at or (q.at == queue[best].at and q.n < queue[best].n)) then best = i end end
		if not best then break end
		local q = queue[best] queue[best] = queue[#queue] queue[#queue] = nil
		M.side = q.side or M.side run(q.co, table.unpack(q.args, 1, q.args.n))
	end
end

----- events
local Signal = {} Signal.__index = Signal
local function signal() return setmetatable({ list = {} }, Signal) end
function Signal:Connect(f) assert(type(f) == "function", "Connect needs a function") local c = { Connected = true, f = f, side = M.side } table.insert(self.list, c) function c.Disconnect() c.Connected = false local i = table.find(self.list, c) if i then table.remove(self.list, i) end end return c end
function Signal:Once(f) local c c = self:Connect(function(...) c.Disconnect() f(...) end) return c end
function Signal:Wait() local co = coroutine.running() self:Once(function(...) wake(clock, co, ...) end) return coroutine.yield() end
function Signal:Fire(...) for _, c in table.clone(self.list) do if c.Connected then local was = M.side M.side = c.side or was tasklib.spawn(c.f, ...) M.side = was end end end
M.signal = signal

----- objects
local Inst = {}
local proxies = setmetatable({}, { __mode = "k" })
local function chain(class) local out = {} while class do local c = db:FindClass(class) if not c then break end table.insert(out, c) if class == "Instance" or class == "Object" then break end class = c.Superclass end return out end
local chains = {}
local function classes(class) local c = chains[class] if not c then c = chain(class) chains[class] = c end return c end
local propsOf = {}
local function prop(class, name)
	local t = propsOf[class] if not t then t = {} propsOf[class] = t end
	local p = t[name] if p ~= nil then return p end
	for _, c in classes(class) do local q = c.Properties[name] if q then t[name] = q return q end end
	t[name] = false return false
end
local function default(class, name) for _, c in classes(class) do local v = c.DefaultProperties[name] if v ~= nil then return v end end return nil end
local EXTRA = { MeshId = true, Parent = true, Name = true, SelectionGroup = "boolean", PrimaryPart = true, CurrentCamera = true, ScreenInsets = true }
local MINE = { side = true, stick = true, keys = true, look = true, dive = true, jump = true, kicked = true }
local EVENTS = { Touched = 1, ChildAdded = 1, ChildRemoved = 1, DescendantAdded = 1, DescendantRemoving = 1, AncestryChanged = 1, Changed = 1, Destroying = 1, Activated = 1, InputBegan = 1, InputEnded = 1, InputChanged = 1, MouseButton1Down = 1, MouseButton1Up = 1, Died = 1, Triggered = 1, OnServerEvent = 1, OnClientEvent = 1,
	PlayerAdded = 1, PlayerRemoving = 1, CharacterAdded = 1, CharacterRemoving = 1, Chatted = 1, Heartbeat = 1, PreSimulation = 1, PreRender = 1, RenderStepped = 1, Stepped = 1, PromptTriggered = 1, WindowFocusReleased = 1, LastInputTypeChanged = 1, TouchPinch = 1, StateChanged = 1, Completed = 1, MouseEnter = 1, MouseLeave = 1 }
local WANT = { Bool = "boolean", String = "string", Float32 = "number", Float64 = "number", Int32 = "number", Int64 = "number", Vector2 = "Vector2", Vector3 = "Vector3", CFrame = "CFrame", Color3 = "Color3", UDim = "UDim", UDim2 = "UDim2", Font = "Font", NumberSequence = "NumberSequence", ColorSequence = "ColorSequence", NumberRange = "NumberRange", ContentId = "string", Content = "string" }
local methods = {}
local typeOf
local function isA(o, class) for _, c in classes(rawget(o, "_class")) do if c.Name == class then return true end end return class == "Instance" end
local mt
local function new(class)
	if not db:FindClass(class) then error("no such class " .. class) end
	local o = setmetatable({ _class = class, _p = {}, _kids = {}, _attr = {}, _sig = {}, _psig = {}, _asig = {}, _tags = {} }, mt)
	return o
end
M.new = new
local function fireUp(o, name, what) local p = o while p do local s = p._sig[name] if s then s:Fire(what) end p = p._p.Parent end end
local function each(o, f) f(o) for _, k in table.clone(o._kids) do each(k, f) end end
local function setParent(o, parent)
	local old = o._p.Parent if old == parent then return end
	if old then
		each(o, function(d) fireUp(old, "DescendantRemoving", d) for t in d._tags do M.tagged(t, d, false) end end)
		local i = table.find(old._kids, o) if i then table.remove(old._kids, i) end
		if old._sig.ChildRemoved then old._sig.ChildRemoved:Fire(o) end
	end
	o._p.Parent = parent
	if parent then
		table.insert(parent._kids, o)
		if parent._sig.ChildAdded then parent._sig.ChildAdded:Fire(o) end
		each(o, function(d) fireUp(parent, "DescendantAdded", d) for t in d._tags do M.tagged(t, d, true) end end)
	end
	each(o, function(d) if d._sig.AncestryChanged then d._sig.AncestryChanged:Fire(o, parent) end end)
end
mt = {
	__index = function(o, k)
		local special = rawget(o, "_get") if special and special[k] then return special[k](o) end
		local v = o._p[k] if v ~= nil then return v end
		local class = o._class
		if k == "ClassName" then return class elseif k == "Name" then return class end
		if methods[k] then return methods[k] end
		if EVENTS[k] then local s = o._sig[k] if not s then s = signal() o._sig[k] = s end return s end
		if k == "Position" and isA(o, "BasePart") then return o.CFrame.Position end
		if k == "Parent" or k == "PrimaryPart" then return nil end
		if k == "AbsolutePosition" then return rb.Vector2.zero end
		if k == "AbsoluteSize" and class ~= "ScreenGui" then return rb.Vector2.zero end -- nothing is laid out here
		if k == "AbsoluteSize" then return M.workspace.CurrentCamera.ViewportSize - rb.Vector2.new(0, 40) end
		local q = prop(class, k)
		if q then return default(class, k) end
		for _, c in o._kids do if c.Name == k then return c end end
		if EXTRA[k] or MINE[k] then return nil end
		error(`{k} is not a valid member of {class} "{o:GetFullName()}"`, 2)
	end,
	__newindex = function(o, k, v)
		if k == "Parent" then return setParent(o, v) end
		local class = o._class
		if k == "Position" and isA(o, "BasePart") then o._p.CFrame = CFrame.new(v) * o.CFrame.Rotation return end
		local q = prop(class, k)
		if not q and not EXTRA[k] and not MINE[k] and k ~= "Name" then problem(`{class} has no property {k}`) end
		if q and v ~= nil then
			local want = q.Datatype
			if type(want) == "string" and WANT[want] then local got = typeOf(v) if got ~= WANT[want] then problem(`{class}.{k} wants {want} but got {got}`) end
			elseif type(want) == "string" and want:sub(1, 5) == "Enum." and typeOf(v) ~= "EnumItem" then problem(`{class}.{k} wants {want} but got {typeOf(v)}`) end
			if type(v) == "number" and v ~= v then problem(`{class}.{k} was set to not-a-number`) end
			if typeOf(v) == "CFrame" then local p = v.Position if p.X ~= p.X or math.abs(p.X) > 1e6 or math.abs(p.Y) > 1e6 then problem(`{class}.{k} was set to a bad place`) end end
		end
		local was = o._p[k] o._p[k] = v
		if was ~= v then
			if o._psig[k] then o._psig[k]:Fire() end
			if o._sig.Changed then if isA(o, "ValueBase") then o._sig.Changed:Fire(v) else o._sig.Changed:Fire(k) end end
			if k == "Health" and class == "Humanoid" and v <= 0 and not rawget(o, "_dead") then rawset(o, "_dead", true) o.Died:Fire() end
		end
	end,
	__tostring = function(o) return o.Name end,
}
function methods.GetChildren(o) return table.clone(o._kids) end
function methods.GetDescendants(o) local out = {} each(o, function(d) if d ~= o then table.insert(out, d) end end) return out end
function methods.FindFirstChild(o, n, deep) for _, c in o._kids do if c.Name == n then return c end end if deep then for _, c in o._kids do local r = c:FindFirstChild(n, true) if r then return r end end end return nil end
function methods.FindFirstChildOfClass(o, n) for _, c in o._kids do if c._class == n then return c end end return nil end
function methods.FindFirstChildWhichIsA(o, n) for _, c in o._kids do if isA(c, n) then return c end end return nil end
function methods.FindFirstAncestor(o, n) local p = o.Parent while p do if p.Name == n then return p end p = p.Parent end return nil end
function methods.WaitForChild(o, n, t) local s = clock while true do local c = o:FindFirstChild(n) if c then return c end if t and clock - s > t then return nil end if not t and clock - s > 20 then problem("waited too long for " .. n .. " in " .. o:GetFullName()) t = 0 end tasklib.wait(.05) end end
function methods.IsA(o, c) return isA(o, c) end
function methods.IsDescendantOf(o, a) local p = o.Parent while p do if p == a then return true end p = p.Parent end return false end
function methods.GetFullName(o) local s, p = o.Name, o.Parent while p and p._class ~= "DataModel" do s = p.Name .. "." .. s p = p.Parent end return s end
function methods.Destroy(o) setParent(o, nil) for _, c in table.clone(o._kids) do c:Destroy() end rawset(o, "_gone", true) end
function methods.ClearAllChildren(o) for _, c in table.clone(o._kids) do c:Destroy() end end
function methods.SetAttribute(o, k, v) local t = typeOf(v) if v ~= nil and t == "table" then problem("attribute " .. k .. " can't hold a table") end if o._attr[k] ~= v then o._attr[k] = v if o._asig[k] then o._asig[k]:Fire() end end end
function methods.GetAttribute(o, k) return o._attr[k] end
function methods.GetAttributeChangedSignal(o, k) local s = o._asig[k] if not s then s = signal() o._asig[k] = s end return s end
function methods.GetPropertyChangedSignal(o, k) if not prop(o._class, k) then problem(`{o._class} has no property {k} to watch`) end local s = o._psig[k] if not s then s = signal() o._psig[k] = s end return s end
function methods.HasTag(o, t) return o._tags[t] == true end
function methods.AddTag(o, t) o._tags[t] = true M.tagged(t, o, true) end
function methods.Clone(o)
	local map = {}
	local function copy(a) local b = new(a._class) map[a] = b for k, v in a._p do if k ~= "Parent" then b._p[k] = v end end for k, v in a._attr do b._attr[k] = v end for t in a._tags do b._tags[t] = true end for _, c in a._kids do local d = copy(c) d._p.Parent = b table.insert(b._kids, d) end return b end
	local r = copy(o)
	for _, b in map do for k, v in b._p do if type(v) == "table" and map[v] and k ~= "Parent" then b._p[k] = map[v] end end end
	return r
end
-- models
function methods.PivotTo(o, cf) local r = o.PrimaryPart if r then r.CFrame = cf end end
function methods.GetPivot(o) return o.PrimaryPart.CFrame end
----- type names
local real = rb
typeOf = function(v)
	local t = type(v) if t == "table" and getmetatable(v) == mt then return "Instance" end
	if t == "table" and v.__type then return v.__type end
	if t == "vector" then return "Vector3" end
	if t == "userdata" then
		return typeof(v)
	end
	return t
end
M.typeOf = typeOf

----- the island: ground and solid parts
local HB, KB, SB = buffer.fromstring(fs.readFile(ROOT .. "tests/heights.bin")), buffer.fromstring(fs.readFile(ROOT .. "tests/kinds.bin")), buffer.fromstring(fs.readFile(ROOT .. "tests/solids.bin"))
local N, X0, V = 2112, -1408, 4 / 3
local function cell(i, j) return buffer.readf32(HB, (j * N + i) * 4) end
local function height(x, z) local u, w = (x - X0) / V - .5, (z - X0) / V - .5 local i, j = math.floor(u), math.floor(w) if i < 0 or j < 0 or i >= N - 1 or j >= N - 1 then return -58 end local a, b = u - i, w - j return (cell(i, j) * (1 - a) + cell(i + 1, j) * a) * (1 - b) + (cell(i, j + 1) * (1 - a) + cell(i + 1, j + 1) * a) * b end
M.height = height
local mats = { [2] = "Grass", [3] = "Slate", [4] = "Concrete", [6] = "Sand", [8] = "Rock", [10] = "Snow", [11] = "Sandstone", [12] = "Mud", [13] = "Basalt", [16] = "Asphalt", [17] = "Cobblestone", [18] = "Ice", [19] = "LeafyGrass", [20] = "Salt", [22] = "Pavement" }
local function ground(x, z) local i, j = math.clamp(math.floor((x - X0) / V), 0, N - 1), math.clamp(math.floor((z - X0) / V), 0, N - 1) return Enum.Material[mats[buffer.readu8(KB, j * N + i)] or "Grass"] end
local solids, grid = {}, {}
for q = 0, buffer.len(SB) // 68 - 1 do local f = table.create(17) for k = 0, 16 do f[k + 1] = buffer.readf32(SB, (q * 17 + k) * 4) end solids[q + 1] = f
	local rx = (math.abs(f[4]) * f[13] + math.abs(f[5]) * f[14] + math.abs(f[6]) * f[15]) / 2 local rz = (math.abs(f[10]) * f[13] + math.abs(f[11]) * f[14] + math.abs(f[12]) * f[15]) / 2
	for i = math.floor((f[1] - rx) / 24), math.floor((f[1] + rx) / 24) do for j = math.floor((f[3] - rz) / 24), math.floor((f[3] + rz) / 24) do local k = i * 10000 + j local c = grid[k] if not c then c = {} grid[k] = c end table.insert(c, q + 1) end end
end
local solidPart -- one object stands for every solid part
local function hitSolid(f, ox, oy, oz, dx, dy, dz, best) -- ray against a turned box, wedge, ball or cylinder; in studs. t is 0..1
	local px, py, pz = ox - f[1], oy - f[2], oz - f[3]
	local a, b, c = px * f[4] + py * f[7] + pz * f[10], px * f[5] + py * f[8] + pz * f[11], px * f[6] + py * f[9] + pz * f[12]
	local u, v, w = dx * f[4] + dy * f[7] + dz * f[10], dx * f[5] + dy * f[8] + dz * f[11], dx * f[6] + dy * f[9] + dz * f[12]
	local hx, hy, hz = f[13] / 2, f[14] / 2, f[15] / 2 local kind = f[16]
	if kind == 0 then local A, B, C = u * u + v * v + w * w, a * u + b * v + c * w, a * a + b * b + c * c - hx * hx local D = B * B - A * C if D < 0 or C < 0 then return nil end local t = (-B - math.sqrt(D)) / A if t < 0 or t > best then return nil end return t, (a + u * t) / hx, (b + v * t) / hx, (c + w * t) / hx end
	local t0, t1, nx, ny, nz = -1e9, 1e9, 0, 0, 0
	local function slab(p, d, h, X, Y, Z) if math.abs(d) < 1e-9 then return math.abs(p) <= h end local s = if d > 0 then -1 else 1 local e, x = (s * h - p) / d, (-s * h - p) / d if e > t0 then t0 = e nx, ny, nz = X * s, Y * s, Z * s end t1 = math.min(t1, x) return t0 <= t1 end
	if not (slab(a, u, hx, 1, 0, 0) and slab(b, v, hy, 0, 1, 0) and slab(c, w, hz, 0, 0, 1)) then return nil end
	if kind == 3 then -- keep what's under the slope: y/hy <= z/hz
		local ly, lz = 1 / hy, -1 / hz local p, d = b * ly + c * lz, v * ly + w * lz local L = math.sqrt(ly * ly + lz * lz)
		if math.abs(d) < 1e-9 then if p > 0 then return nil end else local t = -p / d if d < 0 then if t > t0 then t0 = t nx, ny, nz = 0, ly / L, lz / L end else t1 = math.min(t1, t) end if t0 > t1 then return nil end end
	elseif kind == 2 then -- round the long way
		local A, B, C = v * v + w * w, b * v + c * w, b * b + c * c - hy * hy if A > 1e-9 then local D = B * B - A * C if D < 0 then return nil end local e, x = (-B - math.sqrt(D)) / A, (-B + math.sqrt(D)) / A if e > t0 then t0 = e nx, ny, nz = 0, (b + v * e) / hy, (c + w * e) / hy end t1 = math.min(t1, x) if t0 > t1 then return nil end elseif C > 0 then return nil end
	end
	if t0 < 0 or t0 > best then return nil end return t0, nx, ny, nz, true
end
local PONDS = {}
function M.raycast(o, d, params)
	M.rays += 1
	if o.X ~= o.X or d.X ~= d.X or o.Y ~= o.Y then problem("ray from a bad place") return nil end
	local list = params and params.FilterDescendantsInstances or {} local withMap = params == nil for _, i in list do if i.Name == "Map" or i.Name == "Workspace" then withMap = true end end
	local best, nx, ny, nz, mat = 1.0000001, 0, 1, 0, nil local ox, oy, oz, dx, dy, dz = o.X, o.Y, o.Z, d.X, d.Y, d.Z
	local flat = math.sqrt(dx * dx + dz * dz)
	-- ground
	if flat < 1e-6 then local h = height(ox / 3, oz / 3) * 3 if dy < 0 and oy >= h and oy + dy <= h then best = (oy - h) / -dy mat = true end
	else local n = math.ceil(d.Magnitude / 1.2) local prev = oy - height(ox / 3, oz / 3) * 3 if prev >= 0 then for i = 1, n do local t = i / n local q = oy + dy * t - height((ox + dx * t) / 3, (oz + dz * t) / 3) * 3 if q < 0 then best = (i - 1 + prev / (prev - q)) / n mat = true break end prev = q end end end
	if mat then local x, z = (ox + dx * best) / 3, (oz + dz * best) / 3 local e = .6 local gx, gz = (height(x + e, z) - height(x - e, z)) / (2 * e), (height(x, z + e) - height(x, z - e)) / (2 * e) local L = math.sqrt(gx * gx + gz * gz + 1) nx, ny, nz = -gx / L, 1 / L, -gz / L mat = ground(x, z) end
	-- water: the sea
	if params and not params.IgnoreWater and dy < 0 and oy >= 6 and oy + dy <= 6 and height(ox / 3, oz / 3) < 2 then local t = (oy - 6) / -dy if t < best then best, nx, ny, nz, mat = t, 0, 1, 0, Enum.Material.Water end end
	if withMap then
		local seen = {} local n = math.max(1, math.ceil(flat / 12))
		for i = 0, n do local t = i / n local k = math.floor((ox + dx * t) / 24) * 10000 + math.floor((oz + dz * t) / 24) local c = grid[k]
			if c and not seen[k] then seen[k] = true for _, id in c do local f = solids[id] local h, a, b, c2 = hitSolid(f, ox, oy, oz, dx, dy, dz, best) if h then best = h nx, ny, nz = a * f[4] + b * f[5] + c2 * f[6], a * f[7] + b * f[8] + c2 * f[9], a * f[10] + b * f[11] + c2 * f[12] mat = if f[17] == 2 then Enum.Material.Snow else Enum.Material.SmoothPlastic end end end end
	end
	if not mat then return nil end
	return { __type = "RaycastResult", Position = Vector3.new(ox + dx * best, oy + dy * best, oz + dz * best), Normal = Vector3.new(nx, ny, nz), Distance = d.Magnitude * best, Material = mat, Instance = solidPart }
end

----- services
local game = new("DataModel") M.game = game
game._p.JobId, game._p.PlaceId = "", 0
local services = {}
local function service(name) local s = services[name] if not s then s = new(name) s._p.Name = name services[name] = s setParent(s, game) end return s end
M.service = service
function methods.GetService(o, name) return service(name) end
local closers = {} function methods.BindToClose(o, f) table.insert(closers, f) end
function M.close() for _, f in closers do tasklib.spawn(f) end end
local workspace = service("Workspace") M.workspace = workspace
local terrain = new("Terrain") terrain._p.Name = "Terrain" setParent(terrain, workspace) workspace._p.Terrain = terrain
function methods.SetMaterialColor(o, m, c) assert(typeOf(m) == "EnumItem" and typeOf(c) == "Color3") end
function methods.GetServerTimeNow() return EPOCH + clock + (M.timeShift or 0) end
function methods.Raycast(o, a, b, p) return M.raycast(a, b, p) end
local camera = new("Camera") camera._p.ViewportSize = rb.Vector2.new(1280, 720) camera._p.CFrame = CFrame.new() camera._p.Focus = CFrame.new() setParent(camera, workspace) workspace._p.CurrentCamera = camera
function methods.BulkMoveTo(o, parts, cfs) assert(#parts == #cfs, 'BulkMoveTo needs lists of the same length') for i, q in parts do q._p.CFrame = cfs[i] end M.bulk = (M.bulk or 0) + #parts end
function methods.WorldToScreenPoint(o, p) return methods.WorldToViewportPoint(o, p) end
function methods.WorldToViewportPoint(o, p) local r = o.CFrame:PointToObjectSpace(p) return Vector3.new(640 + r.X / math.max(.1, -r.Z) * 600, 360 - r.Y / math.max(.1, -r.Z) * 600, -r.Z), r.Z < 0 end
local tags = {} function M.tagged(t, o, on) local e = tags[t] if e then if on then e.add:Fire(o) else e.del:Fire(o) end end end
local function tagEvents(t) local e = tags[t] if not e then e = { add = signal(), del = signal() } tags[t] = e end return e end
function methods.GetInstanceAddedSignal(o, t) return tagEvents(t).add end
function methods.GetInstanceRemovedSignal(o, t) return tagEvents(t).del end
function methods.GetTagged(o, t) local out = {} each(game, function(d) if d._tags[t] then table.insert(out, d) end end) return out end
function methods.PlayLocalSound(o, s) assert(isA(s, "Sound")) end
function methods.Play(o) if isA(o, "Sound") then o._p.IsPlaying = true end end
function methods.Stop(o) o._p.IsPlaying = false end
function methods.GenerateGUID() return "server-" .. math.random(1, 1e9) end
function methods.IsTenFootInterface() return false end
function methods.Select(o, i) end
function methods.GetFocusedTextBox() return nil end
function methods.GetMouseLocation() return rb.Vector2.new(400, 300) end
function methods.SetMotor() end
function methods.GetPlayerByUserId(o, id) for _, p in o:GetPlayers() do if p.UserId == id then return p end end return nil end
function methods.IsMouseButtonPressed() return false end
----- tweens finish at once at the end of their time
function methods.Create(o, inst, info, goals) local t = {} for k, v in goals do if not prop(inst._class, k) then problem(`tween: {inst._class} has no property {k}`) end end function t.Play() tasklib.delay(info.Time, function() if not rawget(inst, "_gone") then for k, v in goals do inst[k] = v end end end) end function t.Cancel() end return t end

----- saved data
local stores = {} M.stores = stores M.failing = 0
local function copy(v) return if v == nil then nil else serde.decode("json", serde.encode("json", v)) end
local function store(name) local s = stores[name] if s then return s end s = { data = {} } stores[name] = s
	local function maybe() if M.noStores then error("DataStore: Studio access to APIs is not allowed", 0) end if M.failing > 0 then M.failing -= 1 error("DataStore request was throttled", 0) end tasklib.wait(.05) end
	function s.GetAsync(_, k) maybe() return copy(s.data[k]) end function s.SetAsync(_, k, v) maybe() s.data[k] = copy(v) end
	function s.UpdateAsync(_, k, f) maybe() local v = f(copy(s.data[k])) if v ~= nil then s.data[k] = copy(v) end return if v ~= nil then copy(s.data[k]) else nil end
	function s.GetSortedAsync(_, low, n) maybe() local rows = {} for k, v in s.data do table.insert(rows, { key = k, value = v }) end table.sort(rows, function(a, b) return if low then a.value < b.value else a.value > b.value end) return { GetCurrentPage = function() return rows end } end return s end
function methods.GetDataStore(o, name) return store(name) end
function methods.GetOrderedDataStore(o, name) return store(name) end

----- players
local players = service("Players") M.players = {}
function methods.GetPlayers() local out = {} for _, c in players._kids do table.insert(out, c) end return out end
function methods.GetNameFromUserIdAsync(o, id) return "Player" .. id end
function methods.RequestStreamAroundAsync() tasklib.wait(.1) end
function methods.Kick(o, why) o._p.kicked = why M.kicked = why players.PlayerRemoving:Fire(o) setParent(o, nil) end
local LIMBS = { { "LowerTorso", "HumanoidRootPart", "Root" }, { "UpperTorso", "LowerTorso", "Waist" }, { "Head", "UpperTorso", "Neck" }, { "LeftUpperArm", "UpperTorso", "LeftShoulder" }, { "LeftLowerArm", "LeftUpperArm", "LeftElbow" }, { "RightUpperArm", "UpperTorso", "RightShoulder" }, { "RightLowerArm", "RightUpperArm", "RightElbow" }, { "LeftUpperLeg", "LowerTorso", "LeftHip" }, { "LeftLowerLeg", "LeftUpperLeg", "LeftKnee" }, { "LeftFoot", "LeftLowerLeg", "LeftAnkle" }, { "RightUpperLeg", "LowerTorso", "RightHip" }, { "RightLowerLeg", "RightUpperLeg", "RightKnee" }, { "RightFoot", "RightLowerLeg", "RightAnkle" } }
function M.character(player, at)
	local c = new("Model") c._p.Name = player.Name local root = new("Part") root._p.Name = "HumanoidRootPart" root._p.Size = Vector3.new(2, 2, 1) root._p.CFrame = CFrame.new(at) root._p.AssemblyLinearVelocity = Vector3.zero root._p.AssemblyAngularVelocity = Vector3.zero setParent(root, c) c._p.PrimaryPart = root
	local fig = M.take(M.figure, {}) for _, o in fig:GetChildren() do if o.Name ~= "HumanoidRootPart" and o.ClassName ~= "Humanoid" then if o:IsA("BasePart") then o._p.CanCollide = true end setParent(o, c) end end
	local h = new("Humanoid") h._p.Health, h._p.MaxHealth, h._p.HipHeight, h._p.MoveDirection, h._p.FloorMaterial, h._p.WalkSpeed, h._p.JumpHeight = 100, 100, 1.76, Vector3.zero, Enum.Material.Grass, 14, 7.2 rawset(h, "_state", Enum.HumanoidStateType.Running) setParent(h, c)
	player._p.Character = c setParent(c, workspace) player.CharacterAdded:Fire(c) return c
end
function methods.GetState(o) return o._state end
function methods.ChangeState(o, s) rawset(o, "_state", s) end
function methods.SetStateEnabled() end
function methods.TakeDamage(o, n) assert(n == n and n >= 0) o.Health = math.max(0, o.Health - n) end
function methods.LoadCharacterAsync(o) if o.Character then o.CharacterRemoving:Fire(o.Character) o.Character:Destroy() end local s = workspace:FindFirstChild("Spawn") M.character(o, Vector3.new(-120, 30, 207)) void = nil end
function methods.ToOrientation() end
function M.join(name, id)
	local p = new("Player") p._p.Name, p._p.DisplayName, p._p.UserId = name, name, id local g = new("PlayerGui") g._p.Name = "PlayerGui" setParent(g, p) local s = new("PlayerScripts") s._p.Name = "PlayerScripts" setParent(s, p) local pm = new("ModuleScript") pm._p.Name = "PlayerModule" setParent(pm, s)
	p._p.stick = Vector3.zero
	setParent(p, players) players.PlayerAdded:Fire(p) table.insert(M.players, p) M.character(p, Vector3.new(-120, 27.5, 207)) return p
end

----- remotes: straight across, with a small delay and only plain values, as Roblox does
local function plain(v, depth) depth = depth or 0 local t = typeOf(v) if t == "function" or t == "thread" then problem("sent a " .. t .. " through a remote") return nil end if t == "table" then assert(depth < 12) local o, arr, map = {}, 0, 0 for k, x in v do if type(k) == "number" then arr += 1 else map += 1 end o[k] = plain(x, depth + 1) end if arr > 0 and map > 0 then problem("sent a table mixing numbers and names through a remote") end if arr > 0 and #v ~= arr then problem("sent a list with gaps through a remote") end return o end return v end
M.log = {}
function methods.FireServer(o, ...) local from = M.side.player local a = table.pack(...) for i = 1, a.n do a[i] = plain(a[i]) end M.sent = (M.sent or 0) + 1 M.log[o.Name] = (M.log[o.Name] or 0) + 1 tasklib.delay(.03, function() M.side = M.server o.OnServerEvent:Fire(from, table.unpack(a, 1, a.n)) end) end
function methods.FireClient(o, player, ...) local a = table.pack(...) for i = 1, a.n do a[i] = plain(a[i]) end M.told = M.told or {} table.insert(M.told, { o.Name, player, a }) tasklib.delay(.03, function() local s = player.side if s then local was = M.side M.side = s local e = s.heard[o.Name] if e then e:Fire(table.unpack(a, 1, a.n)) end M.side = was end end) end
function methods.FireAllClients(o, ...) for _, p in methods.GetPlayers() do o:FireClient(p, ...) end end

----- running the game's scripts, once for the server and once for each player
local sources, texts = {}, {}
local function tree(dir, name)
	local o if fs.isFile(ROOT .. dir) then return nil end
	o = new("Folder") o._p.Name = name
	for _, f in fs.readDir(ROOT .. dir) do local path = dir .. "/" .. f if fs.isFile(ROOT .. path) then texts[path] = fs.readFile(ROOT .. path) end
		if fs.isDir(ROOT .. path) then setParent(tree(path, f), o)
		elseif f:match("^init%.") then sources[o] = path
		elseif f:match("%.luau$") or f:match("%.json$") then local m = new("ModuleScript") m._p.Name = f:gsub("%.%w+$", "") sources[m] = path setParent(m, o) end end
	return o
end
local RS, SSS = service("ReplicatedStorage"), service("ServerScriptService")
setParent(tree("src/shared", "Shared"), RS) setParent(tree("src/server", "Server"), SSS)
local clientTree = tree("src/client", "Client")
-- the ride models, with their real joints
local function take(a, parent) local b = new(a.ClassName) b._p.Name = a.Name if a:IsA("BasePart") then b._p.CFrame, b._p.Size, b._p.Color, b._p.Anchored, b._p.Transparency = a.CFrame, a.Size, a.Color, false, a.Transparency end if a.ClassName == "Motor6D" then b._p.C0, b._p.C1, b._p.Transform = a.C0, a.C1, CFrame.new() end parent[a] = b for _, c in a:GetChildren() do setParent(take(c, parent), b) end return b end
M.take = take M.figure = rb.deserializeModel(fs.readFile(ROOT .. "map/Figure.rbxmx"))[1]
do local fig = take(M.figure, {}) fig._p.Name = "Figure" setParent(fig, RS) setParent(take(rb.deserializeModel(fs.readFile(ROOT .. "map/Shapes.rbxmx"))[1], {}), RS) end
do local rides = new("Folder") rides._p.Name = "Rides" local f = rb.deserializeModel(fs.readFile(ROOT .. "map/Rides.rbxmx"))[1]
	for _, m in f:GetChildren() do local map = {} local b = take(m, map) b._p.PrimaryPart = b:FindFirstChild("Base") setParent(b, rides) end setParent(rides, RS) end
do local map = new("Folder") map._p.Name = "Map" local trees = new("Folder") trees._p.Name = "Trees" setParent(trees, map) setParent(map, workspace) solidPart = new("Part") solidPart._p.Name = "Solid" setParent(solidPart, map)
	local w = new("Part") w._p.Color = Color3.fromRGB(255, 223, 154) w._tags.Window = true setParent(w, map) local l = new("Part") l._p.Color = w.Color l._tags.Lamp = true l._p.CFrame = CFrame.new(-120, 40, 200) setParent(l, map) local leaf = new("Part") leaf._p.Name = "Leaves" leaf._p.Shape = Enum.PartType.Ball setParent(leaf, trees) for _, n in { "Drawn", "Glow" } do local g = new("Folder") g._p.Name = n setParent(g, map) local q = new("MeshPart") q._p.Name = "land_000" q._p.TextureID = "" setParent(q, g) end end

local Rand = {} Rand.__index = Rand
local function random(seed) return setmetatable({ s = (seed or math.random(1, 1e9)) % 2147483647 + 1 }, Rand) end
function Rand:NextNumber(a, b) self.s = self.s * 48271 % 2147483647 local v = self.s / 2147483647 return if a then a + (b - a) * v else v end
function Rand:NextInteger(a, b) return math.floor(self:NextNumber(a, b + 1)) end
function Rand:Shuffle(t) for i = #t, 2, -1 do local j = self:NextInteger(1, i) t[i], t[j] = t[j], t[i] end end

local STDTYPE = { Instance = { new = function(c, parent) local o = new(c) if parent then o.Parent = parent end return o end } }
function M.boot(isServer, player)
	local side = { player = player, cache = {}, render = {}, heard = {}, isServer = isServer }
	if player then player._p.side = side end
	local run_ = { Heartbeat = signal(), PreSimulation = signal(), Stepped = signal() } side.run = run_
	local runService = setmetatable({ IsServer = function() return isServer end, IsClient = function() return not isServer end, IsStudio = function() return M.studio ~= false end, BindToRenderStep = function(_, name, pri, f) assert(type(pri) == "number") table.insert(side.render, { pri = pri, f = f, name = name }) table.sort(side.render, function(a, b) return a.pri < b.pri end) end }, { __index = function(_, k) return run_[k] or error("RunService has no " .. k) end })
	local uis = if isServer then nil else new("UserInputService") if uis then uis._p.TouchEnabled, uis._p.KeyboardEnabled = false, true side.uis = uis end
	local pps = new("ProximityPromptService") side.pps = pps
	local playersFor = if isServer then players else setmetatable({}, { __index = function(_, k) if k == "LocalPlayer" then return player end local v = players[k] if type(v) == "function" then return function(_, ...) return v(players, ...) end end return v end })
	local g = setmetatable({}, { __index = function(_, k) if k == "GetService" then return function(_, n) if not db:FindClass(n) then error("no such service " .. n) end if n == "RunService" then return runService elseif n == "UserInputService" then return uis elseif n == "ProximityPromptService" then return pps elseif n == "Players" then return playersFor end return service(n) end end local v = game[k] if type(v) == "function" then return function(_, ...) return v(game, ...) end end return v end })
	local env = {
		game = g, workspace = workspace, Enum = Enum, Vector3 = Vector3, Vector2 = rb.Vector2, CFrame = CFrame, Color3 = Color3, UDim = rb.UDim, UDim2 = rb.UDim2, Font = rb.Font, NumberRange = rb.NumberRange, NumberSequence = rb.NumberSequence, NumberSequenceKeypoint = rb.NumberSequenceKeypoint, ColorSequenceKeypoint = rb.ColorSequenceKeypoint, ColorSequence = rb.ColorSequence,
		TweenInfo = { new = function(t, style, dir) return { __type = "TweenInfo", Time = t or 1 } end }, RaycastParams = { new = function() return { __type = "RaycastParams", FilterDescendantsInstances = {}, IgnoreWater = false } end }, Random = { new = random },
		Instance = STDTYPE.Instance, task = tasklib, typeof = typeOf, print = function(...) table.insert(M.warnings, "print: " .. table.concat({ ... }, " ")) end, warn = function(...) local t = {} for _, v in { ... } do table.insert(t, tostring(v)) end table.insert(M.warnings, table.concat(t, " ")) end,
		os = { clock = function() return clock end, time = function() return math.floor(EPOCH + clock) end, date = os.date },
	}
	local function load(o)
		if side.cache[o] then return side.cache[o].v end
		if o.Name == "PlayerModule" then return { GetControls = function() return { GetMoveVector = function() return player.stick end } end } end
		local path = assert(sources[o], "no source for " .. o:GetFullName()) local text = texts[path]
		if path:match("%.json$") then local v = serde.decode("json", text) side.cache[o] = { v = v } return v end
		local e = table.clone(env) e.script, e.require = o, load
		if side.loading == nil then side.loading = {} end if side.loading[o] then error("modules require each other in a circle: " .. o:GetFullName()) end side.loading[o] = true
		local fn = luau.load(text, { debugName = path:gsub("^src/", ""), environment = e, injectGlobals = true, codegenEnabled = true }) local v = fn() side.loading[o] = nil if not path:match("init%.") and v == nil then problem(path .. " returns nothing") end side.cache[o] = { v = v } return v
	end
	side.load = load side.get = function(name) for o, c in side.cache do if o.Name == name then return c.v end end return nil end
	M.side = side local rootScript
	if isServer then M.server = side rootScript = SSS.Server else local c = clientTree:Clone() local function link(a, b) if sources[a] then sources[b] = sources[a] end for i, k in a._kids do link(k, b._kids[i]) end end link(clientTree, c) setParent(c, player.PlayerScripts) rootScript = c
		-- messages for this player only
		local real_ = RS:FindFirstChild("Remotes") assert(real_, "no remotes") for _, r in real_:GetChildren() do side.heard[r.Name] = signal() end
	end
	tasklib.spawn(function() M.side = side load(rootScript) end)
	if not isServer and not M.title then tasklib.spawn(function() repeat tasklib.wait(.1) until player.PlayerGui:FindFirstChild("Title") M.side = side side.get("Title").close() end) end -- past the title screen, unless a test wants it
	M.side = M.server return side
end
-- a client's OnClientEvent is its own
do local base = mt.__index mt.__index = function(o, k) if k == "OnClientEvent" and M.side and not M.side.isServer then return M.side.heard[o.Name] end return base(o, k) end end

----- one frame
local function walk(p, dt) -- a plain walking body, for when Roblox would be moving it
	local c = p.Character local h = c and c:FindFirstChildOfClass("Humanoid") local r = c and c.PrimaryPart if not r or h.Health <= 0 then return end
	if h.PlatformStand then return end
	local s = p.stick local cam = p.look or math.pi local fx, fz = math.sin(cam), math.cos(cam) local mx, mz = fx * -s.Z - fz * s.X, fz * -s.Z + fx * s.X local dir = Vector3.new(mx, 0, mz) if dir.Magnitude > 1 then dir = dir.Unit end h._p.MoveDirection = dir
	local pos, v = r.CFrame.Position, r.AssemblyLinearVelocity local feet = pos.Y - 3 local want = dir * h.WalkSpeed
	local wet = height(pos.X / 3, pos.Z / 3) * 3 < 6 - 3.6 and feet < 6 - 2.2
	if wet then rawset(h, "_state", Enum.HumanoidStateType.Swimming) local y = if p.dive == "hold" then pos.Y elseif p.dive then math.max(height(pos.X / 3, pos.Z / 3) * 3 + 3, pos.Y - 9 * dt) else pos.Y + (6 - 1.2 - pos.Y) * math.min(1, dt * 4) h._p.FloorMaterial = Enum.Material.Air r._p.AssemblyLinearVelocity = Vector3.new(want.X, 0, want.Z) r._p.CFrame = CFrame.new(pos.X + want.X * dt, y, pos.Z + want.Z * dt) * CFrame.Angles(0, if dir.Magnitude > .1 then math.atan2(dir.X, dir.Z) + math.pi else math.atan2(-r.CFrame.LookVector.X, -r.CFrame.LookVector.Z), 0) return end
	local params = { FilterDescendantsInstances = { workspace }, IgnoreWater = true }
	if dir.Magnitude > .05 then local w = M.raycast(Vector3.new(pos.X, feet + 2.2, pos.Z), want * dt + dir * 1.2, params) if w and w.Normal.Y < .5 then want = Vector3.zero end end
	local vy = v.Y - 196.2 * dt local nx, nz = pos.X + want.X * dt, pos.Z + want.Z * dt local g = M.raycast(Vector3.new(nx, feet + 2, nz), Vector3.new(0, -900, 0), params) local floor = if g then g.Position.Y else -1e3
	local grounded = v.Y <= 1 and feet - floor < .6 if p.jump and grounded then vy = 53 grounded = false p._p.jump = false end
	if grounded or feet + vy * dt <= floor then feet = floor vy = 0 grounded = true else feet += vy * dt end
	h._p.FloorMaterial = if grounded then Enum.Material.Grass else Enum.Material.Air rawset(h, "_state", if grounded then Enum.HumanoidStateType.Running else Enum.HumanoidStateType.Freefall)
	r._p.AssemblyLinearVelocity = Vector3.new(want.X, if grounded then 0 else vy, want.Z) local face = if dir.Magnitude > .1 then math.atan2(dir.X, dir.Z) + math.pi else math.atan2(-r.CFrame.LookVector.X, -r.CFrame.LookVector.Z) r._p.CFrame = CFrame.new(nx, feet + 3, nz) * CFrame.Angles(0, face, 0)
end
function M.frame(dt)
	clock += dt M.side = M.server pump()
	for _, p in M.players do if p.Parent and p.side then M.side = p.side
		for _, r in p.side.render do tasklib.spawn(r.f, dt) end
		p.side.run.PreSimulation:Fire(dt) walk(p, dt) p.side.run.Heartbeat:Fire(dt) end end
	M.side = M.server if M.server then M.server.run.Heartbeat:Fire(dt) end
	-- the default camera looks over your shoulder on foot
	for _, p in M.players do if p.side and p.Character and p.Character.PrimaryPart and camera.CameraType ~= Enum.CameraType.Scriptable then local at = p.Character.PrimaryPart.CFrame.Position local a = p.look or math.pi camera._p.CFrame = CFrame.lookAt(at - Vector3.new(math.sin(a) * 14, -6, math.cos(a) * 14), at) camera._p.Focus = CFrame.new(at) end end
end
function M.go(seconds, each_) local n = math.ceil(seconds * 60) for i = 1, n do M.frame(1 / 60) if each_ and each_(i / 60) then return i / 60 end end return seconds end
function M.now() return clock end
function M.key(p, code, on) M.side = p.side local i = p.keys and p.keys[code] if on then i = { __type = "InputObject", KeyCode = Enum.KeyCode[code], UserInputType = if code:match("^Button") or code:match("^DPad") then Enum.UserInputType.Gamepad1 else Enum.UserInputType.Keyboard, Position = Vector3.zero } p._p.keys = p.keys or {} p._p.keys[code] = i p.side.uis.InputBegan:Fire(i, false) elseif i then p.side.uis.InputEnded:Fire(i, false) p._p.keys[code] = nil end end
function M.tap(p, code, hold) M.key(p, code, true) M.go(hold or .06) M.key(p, code, false) M.go(.03) end
M.tasklib = tasklib
return M
