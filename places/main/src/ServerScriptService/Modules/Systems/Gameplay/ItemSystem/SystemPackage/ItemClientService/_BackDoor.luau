--!strict

const ItemWorld = require("../ItemWorld")

--[[
	Makes the closed back doors of a van see-through on this device while the
	player can reach its cargo, so they see what lies in there.
]]
local Module = {}

-- One on the plain van, two with a window each on the finished one
const DOORS = { "BackDoor", "BackDoorL", "BackDoorR", "GlassBackL", "GlassBackR" }
const SEE_THROUGH = 0.75

local current: Instance? = nil
local doors: { BasePart } = {}

function Module.lookInto(vehicle: ItemWorld.Vehicle?)
	local model = if vehicle then vehicle.Root.Parent else nil
	if model == current then
		return
	end
	for _, door in doors do
		door.LocalTransparencyModifier = 0
	end
	current = model
	doors = {}
	for _, name in DOORS do
		local door = if model then model:FindFirstChild(name, true) else nil
		if door and door:IsA("BasePart") then
			door.LocalTransparencyModifier = SEE_THROUGH
			table.insert(doors, door)
		end
	end
end

return Module
