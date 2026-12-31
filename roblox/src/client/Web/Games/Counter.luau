--!nocheck
-- Comet Park cards
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local S, T, NAN, LEN = Js.S, Js.T, Js.NAN, Js.LEN
local W_ui = require(Web.Page)
local W_skills = require(Web.Skills)
local W_play = require(Web.Player)
local W_jobs = require(Web.Jobs)
local W_fair = require(Web.Games.Fair)
local W_midway = require(Web.Games.Midway)
local W_crew = require(Web.Games.Crew)
local G, save, ICON, open, close, PRIZES, PRICE, rank = W_play.G, W_play.save, W_ui.ICON, W_ui.open, W_ui.close, W_midway.PRIZES, W_crew.PRICE, W_jobs.rank
local tix, wears, patience, JOBS, startJob, wage, cash, FAIRJOBS = W_fair.tix, W_midway.wears, W_crew.patience, W_jobs.JOBS, W_jobs.startJob, W_jobs.wage, W_jobs.cash, W_fair.FAIRJOBS
local SNACKS, shifts, title, nextTitle = W_crew.FOOD, W_crew.shifts, W_crew.title, W_crew.nextTitle
local M = {}
local money, _S, hard, easy, wait, leave, quit
_S = function(q)
	return Js.document.querySelector(q)
end
money = function(n)
	return if math.fmod(n, 1) ~= 0 then "$" .. Js.toFixed(n, 2) else "$" .. S(n)
end
easy = function()
	return W_skills.mode() == "Easy"
end
hard = function()
	return W_skills.mode() == "Hard"
end
wait = function(s)
	return '<div class="pat" style="--s:' .. Js.toFixed(s, 1) .. 's"><i></i></div>'
end
leave = '<button class="btn quiet" data-x="1">Leave work</button>'
quit = function()
	close()
	do
		if G.leaveShift ~= nil then
			G.leaveShift()
		end
	end
	G.say("You left your shift early, so there’s no pay.")
end
G.onTill = function(o, S_, served)
	local lim = patience(if T(hard()) then 26 else 30)
	local t0 = Js.performance.now()
	local notes = Js.cat({ [0] = 20, 10, 5, 1 }, if T(hard()) then { [0] = 0.25 } else {})
	local sum = 0
	local slip = false
	local L = {}
	local b = open(
		"Guest " .. S(S_.n + 1) .. " of " .. S(S_.len),
		'<div class="card">'
			.. S(ICON.fair)
			.. "<div><b>"
			.. S(o.who)
			.. "</b>“"
			.. S(o.say)
			.. "”</div></div>"
			.. S(wait(lim))
			.. '<p style="margin:8px 0">Adult '
			.. S(money(PRICE.adult))
			.. ", child "
			.. S(money(PRICE.child))
			.. ", senior "
			.. S(money(PRICE.senior))
			.. (if T(hard()) then ", park map 75¢" else "")
			.. "."
			.. (if T(easy()) then " <b>That comes to " .. S(money(o.cost)) .. ".</b>" else "")
			.. " They hand you <b>"
			.. S(money(o.pay))
			.. '</b>.</p><div class="chips" id="till">'
			.. Js.join(
				Js.map(notes, function(n)
					return '<button data-n="' .. S(n) .. '">' .. S(if (n or NAN) < 1 then "25¢" else money(n)) .. "</button>"
				end),
				""
			)
			.. '<button data-u="1">Take one back</button></div><p style="font-size:22px;font-weight:900;margin:12px 0 2px">Change: <span id="sum">$0</span></p><p id="no" role="status" style="color:var(--red);font-weight:700;min-height:22px;margin:4px 0 8px"></p><div class="acts"><button class="btn" data-go="1">Give change</button>'
			.. leave
			.. "</div>",
		{ close = false }
	)
	local show = function()
		do
			local _1 = _S("#sum")
			_1.textContent = money(math.floor(sum * 100 + 0.5) / 100)
		end
	end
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
		if T(d.n) then
			Js.push(L, Js.num(d.n))
			sum += Js.num(d.n)
			G.sfx("tick2")
			show()
		end
		if T(d.u) and LEN(L) ~= 0 then
			sum -= Js.pop(L)
			G.sfx("tick")
			show()
		end
		if T(d.x) then
			return quit()
		end
		do
			if T(d.go) then
				local off = math.floor((sum - o.change) * 100 + 0.5) / 100
				do
					if off ~= 0 then
						slip = true
						G.sfx("bad")
						do
							local _4 = _S("#no")
							_4.textContent = if off > 0 then "That’s " .. S(money(off)) .. " too much. The till won’t balance." else "“Excuse me, that’s " .. S(money(-off)) .. " short.”"
						end
						return
					end
				end
				G.sfx("till")
				local fast = math.max(0, 1 - (Js.performance.now() - t0) / 1000 / lim)
				close()
				served({ ok = not slip, fast = fast })
			end
		end
	end
end
G.onSnack = function(o, S_, served)
	local FOOD = if o.menu ~= nil then o.menu else SNACKS
	local lim = patience(24)
	local t0 = Js.performance.now()
	local slip = false
	local again = 0
	local tray = {}
	local hide = if T(easy()) then 0 else (if T(hard()) then 2.4 else 3.6) + LEN(o.items) * (if T(hard()) then 0.5 else 0.9)
	local b = open(
		"Guest " .. S(S_.n + 1) .. " of " .. S(S_.len),
		'<div class="card">'
			.. S(if T(o.menu) then ICON.food else ICON.fair)
			.. "<div><b>"
			.. S(o.who)
			.. '</b><span id="ord">“'
			.. S(o.say)
			.. "”</span></div></div>"
			.. S(wait(lim))
			.. '<div class="chips" id="food" style="margin-top:12px">'
			.. Js.join(
				Js.map(Js.Object.keys(FOOD), function(k)
					return '<button data-f="' .. S(k) .. '">' .. S(FOOD[k][0]) .. (if T(FOOD[k][1]) then ", " .. S(money(FOOD[k][1])) else "") .. "</button>"
				end),
				""
			)
			.. '</div><p style="font-size:18px;font-weight:900;margin:12px 0 2px">'
			.. S(if o.tray ~= nil then o.tray else "Tray")
			.. ': <span id="tray">empty</span></p><p id="no" role="status" style="color:var(--red);font-weight:700;min-height:22px;margin:4px 0 8px"></p><div class="acts"><button class="btn" data-go="1">Serve</button><button class="btn quiet" data-c="1">'
			.. (if T(o.menu) then "Start again" else "Clear the tray")
			.. "</button>"
			.. (if hide ~= 0 then '<button class="btn quiet" data-a="1">Ask again</button>' else "")
			.. leave
			.. "</div>",
		{ close = false }
	)
	local t = 0
	local cover = function()
		Js.clearTimeout(t)
		t = Js.setTimeout(function()
			local e = _S("#ord")
			if T(e) and T(b:contains(e)) then
				e.textContent = "What was it they wanted?"
			end
		end, hide * 1000)
	end
	if hide ~= 0 then
		cover()
	end
	local show = function()
		do
			local _5 = _S("#tray")
			_5.textContent = if LEN(tray) ~= 0
				then Js.join(
					Js.map(tray, function(k)
						return FOOD[k][0]
					end),
					", "
				)
				else "empty"
		end
	end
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
		if T(d.f) then
			Js.push(tray, d.f)
			G.sfx("pop")
			show()
		end
		if T(d.c) then
			Js.cut(tray, 0)
			show()
		end
		do
			if T(d.a) then
				again += 1
				do
					local _8 = _S("#ord")
					_8.textContent = "“" .. S(o.say) .. "”"
				end
				cover()
			end
		end
		if T(d.x) then
			Js.clearTimeout(t)
			return quit()
		end
		do
			if T(d.go) then
				do
					if not (LEN(tray) ~= 0) then
						do
							local _9 = _S("#no")
							_9.textContent = if T(o.menu) then "There’s nothing in the bun." else "The tray’s empty."
						end
						return
					end
				end
				do
					if T(o.al) and Js.includes(tray, "nut") then
						slip = true
						G.sfx("bad")
						do
							local _10 = _S("#no")
							_10.textContent = "Stop! That’s peanut popcorn, and he’s allergic. Always check."
						end
						return
					end
				end
				do
					if T(o.veg) and Js.includes(tray, "beef") then
						slip = true
						G.sfx("bad")
						do
							local _11 = _S("#no")
							_11.textContent = "“Oh, I don’t eat meat. I asked for the veggie one.”"
						end
						return
					end
				end
				do
					if Js.join(Js.sort(Js.cat(tray))) ~= Js.join(o.items) then
						slip = true
						G.sfx("bad")
						do
							local _12 = _S("#no")
							_12.textContent = "“That’s not what I ordered.”"
						end
						return
					end
				end
				Js.clearTimeout(t)
				G.sfx("till")
				local fast = math.max(0, 1 - (Js.performance.now() - t0) / 1000 / lim) / (1 + again)
				close()
				served({ ok = not slip, fast = fast })
			end
		end
	end
end
G.onCrew = function()
	local n = shifts()
	local nx = nextTitle()
	local row = function(k)
		local d = JOBS[k]
		local c = if save.jobs[k] ~= nil then save.jobs[k] else 0
		return '<div class="row1">'
			.. S(ICON[d.icon])
			.. "<div><b>"
			.. S(d.name)
			.. ", "
			.. S(cash(wage(k)))
			.. "</b><span>"
			.. S(d.text)
			.. (if T(c) then " Done " .. S(c) .. " " .. (if c == 1 then "time" else "times") .. (if T(rank(k)) then ", pay up " .. S(rank(k) * 10) .. "%" else "") .. "." else "")
			.. '</span></div><button class="btn" data-j="'
			.. S(k)
			.. '">Start</button></div>'
	end
	local b = open(
		"Crew hut",
		'<div class="card">'
			.. S(ICON.fair)
			.. "<div><b>"
			.. S(title())
			.. "</b>"
			.. (if T(n) then S(n) .. " " .. (if n == 1 then "shift" else "shifts") .. " worked." else "Work a shift and every ride is free.")
			.. " "
			.. (if T(nx)
				then S(nx[0] - n) .. " more to become " .. (if T((Js.regex("^[AEIOU]", "")).test(nx[1])) then "an" else "a") .. " " .. Js.toLowerCase(nx[1]) .. ", with better pay."
				else "You run the place now.")
			.. "</div></div>"
			.. Js.join(Js.map(FAIRJOBS, row), "")
	)
	b.onclick = function(e)
		local k
		do
			local _13
			do
				local _14 = e.target:closest("button")
				if _14 ~= nil then
					_13 = _14.dataset.j
				end
			end
			k = _13
		end
		if T(k) then
			close()
			startJob(k)
		end
	end
end
G.onPrizes = function()
	local n = tix()
	local b = open(
		"Prize booth",
		'<p style="margin-top:0;font-size:20px;font-weight:900">You have '
			.. S(n)
			.. " prize "
			.. (if n == 1 then "ticket" else "tickets")
			.. ".</p>"
			.. Js.join(
				Js.map(Js.Object.keys(PRIZES), function(k)
					local t, c, s
					do
						local _15 = PRIZES[k]
						t = _15[0]
						c = _15[1]
						s = _15[2]
					end
					local own = save.own["pz_" .. S(k)]
					return '<div class="row1">'
						.. S(ICON.fair)
						.. "<div><b>"
						.. S(t)
						.. "</b><span>"
						.. S(s)
						.. (if T(own) then "" else " " .. S(c) .. " tickets.")
						.. "</span></div>"
						.. (if T(own)
							then '<button class="btn quiet" data-w="' .. S(k) .. '">' .. (if T(wears(k)) then "Put away" else "Wear it") .. "</button>"
							else '<button class="btn' .. (if n < c then " quiet" else "") .. '" data-b="' .. S(k) .. '">' .. (if n < c then S(c - n) .. " to go" else "Get it") .. "</button>")
						.. "</div>"
				end),
				""
			)
			.. "<p>Win tickets on the midway, the bumper cars and the carousel.</p>"
	)
	b.onclick = function(e)
		local d
		do
			local _16
			do
				local _17 = e.target:closest("button")
				if _17 ~= nil then
					_16 = _17.dataset
				end
			end
			d = _16
		end
		if not T(d) then
			return
		end
		if T(d.b) then
			local c = PRIZES[d.b][1]
			if tix() < c then
				return G.sfx("bad")
			end
			save.stat.tixUsed = (if save.stat.tixUsed ~= nil then save.stat.tixUsed else 0) + c
			save.own["pz_" .. S(d.b)] = 1
			save.opt["wear_" .. S(d.b)] = true
			G.dirty = true
			G.sfx("win")
			G.onPrizes()
		end
		if T(d.w) then
			save.opt["wear_" .. S(d.w)] = not T(wears(d.w))
			G.dirty = true
			G.sfx("pop")
			G.onPrizes()
		end
	end
end
G.onParkInfo = function()
	open(
		"Comet Park",
		'<p style="margin-top:0">Rides cost $2 to $4. Work a shift for the park and they’re all free.</p><h3>Rides</h3><p>The Comet, a 36 m roller coaster with a loop. The big wheel. The Star Drop. The carousel, where you can grab the brass ring, just as riders did a hundred years ago. Bumper cars.</p><h3>Midway</h3><p>High striker, Knock ’em down and Whack-a-mole, $2 each. Swap your tickets at the prize booth.</p><h3>Jobs</h3><p>Six of them, at the crew hut in the north-east corner.</p>'
	)
end
return M
