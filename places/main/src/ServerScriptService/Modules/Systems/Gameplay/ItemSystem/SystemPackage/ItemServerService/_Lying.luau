--!strict

--[[
	How a thing lies on the ground or on the floor of a van. Its attribute Lies
	may say how it is turned for that, and it is upright without one.
]]
local Module = {}

-- How far under a thing its ground can be, and how far above its middle the
-- search begins. In studs.
const GROUND_BELOW = 6
const GROUND_ABOVE = 0.5

function Module.turnOf(model: Model): CFrame
	local lies = model:GetAttribute("Lies")
	return if typeof(lies) == "CFrame" then lies.Rotation else CFrame.identity
end

-- How far the pivot of a thing is above what it lies on.
function Module.heightOf(model: Model): number
	local pivot, turn = model:GetPivot(), Module.turnOf(model)
	local lowest = 0
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			local place, half = turn * pivot:ToObjectSpace(piece.CFrame), piece.Size / 2
			local reach = math.abs(place.RightVector.Y) * half.X
				+ math.abs(place.UpVector.Y) * half.Y
				+ math.abs(place.LookVector.Y) * half.Z
			lowest = math.min(lowest, place.Y - reach)
		end
	end
	return -lowest
end

-- Lays a thing down here, or as high above the ground as it needs to be.
function Module.layDown(model: Model, position: Vector3)
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	params.FilterDescendantsInstances = { model }
	local hit = workspace:Raycast(
		position + Vector3.yAxis * GROUND_ABOVE,
		-Vector3.yAxis * (GROUND_ABOVE + GROUND_BELOW),
		params
	)
	local least = if hit then hit.Position.Y + Module.heightOf(model) else -math.huge
	local place = Vector3.new(position.X, math.max(position.Y, least), position.Z)
	model:PivotTo(CFrame.new(place) * Module.turnOf(model))
end

return Module
