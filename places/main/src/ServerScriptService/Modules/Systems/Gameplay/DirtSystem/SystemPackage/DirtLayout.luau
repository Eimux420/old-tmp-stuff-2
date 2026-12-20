--!strict

-- Studs between the vehicle's bounds and where the rays start, so no ray
-- starts inside a part.
const PADDING = 1

-- Each view casts rays along -Normal across a grid spanning U and V. No view
-- looks up from below, so the underside gets no cells.
const VIEWS = {
	{ Normal = Vector3.xAxis, U = Vector3.yAxis, V = Vector3.zAxis },
	{ Normal = -Vector3.xAxis, U = Vector3.yAxis, V = Vector3.zAxis },
	{ Normal = Vector3.yAxis, U = Vector3.xAxis, V = Vector3.zAxis },
	{ Normal = Vector3.zAxis, U = Vector3.xAxis, V = Vector3.yAxis },
	{ Normal = -Vector3.zAxis, U = Vector3.xAxis, V = Vector3.yAxis },
}
const FACE_DIRECTIONS = {
	Vector3.xAxis,
	-Vector3.xAxis,
	Vector3.yAxis,
	-Vector3.yAxis,
	Vector3.zAxis,
	-Vector3.zAxis,
}

const DirtTypes = require("./DirtTypes")
type Cell = DirtTypes.Cell

local Module = {}

local function getBounds(parts: { BasePart }, frame: CFrame): (Vector3, Vector3)
	local low = Vector3.one * math.huge
	local high = -Vector3.one * math.huge
	for _, part in parts do
		local half = part.Size / 2
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				for _, z in { -1, 1 } do
					local corner = part.CFrame:PointToWorldSpace(half * Vector3.new(x, y, z))
					local localCorner = frame:PointToObjectSpace(corner)
					low = low:Min(localCorner)
					high = high:Max(localCorner)
				end
			end
		end
	end
	return low - Vector3.one * PADDING, high + Vector3.one * PADDING
end

--[[
	Returns the face direction a local normal points along most, so every
	surface belongs to exactly one view.
]]
local function getClosestFace(localNormal: Vector3): Vector3
	local closest = FACE_DIRECTIONS[1]
	local closestDot = -math.huge
	for _, direction in FACE_DIRECTIONS do
		local dot = localNormal:Dot(direction)
		if dot > closestDot then
			closest = direction
			closestDot = dot
		end
	end
	return closest
end

--[[
	Finds the dirt cells on a vehicle's surface. It casts a grid of rays every
	cellSize studs at the parts from five sides of frame (never from below)
	and keeps each hit only for the side its surface faces most, so no spot
	gets two cells. Returns cells in world space. The rays hit collision
	shapes, so parts should collide where they look solid.
]]
function Module.build(parts: { BasePart }, frame: CFrame, cellSize: number): { Cell }
	local low, high = getBounds(parts, frame)
	local center = (low + high) / 2
	local halfSize = (high - low) / 2

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = parts :: { any }

	local cells = {}
	for _, view in VIEWS do
		local planeCenter = center + view.Normal * halfSize
		local rayLength = 2 * (view.Normal * halfSize).Magnitude
		local direction = frame:VectorToWorldSpace(-view.Normal * rayLength)
		local uLength = 2 * (view.U * halfSize).Magnitude
		local vLength = 2 * (view.V * halfSize).Magnitude

		for uStep = 0, math.ceil(uLength / cellSize) - 1 do
			for vStep = 0, math.ceil(vLength / cellSize) - 1 do
				local u = -uLength / 2 + (uStep + 0.5) * cellSize
				local v = -vLength / 2 + (vStep + 0.5) * cellSize
				local origin = frame:PointToWorldSpace(planeCenter + view.U * u + view.V * v)

				local result = workspace:Raycast(origin, direction, params)
				if not result then
					continue
				end

				local localNormal = frame:VectorToObjectSpace(result.Normal)
				if getClosestFace(localNormal) ~= view.Normal then
					continue
				end

				table.insert(cells, { Position = result.Position, Normal = result.Normal })
			end
		end
	end
	return cells
end

return Module
