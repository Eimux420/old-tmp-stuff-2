--!strict

-- A finer turn than this shows on no wheel, and every change is a message.
const STEP = 0.1

--[[
	What the driver's device tells the server about its steering, for the wheels
	that everybody else sees.
]]
local Module = {}

-- The CarControl control: from -1 (left) to 1 (right).
Module.Control = "steer"

function Module.round(steer: number): number
	return math.round(steer / STEP) * STEP
end

return Module
