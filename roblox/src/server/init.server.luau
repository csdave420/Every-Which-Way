--!strict
-- The one server script. It loads every system, lets each one get ready, then starts them all.
workspace:SetAttribute("Began", workspace:GetServerTimeNow()) -- the year starts with this server, in spring
local loaded: { [string]: any } = {}
for _, child in script.Systems:GetChildren() do
	if child:IsA("ModuleScript") then
		loaded[child.Name] = require(child) :: any
	end
end
for _, system in loaded do
	if type(system.init) == "function" then
		system.init()
	end
end
for name, system in loaded do
	if type(system.start) == "function" then
		task.spawn(system.start)
	end
end
