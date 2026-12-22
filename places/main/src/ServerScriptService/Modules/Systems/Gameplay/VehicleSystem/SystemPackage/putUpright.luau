--!strict

-- Studs the car is lifted when it is put back on its wheels
const LIFT = 3
-- That works for a car that leans over, or that is about to be stuck: one with
-- a lower up direction than this, or slower than this many studs per second.
const LEANING_UP = 0.7
const STUCK_SPEED = 5

--[[
	Puts a car that lies on its side or its roof back on its wheels, and frees
	one that is stuck. Answers whether it did.
]]
local function putUpright(model: Model, block: BasePart): boolean
	local pivot = model:GetPivot()
	if pivot.UpVector.Y > LEANING_UP and block.AssemblyLinearVelocity.Magnitude > STUCK_SPEED then
		return false
	end
	local ahead = pivot.LookVector * Vector3.new(1, 0, 1)
	local level = if ahead.Magnitude > 0.1 then ahead.Unit else Vector3.zAxis
	model:PivotTo(CFrame.lookAlong(pivot.Position + Vector3.new(0, LIFT, 0), level))
	block.AssemblyLinearVelocity = Vector3.zero
	block.AssemblyAngularVelocity = Vector3.zero
	return true
end

return putUpright
