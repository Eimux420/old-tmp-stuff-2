--!strict

-- Studs the car is lifted when it is put back on its wheels
const LIFT = 3
-- A driver gets that for a car that leans over, or that is about to be stuck:
-- one with a lower up direction than this, or slower than this many studs per
-- second.
const LEANING_UP = 0.7
const STUCK_SPEED = 5

-- Puts cars back on their wheels.
local Module = {}

-- How long a driver waits for the next help
Module.PauseSeconds = 2

-- Stops the car and sets it level at this place, with its nose the same way.
function Module.set(model: Model, frame: CFrame)
	local block = model.PrimaryPart
	assert(block, "A car needs its MassBlock as PrimaryPart")
	local ahead = frame.LookVector * Vector3.new(1, 0, 1)
	local level = if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zAxis
	model:PivotTo(CFrame.lookAlong(frame.Position + Vector3.new(0, LIFT, 0), level))
	block.AssemblyLinearVelocity = Vector3.zero
	block.AssemblyAngularVelocity = Vector3.zero
end

--[[
	Whether a car leans so far that it doesn't drive.
]]
function Module.isNeeded(model: Model): boolean
	return model:GetPivot().UpVector.Y <= LEANING_UP
end

--[[
	Helps a driver whose car lies on its side or its roof, or is stuck. Answers
	whether it did.
]]
function Module.help(model: Model): boolean
	local block = model.PrimaryPart
	assert(block, "A car needs its MassBlock as PrimaryPart")
	local pivot = model:GetPivot()
	if pivot.UpVector.Y > LEANING_UP and block.AssemblyLinearVelocity.Magnitude > STUCK_SPEED then
		return false
	end
	Module.set(model, pivot)
	return true
end

return Module
