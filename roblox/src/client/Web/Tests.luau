--!nonstrict
-- The practical half of a licence test, as far as the games here need to know about it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local T = { on = nil }
local Tests = { T = T }
function Tests.quit()
	if T.on then
		Net.ask("Quit")
	end
end
function Tests.markSteps() end
return Tests
