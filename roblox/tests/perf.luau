-- how much work each game costs a frame, compared with just standing about
local T = require("./kit") local M = T.M local p = T.start(1010) local Move, Arcade = T.mod(p, "Move"), T.mod(p, "Arcade") M.go(3, function() return Arcade.ready end) M.go(1) T.say(p, "/own") T.say(p, "/licences") M.go(.5) local G = T.mod(p, "Stage").G
local function cost(name, secs) local t = os.clock() M.go(secs or 3) local ms = (os.clock() - t) / (secs or 3) / 60 * 1000 print(string.format("%-22s %6.2f ms a frame   %s", name, ms, Move.mode)) end
cost("standing in town") T.put(p, 900, 8, 110, 0) M.go(1) cost("standing at the fair")
local function use(id, x, y, z) T.put(p, x, y, z, 0) M.side = p.side Arcade.use(id) M.go(.5) cost(id) M.side = p.side Arcade.away() M.go(1) end
use("kite", 900, 9, 340) use("bunch", 900, 9, 340) use("fish", 300, 3.7, 1194) use("disc", -205, 8, -156) use("archery", -317, 8, -26)
T.go(p, "Hunting lodge") T.click(p, "Go#1") M.go(1) cost("hunt, standing") T.stick(p, 0, .6) cost("hunt, walking") T.stick(p, 0, 0) T.key(p, "sneak") T.stick(p, 0, .6) cost("hunt, sneaking") T.stick(p, 0, 0) M.side = p.side T.mod(p, "Input").press("@draw") cost("hunt, drawn") T.mod(p, "Input").release("@draw") cost("hunt, arrow") M.side = p.side Arcade.away() M.go(1)
for _, g in { { "Soccer", 1 }, { "Basketball", 1 }, { "Football", 1 }, { "Baseball", 1 } } do T.go(p, g[1]) T.click(p, "Play#1") M.go(1) cost(g[1]) M.side = p.side Arcade.away() M.go(1.5) M.side = p.side T.mod(p, "Page").close() M.go(.3) end
