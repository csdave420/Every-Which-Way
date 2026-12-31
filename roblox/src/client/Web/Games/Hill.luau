--!nocheck
-- The chairlift, the racks and everyone else on the ski hill
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local Js = require(Web.Js)
local T, HYP, NAN, OF = Js.T, Js.HYP, Js.NAN, Js.OF
local W_core = require(Web.Core)
local W_world = require(Web.World)
local W_models = require(Web.Games.Models)
local W_play = require(Web.Player)
local G, PAL, THREE, lerp, rider, spots, mat, scene = W_play.G, W_core.PAL, W_core.THREE, W_core.lerp, W_play.rider, W_play.spots, W_core.mat, W_play.scene
local wear, teleport, Builder, clamp, fig, MODES = W_play.wear, W_play.teleport, W_core.Builder, W_core.clamp, W_play.fig, W_play.MODES
local M = {}
local lift, ch, A, LL, Z, P, yaw, sin, R, bodies, heightAt, NT
local V3, up, at, lx, lz, NC, chairs, NS, cos, _m, _q, _p
local one, cable, _e, SPD, chairAt, skiAt, SKI, I, cableY, chairG, nil_, UP
local col, folk, folkTick
function folkTick(dt)
	local far
	far = W_world.skiR(P.x, P.z) > 1100 and G.mode ~= "title"
	bodies.visible = not far
	chairs.visible = bodies.visible
	if T(lift.on) and G.mode ~= "lift" then
		lift.on = false
	end
	if T(lift.on) then
		lift.s = lift.base + lift.d
	else
		lift.s += SPD * dt
	end
	if far then
		return
	end
	for i = 0, NC - 1e-6 do
		chairAt(lift.s + i * 2 * LL / NC, ch)
		chairs:setMatrixAt(i, _m:compose(_p:set(ch.x, ch.y, ch.z), _q:setFromEuler(_e:set(sin(G.t * 1.2 + i) * 0.03, ch.yaw, 0)), one))
		if i < 8 then
			local k = math.fmod(i, 2) == 0 and not T(ch.down) and not (T(lift.on) and HYP(P.x - ch.x, P.z - ch.z) < 4)
			bodies:setMatrixAt(NS + i, _m:compose(_p:set(ch.x, ch.y - 2.95, ch.z), _q:setFromAxisAngle(UP, ch.yaw), if k then one else nil_))
		end
	end
	chairs.instanceMatrix.needsUpdate = true
	Js.forEach(folk, function(f, i)
		local o = Js.at(f.r, f.s)
		local d = HYP(o.x - P.x, o.z - P.z)
		local stop = d < 5 and G.mode ~= "fly"
		f.s += f.v * (if stop then 0.25 else 1) * dt
		if (f.s or NAN) > f.r.len - 6 then
			f.s = 8 + R() * 10
			f.v = 6 + R() * 4
		end
		local off = sin(f.s / 13 + f.ph) * f.a
		local x = o.x + o.tz * off
		local z = o.z - o.tx * off
		local sl = cos(f.s / 13 + f.ph) * f.a / 13
		local y = heightAt(x, z)
		local a = math.atan2(o.tx + o.tz * sl, o.tz - o.tx * sl)
		local pit = math.atan(y - heightAt(x + sin(a), z + cos(a)))
		bodies:setMatrixAt(i, _m:compose(_p:set(x, y, z), _q:setFromEuler(_e:set(pit, a, -sin(f.s / 13 + f.ph) * -0.25)), one))
	end)
	bodies.instanceMatrix.needsUpdate = true
end
M.folkTick = folkTick
do
	heightAt = W_world.heightAt
	skiAt = W_world.skiAt
	SKI = W_world.SKI
end
sin = Js.Math.sin
cos = Js.Math.cos
V3 = THREE.Vector3
P = G.p
I = G.inp
R = Js.Math.random
yaw = SKI.yaw
up = yaw + math.pi
at = function(u, v)
	local x, z
	do
		local _1 = skiAt(u, v)
		x = _1[0]
		z = _1[1]
	end
	return { x = x, z = z, y = heightAt(x, z) }
end
A = at(384, 26)
Z = at(10, 22)
LL = HYP(Z.x - A.x, Z.z - A.z)
NT = 7
cable = Js.Array.from({ length = NT + 1 }, function(_, i)
	local t = i / NT
	local x = lerp(A.x, Z.x, t)
	local z = lerp(A.z, Z.z, t)
	return { x = x, z = z, g = heightAt(x, z), y = heightAt(x, z) + (if i == 0 or i == NT then 5.4 else 9.5) }
end)
lx = cos(yaw)
lz = -sin(yaw)
cableY = function(t)
	local f = clamp(t) * NT
	local i = math.min(NT - 1, math.floor(f))
	return lerp(cable[i].y, cable[i + 1].y, f - i) - sin((f - i) * math.pi) * 0.7
end
chairG = Builder.new()
	:rod(PAL.dark, 0, 0, 0, 0, -0.5, -0.36, 0.035)
	:rod(PAL.dark, 0, -0.5, -0.36, 0, -1.7, -0.4, 0.035)
	:rod(PAL.dark, -0.7, -1.7, -0.4, 0.7, -1.7, -0.4, 0.03)
	:box(PAL.mustard, 0, -2.25, 0.05, 1.5, 0.08, 0.56)
	:box(PAL.mustard, 0, -1.92, -0.3, 1.5, 0.58, 0.07, -0.12, 0, 0)
	:rod(PAL.dark, 0.72, -1.7, -0.4, 0.72, -2.25, 0.3, 0.03)
	:rod(PAL.dark, -0.72, -1.7, -0.4, -0.72, -2.25, 0.3, 0.03)
	:rod(PAL.dark, 0.72, -1.86, -0.2, 0.72, -1.9, 0.44, 0.025)
	:rod(PAL.dark, -0.72, -1.86, -0.2, -0.72, -1.9, 0.44, 0.025)
	:rod(PAL.dark, -0.72, -1.9, 0.44, 0.72, -1.9, 0.44, 0.03)
	:build()
NC = 20
chairs = THREE.InstancedMesh.new(chairG, mat, NC)
scene:add(chairs)
_m = THREE.Matrix4.new()
_q = THREE.Quaternion.new()
_e = THREE.Euler.new(0, 0, 0, "YXZ")
_p = V3.new()
one = V3.new(1, 1, 1)
nil_ = V3.new(0.0001, 0.0001, 0.0001)
UP = V3.new(0, 1, 0)
col = THREE.Color.new()
lift = Js.ordered({ s = 0, on = false, d = 0, gear = nil }, "s on d gear")
SPD = 7
chairAt = function(s, o)
	s = math.fmod(math.fmod(s, 2 * LL) + 2 * LL, 2 * LL)
	local down = (s or NAN) > LL
	local t = if down then 2 - s / LL else s / LL
	local side = if down then 1 else -1
	o.x = lerp(A.x, Z.x, t) + lx * 2.5 * side
	o.z = lerp(A.z, Z.z, t) + lz * 2.5 * side
	o.y = cableY(t)
	o.yaw = if down then yaw else up
	o.t = t
	o.down = down
	return o
end
ch = {}
Js.push(spots, {
	x = A.x - lx * 2.5,
	z = A.z - lz * 2.5,
	y = A.y,
	r = 5.5,
	roll = true,
	label = "Ride the lift up",
	go = function()
		local gear = G.riding()
		wear(nil)
		local k = 2 * LL / NC
		Js.Object.assign(lift, { on = true, d = 3, gear = gear, base = math.floor((lift.s - 3) / k + 0.5) * k })
		lift.s = lift.base + 3
		G.mode = "lift"
		G.yaw = up
		G.cam.free = 0
		G.sfx("door")
		if not T(lift.told) then
			lift.told = 1
			G.say("Enjoy the view, or tap Skip to go straight to the top.")
		end
	end,
})
Js.push(spots, {
	x = Z.x - lx * 6,
	z = Z.z - lz * 6,
	y = Z.y,
	r = 4,
	label = "Take the lift down",
	on = function()
		return G.mode == "foot"
	end,
	go = function()
		teleport(A.x + lx * 6, A.z + lz * 6, yaw)
		G.sfx("chime")
	end,
})
MODES.lift = function(dt)
	lift.d += SPD * dt
	if T(I.hit.skip) then
		lift.d = LL
	end
	chairAt(lift.d, ch)
	P:set(ch.x, ch.y - 2.72, ch.z)
	G.yaw = up
	fig.pose("sit", dt, {})
	rider.position:set(ch.x, ch.y - 2.72, ch.z)
	rider.rotation:set(0, up, 0)
	rider.visible = true
	if (lift.d or NAN) >= LL - 2 then
		local p = at(4, 0)
		local g = lift.gear
		lift.on = false
		wear(nil)
		teleport(p.x, p.z, yaw)
		if T(g) then
			G.ride(g)
		end
		G.cam.yaw = yaw
		G.yaw = yaw
		G.sfx("chime")
		G.say(if T(g) then "Green is easy, blue is faster, orange has jumps, black is steep." else "Racks up here have skis, snowboards and sleds.")
	end
end
NS = 9
bodies = THREE.InstancedMesh.new(W_models.skierGeo(), mat, NS + 8)
scene:add(bodies)
for i = 0, NS + 8 - 1e-6 do
	bodies:setColorAt(i, col:set(({ [0] = PAL.coral, PAL.teal, PAL.mustard, PAL.blue, PAL.plum, PAL.cream, PAL.red })[math.fmod(i, 7)]))
end
folk = Js.Array.from({ length = NS }, function(_, i)
	return { r = W_world.runs[({ [0] = 0, 1, 0, 1, 0, 3, 1, 0, 2 })[i]], s = R() * 380, v = 6 + R() * 4, ph = R() * 6, a = 4 + R() * 6, yaw = 0, off = 0 }
end)
for _, _2 in OF({ [0] = { [0] = 394, -40 }, { [0] = 6, 4 } }) do
	local u = _2[0]
	local v0 = _2[1]
	for _, _3 in OF({ [0] = { [0] = "ski", "Put on skis", 0 }, { [0] = "board", "Ride a snowboard", 5 }, { [0] = "sled", "Grab a sled", 10 } }) do
		local g = _3[0]
		local label = _3[1]
		local dv = _3[2]
		local p = at(u, v0 + dv)
		Js.push(spots, {
			x = p.x,
			z = p.z,
			y = p.y,
			r = 2.4,
			roll = true,
			label = label,
			on = function()
				return G.gearNow() ~= g
			end,
			go = function()
				G.ride(g)
			end,
		})
	end
end
M.folkTick = folkTick
return M
