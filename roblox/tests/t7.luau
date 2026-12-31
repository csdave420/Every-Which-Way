-- the sports and the rest of the web games, played by a clumsy robot: start, press things, finish, pay
local T = require("./kit") local M = T.M local process = require("@lune/process") local p = T.start(1007) local Move, State, Arcade = T.mod(p, "Move"), T.mod(p, "State"), T.mod(p, "Arcade") M.go(3, function() return Arcade.ready end) M.go(1)
T.say(p, "/own") T.say(p, "/licences") T.say(p, "/money 500") M.go(.5) T.problems("start") table.clear(M.warnings)
local only = process.args[1] local St = T.mod(p, "Stage")
local function play(name, spot, pick, secs, mode) if only and not name:find(only, 1, true) then return end
	print("== " .. name) local x0 = {} for k, v in State.p.xp do x0[k] = v end local money = State.p.money
	T.go(p, spot) local words, buttons = T.page(p) if words then  end
	if words and (not pick or #pick == 0) then print("   page:", words:sub(1, 260)) print("   buttons:", table.concat(buttons, " / ")) end T.problems(name .. " page")
	if pick then for _, b in pick do if not T.click(p, b) then T.ok(name .. ": button " .. b, false) end end end M.go(.5)
	T.ok(name .. " starts", Move.mode == (mode or "sport"), `{Move.mode} / {St.G.mode}`) T.problems(name .. " start")
	T.monkey(p, secs or 40) M.go(.5) local w, b = T.page(p) if w then print("   end:", w:sub(1, 260), "[" .. table.concat(b, " / ") .. "]") end
	T.problems(name .. " play") local g = {} for k, v in State.p.xp do if v ~= (x0[k] or 0) then table.insert(g, `{k} +{(v - (x0[k] or 0)) * 10 // 1 / 10}`) end end print("   xp", table.concat(g, ", "), "money", State.p.money - money, "warn", #M.warnings) for i = 1, math.min(3, #M.warnings) do print("   warn", M.warnings[i]) end table.clear(M.warnings)
	if T.page(p) then M.side = p.side T.mod(p, "Page").close() M.go(.3) end for _ = 1, 4 do if Move.mode ~= "foot" then T.key(p, "use") M.go(.6) if T.page(p) then local ok = T.click(p, "Quit") or T.click(p, "Leave") or T.click(p, "Done") M.side = p.side T.mod(p, "Page").close() M.go(.3) end end end
	T.ok(name .. " stops", Move.mode == "foot", Move.mode) T.problems(name .. " stop") if Move.mode ~= "foot" then T.ask(p, "Quit") M.side = p.side St.G.equip(nil) Arcade.follow() end
end
local list = { { "soccer", "Soccer", "Play#1" }, { "shootout", "Soccer", "Play#2" }, { "hoops", "Basketball", "Play#1" }, { "threes", "Basketball", "Play#2" }, { "football", "Football", "Play#1" }, { "goals", "Football", "Play#2" }, { "baseball", "Baseball", "Play#1", 80 }, { "derby", "Baseball", "Play#2" }, { "discgolf", "Frisbee", "Play#1" }, { "fetch", "Frisbee", "Play#2", 40, "disc" }, { "olympic", "Archery", "Play#1" }, { "distances", "Archery", "Play#2" }, { "trail", "Archery", "Play#3" }, { "balloons", "Archery", "Play#4", 70 }, { "practice", "Archery", "Play#5", 30 } }
for _, q in list do play(q[1], q[2], { q[3] }, q[4], q[5]) end
local more = { { "hole", "Play from hole 1", {}, 40, "golf" }, { "club", "Golf club", { "Play" }, 30, "golf" }, { "range", "Driving range", {}, 30, "golf" }, { "mini", "Play mini putt", {}, 40, "putt" }, { "lodge", "Hunting lodge", { "Go#1" }, 60, "hunt" }, { "comet", "Ride the Comet", {}, 60 }, { "wheel", "Ride the big wheel", {}, 60 }, { "star", "Ride the Star Drop", {}, 40 }, { "carousel", "Ride the carousel", {}, 40 }, { "bumper", "Drive a bumper car", {}, 70 }, { "striker", "High striker", {}, 15 }, { "cans", "Knock", {}, 40 }, { "mole", "Whack", {}, 40 }, { "prize", "Prize booth", {}, 5 }, { "crew", "Crew hut", {}, 5 }, { "info", "Park info", {}, 5 }, { "bridge", "Bungee jump, 43", { "Step up" }, 40 }, { "crane", "Bungee jump, 60", { "Step up" }, 40 }, { "skyb", "Bungee jump, 126", { "Step up" }, 40 }, { "train", "rain", {}, 60, "train" } }
for _, q in more do play(q[1], q[2], q[3], q[4], q[5]) end
T.done("t7")
