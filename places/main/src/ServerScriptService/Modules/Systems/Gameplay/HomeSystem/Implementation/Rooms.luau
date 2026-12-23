--!strict

--[[
	Where the inside of a building is.
]]
local Module = {}

-- Studs from the floor to a player who still stands in the room. The gables
-- begin above it.
const HEIGHT = 12

-- What the map puts into a house that players can go into
const ROOM = "Room"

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

--[[
	Whether somebody is inside one of these houses that has a room. The others
	are closed and only look like houses.
]]
function Module.isInsideOne(houses: Instance, body: Vector3): boolean
	for _, house in houses:GetChildren() do
		if house:IsA("Model") and house:FindFirstChild(ROOM) and Module.isInside(house, body) then
			return true
		end
	end
	return false
end

--[[
	Whether somebody is within so many studs of a thing's middle, on the floor.
]]
function Module.isNear(thing: Model?, body: Vector3, reach: number): boolean
	if thing == nil then
		return false
	end
	local from = thing:GetPivot().Position - body
	return Vector2.new(from.X, from.Z).Magnitude <= reach
end

return Module
