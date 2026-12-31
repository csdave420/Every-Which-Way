--!strict
-- What you see while the island arrives. It goes once the title screen is ready.
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local INK, BLUE, WHITE, GOLD = Color3.fromRGB(42, 30, 61), Color3.fromRGB(31, 79, 163), Color3.new(1, 1, 1), Color3.fromRGB(247, 189, 63)
local FACE = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Loading"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
local group = Instance.new("CanvasGroup")
group.Size = UDim2.fromScale(1, 1)
group.BorderSizePixel = 0
group.BackgroundColor3 = WHITE
group.Parent = gui
local sky = Instance.new("UIGradient") -- the same sky as in the game
sky.Rotation = 90
sky.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(104, 196, 226)),
	ColorSequenceKeypoint.new(0.62, Color3.fromRGB(244, 226, 205)),
	ColorSequenceKeypoint.new(0.63, Color3.fromRGB(42, 155, 176)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 134, 160)),
})
sky.Parent = group

local plate = Instance.new("Frame")
plate.BackgroundColor3 = BLUE
plate.AnchorPoint = Vector2.new(0.5, 0.5)
plate.Position = UDim2.fromScale(0.5, 0.44)
plate.Size = UDim2.fromOffset(300, 170)
plate.Rotation = -2
plate.Parent = group
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = plate
local line = Instance.new("UIStroke")
line.Color, line.Thickness = WHITE, 5
line.Parent = plate
local name = Instance.new("TextLabel")
name.BackgroundTransparency = 1
name.Size = UDim2.fromScale(1, 1)
name.FontFace, name.TextSize, name.TextColor3 = FACE, 52, WHITE
name.Text = "Everything\nAlpha"
name.Parent = plate

local note = Instance.new("TextLabel")
note.BackgroundTransparency = 1
note.AnchorPoint = Vector2.new(0.5, 0)
note.Position = UDim2.new(0.5, 0, 0.44, 118)
note.Size = UDim2.fromOffset(400, 26)
note.FontFace, note.TextSize, note.TextColor3 = FACE, 20, WHITE
note.Text = "Loading the island…"
note.Parent = group
local edge = Instance.new("UIStroke")
edge.Color, edge.Thickness = INK, 2
edge.Parent = note
local track = Instance.new("Frame")
track.BackgroundColor3 = INK
track.AnchorPoint = Vector2.new(0.5, 0)
track.Position = UDim2.new(0.5, 0, 0.44, 152)
track.Size = UDim2.fromOffset(260, 14)
track.ClipsDescendants = true
track.Parent = group
local fill = Instance.new("Frame")
fill.BackgroundColor3 = GOLD
fill.Position = UDim2.fromOffset(3, 3)
fill.Size = UDim2.fromOffset(8, 8)
fill.Parent = track
for _, f in { track, fill } do
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
end

gui.Parent = player:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- nobody can say exactly how much is left, so the bar creeps up and slows down as it goes
local start = os.clock()
local beat = RunService.RenderStepped:Connect(function()
	local t = os.clock() - start
	fill.Size = UDim2.fromOffset(8 + 246 * (1 - math.exp(-t / 9)), 8)
end)
while not player:GetAttribute("Shown") and os.clock() - start < 60 do
	task.wait(0.1)
end
beat:Disconnect()
fill.Size = UDim2.fromOffset(254, 8)
local fade = TweenService:Create(group, TweenInfo.new(0.5), { GroupTransparency = 1 })
fade:Play()
fade.Completed:Wait()
gui:Destroy()
