--!strict

--[[
	Where the inside of a farm's buildings is.
]]
local Module = {}

-- Studs from the floor to a player who still stands in the room. The gables
-- begin above it.
const HEIGHT = 12

-- Studs from the stove's middle, on the floor. That is 6 from its front, so
-- whoever can put a log in gets warm there too.
const BESIDE = 7.5

--[[
	Whether somebody is inside a building. Its PrimaryPart is its floor.
]]
function Module.isInside(building: Model?, body: Vector3): boolean
	local floor = if building then building.PrimaryPart else nil
	if floor == nil then
		return false
	end
	local from = floor.CFrame:PointToObjectSpace(body)
	return math.abs(from.X) <= floor.Size.X / 2
		and math.abs(from.Z) <= floor.Size.Z / 2
		and from.Y > 0
		and from.Y < HEIGHT
end

function Module.isBeside(stove: Model?, body: Vector3): boolean
	if stove == nil then
		return false
	end
	local from = stove:GetPivot().Position - body
	return Vector2.new(from.X, from.Z).Magnitude <= BESIDE
end

return Module
