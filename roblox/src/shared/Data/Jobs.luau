--!strict
-- The jobs on offer. `speed` is the pace, in metres a second, that the time allowed is based on.
export type Job = {
	name: string,
	text: string,
	uses: string?,
	ride: boolean,
	base: number,
	speed: number,
	limit: number?,
	start: { number }, -- x, y, z, heading
}
local PI = math.pi
local jobs: { [string]: Job } = {
	round = { name = "Paper round", text = "On foot. Drop five newspapers at five doors in town.", ride = false, base = 24, speed = 3.7, start = { -31, 8, 63, PI } },
	courier = { name = "Bike courier", text = "Five parcels to five doors around town.", uses = "bike", ride = true, base = 28, speed = 6, start = { -31, 8, 63, PI } },
	window = { name = "Window cleaner", text = "Climb up and clean five dirty windows.", uses = "climb", ride = false, base = 34, speed = 0.75, start = { -40, 8, 56, PI } },
	taxi = { name = "Taxi driver", text = "Three fares. Pick them up, drop them off, and be quick.", uses = "car", ride = true, base = 45, speed = 11.5, start = { -2.5, 8, 66, 0 } },
	medic = { name = "Medical courier", text = "Urgent. Collect the medicine and ride it across the island.", uses = "moto", ride = true, base = 48, speed = 17, start = { 77.5, 8, 66, 0 } },
	haul = { name = "Truck haulage", text = "Two loads to opposite ends of the island.", uses = "truck", ride = true, base = 95, speed = 10, start = { 172, 8, 77.5, -PI / 2 } },
	rail = { name = "Train driver", text = "One full lap. You’re paid for passengers and tidy stops.", uses = "train", ride = false, base = 70, speed = 14, limit = 480, start = { 12, 8, 232, 0 } },
	mail = {
		name = "Air mail pilot",
		text = "Drop mail over three places, then land back at the airfield.",
		uses = "plane",
		ride = true,
		base = 110,
		speed = 40,
		limit = 330,
		start = { -900, 8, 285, PI },
	},
	pots = { name = "Crab boat", text = "Haul five crab pots, then bring the catch home.", uses = "boat", ride = true, base = 58, speed = 8, start = { 321, 2, 1152, 0 } },
	salvage = { name = "Salvage diver", text = "Four crates fell off a ship. Find them on the reef.", uses = "dive", ride = false, base = 85, speed = 2, limit = 300, start = { 306, 4, 1195, 0 } },
	survey = { name = "Seabed survey", text = "Scan four points in the trench, then surface.", uses = "sub", ride = true, base = 130, speed = 9, limit = 330, start = { 300, 2, 1214, 0.1 } },
}
-- shifts played as games: at Comet Park, at the hot dog cart, and on the bungee bridge.
-- `least` is the quickest one can honestly be finished, in seconds.
export type Shift = { name: string, text: string, base: number, skill: string, least: number, park: boolean?, uses: string?, need: string? }
local shifts: { [string]: Shift } = {
	fop = { name = "Coaster operator", text = "Check the bars, send the train, and stop it on the mark. Three trains.", base = 52, skill = "fair", least = 40, park = true },
	ftick = { name = "Ticket booth", text = "Sell tickets and count out the right change for six guests.", base = 38, skill = "fair", least = 10, park = true },
	fsnack = { name = "Snack bar", text = "Remember what they ordered. Watch out for allergies.", base = 40, skill = "fair", least = 10, park = true },
	fmech = { name = "Track mechanic", text = "Lock the coaster off, climb the lift hill, and tighten five loose bolts.", base = 50, skill = "fair", least = 12, park = true },
	fclean = { name = "Park cleaner", text = "Pick up ten bits of litter and get them in the bin.", base = 28, skill = "fair", least = 12, park = true },
	fmasc = { name = "Mascot", text = "Put on the bear suit and do what the children shout.", base = 36, skill = "fair", least = 14, park = true },
	dogs = { name = "Hot dog cart", text = "Make six hot dogs just how people ask for them. Listen for who wants veggie.", base = 34, skill = "fair", least = 10 },
	jumpm = { name = "Jump master", text = "Pick the cord, set its length and check the straps for four jumpers.", base = 62, skill = "bungee", least = 25, uses = "bungee", need = "bungee" },
}
-- what's at the prize booth, in tickets
local prizes: { [string]: number } = { cap = 6, balloon = 9, teddy = 18 }
-- everything that can go in the catch log
local logged: { [string]: boolean } = {}
for id in ("mackerel bass flounder garfish cod tuna sword trout salmon pike eel perch char burbot golden h_deer h_moose h_turkey h_hare"):gmatch("%S+") do
	logged[id] = true
end
return {
	jobs = jobs,
	order = { "round", "courier", "window", "taxi", "medic", "haul", "rail", "mail", "pots", "salvage", "survey" },
	shifts = shifts,
	prizes = prizes,
	logged = logged,
}
