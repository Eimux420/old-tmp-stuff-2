--!strict

const ROPE = "TowRope"
const TOWED_CAR = "TowedCar"
-- Studs
const LENGTH = 18
-- Where the hook sits, up the car's MassBlock from its middle
const HOOK_HEIGHT = -0.6

--[[
	The rope between two cars. It hangs on the towed car, and the car that pulls
	holds a pointer to the towed one, so each side finds the other.
]]
local Module = {}

Module.Length = LENGTH

local function addHook(model: Model, way: number): Attachment
	local block = model.PrimaryPart
	assert(block, "A car needs its MassBlock as PrimaryPart")
	local hook = Instance.new("Attachment")
	hook.Name = "TowHook"
	hook.Position = Vector3.new(0, HOOK_HEIGHT, way * block.Size.Z / 2)
	hook.Parent = block
	return hook
end

function Module.tie(tower: Model, towed: Model)
	local rope = Instance.new("RopeConstraint")
	rope.Name = ROPE
	rope.Attachment0 = addHook(tower, 1)
	rope.Attachment1 = addHook(towed, -1)
	rope.Length = LENGTH
	rope.Thickness = 0.25
	rope.Color = BrickColor.new("Bright yellow")
	rope.Visible = true
	rope.Parent = towed

	local old = tower:FindFirstChild(TOWED_CAR)
	if old then
		old:Destroy()
	end
	local pointer = Instance.new("ObjectValue")
	pointer.Name = TOWED_CAR
	pointer.Value = towed
	pointer.Parent = tower
end

-- The car that hangs on this one's rope.
function Module.getTowed(tower: Model): Model?
	local pointer = tower:FindFirstChild(TOWED_CAR)
	local towed = if pointer and pointer:IsA("ObjectValue") then pointer.Value else nil
	return if towed and towed:IsA("Model") and towed:IsDescendantOf(workspace) then towed else nil
end

-- From this car's hook to the hook of the car that pulls it, in studs, or nil
-- for a car on no rope.
function Module.getPull(towed: Model): Vector3?
	local rope = towed:FindFirstChild(ROPE)
	if not (rope and rope:IsA("RopeConstraint") and rope.Attachment0 and rope.Attachment1) then
		return nil
	end
	return rope.Attachment0.WorldPosition - rope.Attachment1.WorldPosition
end

return Module
