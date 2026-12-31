--!strict
-- Numbers worth tuning, in one place. Players can read this file, so nothing here is a secret.
local Config = {
	SCALE = 3, -- studs in a metre; the island's data is in metres
	SEA = 2, -- height of the sea, in metres
	BASE = 8, -- height of the town, in metres

	WALK = 14, -- studs a second. Everything you ride is faster than a sprint.
	SPRINT = 22,
	RIDE_FLOOR = 9, -- metres a second: the slowest top speed anything you ride can have on any ground

	DAY_SECONDS = 24 * 60, -- one day and night
	DAYS_IN_SEASON = 0.5, -- twelve minutes each
	SEASONS = { "Spring", "Summer", "Autumn", "Winter" },

	PACE = { Easy = 2, Normal = 1, Hard = 0.5 } :: { [string]: number }, -- how fast experience comes
	STAMINA = { 30, 60, 110, 190 }, -- with 0 to 3 stamina skills

	RACE_FEE = 0,
	RESPAWN_FEE = 5, -- what waking up in the first aid tent costs, never more than you have

	-- People who can use the test commands in a live game. Put your own Roblox user id here. In Studio everyone can.
	TESTERS = {} :: { number },
}

return Config
