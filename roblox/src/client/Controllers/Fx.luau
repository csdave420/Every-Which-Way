--!strict
-- Dust, spray, sparks, screen shake and sounds. Puffs are made once and used again and again.
local SoundService = game:GetService("SoundService")

local Fx = {}
local COUNT = 70
type Puff = { part: Part, life: number, v: Vector3, size: number }
local puffs: { Puff } = {}
local at = 0
Fx.shake = 0
-- everything the game plays goes through here, so one switch can silence it
local group = Instance.new("SoundGroup")
group.Name = "Game"
local silent = false
function Fx.mute(quiet: boolean)
	silent = quiet
	group.Volume = if quiet then 0 else 1
end
function Fx.join(s: Sound)
	s.SoundGroup = group
end

-- sounds that come with Roblox itself, so there's nothing to upload: { file, volume, speed }
local BANK: { [string]: { any } } = {
	hop = { "rbxasset://sounds/action_jump.mp3", 0.35, 1.25 },
	land = { "rbxasset://sounds/action_jump_land.mp3", 0.5, 1 },
	bump = { "rbxasset://sounds/action_jump_land.mp3", 0.9, 0.7 },
	splash = { "rbxasset://sounds/impact_water.mp3", 0.5, 1 },
	whoosh = { "rbxasset://sounds/action_falling.mp3", 0.3, 1.6 },
	click = { "rbxasset://sounds/clickfast.wav", 0.4, 1 },
	tick = { "rbxasset://sounds/clickfast.wav", 0.35, 1.5 },
	coin = { "rbxasset://sounds/electronicpingshort.wav", 0.35, 1.25 },
	chime = { "rbxasset://sounds/electronicpingshort.wav", 0.3, 0.9 },
	win = { "rbxasset://sounds/electronicpingshort.wav", 0.5, 0.7 },
	bad = { "rbxasset://sounds/clickfast.wav", 0.5, 0.5 },
	snap = { "rbxasset://sounds/snap.mp3", 0.3, 1.2 },
}
local sounds: { [string]: Sound } = {}
local loops: { [string]: Sound } = {}

function Fx.sound(name: string, speed: number?, volume: number?)
	local s = sounds[name]
	if s and not silent then
		s.PlaybackSpeed = BANK[name][3] * (0.94 + math.random() * 0.12) * (speed or 1)
		s.Volume = BANK[name][2] * (volume or 1)
		SoundService:PlayLocalSound(s)
	end
end

function Fx.horn(deep: number) -- two notes together
	Fx.sound("win", 0.62 / deep, 1.2)
	Fx.sound("chime", 0.6 / deep, 1.2)
end

-- Roblox now and then renames its own sound files. The ones your character is using are always right, so those win.
local SAME: { [string]: { string } } = { Jumping = { "hop" }, Landing = { "land", "bump" }, Splash = { "splash" }, FreeFalling = { "whoosh", "wind" }, Swimming = { "water" } }
function Fx.learn(s: Sound)
	for _, name in SAME[s.Name] or {} do
		local mine = sounds[name] or loops[name]
		if mine and s.SoundId ~= "" and mine.SoundId ~= s.SoundId then
			mine.SoundId = s.SoundId
		end
	end
end

-- a steady sound (engine, wind) whose loudness and pitch follow what you're doing
function Fx.loop(name: string, volume: number, speed: number)
	local s = loops[name]
	if s then
		s.Volume = volume
		s.PlaybackSpeed = speed
		if volume > 0.01 and not s.IsPlaying then
			s:Play()
		elseif volume <= 0.01 and s.IsPlaying then
			s:Stop()
		end
	end
end

-- x, y, z in metres; speed in metres a second; size in metres
function Fx.puff(x: number, y: number, z: number, n: number, speed: number, size: number, colour: Color3?)
	for _ = 1, n do
		at = at % COUNT + 1
		local p = puffs[at]
		if not p then
			return
		end
		p.life = 1
		p.size = size * 3 * (0.7 + math.random() * 0.6)
		p.v = Vector3.new((math.random() - 0.5) * 2, math.random() * 0.9, (math.random() - 0.5) * 2) * speed * 3
		p.part.Color = colour or Color3.fromRGB(255, 246, 230)
		p.part.CFrame = CFrame.new(x * 3, y * 3, z * 3)
	end
end

function Fx.kick(n: number)
	Fx.shake = math.max(Fx.shake, n)
end

function Fx.step(dt: number)
	Fx.shake = math.max(0, Fx.shake - dt * 1.6)
	for _, p in puffs do
		if p.life > 0 then
			p.life -= dt * 1.7
			if p.life <= 0 then
				p.part.CFrame = CFrame.new(0, 9000, 0)
			else
				p.v += Vector3.new(0, -6 * dt, 0)
				local s = p.size * (1.6 - p.life * 0.8)
				p.part.Size = Vector3.new(s, s, s)
				p.part.Transparency = 1 - p.life * 0.75
				p.part.CFrame += p.v * dt
			end
		end
	end
end

function Fx.init()
	local folder = Instance.new("Folder")
	folder.Name = "Puffs"
	folder.Parent = workspace
	group.Parent = SoundService
	for i = 1, COUNT do
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = false, false, false, false
		part.Transparency = 1
		part.CFrame = CFrame.new(0, 9000, 0)
		part.Parent = folder
		puffs[i] = { part = part, life = 0, v = Vector3.zero, size = 1 }
	end
	for name, b in BANK do
		local s = Instance.new("Sound")
		s.Name = name
		s.SoundId, s.Volume, s.PlaybackSpeed = b[1], b[2], b[3]
		s.SoundGroup = group
		s.Parent = SoundService
		sounds[name] = s
	end
	for name, file in { wind = "rbxasset://sounds/action_falling.mp3", water = "rbxasset://sounds/action_swim.mp3" } :: { [string]: string } do
		local s = Instance.new("Sound")
		s.Name = name .. "Loop"
		s.SoundId = file
		s.Looped = true
		s.Volume = 0
		s.SoundGroup = group
		s.Parent = SoundService
		loops[name] = s
	end
end

return Fx
