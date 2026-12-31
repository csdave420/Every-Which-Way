--!nonstrict
-- The web game's sound names, played with sounds that come with Roblox.
local Fx = require(script.Parent.Parent.Controllers.Fx)
local Audio = {}
-- name = { which sound, how fast, how loud }
local SOUNDS: { [string]: { any } } = {
	win = { "win" },
	bad = { "bad" },
	tick = { "tick" },
	tick2 = { "chime", 1.4, 0.6 },
	chime = { "chime" },
	pop = { "snap", 1.6, 0.7 },
	hop = { "hop" },
	land = { "land" },
	bump = { "bump" },
	splash = { "splash" },
	whoosh = { "whoosh" },
	door = { "land", 1.3, 0.5 },
	boot = { "land", 1.5, 0.8 },
	kick = { "land", 1.5 },
	whistle = { "chime", 2.2, 0.8 },
	crowd = { "win", 1.2 },
	post = { "chime", 1.7, 0.9 },
	rim = { "tick", 0.7 },
	swish = { "whoosh", 2, 0.7 },
	pat = { "land", 1.8, 0.35 },
	dunk = { "bump", 1.4 },
	bat = { "snap", 0.8 },
	glove = { "land", 1.7, 0.6 },
	bark = { "bad", 1.5 },
	chain = { "coin", 1.6, 0.7 },
	stroke = { "splash", 1.6, 0.35 },
	drive = { "snap", 0.65 },
	putt = { "tick", 0.8 },
	bounce = { "land", 2, 0.4 },
	knock = { "tick", 0.6 },
	cup = { "coin", 0.8 },
	creak = { "bad", 0.4, 0.4 },
	clicker = { "tick", 1.8, 0.5 },
	loose = { "snap", 1.3 },
	thunk = { "bump", 1.6, 0.8 },
	clank = { "tick", 0.45, 0.6 },
	scream = { "whoosh", 1.8 },
	bonk = { "bump", 2 },
	bell = { "chime", 1.9 },
	till = { "coin", 1.4 },
	coin = { "coin" },
	bite = { "chime", 1.5 },
	ping = { "chime", 1.2 },
	snap = { "snap" },
	rasp = { "bad", 0.6 },
	grunt = { "bad", 0.35 },
	gobble = { "bad", 1.8 },
	cluck = { "tick", 0.9 },
	horn = { "chime", 0.45 },
	crash = { "bump", 0.7 },
}
function Audio.play(name: string)
	local s = SOUNDS[name]
	if s then
		Fx.sound(s[1], s[2], s[3])
	end
end
return Audio
