--!nonstrict
-- What a job looks like while you're on it: the dirty window, the crate on the seabed, the passenger waiting
-- at the kerb, the train you're driving, and the knocks that come off your pay.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local JobList = require(Shared.Data.Jobs)
local Arcade = require(script.Parent.Arcade)
local Move = require(script.Parent.Move)
local Space = require(script.Parent.Space)
local Tasks = require(script.Parent.Tasks)
local Ui = require(script.Parent.Ui)
local Js = require(script.Parent.Parent.Web.Js)
local Stage = require(script.Parent.Parent.Web.Stage)

local Work = {}
local S = Config.SCALE
local G = Stage.G
local AWAY = CFrame.new(0, 9000, 0)
local dirt: { any }, crate: { any } = {}, {}
local fare = { st = -1, x = 0, z = 0, y = 0, yaw = 0, show = 1, hide = true } -- drawn with the townspeople
local rail: string? = nil -- "wait" until you've arrived at the station, then "on"
local cool, since = 0, 0

local function put(set: { any }, cf: CFrame)
	for _, q in ipairs(set) do
		q[1].CFrame = if cf == AWAY then AWAY else cf * q[2]
	end
end
local function build()
	local function add(set: { any }, size: Vector3, colour: Color3, cf: CFrame, round: boolean?)
		local p = Tasks.piece("Job", size, colour)
		if round then
			(p :: Part).Shape = Enum.PartType.Cylinder
			cf *= CFrame.Angles(0, math.pi / 2, 0)
		end
		table.insert(set, { p, cf })
	end
	local mud, dark = Color3.fromRGB(138, 107, 77), Color3.fromRGB(109, 82, 56)
	add(dirt, Vector3.new(0.3, 5.7, 5.7), mud, CFrame.new(), true)
	add(dirt, Vector3.new(0.3, 2.4, 2.4), dark, CFrame.new(1.2, 1, 0.1), true)
	add(dirt, Vector3.new(0.3, 2, 2), dark, CFrame.new(-1.35, -0.9, 0.1), true)
	local wood, band = Color3.fromRGB(201, 145, 96), Color3.fromRGB(138, 95, 56)
	add(crate, Vector3.one * 4.2, wood, CFrame.new())
	add(crate, Vector3.new(4.4, 0.7, 4.4), band, CFrame.new(0, 1.65, 0))
	add(crate, Vector3.new(4.4, 0.7, 4.4), band, CFrame.new(0, -1.65, 0))
	add(crate, Vector3.new(2.1, 0.5, 0.2), Ui.RED, CFrame.new(0, 0, 2.15))
	add(crate, Vector3.new(0.5, 2.1, 0.2), Ui.RED, CFrame.new(0, 0, 2.15))
end

function Work.knock(n: number)
	local j = Tasks.work()
	if j and n > 1.6 and os.clock() > cool and Move.ride ~= nil and JobList.jobs[j.id].ride then
		cool = os.clock() + 2
		Net.ask("Do", "knock")
	end
end
function Work.station()
	local j, train = Tasks.work(), Arcade.games and Arcade.games.train
	if j and j.id == "rail" and train then
		Net.ask("Do", "station", math.abs(train.train.dist or 30))
	end
end

local function step()
	local j = Tasks.work()
	if not j then
		if rail or not fare.hide then
			rail, fare.hide = nil, true
		end
		if dirt.shown or crate.shown then
			dirt.shown, crate.shown = false, false
			put(dirt, AWAY)
			put(crate, AWAY)
		end
		Tasks.lost = nil
		return
	end
	local job, s = JobList.jobs[j.id], j.steps[j.i]
	-- the train is yours as soon as you're standing on the platform
	if j.id == "rail" then
		if rail == nil then
			rail, since = "wait", os.clock()
		elseif rail == "wait" then
			local start = job.start
			local here = math.abs(Move.x - start[1]) + math.abs(Move.z - start[3]) < 14 and os.clock() - since > 0.6
			if Arcade.ready and (here or os.clock() - since > 5) then
				rail = "on"
				G.mode = "foot"
				Arcade.games.train.take(0)
				Arcade.follow()
			end
		end
		local train = Arcade.games and Arcade.games.train.train
		Tasks.lost = if rail == "on" and Move.mode ~= "train" and train then { train.x, train.y, train.z, "train" } else nil
	end
	-- what's waiting there
	local window, box = j.id == "window", j.id == "salvage"
	if window then
		dirt.shown = true
		put(dirt, CFrame.new(s.x * S, s.y * S, (s.z + 0.06) * S))
	elseif box then
		crate.shown = true
		put(crate, CFrame.new(s.x * S, s.y * S, s.z * S) * CFrame.Angles(0, os.clock() * 0.2, 0))
	end
	if s.fare then
		if fare.hide or fare.i ~= j.i then
			fare.i, fare.hide = j.i, false
			fare.x, fare.z = s.x + 5.4, s.z
			fare.y = Space.height(fare.x, fare.z, 60, 80) or s.y
		end
		fare.yaw = math.atan2(Move.x - fare.x, Move.z - fare.z)
	else
		fare.hide = true
	end
end

function Work.init()
	build()
	Js.push(Stage.people, fare)
	game:GetService("RunService").Heartbeat:Connect(step)
end

return Work
