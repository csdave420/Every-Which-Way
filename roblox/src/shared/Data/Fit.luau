--!strict
-- How a rider sits on each thing: where their feet would be, above its base (metres: right, up, back),
-- which of the figure's poses they take, and which set of controls drives it.
export type Fit = {
	mode: string, -- which set of controls drives it
	pose: string,
	at: Vector3?,
	hidden: boolean?, -- the rider is inside
	feet: boolean?, -- worn on both feet
}

local Fit: { [string]: Fit } = {
	bike = { mode = "roll", pose = "bike" },
	bmx = { mode = "roll", pose = "bike" },
	skate = { mode = "roll", pose = "stand" },
	board = { mode = "roll", pose = "stand" },
	sled = { mode = "roll", pose = "sled" },
	quad = { mode = "roll", pose = "skate", feet = true },
	inline = { mode = "roll", pose = "skate", feet = true },
	ice = { mode = "roll", pose = "skate", feet = true },
	ski = { mode = "roll", pose = "ski", feet = true },
	car = { mode = "drive", pose = "sit", at = Vector3.new(-0.38, 0.1, 0.3), hidden = true },
	truck = { mode = "drive", pose = "sit", at = Vector3.new(-0.5, 1.2, -1.3), hidden = true },
	moto = { mode = "drive", pose = "moto" },
	boat = { mode = "boat", pose = "sit", at = Vector3.new(-0.35, 0.52, 0.35) },
	sail = { mode = "boat", pose = "sit", at = Vector3.new(-0.1, 0.62, 2.5) },
	sub = { mode = "sub", pose = "sit", hidden = true },
	plane = { mode = "fly", pose = "sit", at = Vector3.new(0, 0.6, 0), hidden = true },
	glider = { mode = "fly", pose = "sit", at = Vector3.new(0, 0.2, -0.9), hidden = true },
	balloon = { mode = "balloon", pose = "walk", at = Vector3.new(0, 0.18, 0) },
	hang = { mode = "hang", pose = "prone", at = Vector3.new(0, 0.78, 0.92) },
	chute = { mode = "chute", pose = "chute" },
}

return Fit
