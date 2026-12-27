--!strict

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)

--[[
	Where a player lies in a bed of a farm, and where they stand when they get up. A
	place is nil while the farm has no house.
]]
local Module = {}

type Farm = FarmServerService.Farm

-- From the middle of a bed, on the floor, to the middle of somebody who stands at its
-- foot
const STANDING = CFrame.new(0, 3, -5.2)
-- Studs between two players who stand at the same bed
const BESIDE = 2.5
-- To the seat of somebody who lies on their back with the head on the pillow
const LYING = CFrame.new(0, 2.2, -0.8) * CFrame.Angles(math.pi / 2, 0, 0)

-- The middle of a bed on the floor. The way into the room is ahead, and the pillow is
-- behind.
local function findBed(farm: Farm, bed: number): CFrame?
	local house = FarmServerService:Find(farm.Id, "House")
	local floor = if house then house.PrimaryPart else nil
	if floor == nil then
		return nil
	end
	local at = farm.Frame * FarmLayout.House * FarmLayout.Beds[bed]
	return at + (floor.Position.Y + floor.Size.Y / 2 - at.Y) * Vector3.yAxis
end

--[[
	The way from a spot in the house to the nearest doorway between its rooms. Both count
	from the house.
]]
function Module.wayOut(spot: Vector3): Vector3
	local nearest: Vector3? = nil
	for _, wall in FarmLayout.InnerWalls do
		for _, doorway in wall.Doorways do
			local way = wall.Middle * Vector3.new(doorway, spot.Y, 0) - spot
			if nearest == nil or way.Magnitude < nearest.Magnitude then
				nearest = way
			end
		end
	end
	assert(nearest, "The rooms of the house have a doorway")
	return nearest
end

--[[
	Whoever stands there looks to the doorway, and not at a wall. before says how many
	others stand there already: the next one stands one step farther into the room.
]]
function Module.standing(farm: Farm, bed: number, before: number): CFrame?
	local at = findBed(farm, bed)
	if at == nil then
		return nil
	end
	local spot = (at * STANDING * CFrame.new(0, 0, -BESIDE * before)).Position
	local house = farm.Frame * FarmLayout.House
	local way = Module.wayOut(house:PointToObjectSpace(spot))
	return CFrame.lookAlong(spot, house:VectorToWorldSpace(way))
end

--[[
	Where the seat goes that holds a sleeper.
]]
function Module.lying(farm: Farm, bed: number): CFrame?
	local at = findBed(farm, bed)
	return if at then at * LYING else nil
end

return Module
