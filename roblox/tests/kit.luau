-- helpers shared by the tests
local process = require("@lune/process")
local M = require("./mock")
local T = { M = M, fails = 0 }
local V3 = require("@lune/roblox").Vector3
function T.ok(what, good, note) if not good then T.fails += 1 end print((if good then "  ok   " else "  FAIL ") .. what .. (if note ~= nil then "  (" .. tostring(note) .. ")" else "")) end
function T.problems(where) local c = 0 for p, n in M.problems do T.fails += 1 c += 1 if c < 4 then local t = p:gsub('%[string "([^"]+)"%]', "%1") local a = t:split("\n") print(`  FAIL {where}: [{n}x] {table.concat(a, " < ", 1, math.min(6, #a))}`) end end table.clear(M.problems) end
function T.start(id) M.boot(true) M.go(.3) local p = M.join("Tester" .. id, id) M.go(.3) M.boot(false, p) M.go(1.5) local d = M.server.get("PlayerData") d.get(p).opt.invert = false d.push(p, "opt") M.go(.1) return p end -- the tests climb by pushing forward
function T.mod(p, n) return p.side.get(n) end
function T.stick(p, x, y) p._p.stick = V3.new(x, 0, -y) end
function T.say(p, text) M.side = M.server M.server.get("Cheats").run(p, text) M.go(.1) end
function T.told(p, name) for i = #(M.told or {}), 1, -1 do local t = M.told[i] if t[1] == name and t[2] == p then return table.unpack(t[3], 1, t[3].n) end end end
function T.ask(p, name, ...) M.side = p.side p.side.get("Net").ask(name, ...) M.go(.25) end
function T.wrap(a) return (a + math.pi) % (math.pi * 2) - math.pi end
function T.toward(p, x, z, push) -- steer at a place; returns how far it is
	local Move = T.mod(p, "Move") local dx, dz = x - Move.x, z - Move.z local want = math.atan2(dx, dz) p._p.look = want
	if Move.mode == "foot" then T.stick(p, 0, push or 1) else local e = T.wrap(want - Move.yaw) T.stick(p, math.clamp(-e * 2.2, -1, 1), if math.abs(e) > 1.4 then .25 else push or 1) end
	return math.sqrt(dx * dx + dz * dz)
end
function T.put(p, x, y, z, yaw) M.side = M.server M.tasklib.spawn(function() M.server.get("Where").put(p, x, y, z, yaw or 0) end) M.go(.3) end
function T.ride(p, id) T.ask(p, "Ride", id) M.go(.5) return T.mod(p, "Move").mode end
-- the games from the web version
function T.arcade(p) return T.mod(p, "Arcade") end
function T.spot(p, words) local St, Js = T.mod(p, "Stage"), T.mod(p, "Js") for i = 0, #St.spots do local s = St.spots[i] local l = Js.S(if type(s.label) == "function" then s.label() else s.label) if l:find(words, 1, true) then return s end end error("no spot called " .. words) end
function T.go(p, words) local s = T.spot(p, words) T.put(p, s.x, s.y, s.z, 0) M.go(.3) M.side = p.side M.tasklib.spawn(function() s.go() T.arcade(p).follow() end) M.go(.2) return s end
function T.page(p) local g = p.PlayerGui:FindFirstChild("Page") if not g or not g.Enabled then return nil end local out, b = {}, {} for _, o in g:GetDescendants() do if o.ClassName == "TextButton" and o.Text ~= "" then table.insert(b, o.Text) elseif o.ClassName == "TextLabel" then table.insert(out, o.Text) end end return table.concat(out, " | "), b end
function T.click(p, words) local g, n = p.PlayerGui:FindFirstChild("Page"), 0 local label, at = words:match("^(.-)#(%d+)$") words, at = label or words, tonumber(at) or 1 for _, o in g:GetDescendants() do if o.ClassName == "TextButton" and (if words:sub(1, 1) == "=" then o.Text == words:sub(2) else o.Text:find(words, 1, true)) then n += 1 if n == at then M.side = p.side o.Activated:Fire() M.go(.1) return true end end end return false end
function T.key(p, k, secs) M.side = p.side local I = T.mod(p, "Input") I.press("@" .. k) M.go(secs or .05) M.side = p.side I.release("@" .. k) M.go(.03) end
function T.monkey(p, secs, each) local Input = T.mod(p, "Input") local held, t = nil, 0 local St = T.mod(p, "Stage") while t < secs do M.side = p.side local ks = {} for _, b in T.arcade(p).offered do if b.k ~= "use" then table.insert(ks, b.k) end end T.stick(p, math.random() * 2 - 1, math.random() * 2 - 1) if #ks > 0 then T.key(p, ks[math.random(#ks)], math.random() * .8) end M.go(.25) t += .7 if each then each() end if not T.mod(p, "Move").web then break end end T.stick(p, 0, 0) end
function T.done(name) T.problems(name) print(`{name}: {if T.fails == 0 then "all good" else T.fails .. " FAILED"}   rays {M.rays}`) process.exit(if T.fails == 0 then 0 else 1) end
return T
