--!nocheck
-- Pass and play
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local S, T, NAN, LEN = Js.S, Js.T, Js.NAN, Js.LEN
local W_ui = require(Web.Page)
local W_skills = require(Web.Skills)
local W_play = require(Web.Player)
local W_park = require(Web.Games.Park)
local W_fair = require(Web.Games.Fair)
local W_bungee = require(Web.Games.Bungee)
local W_sport = require(Web.Games.Sport)
local G, close, open, sport, KINDS, save, SP, ICON = W_play.G, W_ui.close, W_ui.open, W_park.play, W_fair.KINDS, W_play.save, W_sport.SP, W_ui.ICON
local SITES, jump, fit, cls, weigh = W_bungee.SITES, W_bungee.jump, W_bungee.fit, W_bungee.cls, W_bungee.weigh
local M = {}
local PY, EV, set, turn, LOWER, race, ranked, rows, restore, quit, startParty, wait
local ORDER, unit, best, done, partyTick
function set()
	local b
	b = open(
		"Pass and play",
		'<p style="margin-top:0">Two to four players on this device. Take turns at the same event, and the best score wins.</p><h3>Players</h3><div class="chips">'
			.. Js.join(
				Js.map({ [0] = 2, 3, 4 }, function(n)
					return '<button data-n="' .. S(n) .. '" class="' .. (if PY.n == n then "on" else "") .. '">' .. S(n) .. " players</button>"
				end),
				""
			)
			.. "</div>"
			.. Js.join(
				Js.map(Js.slice(PY.names, 0, PY.n), function(s, i)
					return '<label class="nm"><span>Player ' .. S(i + 1) .. '</span><input type="text" data-p="' .. S(i) .. '" value="' .. S(s) .. '"></label>'
				end),
				""
			)
			.. '<h3>Event</h3><div class="chips">'
			.. Js.join(
				Js.map(ORDER, function(k)
					return '<button data-ev="' .. S(k) .. '" class="' .. (if PY.ev == k then "on" else "") .. '">' .. S(EV[k][0]) .. "</button>"
				end),
				""
			)
			.. '</div><h3>Rounds</h3><div class="chips">'
			.. Js.join(
				Js.map({ [0] = 1, 2, 3 }, function(n)
					return '<button data-r="' .. S(n) .. '" class="' .. (if PY.rounds == n then "on" else "") .. '">' .. S(n) .. "</button>"
				end),
				""
			)
			.. '</div><div class="acts"><button class="btn" data-start="1">Start</button></div>'
	)
	b.oninput = function(e)
		PY.names[Js.num(e.target.dataset.p)] = if T(e.target.value) then e.target.value else "Player " .. S(Js.num(e.target.dataset.p) + 1)
	end
	b.onclick = function(e)
		local d
		do
			local _1
			do
				local _2 = e.target:closest("button")
				if _2 ~= nil then
					_1 = _2.dataset
				end
			end
			d = _1
		end
		if not T(d) then
			return
		end
		if T(d.n) then
			PY.n = Js.num(d.n)
			return set()
		end
		if T(d.ev) then
			PY.ev = d.ev
			return set()
		end
		if T(d.r) then
			PY.rounds = Js.num(d.r)
			return set()
		end
		if T(d.start) then
			close()
			startParty()
		end
	end
end
M.set = set
function turn(again)
	local i, r, b
	restore()
	PY.st = "card"
	i = math.fmod(PY.t, PY.n)
	r = math.floor(PY.t / PY.n)
	if r >= (PY.rounds or NAN) then
		return done()
	end
	b = open(
		EV[PY.ev][0],
		'<div class="card">'
			.. S(ICON[EV[PY.ev][1]])
			.. "<div><b>"
			.. S(PY.names[i])
			.. ", you’re up</b>"
			.. (if (PY.rounds or NAN) > 1 then "Round " .. S(r + 1) .. " of " .. S(PY.rounds) .. ". " else "")
			.. (if T(again) then "That turn didn’t count. Have another go, or skip it." else "Take the controls, then tap Start.")
			.. "</div></div>"
			.. S(if T(PY.t) then rows() else "")
			.. '<div class="acts"><button class="btn" data-go="1">Start</button>'
			.. (if T(again) then '<button class="btn quiet" data-skip="1">Skip my turn</button>' else "")
			.. '<button class="btn quiet" data-x="1">Stop playing</button></div>',
		{ close = false }
	)
	b.onclick = function(e)
		local d
		do
			local _3
			do
				local _4 = e.target:closest("button")
				if _4 ~= nil then
					_3 = _4.dataset
				end
			end
			d = _3
		end
		if not T(d) then
			return
		end
		if T(d.x) then
			close()
			return quit()
		end
		if T(d.skip) then
			Js.push(PY.res[i], -1)
			PY.t += 1
			return turn()
		end
		if T(d.go) then
			close()
			PY.st = "play"
			PY.t0 = G.t
			G.party = true
			EV[PY.ev][2]()
		end
	end
end
function done()
	local L, tie, b
	L = ranked()
	tie = (L[1].v or NAN) >= 0 and L[0].v == L[1].v
	b = open(
		if (L[0].v or NAN) < 0 then "No winner" else if tie then "It’s a tie!" else S(L[0].n) .. " wins!",
		S(rows())
			.. '<div class="acts"><button class="btn" data-a="1">Play again</button><button class="btn quiet" data-c="1">Change the event</button><button class="btn quiet" data-x="1">Done</button></div>'
	)
	G.sfx("win")
	quit()
	b.onclick = function(e)
		local d
		do
			local _5
			do
				local _6 = e.target:closest("button")
				if _6 ~= nil then
					_5 = _6.dataset
				end
			end
			d = _5
		end
		if not T(d) then
			return
		end
		close()
		if T(d.a) then
			return startParty()
		end
		if T(d.c) then
			return set()
		end
	end
end
function startParty()
	Js.Object.assign(PY, { on = true, t = 0, res = Js.Array.from({ length = PY.n }, function()
		return {}
	end), keep = { v = save.best[PY.ev] } })
	turn()
end
M.startParty = startParty
function partyTick(dt)
	if not T(PY.on) then
		return
	end
	do
		local _7 = PY.st == "got"
		if _7 then
			wait -= dt
			_7 = wait < 0
		end
		if _7 and not T(G.paused) and not T(SP.on) and not T(G.busy()) then
			turn()
		end
	end
	if PY.st == "play" and G.t - PY.t0 > 3 and not T(G.paused) and not T(SP.on) and not T(G.busy()) and G.mode == "foot" then
		turn(true)
	end
end
M.partyTick = partyTick
LOWER = { [0] = "race_town", "race_dash" }
race = function(id)
	return G.onRace(id)
end
EV = {
	race_town = {
		[0] = "Town loop",
		"bike",
		function()
			return race("town")
		end,
	},
	race_dash = {
		[0] = "Park dash",
		"climb",
		function()
			return race("dash")
		end,
	},
	bung_gorge = {
		[0] = "Gorge bungee",
		"bungee",
		function()
			local s = SITES.gorge
			local kg = weigh()
			jump(s, fit(s, cls(kg), kg, s.goal))
		end,
	},
	bumper = {
		[0] = "Bumper cars",
		"fair",
		function()
			return KINDS.bumper.start()
		end,
	},
	mole = {
		[0] = "Whack-a-mole",
		"fair",
		function()
			return KINDS.mole.start()
		end,
	},
	cans = {
		[0] = "Knock ’em down",
		"fair",
		function()
			return KINDS.cans.start()
		end,
	},
	threes = {
		[0] = "Three-pointers",
		"hoops",
		function()
			return sport("hoops", 1)
		end,
	},
	derby = {
		[0] = "Home run derby",
		"baseball",
		function()
			return sport("baseball", 1)
		end,
	},
	archpop = {
		[0] = "Balloon pop",
		"archery",
		function()
			return sport("archery", 3)
		end,
	},
}
ORDER = { [0] = "bung_gorge", "bumper", "mole", "cans", "threes", "derby", "archpop", "race_town", "race_dash" }
PY = Js.ordered(
	{ on = false, n = 2, names = { [0] = "Player 1", "Player 2", "Player 3", "Player 4" }, ev = "bung_gorge", rounds = 1, res = {}, t = 0, t0 = 0, st = "", keep = nil },
	"on n names ev rounds res t t0 st keep"
)
M.PY = PY
unit = function(v)
	return if Js.includes(LOWER, PY.ev) then Js.toFixed(v, 1) .. " s" else S(v) .. " " .. (if v == 1 then "point" else "points")
end
best = function(i)
	local L = Js.filter(PY.res[i], function(v)
		return (v or NAN) >= 0
	end)
	return if LEN(L) ~= 0 then if Js.includes(LOWER, PY.ev) then math.min(Js.unpack(L)) else math.max(Js.unpack(L)) else -1
end
ranked = function()
	return Js.sort(
		Js.map(Js.slice(PY.names, 0, PY.n), function(n, i)
			return { n = n, i = i, v = best(i) }
		end),
		function(a, b)
			return if (a.v or NAN) < 0 then 1 else if (b.v or NAN) < 0 then -1 else (a.v - b.v) * (if Js.includes(LOWER, PY.ev) then 1 else -1)
		end
	)
end
rows = function()
	return Js.join(
		Js.map(ranked(), function(q, i)
			return '<p style="font-size:18px">'
				.. S(if (q.v or NAN) < 0 then "–" else i + 1)
				.. ".  <b>"
				.. S(q.n)
				.. "</b>   "
				.. S(if (q.v or NAN) < 0 then "No score yet" else unit(q.v))
				.. "</p>"
		end),
		""
	)
end
restore = function()
	if T(PY.keep) then
		save.best[PY.ev] = PY.keep.v
	end
end
quit = function()
	restore()
	PY.on = false
	G.party = false
end
wait = 0
G.scored = function(k, v)
	if not T(PY.on) or PY.st ~= "play" or k ~= PY.ev then
		return
	end
	PY.st = "got"
	Js.push(PY.res[math.fmod(PY.t, PY.n)], v)
	PY.t += 1
	wait = 2.6
end
return M
