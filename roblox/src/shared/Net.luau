--!strict
-- One doorway for messages. On the server every handler is rate limited before it runs, and errors never reach the sender.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Remotes = require(script.Parent.Remotes)

local Net = {}
local SERVER = RunService:IsServer()
local folder: Folder

type Bucket = { tokens: number, last: number }
local buckets: { [Player]: { [string]: Bucket } } = {}

if SERVER then
	folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for name in Remotes.ask do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	for _, name in Remotes.tell do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
	Players.PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
else
	folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
end

local function remote(name: string): RemoteEvent
	return (if SERVER then folder:FindFirstChild(name) else folder:WaitForChild(name)) :: RemoteEvent
end

local function allowed(player: Player, name: string): boolean
	local rate, burst = Remotes.ask[name][1], Remotes.ask[name][2]
	local mine = buckets[player]
	if not mine then
		mine = {}
		buckets[player] = mine
	end
	local now = os.clock()
	local b = mine[name]
	if not b then
		b = { tokens = burst, last = now }
		mine[name] = b
	end
	b.tokens = math.min(burst, b.tokens + (now - b.last) * rate)
	b.last = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

-- server: listen to players. Arguments arrive as `unknown`; check every one before using it.
function Net.on(name: string, handler: (player: Player, ...any) -> ())
	assert(SERVER and Remotes.ask[name], name)
	remote(name).OnServerEvent:Connect(function(player: Player, ...: any)
		if allowed(player, name) then
			handler(player, ...)
		end
	end)
end

function Net.tell(player: Player, name: string, ...: any)
	remote(name):FireClient(player, ...)
end

function Net.tellAll(name: string, ...: any)
	remote(name):FireAllClients(...)
end

-- player's side
function Net.ask(name: string, ...: any)
	remote(name):FireServer(...)
end

function Net.hear(name: string, handler: (...any) -> ())
	remote(name).OnClientEvent:Connect(handler)
end

return Net
