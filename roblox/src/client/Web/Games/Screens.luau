--!nocheck
-- Menus and results for the games
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local S, T, LEN, NAN = Js.S, Js.T, Js.LEN, Js.NAN
local W_ui = require(Web.Page)
local W_core = require(Web.Core)
local W_skills = require(Web.Skills)
local W_play = require(Web.Player)
local W_jobs = require(Web.Jobs)
local W_tests = require(Web.Tests)
local W_sport = require(Web.Games.Sport)
local W_park = require(Web.Games.Park)
local W_water = require(Web.Games.Water)
local W_bungee = require(Web.Games.Bungee)
local W_hunt = require(Web.Games.Hunt)
local W_golf = require(Web.Games.Golf)
local G, open, close, ICON, save, MENU, T_, play = W_play.G, W_ui.open, W_ui.close, W_ui.ICON, W_play.save, W_park.MENU, W_tests.T, W_park.play
local guess, depth, KIND, SEASON, playRound, trees, BEST, span = W_bungee.guess, W_bungee.depth, W_hunt.KIND, W_hunt.SEASON, W_golf.playRound, W_ui.trees, W_park.BEST, W_bungee.span
local bungeeJump, playMini, theory, clamp, notes, cash, startJob, quit = W_bungee.jump, W_golf.playMini, W_ui.theory, W_core.clamp, W_core.notes, W_jobs.cash, W_jobs.startJob, W_tests.quit
local SP, FISH, WHERE, settle, BJ, CORDS, CHECKS, WISH = W_sport.SP, W_water.FISH, W_water.WHERE, W_water.settle, W_bungee.B, W_bungee.CORDS, W_bungee.CHECKS, W_bungee.WISH
local fit, cls, weigh, RECORD, HN, claim, goHunt, GF = W_bungee.fit, W_bungee.cls, W_bungee.weigh, W_bungee.RECORD, W_hunt.H, W_hunt.claim, W_hunt.go, W_golf.GF
local parText, playRange = W_golf.parText, W_golf.playRange
local M = {}
local _S, lengthRow, catchLog
function catchLog()
	open(
		"Catch log",
		Js.join(
			Js.map({ [0] = "sea", "deep", "river", "lake" }, function(w)
				return "<h3>Caught "
					.. S(WHERE[w])
					.. "</h3>"
					.. Js.join(
						Js.map(
							Js.filter(Js.Object.entries(FISH), function(f)
								return f[1][1] == w
							end),
							function(_1)
								local k = _1[0]
								local f = _1[1]
								local l = save.log[k]
								return '<div class="row1">'
									.. (if T(l) then "🐟" else "·")
									.. "<div><b>"
									.. S(if T(l) then f[0] else "Not caught yet")
									.. "</b><span>"
									.. (if T(l) then "Biggest " .. S(l.cm) .. " cm, " .. S(l.kg) .. " kg. Caught " .. S(l.n) else "Size limit " .. S(f[4]) .. " cm")
									.. "</span></div></div>"
							end
						),
						""
					)
			end),
			""
		)
	)
end
M.catchLog = catchLog
_S = function(q)
	return Js.document.querySelector(q)
end
G.onLodge = function()
	local lic = save.lic.hunt
	local log = Js.filter(
		Js.map(Js.Object.keys(KIND), function(k)
			local l = save.log["h_" .. S(k)]
			return if T(l) then S(KIND[k].name) .. ": " .. S(l.n) .. ", biggest " .. S(l.kg) .. " kg" .. (if T(l.cm) then ", " .. S(l.cm) .. " points" else "") else ""
		end),
		Js.Boolean
	)
	local b = open(
		"Hunting lodge",
		(
			if T(lic)
				then '<h3 style="margin-top:0">Choose a season</h3><p>It changes the season across the island too.</p>' .. Js.join(
					Js.map(Js.Object.keys(SEASON), function(k)
						return '<div class="row1">'
							.. S(ICON.hunt)
							.. "<div><b>"
							.. S(SEASON[k].name)
							.. "</b><span>"
							.. S(SEASON[k].text)
							.. '</span></div><button class="btn" data-s="'
							.. S(k)
							.. '">Go</button></div>'
					end),
					""
				)
				else '<p style="margin-top:0">You need a hunting licence first. The test covers safety, the law and how to stalk.</p><div class="acts"><button class="btn" data-l="1">Take the test</button></div>'
		)
			.. "<h3>How it works</h3><p>Animals see, hear and smell you. Tap Sneak, use the bushes, and keep the wind blowing from them to you. Wait until one stands side on, then aim just behind its front leg.</p><p>Look before you shoot. The wrong animal costs $40, and three mistakes suspend your licence.</p>"
			.. (if LEN(log) ~= 0 then "<h3>Your records</h3><p>" .. Js.join(log, "<br>") .. "</p>" else "")
	)
	b.onclick = function(e)
		local d
		do
			local _2
			do
				local _3 = e.target:closest("button")
				if _3 ~= nil then
					_2 = _3.dataset
				end
			end
			d = _2
		end
		if not T(d) then
			return
		end
		if T(d.l) then
			return theory("hunt")
		end
		if T(d.s) then
			close()
			goHunt(d.s)
		end
	end
end
lengthRow = function(s, L)
	local a, b
	do
		local _4 = span(s)
		a = _4[0]
		b = _4[1]
	end
	return '<label class="sl"><span>Cord length</span><input type="range" id="cl" min="' .. S(a) .. '" max="' .. S(b) .. '" step=".25" value="' .. S(L) .. '"><output></output></label>'
end
G.onBungee = function(s)
	local kg = weigh()
	local c = cls(kg)
	local aim = { [0] = { [0] = "Stay dry", 3 }, { [0] = "Touch the water", -0.35 }, { [0] = "Dunk your head", -1 } }
	if not T(s.water) then
		Js.splice(aim, 0, 3, { [0] = "Play it safe", 5 }, { [0] = if s.id == "own" then "Reach the mark" else "Ring the bell", 0 })
	end
	local at = function(d)
		return fit(s, c, kg, (if T(s.water) then s.floor else s.goal) + d)
	end
	local L = if BJ.L[s.id] ~= nil then BJ.L[s.id] else at(aim[1][1])
	local rec = save.best["bung_" .. S(s.id)]
	local b = open(
		s.name,
		'<div class="card">'
			.. S(ICON.bungee)
			.. "<div><b>"
			.. S(s.h)
			.. " m</b>"
			.. S(s.text)
			.. "<br>You weigh "
			.. S(kg)
			.. " kg with your harness."
			.. (if T(rec) then " Your best is " .. S(rec) .. " points." else "")
			.. '</div></div><div class="chips" id="aim">'
			.. Js.join(
				Js.map(aim, function(o, i)
					return '<button data-a="' .. S(i) .. '">' .. S(o[0]) .. "</button>"
				end),
				""
			)
			.. "</div>"
			.. S(lengthRow(s, L))
			.. '<p id="est" style="min-height:44px;margin:4px 0 8px;font-weight:700"></p><div class="acts"><button class="btn" data-go="1">Step up to the edge</button></div><p>Hold Jump to crouch and let go on “Go”. In the air, steer up or down to flip, tuck to spin faster, and be feet up before the cord goes tight. Tucking takes you lower, spreading out keeps you higher.</p>'
	)
	local r = _S("#cl")
	local go = b:querySelector("[data-go]")
	local show = function()
		L = Js.num(r.value)
		local y = guess(s, L, c, kg)
		local bad = y < s.min - 0.2
		r.nextElementSibling.value = S(L) .. " m"
		do
			local _5 = _S("#est")
			_5.textContent = if bad
				then "The jump master says no. That’s too long for a " .. S(s.h) .. " m drop."
				else "Your fingertips should " .. (if T(s.water) and y <= s.floor + 0.05 then "go" else "stop") .. " " .. S(depth(s, y)) .. "."
		end
		go.disabled = bad
		Js.forEach(b:querySelectorAll("#aim button"), function(e, i)
			return e.classList:toggle("on", at(aim[i][1]) == L)
		end)
	end
	r.oninput = show
	show()
	b.onclick = function(e)
		local d
		do
			local _6
			do
				local _7 = e.target:closest("button")
				if _7 ~= nil then
					_6 = _7.dataset
				end
			end
			d = _6
		end
		if not T(d) then
			return
		end
		if T(d.a) then
			r.value = at(aim[Js.num(d.a)][1])
			show()
		end
		if T(d.go) then
			close()
			bungeeJump(s, L)
		end
	end
end
G.onJumped = function(r)
	local id = "bungee"
	local b = open(
		r.title,
		'<p style="font-size:20px;font-weight:700;margin:6px 0 14px">'
			.. S(r.text)
			.. (if T(r.best) then " Your best here yet!" else "")
			.. "</p><p>"
			.. (if T(W_skills.points(id)) then "You have a skill point to spend." else if T(W_skills.toNext(id)) then S(W_skills.toNext(id)) .. " more experience earns a skill point." else "")
			.. '</p><div class="acts"><button class="btn" data-a="1">Jump again</button><button class="btn quiet" data-c="1">Change the cord</button>'
			.. (if T(W_skills.points(id)) then '<button class="btn" data-t="1">Skill tree</button>' else "")
			.. '<button class="btn quiet" data-x="1">Done</button></div>'
	)
	b.onclick = function(e)
		local d = e.target.dataset
		if T(d.t) then
			return trees(id)
		end
		if T(d.c) then
			return G.onBungee(r.s)
		end
		if not T(d.a) and not T(d.x) then
			return
		end
		close()
		if T(d.a) then
			bungeeJump(r.s, r.L, true)
		end
	end
end
G.onRigUp = function(p, s, done, title)
	local c = -1
	local L = math.floor(Js.reduce(span(s), function(a, b)
		return a + b
	end) / 2 + 0.5)
	local fixed = Js.Set.new()
	local lv = W_skills.mode()
	local rows = function()
		return Js.join(
			Js.map(CHECKS, function(_8, i)
				local n = _8[0]
				local ok = _8[1]
				local bad = _8[2]
				local no = p.bad == i and not T(fixed:has(i))
				return '<button data-k="' .. S(i) .. '" class="' .. (if T(fixed:has(i)) then "on" else "") .. '">' .. S(n) .. ": " .. S(if no then bad else ok) .. "</button>"
			end),
			""
		)
	end
	local b = open(
		title,
		'<div class="card">'
			.. S(ICON.bungee)
			.. "<div><b>"
			.. S(p.name)
			.. ", "
			.. S(p.kg)
			.. " kg</b>“"
			.. S(WISH[p.wish][0])
			.. '”</div></div><h3>Cord</h3><div class="chips" id="cc">'
			.. Js.join(
				Js.map(CORDS, function(o, i)
					return '<button data-c="' .. S(i) .. '">' .. S(o[0]) .. ", " .. S(o[1]) .. " to " .. S(o[2]) .. " kg</button>"
				end),
				""
			)
			.. "</div>"
			.. S(lengthRow(s, L))
			.. '<p id="est" style="min-height:22px;margin:4px 0 8px;font-weight:700"></p><h3>Straps and clips <small style="font-weight:500">Tap anything that’s wrong to fix it</small></h3><div class="chips" id="ck">'
			.. S(rows())
			.. '</div><p id="no" role="status" style="color:var(--red);font-weight:700;min-height:22px;margin:8px 0"></p><div class="acts"><button class="btn" data-go="1">Clear to jump</button><button class="btn quiet" data-x="1">'
			.. (if T(T_.on) then "Quit the test" else "Leave work")
			.. "</button></div>",
		{ close = false }
	)
	local r = _S("#cl")
	local show = function()
		L = Js.num(r.value)
		r.nextElementSibling.value = S(L) .. " m"
		Js.forEach(b:querySelectorAll("#cc button"), function(e, i)
			return e.classList:toggle("on", i == c)
		end)
		do
			local _9 = _S("#est")
			_9.textContent = if c < 0
				then "It’s " .. S(s.h) .. " m to the water. Pick a cord first."
				else if lv == "Easy"
					then "Fingertips should end up " .. S(depth(s, guess(s, L, c, p.kg))) .. "."
					else if lv == "Normal"
						then "They should drop about " .. S(math.floor(s.y - guess(s, L, c, p.kg) + 0.5)) .. " m. It’s " .. S(s.h) .. " m to the water."
						else "It’s " .. S(s.h) .. " m to the water. People fall about 2.2 times the length of the cord."
		end
	end
	r.oninput = show
	show()
	b.onclick = function(e)
		local d
		do
			local _10
			do
				local _11 = e.target:closest("button")
				if _11 ~= nil then
					_10 = _11.dataset
				end
			end
			d = _10
		end
		if not T(d) then
			return
		end
		if T(d.c) then
			c = Js.num(d.c)
			G.sfx("tick2")
			show()
		end
		do
			if T(d.k) then
				local i = Js.num(d.k)
				if p.bad == i then
					fixed:add(i)
					G.sfx("chime")
				else
					G.sfx("tick")
				end
				do
					local _12 = _S("#ck")
					_12.innerHTML = rows()
				end
			end
		end
		if T(d.x) then
			close()
			if T(T_.on) then
				quit()
			else
				do
					if G.leaveShift ~= nil then
						G.leaveShift()
					end
				end
				G.say("You left your shift early, so there’s no pay.")
			end
		end
		do
			if T(d.go) then
				do
					if c < 0 then
						do
							local _13 = _S("#no")
							_13.textContent = "Pick a cord first."
						end
						return
					end
				end
				local no = done(c, L, fixed)
				do
					if T(no) then
						do
							local _14 = _S("#no")
							_14.textContent = no
						end
					elseif no == nil then
						close()
					end
				end
			end
		end
	end
end
G.onShift = function(r)
	local b = open(
		r.title,
		'<p style="font-size:20px;font-weight:700;margin:6px 0 14px">'
			.. S(r.text)
			.. '</p><div class="acts"><button class="btn" data-a="1">Work another shift</button><button class="btn quiet" data-x="1">Done</button></div>'
	)
	b.onclick = function(e)
		local d = e.target.dataset
		if not T(d.a) and not T(d.x) then
			return
		end
		close()
		if T(d.a) then
			startJob(r.id)
		end
	end
end
G.onHunt = function(q)
	local S_ = KIND[q.k]
	local b = open(
		"Fill in your tag",
		'<div class="card">'
			.. S(ICON.hunt)
			.. "<div><b>"
			.. S(if q.k == "hare" then S_.name else S(S_.name) .. ", " .. Js.toLowerCase(S_.m[0]))
			.. "</b>"
			.. S(q.kg)
			.. " kg"
			.. (if T(q.pts) then ", " .. S(q.pts) .. " points" else "")
			.. "<br>Taken at "
			.. S(q.far)
			.. ' m</div></div><p>You can keep the meat, or give it to a food bank. In the US, a group called Farmers and Hunters Feeding the Hungry does this for real.</p><div class="acts"><button class="btn" data-a="keep">Keep the meat</button><button class="btn quiet" data-a="give">Give it to the food bank</button></div>',
		{ close = false }
	)
	b.onclick = function(e)
		local a
		do
			local _15
			do
				local _16 = e.target:closest("button")
				if _16 ~= nil then
					_15 = _16.dataset.a
				end
			end
			a = _15
		end
		if not T(a) then
			return
		end
		close()
		claim(q, a == "give")
	end
end
G.onPark = function(id)
	local row = function(k)
		local name, opts
		do
			local _17 = MENU[k]
			name = _17[0]
			opts = _17[3]
		end
		local b
		do
			local _18
			do
				local _19 = BEST[k]
				if _19 ~= nil then
					_18 = _19(save)
				end
			end
			b = _18
		end
		return "<h3>"
			.. S(name)
			.. (if T(b) then ' <small style="font-weight:500">' .. S(b) .. "</small>" else "")
			.. "</h3>"
			.. Js.join(
				Js.map(opts, function(o, i)
					return '<div class="row1">'
						.. S(ICON[k])
						.. "<div><b>"
						.. S(o[0])
						.. "</b><span>"
						.. S(o[1])
						.. '</span></div><button class="btn" data-k="'
						.. S(k)
						.. '" data-i="'
						.. S(i)
						.. '">Play</button></div>'
				end),
				""
			)
	end
	local b = open(if T(id) then MENU[id][0] else "Sports park", Js.replace(Js.join(Js.map(if T(id) then { [0] = id } else Js.Object.keys(MENU), row), ""), "<h3>", '<h3 style="margin-top:0">'))
	b.onclick = function(e)
		local d
		do
			local _20
			do
				local _21 = e.target:closest("button")
				if _21 ~= nil then
					_20 = _21.dataset
				end
			end
			d = _20
		end
		if not T(d and d.k) then
			return
		end
		close()
		play(d.k, Js.num(d.i))
	end
end
G.onResult = function(r)
	local b = open(
		r.title,
		'<p style="font-size:20px;font-weight:700;margin:6px 0 14px">'
			.. S(r.text)
			.. "</p><p>"
			.. (if T(W_skills.points(r.id)) then "You have a skill point to spend." else if T(W_skills.toNext(r.id)) then S(W_skills.toNext(r.id)) .. " more experience earns a skill point." else "")
			.. '</p><div class="acts"><button class="btn" data-a="1">Play again</button>'
			.. (if T(W_skills.points(r.id)) then '<button class="btn" data-t="1">Skill tree</button>' else "")
			.. '<button class="btn quiet" data-x="1">Done</button></div>'
	)
	b.onclick = function(e)
		local d = e.target.dataset
		if T(d.t) then
			return trees(r.id)
		end
		if not T(d.a) and not T(d.x) then
			return
		end
		close()
		if T(d.a) then
			local i = Js.findIndex(MENU[r.id][3], function(o)
				return notes(o[2]).kind == r.kind
			end)
			play(r.id, math.max(0, i))
		end
	end
end
G.onClub = function()
	local r = function(i, n, t, k, go)
		if go == nil then
			go = "Play"
		end
		return '<div class="row1">' .. S(ICON[i]) .. "<div><b>" .. S(n) .. "</b><span>" .. S(t) .. '</span></div><button class="btn" data-k="' .. S(k) .. '">' .. S(go) .. "</button></div>"
	end
	local B = save.best
	local b = open(
		"Golf club",
		'<p style="margin-top:0">Tap Swing to start the meter, tap for power, then tap as it comes back through the green zone.</p>'
			.. S(r("golf", "Nine holes", "Par 33" .. (if T(B.golf9) then ". Your best is " .. S(B.golf9) else ""), "nine"))
			.. S(r("golf", "Three holes", "A quick game: holes 1, 2 and 3", "three"))
			.. S(r("golf", "Driving range", "Practise with any club" .. (if T(B.drive) then ". Your longest shot is " .. S(B.drive) .. " m" else ""), "range"))
			.. S(r("putt", "Mini putt", "Nine lanes with a windmill, trains and a volcano" .. (if T(B.putt9) then ". Your best is " .. S(B.putt9) else ""), "mini"))
	)
	b.onclick = function(e)
		local k
		do
			local _22
			do
				local _23 = e.target:closest("button")
				if _23 ~= nil then
					_22 = _23.dataset.k
				end
			end
			k = _22
		end
		if not T(k) then
			return
		end
		close()
		do
			local a = if k == "mini" then "putt" else "golf"
			if T(G.locked(a)) then
				return G.onNeed(a)
			end
		end
		if k == "nine" then
			playRound({ [0] = 0, 1, 2, 3, 4, 5, 6, 7, 8 })
		end
		if k == "three" then
			playRound({ [0] = 0, 1, 2 })
		end
		if k == "range" then
			playRange()
		end
		if k == "mini" then
			playMini()
		end
	end
end
G.onCard = function(r)
	local c = function(a, k)
		if k == nil then
			k = ""
		end
		return '<i class="' .. S(k) .. '">' .. S(a) .. "</i>"
	end
	local b = open(
		if r.title ~= nil then r.title else if T(r.mini) then "Mini putt scorecard" else "Scorecard",
		'<div class="card9" style="--n:'
			.. S(LEN(r.list) + 2)
			.. '">'
			.. S(c(if r.label ~= nil then r.label else if T(r.mini) then "Lane" else "Hole", "h"))
			.. Js.join(
				Js.map(r.list, function(i)
					return c(i + 1, "h")
				end),
				""
			)
			.. S(c("Total", "h"))
			.. S(c("Par"))
			.. Js.join(
				Js.map(r.pars, function(p)
					return c(p)
				end),
				""
			)
			.. S(c(Js.reduce(r.pars, function(a, b)
				return a + b
			end, 0)))
			.. S(c("You", "y"))
			.. Js.join(
				Js.map(r.card, function(n, i)
					return c(n, if (n or NAN) < (r.pars[i] or NAN) then "u" else if (n or NAN) > (r.pars[i] or NAN) then "o" else "")
				end),
				""
			)
			.. S(c(r.tot, "y"))
			.. '</div><p style="font-size:20px;font-weight:900;margin:14px 0 4px">'
			.. Js.replace(parText(r.d), Js.regex("^.", ""), function(x)
				return Js.toUpperCase(x)
			end)
			.. (if T(r.best) then ", and your best yet" else "")
			.. "</p>"
			.. (if T(r.prize) then "<p>You win " .. S(cash(r.prize)) .. ".</p>" else "")
			.. '<div class="acts"><button class="btn" data-k="again">Play again</button><button class="btn quiet" data-k="x">Done</button></div>'
	)
	b.onclick = function(e)
		local k = e.target.dataset and e.target.dataset.k
		if not T(k) then
			return
		end
		close()
		if k == "again" then
			if T(r.play) then
				r.play()
			else
				if T(r.mini) then
					playMini(r.list[0])
				else
					playRound(r.list)
				end
			end
		end
	end
end
G.onCatch = function(f)
	local b
	do
		local _28 = f.name
		local _25 = S(f.cm)
		local _26 = S(f.kg)
		local _27 = S(f.min)
		local _24
		do
			if G.sellText ~= nil then
				_24 = G.sellText(f)
			end
		end
		b = open(
			_28,
			'<p style="font-size:20px;font-weight:700">'
				.. _25
				.. " cm, "
				.. _26
				.. " kg</p><p>The smallest you may keep is <b>"
				.. _27
				.. ' cm</b>.</p><div class="acts"><button class="btn" data-a="keep">'
				.. S(if _24 ~= nil then _24 else "Keep it")
				.. '</button><button class="btn quiet" data-a="free">Let it go</button></div>',
			{ close = false }
		)
	end
	b.onclick = function(e)
		local a = e.target.dataset and e.target.dataset.a
		if not T(a) then
			return
		end
		close()
		local ok = settle(f, a == "keep")
		if T_.on == "fish" then
			if T(ok) then
				G.onDo("rule")
			else
				G.onHit(3, "size")
			end
		elseif T(ok) and a == "keep" then
			do
				if G.onSell ~= nil then
					G.onSell(f)
				end
			end
		end
	end
end
local _ = { [0] = HN, SP, RECORD, clamp, GF, play, BEST, depth }
return M
