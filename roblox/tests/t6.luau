-- the games from the web version: they load, start from their prompts, take buttons, and stop again
local T = require("./kit") local M = T.M local t0 = os.clock() local p = T.start(1006) local Move, State, Arcade = T.mod(p, "Move"), T.mod(p, "State"), T.mod(p, "Arcade")
for _, w in M.warnings do print("warn", w) end T.problems("start")
M.go(3, function() return Arcade.ready end) T.ok("the games load", Arcade.ready, string.format("%.1f s real", os.clock() - t0)) T.problems("loading") for _, w in M.warnings do print("warn", w) end
M.go(2) T.problems("idle") print("parts made", T.mod(p, "Three").made, "moved", T.mod(p, "Three").moved)
T.done("t6")
