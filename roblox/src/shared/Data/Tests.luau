--!strict
-- The practical half of each licence test: a course to follow, with three faults and you're out. Metres and headings.
local Config = require(script.Parent.Parent.Config)
local Places = require(script.Parent.Places) :: any
local PI = math.pi
local S, N, E, W = 0, PI, PI / 2, -PI / 2
local SEA = Config.SEA
export type Step = {
	kind: string, -- gate, stop, ring, speed, station, alt, land, depth, safe or do
	x: number?,
	y: number?,
	z: number?,
	yaw: number?,
	r: number?,
	say: string?,
	v: number?, -- a speed, height or depth to reach
	key: string?, -- for "do": what the game reports when you've done it
	max: number?, -- km/h allowed on this part
	up: boolean?, -- has to be at the surface
}
export type Test = {
	name: string,
	brief: string,
	steps: { Step },
	ride: string?, -- what you drive
	gear: string?, -- or the game you take it in
	start: { number }?, -- x, y, z, heading
	limit: number?, -- km/h
	needs: string?, -- another licence first
	water: boolean?,
}
local function gate(x: number, z: number, yaw: number, r: number?): Step
	return { kind = "gate", x = x, z = z, yaw = yaw, r = r or 5.5 }
end
local function stop(x: number, z: number, yaw: number, say: string, r: number?): Step
	return { kind = "stop", x = x, z = z, yaw = yaw, say = say, r = r or 4.5 }
end
local function ring(x: number, y: number, z: number, yaw: number): Step
	return { kind = "ring", x = x, y = y, z = z, yaw = yaw, r = 21 }
end
local function buoys(x: number, z: number, yaw: number, max: number?, say: string?): Step
	return { kind = "gate", x = x, y = SEA, z = z, yaw = yaw, r = 6, max = max, say = say or "Steer through the buoys" }
end
local function dock(x: number, z: number, yaw: number, say: string, r: number, max: number?, up: boolean?): Step
	return { kind = "stop", x = x, y = SEA, z = z, yaw = yaw, say = say, r = r, max = max, up = up }
end
local function under(x: number, y: number, z: number, yaw: number, r: number?): Step
	return { kind = "ring", x = x, y = SEA - y, z = z, yaw = yaw, r = r or 8, say = "Go through the ring" }
end
local function act(key: string, say: string, x: number?, z: number?): Step
	return { kind = "do", key = key, say = say, x = x, z = z }
end
local PIER = Places.pier
local BAY = { x = 213.5, z = 111.5 }
local GORGE = { x = -405, y = 45, z = 600 }
local tests: { [string]: Test } = {
	car = {
		name = "Car",
		ride = "car",
		limit = 50,
		start = { 182, 8, 77.5, W },
		brief = "Drive a loop of the town. Keep right, pass through each gate, stop where you’re told, then park in the bay.",
		steps = {
			gate(120, 77.5, W),
			stop(91, 77.5, W, "Stop at the junction, then turn right"),
			gate(82.5, 56, N),
			gate(82.5, 0, N),
			gate(82.5, -40, N),
			stop(82.5, -69, N, "Stop at the junction, then turn right"),
			gate(104, -77.5, E),
			gate(146, -77.5, E),
			gate(157.5, -56, S),
			gate(157.5, 0, S),
			gate(157.5, 60, S),
			gate(176, 82.5, E),
			stop(BAY.x, BAY.z, N, "Park in the marked bay", 3.4),
		},
	},
	moto = {
		name = "Motorcycle",
		ride = "moto",
		limit = 60,
		start = { 187, 8, 60, E },
		brief = "Weave through the cones in the test yard, show a controlled stop, then ride out through town.",
		steps = {
			gate(199, 57, E, 2.7),
			gate(209, 63, E, 2.7),
			gate(219, 57, E, 2.7),
			gate(229, 63, E, 2.7),
			gate(239, 57, E, 2.7),
			gate(247, 78, S, 4),
			gate(236, 95, W, 4),
			{ kind = "speed", v = 11.2, say = "Get up to 40 km/h" },
			stop(196, 88, W, "Brake to a stop in the box", 5),
			gate(146, 77.5, W),
			gate(98, 77.5, W),
			gate(82.5, 56, N),
			stop(82.5, 8, N, "Pull up and stop"),
		},
	},
	truck = {
		name = "Truck",
		ride = "truck",
		limit = 50,
		needs = "car",
		start = { 262, 8, 52, W },
		brief = "Take the trailer out of town and over the railway. Swing wide on corners and brake early.",
		steps = {
			gate(200, 66, W, 7),
			gate(178, 77.5, W),
			gate(162.5, 50, N, 6),
			gate(162.5, -20, N),
			gate(162.5, -90, N),
			gate(162.5, -140, N),
			gate(136, -162.5, W, 6.5),
			gate(80, -162.5, W),
			gate(24, -162.5, W),
			gate(2.5, -188, N, 6.5),
			gate(2.5, -260, N),
			gate(2.5, -330, N),
			stop(2.5, -426, N, "Stop before the railway line", 5),
			gate(2.5, -470, N),
			stop(2.5, -519, N, "Stop at the ring road", 5),
		},
	},
	train = {
		name = "Train",
		gear = "train",
		brief = "Take the train from Town Central to Meadow. Obey the limits, stop at the red diamond and open the doors.",
		start = { 12, 8, 232, 0 },
		steps = { { kind = "speed", v = 13.8, say = "Raise the power and reach 50 km/h" }, { kind = "station", x = 800, y = 12, z = 120, say = "Stop at Meadow and open the doors" } },
	},
	plane = {
		name = "Pilot",
		ride = "plane",
		start = { -900, 8, 285, N },
		brief = "Take off, fly through the rings, come back to the same runway and land.",
		steps = {
			{ kind = "alt", v = 35, say = "Full throttle, then stick back to take off" },
			ring(-900, 80, -400, N),
			ring(-760, 115, -760, PI * 0.75),
			ring(-470, 125, -640, 0.45),
			ring(-380, 125, -200, 0.1),
			ring(-430, 120, 300, -0.35),
			ring(-600, 105, 700, -0.75),
			ring(-800, 85, 800, -1.9),
			ring(-900, 48, 580, N),
			{ kind = "land", x = -900, y = 8, z = 150, r = 0, say = "Throttle to zero, glide down and stop on the runway" },
		},
	},
	fish = {
		name = "Fishing",
		gear = "fish",
		start = { PIER.x, PIER.y, 1194, 0 },
		brief = "Cast at least 14 m from the pier, hook a fish, land it, then follow the size limit.",
		steps = {
			act("cast", "Hold Cast, let go, and reach at least 14 m"),
			act("hook", "Wait for the bite, then tap Hook"),
			act("land", "Reel it in without snapping the line"),
			act("rule", "Check the size limit, then keep it or let it go"),
		},
	},
	boat = {
		name = "Boating",
		ride = "boat",
		limit = 60,
		water = true,
		start = { PIER.x + 21, SEA, 1152, 0 },
		brief = "Leave the harbour slowly, follow the buoys, stop beside the life ring, then bring the boat back to the pier. This licence covers motorboats and sailboats.",
		steps = {
			buoys(PIER.x + 22, 1190, 0, 20, "Slowly out of the harbour: 20 km/h at most"),
			buoys(PIER.x + 28, 1250, 0.3),
			buoys(380, 1310, 1.1),
			buoys(460, 1300, 2.2),
			buoys(478, 1230, 3.1),
			dock(450, 1190, 3.6, "Stop beside the life ring", 7),
			buoys(385, 1200, -1.6),
			dock(PIER.x + 12, 1150, PI, "Come alongside the pier and stop", 6, 20),
		},
	},
	dive = {
		name = "Diving",
		gear = "dive",
		start = { PIER.x + 8, SEA, 1199, 0.2 },
		brief = "Go down to the reef, swim through the rings, then come up the safe way with a stop at 5 m.",
		steps = {
			{ kind = "depth", v = 1.5, say = "Hold Down to go under" },
			{ kind = "depth", v = 8, say = "Go down to 8 m" },
			under(318, 9, 1222, 0.7),
			under(336, 11, 1238, 0.8),
			under(322, 12, 1256, -1),
			{ kind = "safe", say = "Hold at 5 m for 5 seconds" },
			{ kind = "surface", say = "Come up to the surface" },
		},
	},
	bungee = {
		name = "Jump master",
		gear = "bungee",
		start = { GORGE.x, GORGE.y, GORGE.z + 0.6, 0 },
		brief = "Rig three jumpers with the right cord and safe straps, then jump yourself.",
		steps = { act("rig", "Rig three jumpers safely"), act("jump", "Now jump, and get within 3.5 m of the water") },
	},
	hunt = {
		name = "Hunting",
		gear = "hunt",
		start = { -176, 8, 513, -1.3 },
		brief = "Tap Sneak and creep up on the foam deer, hit the rings, then show you know when not to shoot.",
		steps = {
			act("close", "Tap Sneak, then creep to within 20 m of the foam deer", -222, 527),
			act("vital", "Draw, and hit the rings on the deer"),
			act("wait", "Someone’s walking past. Keep your bow down until they’ve gone"),
		},
	},
	sub = {
		name = "Submarine",
		ride = "sub",
		needs = "boat",
		water = true,
		start = { PIER.x, SEA - 0.55, 1212, 0.1 },
		brief = "Take her down, thread the rings, try the sonar, then surface in the box and stop.",
		steps = {
			{ kind = "depth", v = 7, say = "Move clear of the pier, then hold Down to reach 7 m" },
			under(305, 11, 1262, 0.1, 11),
			under(300, 20, 1330, -0.1, 11),
			under(330, 28, 1400, 0.5, 11),
			act("ping", "Tap Sonar"),
			under(390, 18, 1370, 2.5, 11),
			dock(400, 1290, 3, "Surface inside the box and stop", 9, nil, true),
		},
	},
}
return {
	tests = tests,
	order = { "car", "moto", "truck", "boat", "sub", "dive", "plane", "train", "fish", "hunt", "bungee" },
}
