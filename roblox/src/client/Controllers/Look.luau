--!strict
-- The sky and the light: day, night and seasons. Everyone sees the same time because it's worked out from the clock.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Pictures = require(Shared.Data.Pictures)
local Places = require(Shared.Data.Places) :: any
local Num = require(Shared.Util.Num)
local Move = require(script.Parent.Move)
local Prefs = require(script.Parent.Prefs)
local Space = require(script.Parent.Space)
local Three = require(script.Parent.Parent.Web.Three) :: any
local Ui = require(script.Parent.Ui)

local Look = {}
Look.hour = 10
Look.season = 1
Look.night = false
Look.dark = false -- street races happen at night, whatever the time
Look.pick = nil :: number? -- a season chosen for a hunting trip, on this screen only

local rgb = Color3.fromRGB
-- the web game's ground in spring, summer, autumn and a winter without snow; then the wind, and the haze in the distance
type Season = { grass: Color3, dark: Color3, field: Color3, field2: Color3, haze: Color3, power: number, colours: string }
local GOLD = rgb(235, 198, 80)
local SEASONS: { Season } = {
	{ grass = rgb(146, 205, 73), dark = rgb(108, 173, 63), field = GOLD, field2 = rgb(196, 215, 87), haze = rgb(253, 233, 212), power = 1.05, colours = "colours_spring" },
	{ grass = rgb(156, 203, 82), dark = rgb(116, 171, 71), field = GOLD, field2 = rgb(201, 214, 90), haze = rgb(253, 230, 200), power = 0.88, colours = "colours_summer" },
	{ grass = rgb(186, 175, 81), dark = rgb(154, 147, 67), field = GOLD, field2 = rgb(201, 204, 89), haze = rgb(251, 220, 180), power = 1.25, colours = "colours_fall" },
	{ grass = rgb(170, 179, 121), dark = rgb(141, 151, 101), field = GOLD, field2 = rgb(195, 205, 106), haze = rgb(233, 238, 245), power = 1.1, colours = "colours_winter" },
}
local SNOW = rgb(246, 248, 255)

-- parts that change, a few at a time so nothing stutters
local todo: { () -> () } = {}
local lamps: { [BasePart]: boolean } = {}
local lit = 0
local glows: { BasePart } = {}
local function lamp(part: Instance)
	if part:IsA("BasePart") then
		lamps[part] = true
	end
end
local function glow(part: Instance)
	if part:IsA("BasePart") then
		table.insert(glows, part)
		part.Color = rgb(226, 150, 104) -- it shines, so this comes out as warm yellow
		part.Transparency = 1 - lit
	end
end

----- the scenery changes colour with the season by swapping its picture
local colours = Pictures.id.colours_spring
local function recolour(part: Instance)
	if part:IsA("MeshPart") and part.TextureID ~= colours and part.Name:sub(1, 3) ~= "sea" then
		part.TextureID = colours
	end
end
local drawn: { Instance } = {}
local function dress(season: number, white: boolean)
	local s = SEASONS[season]
	local T = workspace.Terrain
	T:SetMaterialColor(Enum.Material.Grass, if white then SNOW else s.grass)
	T:SetMaterialColor(Enum.Material.LeafyGrass, if white then rgb(232, 238, 250) else s.dark)
	T:SetMaterialColor(Enum.Material.Sandstone, if white then SNOW else s.field)
	T:SetMaterialColor(Enum.Material.Salt, if white then rgb(238, 242, 252) else s.field2)
	Space.winter = white
	local want = (Pictures.id :: any)[if white then "colours_snow" else s.colours]
	if want ~= colours then
		colours = want
		for _, group in drawn do
			for _, p in group:GetDescendants() do
				table.insert(todo, function()
					recolour(p)
				end)
			end
		end
	end
end

----- the web game's sky, in five steps from noon to midnight
local STEPS = { { 0.06, "day" }, { 0.32, "gold" }, { 0.66, "dusk" }, { 0.92, "late" }, { 2, "night" } }
local sky: Sky
local now = "day"
local function heavens(dark: number)
	for _, q in STEPS do
		if dark < (q[1] :: number) then
			local name = q[2] :: string
			if name ~= now then
				now = name
				local id = Pictures.id :: any
				local side = id["sky_" .. name .. "_side"]
				sky.SkyboxBk, sky.SkyboxFt, sky.SkyboxLf, sky.SkyboxRt = side, side, side, side
				sky.SkyboxUp, sky.SkyboxDn = id["sky_" .. name .. "_up"], id["sky_" .. name .. "_down"]
			end
			return
		end
	end
end

----- clouds, drifting with the wind
type Cloud = { part: BasePart, x: number, y: number, z: number }
local clouds: { Cloud } = {}
local function billow()
	local shape = ReplicatedStorage:WaitForChild("Shapes"):WaitForChild("cloud") :: MeshPart
	local dice = Random.new(539)
	local holder = Ui.make("Folder", { Name = "Clouds", Parent = workspace })
	for i = 1, 46 do
		local t = Places.thermals[i]
		local part = shape:Clone()
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Size = shape.Size * dice:NextNumber(1, 2.3)
		local x, z = dice:NextNumber(-1900, 1900), dice:NextNumber(-1900, 1900)
		local c: Cloud = { part = part :: BasePart, x = if t then t.x :: number else x, y = if t then 470 else dice:NextNumber(390, 580), z = if t then t.z :: number else z }
		part.CFrame = CFrame.new(c.x * 3, c.y * 3, c.z * 3) * CFrame.Angles(0, dice:NextNumber(0, 6), 0)
		part.Parent = holder
		clouds[i] = c
	end
end

local lights: { PointLight } = {}
local headlight: SpotLight? = nil
local snow: ParticleEmitter? = nil
local effect: ColorCorrectionEffect

----- bolder ink outlines, for anyone who wants them: round people, then vehicles too
local pens: { Highlight } = {}
local function ink()
	local level = Prefs.get("line")
	local want: { Instance } = {}
	local character = Move.root and Move.root.Parent
	Three.lines = level >= 1
	if level >= 2 then
		if character then
			table.insert(want, character)
		end
		for _, p in Players:GetPlayers() do
			if p.Character and p.Character ~= character and #want < 14 then
				table.insert(want, p.Character)
			end
		end
		local games = workspace:FindFirstChild("Games")
		local folk = games and games:FindFirstChild("People")
		if folk then
			table.insert(want, folk)
		end
	end
	if level >= 3 then
		for _, name in { "Life", "Parked" } do
			local group = workspace:FindFirstChild(name)
			for _, m in if group then group:GetChildren() else {} do
				if m:IsA("Model") and #want < 28 and (m:GetPivot().Position - Vector3.new(Move.x, Move.y, Move.z) * 3).Magnitude < 500 then
					table.insert(want, m)
				end
			end
		end
	end
	for i = 1, math.max(#want, #pens) do
		local pen = pens[i]
		if not pen then
			local holder = workspace:FindFirstChild("Ink") or Ui.make("Folder", { Name = "Ink", Parent = workspace })
			pen = Ui.make("Highlight", { FillTransparency = 1, OutlineColor = Ui.INK, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.Occluded, Parent = holder })
			pens[i] = pen
		end
		local on = want[i]
		if pen.Adornee ~= on then
			pen.Adornee = on
		end
		pen.Enabled = on ~= nil
	end
end

local shadows: boolean?, softness: number? = nil, nil
local SUN = 2.3 -- how bright Roblox's sun must be to match the web game's
local slow = 0
local function step(dt: number)
	for _ = 1, math.min(#todo, 60) do
		(table.remove(todo) :: () -> ())()
	end
	slow += dt
	if slow < 0.25 then
		return
	end
	slow = 0
	local began = workspace:GetAttribute("Began") -- when this server started: every island begins on a spring morning
	local days = (workspace:GetServerTimeNow() - (if type(began) == "number" then began else workspace:GetServerTimeNow())) / Config.DAY_SECONDS
	local time, year, lies = Prefs.get("time"), Prefs.get("year"), Prefs.get("snow")
	local hour = if Look.dark then 23 elseif time == "Day" then 11 elseif time == "Night" then 23 else (days + 0.4) % 1 * 24
	local season = Look.pick or table.find(Config.SEASONS, year) or math.floor(days / Config.DAYS_IN_SEASON) % 4 + 1
	local white = lies == "Always" or (lies == "Winter" and season == 4)
	local s = SEASONS[season]
	Space.power = s.power * Prefs.get("wind")
	ink()
	Look.hour = hour
	if season ~= Look.season or Lighting:GetAttribute("Season") ~= season or white ~= Space.winter then
		Look.season = season
		Lighting:SetAttribute("Season", season)
		dress(season, white)
	end
	local day = Num.smooth(5, 7.4, hour) * (1 - Num.smooth(17.8, 20.4, hour)) -- 1 in daylight, 0 at night
	local dark = 1 - day
	Look.night = day < 0.4
	-- the sun stands where it does in the web game, and only wanders a little. After dark the moon takes its place:
	-- Roblox's own night would paint the sky pictures black
	Lighting.GeographicLatitude = 48.3
	Lighting.ClockTime = if day > 0.12 then (if time == "Changing" and not Look.dark then 8.9 + math.clamp((hour - 5) / 15.4, 0, 1) * 5.4 else 9.67) else 9.67
	heavens(dark)
	local glowing = Num.smooth(0.3, 0.75, dark)
	if math.abs(glowing - lit) > 0.04 or glowing ~= lit and (glowing == 0 or glowing == 1) then
		lit = glowing
		for _, p in glows do
			p.Transparency = 1 - lit
		end
	end
	-- light: how much comes from all round, and how much from the sun
	local round = 1 - Prefs.get("depth") * 0.75
	local function shade(r: number, g: number, b: number): Color3 -- from amounts of light to a screen colour
		local function f(v: number): number
			v = math.clamp(v, 0, 1)
			return if v < 0.0031308 then v * 12.92 else 1.055 * v ^ (1 / 2.4) - 0.055
		end
		return Color3.new(f(r), f(g), f(b))
	end
	local ambient = shade(round * 0.93 * (1 - 0.6 * dark), round * 0.92 * (1 - 0.555 * dark), round * 1.04 * (1 - 0.28 * dark))
	Lighting.Ambient, Lighting.OutdoorAmbient = ambient, ambient
	Lighting.Brightness = SUN * (1 - round) * (1 - 0.42 * dark)
	local cast, soft = Prefs.get("shadow"), Prefs.get("soft")
	if cast ~= shadows or soft ~= softness then
		shadows, softness = cast, soft
		pcall(function()
			Lighting.GlobalShadows = cast
			Lighting.ShadowSoftness = soft
		end)
	end
	Lighting.FogColor = s.haze:Lerp(rgb(28, 37, 80), dark * 0.96)
	Lighting.FogStart, Lighting.FogEnd = 2100, 9000
	effect.Contrast, effect.Saturation = Prefs.get("punch") - 0.05, Prefs.get("sat") - 1.05
	effect.TintColor = rgb(255, 255, 255):Lerp(rgb(226, 232, 255), dark)
	local w = Space.wind(0, 300, 0)
	for _, c in clouds do
		c.x += w.x * 0.06
		c.z += w.z * 0.06
		if math.abs(c.x) > 1950 then
			c.x = -c.x * 0.98
		end
		if math.abs(c.z) > 1950 then
			c.z = -c.z * 0.98
		end
		c.part.Position = Vector3.new(c.x, c.y, c.z) * 3
	end
	-- the street lamps nearest you give real light
	if Look.night then
		local best: { { d: number, p: BasePart } } = {}
		for part in lamps do
			local d = (part.Position / 3 - Vector3.new(Move.x, Move.y, Move.z)).Magnitude
			if d < 90 then
				table.insert(best, { d = d, p = part })
			end
		end
		table.sort(best, function(a: { d: number, p: BasePart }, b: { d: number, p: BasePart }): boolean
			return a.d < b.d
		end)
		for i, l in lights do
			local b = best[i]
			l.Enabled = b ~= nil
			if b and l.Parent ~= b.p then
				l.Parent = b.p
			end
		end
	else
		for _, l in lights do
			l.Enabled = false
		end
	end
	local root = Move.root
	if headlight then
		headlight.Enabled = Look.night and Move.ride ~= nil
		if root and headlight.Parent ~= root then
			headlight.Parent = root
		end
	end
	-- snow falls in the mountains, and everywhere in winter
	if snow then
		local high = Move.y > 70 or (Move.x + 640) ^ 2 + (Move.z + 1010) ^ 2 < 420 * 420
		snow.Rate = if (white or high) and not Space.roof(Move.x, Move.y + 2, Move.z, 30) then 90 else 0
		local holder = snow.Parent
		local camera = workspace.CurrentCamera
		if holder and holder:IsA("BasePart") and camera then
			holder.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * 30 + Vector3.new(0, 34, 0))
		end
	end
end

function Look.init()
	sky = Lighting:FindFirstChildOfClass("Sky") or Ui.make("Sky", { Parent = Lighting })
	effect = Ui.make("ColorCorrectionEffect", { Parent = Lighting })
	task.spawn(billow)
	for i = 1, 6 do
		lights[i] = Ui.make("PointLight", { Range = 42, Brightness = 0.8, Color = rgb(255, 214, 150), Shadows = false, Enabled = false })
	end
	headlight = Ui.make("SpotLight", { Range = 60, Angle = 70, Brightness = 2.2, Color = rgb(255, 240, 210), Face = Enum.NormalId.Front, Shadows = false, Enabled = false })
	local cloud = Ui.make("Part", { Name = "Snow", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(110, 1, 110), Parent = workspace })
	snow = Ui.make("ParticleEmitter", {
		Rate = 0,
		Lifetime = NumberRange.new(5, 7),
		Speed = NumberRange.new(9, 14),
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(20, 20),
		Size = NumberSequence.new(0.35),
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		LightInfluence = 0.6,
		Transparency = NumberSequence.new(0.1),
		Parent = cloud,
	})
	for tag, fn in { Lamp = lamp } :: { [string]: (Instance) -> () } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
		for _, o in CollectionService:GetTagged(tag) do
			fn(o)
		end
	end
	CollectionService:GetInstanceRemovedSignal("Lamp"):Connect(function(o)
		lamps[o :: any] = nil
	end)
	game:GetService("RunService").Heartbeat:Connect(step)
	-- anything that loads later needs the right colours too
	task.spawn(function()
		local map = workspace:WaitForChild("Map")
		for _, name in { "Drawn", "Trees" } do
			local group = map:WaitForChild(name, 30)
			if group then
				table.insert(drawn, group)
				group.DescendantAdded:Connect(recolour)
				for _, p in group:GetDescendants() do
					recolour(p)
				end
			end
		end
		local group = map:WaitForChild("Glow", 30)
		if group then
			group.ChildAdded:Connect(glow)
			for _, p in group:GetChildren() do
				glow(p)
			end
		end
	end)
end

return Look
