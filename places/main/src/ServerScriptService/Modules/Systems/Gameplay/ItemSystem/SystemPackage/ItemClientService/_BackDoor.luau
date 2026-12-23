--!strict

const ItemWorld = require("../ItemWorld")

--[[
	Makes the closed back door of a van see-through on this device while the
	player can reach its cargo, so they see what lies in there.
]]
local Module = {}

const SEE_THROUGH = 0.75

local current: BasePart? = nil

function Module.lookInto(vehicle: ItemWorld.Vehicle?)
	local model = if vehicle then vehicle.Root.Parent else nil
	local found = if model then model:FindFirstChild("BackDoor", true) else nil
	local door = if found and found:IsA("BasePart") then found else nil
	if door ~= current then
		if current then
			current.LocalTransparencyModifier = 0
		end
		current = door
		if door then
			door.LocalTransparencyModifier = SEE_THROUGH
		end
	end
end

return Module
