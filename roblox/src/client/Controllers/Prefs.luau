--!strict
-- Your settings. A change shows straight away here, and is sent to be saved once you've stopped fiddling with it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Options = require(Shared.Data.Options)
local State = require(script.Parent.State)

local Prefs = {}
local fresh: { [string]: { any } } = {} -- not saved yet: { value, when to send it }
local waiting = false

function Prefs.get(key: string): any
	local f = fresh[key]
	return if f then f[1] else Options.get(State.p.opt, key)
end

local function send()
	while next(fresh) do
		task.wait(0.3)
		local now = os.clock()
		for key, f in table.clone(fresh) do
			if f[2] ~= 0 and now > f[2] then
				f[2] = 0
				Net.ask("Option", key, f[1])
				task.delay(3, function() -- by now the server has sent it back
					if fresh[key] == f then
						fresh[key] = nil
					end
				end)
				task.wait(0.15)
			end
		end
	end
	waiting = false
end
function Prefs.set(key: string, value: any)
	if not Options.ok(key, value) then
		return
	end
	fresh[key] = { value, os.clock() + 0.5 }
	if not waiting then
		waiting = true
		task.spawn(send)
	end
end

return Prefs
