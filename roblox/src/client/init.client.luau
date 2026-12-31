--!strict
-- The one script that starts everything on a player's device.
type Part = { init: (() -> ())?, start: (() -> ())? }
local loaded: { [string]: Part } = {}
for _, folder in { script.Controllers, script.Modes } do
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			loaded[child.Name] = require(child) :: any
		end
	end
end

-- the ones others lean on get ready first
local ORDER = { "State", "Space", "Input", "Fx", "Body", "Move", "Hud", "Menu", "Tasks", "Camera", "Look", "Life" }
for name in loaded do
	if not table.find(ORDER, name) then
		table.insert(ORDER, name)
	end
end
for _, name in ORDER do
	local c = loaded[name]
	if c and c.init then
		c.init()
	end
end
for _, name in ORDER do
	local c = loaded[name]
	if c and c.start then
		task.spawn(c.start)
	end
end
