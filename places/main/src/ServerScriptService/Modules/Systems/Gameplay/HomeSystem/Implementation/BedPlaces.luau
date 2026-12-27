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
-- foot and looks into the room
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
	before says how many others stand there already. Whoever comes next stands one step
	farther into the room.
]]
function Module.standing(farm: Farm, bed: number, before: number): CFrame?
	local at = findBed(farm, bed)
	return if at then at * STANDING * CFrame.new(0, 0, -BESIDE * before) else nil
end

--[[
	Where the seat goes that holds a sleeper.
]]
function Module.lying(farm: Farm, bed: number): CFrame?
	local at = findBed(farm, bed)
	return if at then at * LYING else nil
end

return Module
