--!nocheck
-- Working at Comet Park
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local NAN, T, LEN, S, OF = Js.NAN, Js.T, Js.LEN, Js.S, Js.OF
local W_sport = require(Web.Games.Sport)
local W_jobs = require(Web.Jobs)
local W_food = require(Web.Food)
local W_fair = require(Web.Games.Fair)
local S_, G, TR, SP, PAL, R, Z, you = W_fair.S, W_sport.G, W_fair.TR, W_sport.SP, W_sport.PAL, W_sport.R, W_fair.Z, W_fair.you
local Builder, P, I, lv, J, LEN_, rider, STAND = W_sport.Builder, W_sport.P, W_sport.I, W_sport.lv, W_jobs.J, W_fair.LEN, W_sport.rider, W_fair.STAND
local CARS, clamp, damp, fig, KINDS, gain, hyp, lerp = W_fair.CARS, W_sport.clamp, W_sport.damp, W_sport.fig, W_fair.KINDS, W_sport.gain, W_sport.hyp, W_sport.lerp
local save, sin, act, play, ease, roll, track, K = W_sport.save, W_sport.sin, W_sport.act, W_fair.play, W_fair.ease, W_fair.roll, W_fair.track, W_sport.K
local scene, spots, teleport, abs, O, JOBS, FAIRJOBS, has = W_sport.scene, W_sport.spots, W_sport.teleport, W_sport.abs, W_sport.O, W_jobs.JOBS, W_fair.FAIRJOBS, W_sport.has
local W, cos, ath, live, drawCrew, finish, shift, STANDS = W_sport.W, W_sport.cos, W_sport.ath, W_sport.live, W_sport.drawCrew, W_sport.finish, W_jobs.shift, W_food.STANDS
local here, place3, camOn, BINS = W_fair.here, W_fair.place3, W_fair.camOn, W_fair.BINS
local M = {}
local Y0, h, CART, pick, job, extraPay, TITLE, opMark, last, some, bolt, panel
local bear, suit, MOVE, tip, patience, end_, PRICE, WHO, counter, cards, trash, KEYS
local slips, shifts, title, DESK, newTrain, plural, SAID, FUN, FOOD, ticketOrder, snackOrder, TOP
local dogOrder, LIFT, PATH, nextTitle, crewTick
function newTrain()
	local n, up
	n = lv(1, 2, 2) + (if R() < 0.4 then 1 else 0)
	up = some({ [0] = 0, 1, 2, 3 }, n)
	S_.bars = Js.map({ [0] = 0, 1, 2, 3 }, function(i)
		return not Js.includes(up, i)
	end)
	S_.gate = false
	S_.st = "load"
	S_.w = 2.2
	S_.fuss = if R() < 0.55 then Z.stop + 30 + R() * 60 else 0
	S_.stood = 0
	S_.t = 0
	TR.v = 0
	TR.brake = 0
	Js.forEach(CARS, function(c)
		c.right.visible = false
		c.left.visible = false
	end)
end
function ticketOrder()
	local hard, a, c, s, cost, give, pay, L, extra
	hard = lv(0, 1, 2)
	a = 1 + math.floor(R() * 2)
	c = math.floor(R() * (hard + 2))
	s = if R() < 0.35 * hard then 1 else 0
	cost = a * PRICE.adult + c * PRICE.child + s * PRICE.senior + (if hard == 2 and R() < 0.7 then 0.75 else 0)
	give = Js.filter({ [0] = 20, 40, 50, 60, 100 }, function(n)
		return (n or NAN) > cost and n - cost < (if T(hard) then 70 else 32)
	end)
	pay = pick(if LEN(give) ~= 0 then give else { [0] = 100 })
	L = { [0] = plural(a, "adult", "adults") }
	if c ~= 0 then
		Js.push(L, plural(c, "child", "children"))
	end
	if s ~= 0 then
		Js.push(L, "one senior")
	end
	extra = if math.fmod(cost, 1) ~= 0 then ", and a park map for 75¢" else ""
	return {
		who = pick(WHO),
		say = Js.replace(S(if LEN(L) > 1 then Js.join(Js.slice(L, 0, -1), ", ") .. " and " .. S(Js.at(L, -1)) else L[0]) .. extra .. ", please.", Js.regex("^.", ""), function(x)
			return Js.toUpperCase(x)
		end),
		cost = cost,
		pay = pay,
		change = math.floor((pay - cost) * 100 + 0.5) / 100,
	}
end
M.ticketOrder = ticketOrder
function snackOrder(i)
	local n, ids, al, L, w, j
	n = math.min(4, 1 + math.floor(R() * 2) + (if (i or NAN) > 2 then 1 else 0) + (if T(lv(0, 0, 1)) and R() < 0.5 then 1 else 0))
	ids = some({ [0] = "pop", "dog", "floss", "lemon", "ice", "pretzel" }, n)
	al = R() < 0.3
	L = if al and not Js.includes(ids, "pop") then Js.cat({ [0] = "pop" }, Js.slice(ids, 1)) else ids
	w = Js.map(L, function(k)
		return ({ pop = "popcorn", dog = "a hot dog", floss = "candy floss", lemon = "a lemonade", ice = "an ice cream", pretzel = "a pretzel" })[k]
	end)
	j = Js.indexOf(L, "pop")
	if not al and j >= 0 and R() < 0.4 then
		L[j] = "nut"
		w[j] = "peanut popcorn"
	end
	return {
		who = pick(WHO),
		items = Js.sort(Js.cat(L)),
		al = al,
		say = Js.replace(
			S(if LEN(w) > 1 then Js.join(Js.slice(w, 0, -1), ", ") .. " and " .. S(Js.at(w, -1)) else w[0]) .. ", please." .. (if al then " No peanuts, my son’s allergic." else ""),
			Js.regex("^.", ""),
			function(x)
				return Js.toUpperCase(x)
			end
		),
		cost = Js.reduce(L, function(a, k)
			return a + FOOD[k][1]
		end, 0),
	}
end
M.snackOrder = snackOrder
function dogOrder(i)
	local veg, n, t, w
	veg = R() < 0.35
	n = math.min(4, 1 + math.floor(R() * 2) + (if (i or NAN) > 2 then 1 else 0) + (if T(lv(0, 0, 1)) and R() < 0.5 then 1 else 0))
	t = some(Js.Object.keys(SAID), n)
	w = Js.map(t, function(k)
		return SAID[k]
	end)
	return {
		who = pick(WHO),
		veg = veg,
		menu = TOP,
		tray = "In the bun",
		items = Js.sort(Js.cat({ [0] = if veg then "veggie" else "beef" }, t)),
		say = "A " .. (if veg then "veggie dog" else "hot dog") .. " with " .. S(if LEN(w) > 1 then Js.join(Js.slice(w, 0, -1), ", ") .. " and " .. S(Js.at(w, -1)) else w[0]) .. ", please.",
	}
end
M.dogOrder = dogOrder
function crewTick(dt)
	local on, a, m, n
	on = J.on == "fmech" or J.on == "fclean"
	a = if on then J.steps[J.i] else nil
	if TR.by == "lock" and J.on ~= "fmech" then
		Js.Object.assign(TR, { by = "", st = "wait", t = 6 })
	end
	bolt.visible = (a and a.fair) == "bolt"
	panel.visible = (a and a.fair) == "panel"
	Js.forEach(trash, function(m, i)
		m.visible = (a and a.fair) == "trash" and a.k == i
	end)
	m = if T(bolt.visible) then bolt else if T(panel.visible) then panel else if (a and a.fair) == "trash" then trash[a.k] else nil
	if T(m) then
		m.position:set(a.x, if a.fair == "bolt" then a.y - 0.3 else Y0, a.z + (if a.fair == "bolt" then 0.75 else 0))
		if a.fair == "bolt" then
			m.rotation.y = math.pi
			m.rotation.z = G.t * 1.5
		end
	end
	do
		if T(last) and a ~= last then
			do
				local _2 = G.sfx
				local _1 = ({ bolt = "clicker", panel = "snap", trash = "pop", bin = "thunk" })[last.fair]
				_2(if _1 ~= nil then _1 else "")
			end
			if last.fair == "bolt" and on then
				gain("fair", 1.5, { [0] = "Tight" })
			end
		end
	end
	last = a
	n = Js.findIndex(TITLE, function(t)
		return t[1] == title()
	end)
	if n > (if save.stat.fairRank ~= nil then save.stat.fairRank else 0) and G.mode == "foot" then
		save.stat.fairRank = n
		G.pay(n * 50)
		G.dirty = true
		G.big(TITLE[n][1], "You’ve been promoted at Comet Park. Here’s a $" .. S(n * 50) .. " bonus.")
		G.sfx("win")
	end
end
M.crewTick = crewTick
do
	FUN = W.FUN
end
Y0 = FUN.y
h = here()
pick = function(a)
	return a[math.floor(R() * LEN(a))]
end
some = function(a, n)
	return Js.slice(
		Js.sort(Js.slice(a), function()
			return R() - 0.5
		end),
		0,
		n
	)
end
tip = function(n)
	return n * K("fair", "tips", 1.5)
end
slips = function(n)
	return math.max(0, n - (if has("fair", "wise") then 1 else 0))
end
patience = function(s)
	return s * K("fair", "quick", 1.35) * lv(1.5, 1, 0.75)
end
M.patience = patience
job = function(id, o)
	JOBS[id] = Js.Object.assign({}, { skill = "fair", park = true }, o)
	Js.push(FAIRJOBS, id)
end
shifts = function()
	return Js.reduce(FAIRJOBS, function(a, k)
		return a + (if save.jobs[k] ~= nil then save.jobs[k] else 0)
	end, 0)
end
TITLE = { [0] = { [0] = 0, "New starter" }, { [0] = 3, "Crew member" }, { [0] = 8, "Senior crew" }, { [0] = 15, "Shift leader" }, { [0] = 25, "Park manager" } }
title = function(n)
	if n == nil then
		n = shifts()
	end
	return Js.at(
		Js.filter(TITLE, function(t)
			return (n or NAN) >= (t[0] or NAN)
		end),
		-1
	)[1]
end
nextTitle = function()
	return Js.find(TITLE, function(t)
		return (t[0] or NAN) > shifts()
	end)
end
M.shifts = shifts
M.TITLE = TITLE
M.title = title
M.nextTitle = nextTitle
extraPay = function()
	return 1 + 0.08 * Js.findIndex(TITLE, function(t)
		return t[1] == title()
	end)
end
DESK = { [0] = 903.2, 86.2 }
opMark = Builder.new():box(PAL.mustard, 0, 0.02, 0, 0.3, 0.04, 2.2):mesh()
opMark.visible = false
scene:add(opMark)
job("fop", {
	name = "Coaster operator",
	icon = "fair",
	base = 52,
	bonus = extraPay,
	text = "Check the bars, send the train, and stop it on the mark. Three trains.",
	run = function()
		play("jobop", "Coaster operator", { [0] = 896, 90, 0, Y0 }, { n = 0, score = 0, slips = 0, st = "load", w = 2 })
		Js.Object.assign(TR, { s = Z.stop, v = 0, st = "load", by = "op", brake = 0 })
		you.j = Js.cat(STAND)
		G.cam.yaw = math.pi + 0.28
		newTrain()
		G.say("Guests are getting on. Look for bars that are still up, and lock them.")
	end,
})
KINDS.jobop = {
	step = function(dt)
		S_.t += dt
		if S_.st == "load" then
			S_.w -= dt
			Js.forEach(CARS, function(c, i)
				c.open = damp(c.open, 1, 6, dt)
				if (S_.t or NAN) > 0.4 + i * 0.35 then
					c.left.visible = true
				end
				if (S_.t or NAN) > 0.6 + i * 0.35 then
					c.right.visible = true
				end
			end)
			if (S_.w or NAN) <= 0 then
				S_.st = "check"
				S_.t = 0
				G.sfx("chime")
			end
		end
		if S_.st == "check" then
			Js.forEach(CARS, function(c, i)
				c.open = damp(c.open, if T(S_.bars[i]) then 0 else 1, 7, dt)
				if T(I.hit["b" .. S(i)]) then
					if not T(S_.bars[i]) then
						S_.bars[i] = true
						G.sfx("snap")
					else
						G.sfx("tick")
					end
				end
			end)
			if T(I.hit.gates) then
				S_.gate = not T(S_.gate)
				G.sfx("door")
			end
			if T(I.hit.now) then
				local bad = Js.indexOf(S_.bars, false)
				if bad >= 0 or not T(S_.gate) then
					S_.slips += 1
					G.sfx("bad")
					G.say(if bad >= 0 then "Stop! The bar on car " .. S(bad + 1) .. " is still up." else "Stop! Close the platform gates first.")
				else
					S_.quick = (S_.t or NAN) < patience(11)
					S_.st = "run"
					TR.v = 1
					G.sfx("whoosh")
				end
			end
		end
		if S_.st == "run" then
			local fast = if (TR.s or NAN) > (Z.stop or NAN) and (TR.s or NAN) < (Z.top or NAN) then 2.4 else 1.5
			if (S_.stood or NAN) > 0 then
				S_.stood -= dt
				TR.v = damp(TR.v, if T(S_.halt) then 0 else TR.v, 8, dt)
				if not T(S_.halt) then
					roll(TR, dt)
				end
				if T(I.hit.now) and not T(S_.halt) then
					S_.halt = true
					S_.stood = 2.2
					G.sfx("snap")
					G.say("Train stopped. “Please sit down, sir.” He’s sitting again.")
					gain("fair", 3, { [0] = "Quick stop" })
					S_.score += 0.34
				elseif (S_.stood or NAN) <= 0 then
					if not T(S_.halt) then
						S_.slips += 1
						G.sfx("bad")
						G.say("You should have stopped the train. He was lucky.")
					end
					S_.fuss = 0
					S_.halt = false
					TR.v = math.max(TR.v, 5)
				end
			else
				local was = TR.s
				for k = 0, 2 do
					roll(TR, dt * fast / 3, false)
				end
				if T(S_.fuss) and (TR.s or NAN) > (S_.fuss or NAN) and (TR.s or NAN) < (Z.lift or NAN) then
					S_.stood = patience(2.6)
					G.sfx("bad")
					G.say("Someone’s standing up! Stop the train!")
				end
				if was < (Z.top or NAN) and (TR.s or NAN) >= (Z.top or NAN) then
					G.sfx("scream")
				end
				if (TR.s or NAN) >= (Z.brake or NAN) then
					S_.st = "brake"
					TR.v = math.min(TR.v, 13.5)
					G.say("Here they come. Hold Brake and stop on the yellow line.")
				end
			end
		end
		if S_.st == "brake" then
			TR.brake = if T(I.b.slow) then 1 else 0
			roll(TR, dt, "hand")
			local s = if (TR.s or NAN) < LEN_ / 2 then TR.s + LEN_ else TR.s
			local off = s - (Z.stop + LEN_)
			if T(I.b.slow) and not T(S_.hiss) then
				G.sfx("rasp")
			end
			S_.hiss = I.b.slow
			if (TR.v or NAN) < 0.06 or off > 6 then
				local e = abs(off)
				local k = if e < 0.8 then 1 else if e < 2 then 0.75 else if e < 4 then 0.45 else 0.15
				S_.score += k * 0.66
				if T(S_.quick) then
					S_.score += 0.34
				end
				G.say(if e < 0.8 then "Right on the mark!" else Js.toFixed(e, 1) .. " m " .. (if off > 0 then "too far" else "short") .. ".")
				G.sfx(if k > 0.7 then "win" else "tick2")
				if k == 1 then
					gain("fair", 3, { [0] = "Perfect stop" })
				end
				TR.v = 0
				S_.st = "off"
				S_.w = 1.8
			end
			SP.meter = { v = clamp(1 + off / 40, 0, 1.2), zone = { [0] = 0.97, 1.03 } }
		end
		if S_.st == "off" then
			S_.w -= dt
			local s = if (TR.s or NAN) < LEN_ / 2 then TR.s + LEN_ else TR.s
			TR.s = math.fmod(damp(s, Z.stop + LEN_, 2.4, dt), LEN_)
			Js.forEach(CARS, function(c)
				c.open = damp(c.open, 1, 6, dt)
			end)
			if (S_.w or NAN) <= 0 then
				S_.n += 1
				TR.s = Z.stop
				if (S_.n or NAN) >= 3 then
					local k = slips(S_.slips)
					local q = clamp(S_.score / 3 - k * 0.12)
					return end_("fop", q, tip(q * 16), "Three trains sent" .. (if T(k) then ", " .. S(k) .. " safety " .. (if k == 1 then "slip" else "slips") else " with no slips") .. ".")
				end
				newTrain()
			end
		end
		place3()
		ease(you, STAND, dt)
		P:set(DESK[0], Y0 + 1.4, DESK[1] - 2.4)
		rider.position:copy(P)
		rider.rotation:set(0, -1.9, 0)
		fig.raw(you.j)
		track(TR.s - 3.6, h)
		if S_.st == "run" then
			camOn(h, 8.5, 4.4, 0, 6, dt, 60, 7, TR.s)
		elseif S_.st == "brake" then
			SP.cam = nil
			SP.view = { x = h.p.x, y = h.p.y, z = h.p.z, yaw = -0.75, d = 13, h = 1, pit = 0, k = 8, fov = 56 }
		else
			if not T(SP.cam and SP.cam.fix) then
				SP.cam = { fix = true, eye = P:clone(), look = P:clone(), dir = nil, hide = false, fov = 57 }
			end
			local V = SP.cam
			V.eye:set(h.p.x - 0.2, Y0 + 4.75, 85.3)
			V.look:copy(h.p)
			V.yaw = math.pi
			V.el = -0.43
		end
		opMark.visible = S_.st == "brake" or S_.st == "off"
		track(Z.stop + 1.4, h)
		opMark.position:set(h.p.x, h.p.y - 0.1, h.p.z)
		if S_.st == "check" then
			SP.tags = Js.map(CARS, function(c, i)
				track(TR.s - i * 2.62, h)
				return {
					x = h.p.x,
					y = h.p.y + 0.02,
					z = h.p.z + 0.7,
					t = S(i + 1),
					k = "b" .. S(i),
					cls = "bar" .. (if T(lv(1, 0, 0)) and not T(S_.bars[i]) then " open" else if T(S_.bars[i]) and (c.open or NAN) < 0.3 and T(lv(1, 1, 0)) then " ok" else ""),
				}
			end)
		end
		SP.num = S(math.min(3, S_.n + 1)) .. "/3"
		SP.unit = "trains"
		SP.sub = ({
			load = "Guests getting on",
			check = if T(S_.gate) then "Gates closed. Check the bars" else "Check the bars, close the gates",
			run = if (S_.stood or NAN) > 0 then "Someone’s standing!" else "Train’s out",
			brake = S(math.floor(TR.v * 3.6 + 0.5)) .. " km/h",
			off = "Guests getting off",
		})[S_.st]
		if T(S_.slips) then
			Js.push(SP.rows, S(S_.slips) .. " " .. (if S_.slips == 1 then "slip" else "slips"))
		end
	end,
	pads = function(add)
		if S_.st == "check" then
			add("now", "Send it", "Space", "main big")
			add("gates", if T(S_.gate) then "Open gates" else "Close gates", "KeyE", if T(S_.gate) then "lit" else "")
			if not T(Js.document.body.classList:contains("touch")) then
				for i = 3, 0, -1 do
					add("b" .. S(i), S(i + 1), "Digit" .. S(i + 1))
				end
			end
		end
		if S_.st == "run" then
			add("now", "Stop", "Space", "main big" .. (if (S_.stood or NAN) > 0 and not T(S_.halt) then " lit" else ""))
		end
		if S_.st == "brake" then
			add("slow", "Brake", "Space", "main big")
		end
	end,
	stop = function()
		opMark.visible = false
		Js.Object.assign(TR, { s = Z.stop, v = 0, st = "wait", t = 6, by = "", brake = 0 })
		Js.forEach(CARS, function(c)
			c.right.visible = true
			c.left.visible = true
		end)
	end,
	bye = function()
		return "You left your shift early, so there’s no pay."
	end,
}
end_ = function(...)
	local a = Js.pack(...)
	finish()
	shift(Js.unpack(a))
end
PRICE = { adult = 8, child = 5, senior = 6 }
FOOD = Js.ordered({
	pop = { [0] = "Popcorn", 4 },
	nut = { [0] = "Peanut popcorn", 5 },
	dog = { [0] = "Hot dog", 6 },
	floss = { [0] = "Candy floss", 3 },
	lemon = { [0] = "Lemonade", 3 },
	ice = { [0] = "Ice cream", 4 },
	pretzel = { [0] = "Pretzel", 4 },
}, "pop nut dog floss lemon ice pretzel")
M.PRICE = PRICE
M.FOOD = FOOD
WHO = { [0] = "Maya", "Leo", "Ingrid", "Sam", "Nadia", "Oscar", "Fatima", "Jules", "Wei", "Carlos", "Tess", "Ivan" }
plural = function(n, a, b)
	return if n == 1 then "one " .. S(a) else S(({ [0] = "", "one", "two", "three", "four" })[n]) .. " " .. S(b)
end
counter = function(x, z, yaw)
	return {
		step = function(dt)
			S_.t += dt
			ease(you, STAND, dt)
			P:set(x, Y0, z)
			rider.position:copy(P)
			rider.rotation:set(0, yaw, 0)
			fig.raw(you.j)
			SP.view = { x = x, y = Y0, z = z, yaw = yaw + math.pi - 0.5, d = 6.5, h = 1.6, pit = 0.1, k = 6, fov = 56 }
			SP.num = S(math.min(S_.len, S_.n + 1)) .. "/" .. S(S_.len)
			SP.unit = "guests"
			if not T(S_.open) then
				S_.open = true
				S_.next()
			end
		end,
		bye = function()
			return "You left your shift early, so there’s no pay."
		end,
	}
end
KINDS.jobtick = counter(844, 124.4, math.pi)
KINDS.jobsnack = counter(936, 98.6, 0)
cards = function(id, kind, name, len, order, show, back)
	return function()
		play(kind, name, back, {
			n = 0,
			good = 0,
			tips = 0,
			slips = 0,
			len = len,
			next = function()
				local o = order(S_.n)
				show(o, S_, function(r)
					S_.n += 1
					if T(r.ok) then
						S_.good += 1
						S_.tips += tip(r.fast * 2.2)
					else
						S_.slips += 1
					end
					if (S_.n or NAN) >= (S_.len or NAN) then
						local k = slips(S_.slips)
						local q = clamp((S_.len - k) / S_.len)
						end_(
							id,
							q * q,
							S_.tips,
							S(S_.len) .. " guests served, " .. (if T(S_.slips) then S(S_.slips) .. " " .. (if S_.slips == 1 then "mistake" else "mistakes") else "no mistakes") .. "."
						)
						return true
					end
					S_.next()
					return false
				end)
			end,
		})
		you.j = Js.cat(STAND)
	end
end
job("ftick", {
	name = "Ticket booth",
	icon = "fair",
	base = 38,
	bonus = extraPay,
	text = "Sell tickets and count out the right change for six guests.",
	run = cards("ftick", "jobtick", "Ticket booth", 6, ticketOrder, function(...)
		local a = Js.pack(...)
		local _3
		do
			if G.onTill ~= nil then
				_3 = G.onTill(Js.unpack(a))
			end
		end
		return _3
	end, { [0] = 844, 119, math.pi, Y0 }),
})
job("fsnack", {
	name = "Snack bar",
	icon = "fair",
	base = 40,
	bonus = extraPay,
	text = "Remember what they ordered. Watch out for allergies.",
	run = cards("fsnack", "jobsnack", "Snack bar", 6, snackOrder, function(...)
		local a = Js.pack(...)
		local _4
		do
			if G.onSnack ~= nil then
				_4 = G.onSnack(Js.unpack(a))
			end
		end
		return _4
	end, { [0] = 936, 103, 0, Y0 }),
})
TOP = {
	beef = { [0] = "Beef sausage" },
	veggie = { [0] = "Veggie sausage" },
	ketchup = { [0] = "Ketchup" },
	mustard = { [0] = "Mustard" },
	onion = { [0] = "Fried onions" },
	relish = { [0] = "Relish" },
	kraut = { [0] = "Sauerkraut" },
	cheese = { [0] = "Cheese" },
}
SAID = Js.ordered({ ketchup = "ketchup", mustard = "mustard", onion = "fried onions", relish = "relish", kraut = "sauerkraut", cheese = "cheese" }, "ketchup mustard onion relish kraut cheese")
CART = Js.find(STANDS, function(o)
	return o.id == "town"
end)
KINDS.jobdog = Js.Object.assign({}, counter(Js.unpack(Js.cat(CART.behind, { [0] = CART.yaw }))), {
	stop = function()
		CART.man.hide = false
	end,
})
JOBS.dogs = {
	name = "Hot dog cart",
	icon = "food",
	skill = "fair",
	base = 34,
	text = "Make six hot dogs just how people ask for them. Listen for who wants veggie.",
	run = function()
		cards("dogs", "jobdog", "Hot dog cart", 6, dogOrder, function(...)
			local a = Js.pack(...)
			local _5
			do
				if G.onSnack ~= nil then
					_5 = G.onSnack(Js.unpack(a))
				end
			end
			return _5
		end, { [0] = CART.fx, CART.fz, CART.yaw + math.pi, CART.y })()
		CART.man.hide = true
	end,
}
bolt = Builder.new():cyl(PAL.red, 0, 0, 0, 0.2, 0.16, math.pi / 2, 0, 0, 6):cyl(PAL.mustard, 0, 0, 0.12, 0.12, 0.12, math.pi / 2, 0, 0, 6):mesh()
panel = Builder.new():box(PAL.mustard, 0, 0.6, 0, 0.7, 1.2, 0.3):box(PAL.red, 0, 0.9, 0.17, 0.3, 0.3, 0.06):mesh()
trash = {
	[0] = Builder.new():cyl(PAL.red, 0, 0.12, 0, 0.1, 0.26, 0, 0, 0, 10, 1.2):rod(PAL.white, 0.03, 0.2, 0, 0.06, 0.42, 0, 0.015):mesh(),
	Builder.new():box(PAL.cream, 0, 0.04, 0, 0.34, 0.05, 0.26, 0, 0.4, 0.1):box(PAL.coral, 0.04, 0.08, 0, 0.14, 0.05, 0.14):mesh(),
	Builder.new():cyl(PAL.teal, 0, 0.07, 0, 0.07, 0.24, math.pi / 2, 0, 0.3, 10):mesh(),
}
for _, m in OF(Js.cat({ [0] = bolt, panel }, trash)) do
	m.visible = false
	scene:add(m)
end
LIFT = function(u)
	local a = { [0] = 869, Y0 + 3 - 0.35, 32.25 }
	local b = { [0] = 924.5, Y0 + 33.6 - 0.35, 32.25 }
	return { [0] = lerp(a[0], b[0], u), lerp(a[1], b[1], u), a[2] }
end
job("fmech", {
	name = "Track mechanic",
	icon = "climb",
	base = 50,
	speed = 3.2,
	bonus = extraPay,
	text = "Lock the coaster off, climb the lift hill, and tighten five loose bolts.",
	start = function()
		teleport(860, 27, math.pi / 2, Y0)
		Js.Object.assign(TR, { s = Z.stop, v = 0, st = "wait", t = 9, by = "lock" })
		G.say("Safety first: switch the ride off at the yellow panel before you go near the track.")
	end,
	steps = function()
		return Js.cat(
			{ [0] = { t = "touch", x = 857, y = Y0 + 0.5, z = 30.2, r = 2, fair = "panel", say = "Switch the coaster off at the panel" } },
			Js.map({ [0] = 0.12, 0.34, 0.58, 0.82 }, function(u)
				local x, y, z
				do
					local _6 = LIFT(clamp(u + (R() - 0.5) * 0.1))
					x = _6[0]
					y = _6[1]
					z = _6[2]
				end
				return { t = "touch", x = x, y = y + 0.9, z = z, r = 1.9, hold = 2.2, fair = "bolt", say = "Walk up the lift hill and stand by the loose bolt to tighten it" }
			end),
			{
				[0] = { t = "touch", x = 930.4, y = Y0 + 34.2, z = 32.25, r = 2, hold = 2.2, fair = "bolt", say = "One more at the very top. Hold the rail" },
				{ t = "touch", x = 857, y = Y0 + 0.5, z = 30.2, r = 2.2, fair = "panel", say = "All tight. Walk down and switch it back on" },
			}
		)
	end,
})
PATH = {
	[0] = { [0] = 846, 110 },
	{ [0] = 858, 116 },
	{ [0] = 871, 111 },
	{ [0] = 884, 98 },
	{ [0] = 893, 104 },
	{ [0] = 878, 126 },
	{ [0] = 900, 125 },
	{ [0] = 915, 125 },
	{ [0] = 932, 114 },
	{ [0] = 947, 110 },
	{ [0] = 962, 116 },
	{ [0] = 975, 111 },
	{ [0] = 940, 103 },
	{ [0] = 885, 140 },
	{ [0] = 900, 146 },
	{ [0] = 925, 147 },
	{ [0] = 948, 148 },
	{ [0] = 866, 150 },
	{ [0] = 857, 146 },
	{ [0] = 872, 121 },
	{ [0] = 935, 126 },
}
job("fclean", {
	name = "Park cleaner",
	icon = "fair",
	base = 28,
	speed = 3.6,
	bonus = extraPay,
	text = "Pick up ten bits of litter and get them in the bin.",
	start = function()
		teleport(938, 104.5, 0, Y0)
	end,
	steps = function()
		local L = some(PATH, 10)
		local o = {}
		local x = 938
		local z = 104
		while LEN(L) ~= 0 do
			Js.sort(L, function(a, b)
				return hyp(a[0] - x, a[1] - z) - hyp(b[0] - x, b[1] - z)
			end)
			local a, b
			do
				local _7 = Js.shift(L)
				a = _7[0]
				b = _7[1]
			end
			x = a
			z = b
			Js.push(o, { t = "touch", x = x, y = Y0, z = z, r = 1.5, fair = "trash", k = math.fmod(LEN(o), 3), say = "Pick up the litter, " .. S(10 - LEN(o)) .. " to go" })
		end
		local B = Js.sort(Js.slice(BINS), function(a, b)
			return hyp(a[0] - x, a[1] - z) - hyp(b[0] - x, b[1] - z)
		end)[0]
		Js.push(o, { t = "touch", x = B[0], y = Y0, z = B[1], r = 1.9, fair = "bin", say = "Now into the nearest bin" })
		return o
	end,
})
last = nil
bear = Builder.new()
	:ball(0xc98b4e, 0, 0.24, 0, 0.33, 0.32, 0.3, 2)
	:ball(0xc98b4e, 0.24, 0.5, 0, 0.1)
	:ball(0xc98b4e, -0.24, 0.5, 0, 0.1)
	:ball(0xf0d2a6, 0, 0.14, 0.24, 0.15, 0.11, 0.1)
	:ball(PAL.ink, 0, 0.2, 0.33, 0.045)
	:ball(PAL.ink, 0.11, 0.3, 0.26, 0.035)
	:ball(PAL.ink, -0.11, 0.3, 0.26, 0.035)
	:box(PAL.blue, 0, 0.5, 0, 0.34, 0.1, 0.34)
	:cone(PAL.mustard, 0, 0.66, 0, 0.14, 0.26, 8)
	:mesh()
suit = Builder.new():ball(0xc98b4e, 0, 0.28, 0, 0.33, 0.36, 0.27, 2):ball(0xf0d2a6, 0, 0.26, 0.12, 0.22, 0.26, 0.17, 2):mesh()
suit.visible = false
bear.visible = false
fig.head:add(bear)
fig.body:add(suit)
MOVE = Js.ordered({
	wave = { [0] = "Wave", { [0] = 0.92, 0, 0, 0, 0, 0, 0, 0, 0, 0.3, -0.2, -2.6, -0.5, -0.5, 0, 0.08, 0.05, 0, 0, -0.08, 0.05, 0 } },
	spin = { [0] = "Spin", { [0] = 0.92, 0, 0, 0, 0, 0, 0, 0, 0, 1.5, -0.1, 0, -1.5, -0.1, 0, 0.08, 0.05, 0, -0.5, -0.08, 0.9, 0 } },
	hop = { [0] = "Jump", { [0] = 0.96, 0, 0, 0, -0.2, 0, 0, 0, -2.8, 0.3, -0.1, -2.8, -0.3, -0.1, -0.4, 0.2, 0.8, 0.4, -0.4, -0.2, 0.8, 0.4 } },
	hug = { [0] = "Hug", { [0] = 0.86, 0, 0.3, 0, 0, 0, 0, 0, -1.4, 0.5, -0.5, -1.4, -0.5, -0.5, -0.2, 0.1, 0.4, -0.1, -0.2, -0.1, 0.4, -0.1 } },
}, "wave spin hop hug")
KEYS = Js.Object.keys(MOVE)
job("fmasc", {
	name = "Mascot",
	icon = "fair",
	base = 36,
	bonus = extraPay,
	text = "Put on the bear suit and do what the children shout.",
	run = function()
		play("jobmasc", "Mascot", { [0] = 893, 113.4, 0, Y0 }, {
			n = 0,
			len = 18,
			hits = 0,
			streak = 0,
			best = 0,
			tips = 0,
			w = 1.6,
			st = "wait",
			kids = Js.Array.from({ length = 6 }, function(_, i)
				return ath({
					id = i,
					shirt = ({ [0] = PAL.coral, PAL.teal, PAL.mustard, PAL.blue, PAL.plum, PAL.red })[i],
					short = 0x35507e,
					x = 893 + cos(-0.5 - i * 0.43) * 2.9,
					z = 116 - sin(-0.5 - i * 0.43) * 2.9,
					hat = if math.fmod(i, 3) == 0 then 1 else 0,
				})
			end),
		})
		you.j = Js.cat(STAND)
		suit.visible = true
		bear.visible = true
		G.cam.yaw = math.pi - 0.3
		G.say("Do what they shout before the bar runs out.")
	end,
})
KINDS.jobmasc = {
	step = function(dt)
		S_.t += dt
		S_.w -= dt
		if S_.st == "wait" and (S_.w or NAN) <= 0 then
			if (S_.n or NAN) >= (S_.len or NAN) then
				local q = S_.hits / S_.len
				return end_("fmasc", q, tip(S_.tips), S(S_.hits) .. " of " .. S(S_.len) .. " moves right, best streak " .. S(S_.best) .. ".")
			end
			local k = pick(KEYS)
			if k == S_.ask and R() < 0.6 then
				k = pick(KEYS)
			end
			S_.ask = k
			S_.st = "ask"
			S_.lim = patience(lerp(2.2, 1.05, S_.n / S_.len))
			S_.w = S_.lim
			S_.kid = math.floor(R() * 6)
			act(S_.kids[S_.kid], "cheer", 0.7)
			G.sfx("tick2")
		end
		if S_.st == "ask" then
			local k = Js.find(KEYS, function(k)
				return I.hit[k]
			end)
			local late = (S_.w or NAN) <= 0
			if k ~= nil or late then
				local ok = k == S_.ask
				S_.n += 1
				S_.did = k
				S_.mv = 0.75
				if ok then
					S_.hits += 1
					S_.streak += 1
					S_.best = math.max(S_.best, S_.streak)
					S_.tips += 0.5 + S_.streak * 0.06
					gain("fair", 0.5)
					G.sfx("chime")
					for _, q in OF(S_.kids) do
						if R() < 0.5 then
							act(q, "cheer", 0.6)
						end
					end
					if math.fmod(S_.streak, 6) == 0 then
						G.sfx("crowd")
						G.say(S(S_.streak) .. " in a row!")
					end
				else
					S_.streak = 0
					G.sfx("bad")
					G.say(if late then "Too slow!" else "They wanted “" .. S(MOVE[S_.ask][0]) .. "”.")
					if not late then
						act(S_.kids[S_.kid], "sad", 0.8)
					end
				end
				S_.st = "wait"
				S_.w = 0.8
			end
		end
		S_.mv = math.max(0, (if S_.mv ~= nil then S_.mv else 0) - dt)
		local m = if (S_.mv or NAN) > 0 and T(S_.did) then MOVE[S_.did] else nil
		ease(you, if T(m) then m[1] else STAND, dt, 13)
		if T(m) and S_.did == "wave" then
			you.j[12] = -0.5 + sin(G.t * 18) * 0.4
		end
		local y = Y0 + (if T(m) and S_.did == "hop" then abs(sin(S_.mv / 0.75 * math.pi)) * 0.8 else 0)
		S_.turn = if T(m) and S_.did == "spin" then (1 - S_.mv / 0.75) * 6.283 else 0
		P:set(893, y, 116)
		rider.position:copy(P)
		rider.rotation:set(0, S_.turn, 0)
		fig.raw(you.j)
		G.yaw = 0
		O.z = 0
		O.x = 0
		for _, q in OF(S_.kids) do
			q.vz = 0
			q.vx = 0
			q.yaw = math.atan2(893 - q.x, 116 - q.z)
			q.look = q.yaw
			live(q, dt)
		end
		drawCrew(S_.kids)
		SP.view = { x = 893, y = Y0, z = 116.6, yaw = math.pi - 0.3, d = 7.4, h = 1.5, pit = 0.12, k = 5, fov = 58 }
		if S_.st == "ask" then
			local q = S_.kids[S_.kid]
			SP.tags = { [0] = { x = q.x, y = Y0 + 2.5, z = q.z, t = S(MOVE[S_.ask][0]) .. "!", cls = "shout" } }
			SP.meter = { v = 1.2 * clamp(S_.w / S_.lim) }
		end
		SP.num = S_.hits
		SP.unit = if S_.hits == 1 then "happy move" else "happy moves"
		SP.sub = S(math.max(0, S_.len - S_.n)) .. " to go"
		if (S_.streak or NAN) > 2 then
			Js.push(SP.rows, "Streak " .. S(S_.streak))
		end
	end,
	pads = function(add)
		add("wave", "Wave", "KeyQ", "main")
		add("spin", "Spin", "KeyE", "main")
		add("hop", "Jump", "Space", "main")
		add("hug", "Hug", "KeyR", "main")
	end,
	stop = function()
		suit.visible = false
		bear.visible = false
	end,
	bye = function()
		return "You left your shift early, so there’s no pay."
	end,
}
Js.push(spots, {
	x = 951.4,
	z = 101.6,
	y = Y0,
	r = 3.4,
	label = "Crew hut: jobs",
	on = function()
		return not T(SP.on) and not T(G.testing) and not T(J.on)
	end,
	go = function()
		local _8
		do
			if G.onCrew ~= nil then
				_8 = G.onCrew()
			end
		end
		return _8
	end,
})
Js.push(spots, {
	x = 844,
	z = 120.6,
	y = Y0,
	r = 3,
	label = "Park info",
	on = function()
		return not T(SP.on) and not T(G.testing) and not T(J.on)
	end,
	go = function()
		local _9
		do
			if G.onParkInfo ~= nil then
				_9 = G.onParkInfo()
			end
		end
		return _9
	end,
})
return M
