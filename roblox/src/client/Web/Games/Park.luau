--!nocheck
-- What you can play at the sports park
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, S, OF = Js.T, Js.S, Js.OF
local W_sport = require(Web.Games.Sport)
local W_soccer = require(Web.Games.Soccer)
local W_hoops = require(Web.Games.Hoops)
local W_gridiron = require(Web.Games.Gridiron)
local W_baseball = require(Web.Games.Baseball)
local W_disc = require(Web.Games.Disc)
local W_archery = require(Web.Games.Archery)
local PARK, G, spots, BASE, SP, soccerMatch, soccerPens, hoopsGame = W_sport.PARK, W_sport.G, W_sport.spots, W_sport.BASE, W_sport.SP, W_soccer.soccerMatch, W_soccer.soccerPens, W_hoops.hoopsGame
local threes, drill, fieldGoals, ballGame, derby, discGolf, playFetch, match =
	W_hoops.threes, W_gridiron.drill, W_gridiron.fieldGoals, W_baseball.ballGame, W_baseball.derby, W_disc.discGolf, W_disc.playFetch, W_archery.match
local round, trail, balloons, practice = W_archery.round, W_archery.trail, W_archery.balloons, W_archery.practice
local M = {}
local MENU, BEST, play
MENU = Js.ordered({
	soccer = {
		[0] = "Soccer",
		PARK.soccer[0] - 14,
		PARK.soccer[1] - 25,
		{ [0] = { [0] = "Match", "Four a side, two halves of 90 seconds", soccerMatch }, { [0] = "Penalty shootout", "Five each, and you go in goal too", soccerPens } },
	},
	hoops = {
		[0] = "Basketball",
		PARK.hoops[0] + 2,
		PARK.hoops[1] + 10.4,
		{ [0] = { [0] = "One on one", "First to 11. Shots past the arc count 2", hoopsGame }, { [0] = "Three-point contest", "Five racks, 25 balls, 70 seconds", threes } },
	},
	football = {
		[0] = "Football",
		PARK.field[0] + 8,
		PARK.field[1] + 20.5,
		{ [0] = { [0] = "Two-minute drill", "You’re the quarterback. Score all you can", drill }, { [0] = "Field goals", "Five kicks from 20 to 52 yards, with real wind", fieldGoals } },
	},
	baseball = {
		[0] = "Baseball",
		PARK.ball[0] - 7,
		PARK.ball[1] - 9,
		{ [0] = { [0] = "Three innings", "Bat, then pitch, against a full team", ballGame }, { [0] = "Home run derby", "Ten swings at the fence", derby } },
	},
	disc = {
		[0] = "Frisbee",
		-205,
		-156,
		{ [0] = { [0] = "Disc golf", "Nine baskets, par 27, real wind", discGolf }, { [0] = "Fetch with Biscuit", "Throw it far and he’ll chase it. The Frisbee is in your bag too", playFetch } },
	},
	archery = {
		[0] = "Archery",
		-317,
		-26,
		{
			[0] = { [0] = "Olympic match", "One on one at 70 m. First to 6 set points", match },
			{ [0] = "Four distances", "Three arrows each at 18, 30, 50 and 70 m", round },
			{ [0] = "Target trail", "Eight foam animals on the hillside. You judge the distance", trail },
			{ [0] = "Balloon pop", "One minute, as many as you can", balloons },
			{ [0] = "Practice", "Any distance, for as long as you like", practice },
		},
	},
}, "soccer hoops football baseball disc archery")
M.MENU = MENU
BEST = {
	soccer = function(s)
		return if T(s.stat.wins) then S(s.stat.wins) .. " " .. (if s.stat.wins == 1 then "win" else "wins") .. ", " .. S(if s.stat.goals ~= nil then s.stat.goals else 0) .. " goals" else ""
	end,
	hoops = function(s)
		return if T(s.best.threes) then "Best contest " .. S(s.best.threes) .. " points" else ""
	end,
	football = function(s)
		return Js.join(
			Js.filter({ [0] = if T(s.best.drill) then "best drill " .. S(s.best.drill) else "", if T(s.best.fieldgoal) then "longest kick " .. S(s.best.fieldgoal) .. " yards" else "" }, Js.Boolean),
			", "
		)
	end,
	baseball = function(s)
		return Js.join(Js.filter({ [0] = if T(s.best.derby) then "best derby " .. S(s.best.derby) else "", if T(s.best.homer) then "longest " .. S(s.best.homer) .. " m" else "" }, Js.Boolean), ", ")
	end,
	archery = function(s)
		return Js.join(
			Js.filter({
				[0] = if T(s.best.arch12) then "best round " .. S(s.best.arch12) .. " of 120" else "",
				if T(s.best.arch3d) then "trail " .. S(s.best.arch3d) .. " of 176" else "",
				if T(s.stat.bows) then S(s.stat.bows) .. " " .. (if s.stat.bows == 1 then "match" else "matches") .. " won" else "",
			}, Js.Boolean),
			", "
		)
	end,
	disc = function(s)
		return Js.join(
			Js.filter({ [0] = if T(s.best.disc9) then "best round " .. S(s.best.disc9) else "", if T(s.best.fetch) then "longest catch " .. S(s.best.fetch) .. " m" else "" }, Js.Boolean),
			", "
		)
	end,
}
M.BEST = BEST
do
	for _, id in OF(Js.Object.keys(MENU)) do
		local name, x, z
		do
			local _1 = MENU[id]
			name = _1[0]
			x = _1[1]
			z = _1[2]
		end
		Js.push(spots, {
			x = x,
			z = z,
			y = BASE,
			r = 5,
			label = name,
			on = function()
				return not T(SP.on)
			end,
			go = function()
				local _2
				do
					if G.onPark ~= nil then
						_2 = G.onPark(id)
					end
				end
				return _2
			end,
		})
	end
end
Js.push(spots, {
	x = PARK.gate[0] - 7,
	z = PARK.gate[1],
	y = BASE,
	r = 6,
	label = "Sports park",
	on = function()
		return not T(SP.on)
	end,
	go = function()
		local _3
		do
			if G.onPark ~= nil then
				_3 = G.onPark()
			end
		end
		return _3
	end,
})
play = function(id, i)
	local _4
	do
		if G.locked ~= nil then
			_4 = G.locked(id)
		end
	end
	local _8
	if T(_4) then
		_8 = G.onNeed(id)
	else
		local _5
		do
			local _6 = MENU[id]
			if _6 ~= nil then
				local _7 = _6[3][i]
				if _7 ~= nil then
					_5 = _7[2]()
				end
			end
		end
		_8 = _5
	end
	return _8
end
M.play = play
return M
