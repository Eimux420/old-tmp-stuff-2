--!strict

const VehicleSharedService = require("./VehicleSharedService")

-- The model maker swung the van's doors as far as this, and they hit nothing.
const WIDE_OPEN = math.rad(75)

--[[
	The doors of a car that open by themselves when somebody gets in or out. Each is
	a Motor6D of the MassBlock at the line of its hinges, with the car's own axes, and
	a seat names the one beside it.

	The server only says which doors are open. Each player's device lets its own copy
	swing there (CarDoorClientService), so it is smooth on a moving car too.
]]
local Module = {}

-- On every door
Module.Tag = "CarDoor"
-- On a door that is open, or on its way there
Module.OpenAttribute = "IsOpen"

-- What will shut each open door
const shutting: { [Motor6D]: thread? } = {}

-- The door beside a seat, or nil for a seat without one.
function Module.find(seat: BasePart, block: BasePart): Motor6D?
	local name = seat:GetAttribute(VehicleSharedService.SeatAttributes.Door)
	local door = if typeof(name) == "string" then block:FindFirstChild(name) else nil
	return if door and door:IsA("Motor6D") then door else nil
end

function Module.isOpen(door: Motor6D): boolean
	return door:GetAttribute(Module.OpenAttribute) == true
end

-- How far a door is round on its hinges once it has swung. They are at its front
-- edge, so the rear one goes outwards.
function Module.getSwing(door: Motor6D): CFrame
	if not Module.isOpen(door) then
		return CFrame.identity
	end
	return CFrame.Angles(0, math.sign(door.C0.Position.X) * WIDE_OPEN, 0)
end

--[[
	Opens a door, and shuts it after so many seconds. When somebody else opens it in
	that time, only their seconds count. For the server.
]]
function Module.openFor(door: Motor6D, seconds: number)
	local old = shutting[door]
	if old then
		task.cancel(old)
	end
	door:SetAttribute(Module.OpenAttribute, true)
	shutting[door] = task.delay(seconds, function()
		shutting[door] = nil
		door:SetAttribute(Module.OpenAttribute, false)
	end)
end

return Module
