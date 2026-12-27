--!strict

const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

--[[
	Where everything of a farm stands, for every plot alike. The places count
	from the farm's frame: its zero point is on the ground in the middle of the
	plot, and it looks the way somebody does who comes in through the gate.

	A building's own front is -Z, and its door is there.
]]
local Module = {}

export type Area = { Name: string, Frame: CFrame, Size: Vector2 }

export type Box = {
	Id: string,
	Text: string,
	Place: CFrame,
	-- The words on the lid of one that is nailed shut
	Nailed: string?,
}

-- A wall between two rooms of the house. It runs along its X.
export type InnerWall = {
	-- The middle of its foot
	Middle: CFrame,
	Length: number,
	-- How far the middle of each doorway is from the middle of the wall
	Doorways: { number },
}

export type HouseLamp = {
	-- What it hangs over
	At: Vector3,
	Range: number,
	Brightness: number,
	HasShadows: boolean?,
}

const TO_GATE = CFrame.Angles(0, math.pi, 0)
const TO_RIGHT = CFrame.Angles(0, -math.pi / 2, 0)
const TO_LEFT = CFrame.Angles(0, math.pi / 2, 0)

Module.Spawn = CFrame.new(-4, 0, 138)
Module.Van = CFrame.new(4.6, 0, 124)
-- Where the van goes, the best place first: farther in along the lane when another
-- car stands there
Module.VanPlaces = {
	Module.Van,
	CFrame.new(4.6, 0, 100),
	CFrame.new(4.6, 0, 76),
	CFrame.new(4.6, 0, 52),
}
Module.House = CFrame.new(-42, 0, 5) * TO_RIGHT
Module.Barn = CFrame.new(0, 0, -58) * TO_GATE
-- Beside the barn door, for a thing that somebody held when they left, and for
-- what lay away from the farm. More of them lie in rows, away from the door and
-- then towards the gate.
Module.Return = CFrame.new(15, 0, -33)
Module.ReturnRow = 4
Module.ReturnGap = 3.5
-- The width and the depth of each building
Module.HouseSize = Vector2.new(40, 30)
Module.BarnSize = Vector2.new(60, 40)

-- In the barn
Module.Kettu = CFrame.new(0, 0, 1)
Module.StandId = "engine"
-- Beside the workbench, and out of the way from the wheels to the car
Module.EngineStand = CFrame.new(20, 0, 12)
-- Where a developer's button brings them: before the engine on its stand
Module.InBarn = CFrame.lookAt(Vector3.new(18, 3.6, 4), Vector3.new(20, 3.6, 12))
-- Farther from the hinges of the big door than its leaves are wide
Module.WorkLamp = CFrame.new(14, 0, -7)
Module.Boxes = {
	{ Id = "motor", Text = "MOTOR", Place = CFrame.new(-24, 0, -8) * TO_RIGHT },
	{
		Id = "body",
		Text = "BODY",
		Place = CFrame.new(-24, 0, 0) * TO_RIGHT,
		-- It stays shut, and says why.
		Nailed = "Not yet. First make her run. Halvor",
	},
	{ Id = "seats", Text = "SEATS", Place = CFrame.new(-24, 0, 8) * TO_RIGHT },
} :: { Box }
-- They lean on the wall with their upper edge.
Module.Wheels = {
	CFrame.new(28.1, 1.2, -6) * CFrame.Angles(0, 0, math.rad(-14)),
	CFrame.new(28.1, 1.2, -2) * CFrame.Angles(0, 0, math.rad(-14)),
	CFrame.new(28.1, 1.2, 2) * CFrame.Angles(0, 0, math.rad(-14)),
	CFrame.new(28.1, 1.2, 6) * CFrame.Angles(0, 0, math.rad(-14)),
}
Module.Battery = CFrame.new(-7, 0.6, -5)

-- In the house
Module.Stove = CFrame.new(-15, 0, 11)
Module.Woodbox = CFrame.new(-8, 0, 12)
-- The kitchen and living room is on the left, with the front door. Behind the long
-- wall are the owner's room, at the front, and the room of their friends.
Module.InnerWalls = {
	{ Middle = CFrame.new(6.25, 0, 0) * TO_LEFT, Length = 28.4, Doorways = { 6.4, -5.7 } },
	{ Middle = CFrame.new(12.825, 0, -3.4), Length = 12.75, Doorways = {} },
} :: { InnerWall }
-- The first is the owner's. Each has its head at the right wall, so whoever wakes up
-- stands at its foot and looks into the room. The first and the third stand opposite
-- the doorways, and whoever shares the first has the doorway to stand before.
Module.Beds = {
	CFrame.new(15.5, 0, -6.4) * TO_LEFT,
	CFrame.new(15.5, 0, 0) * TO_LEFT,
	CFrame.new(15.5, 0, 5.7) * TO_LEFT,
	CFrame.new(15.5, 0, 11.4) * TO_LEFT,
}
-- How much of the room a bed fills, up to its blanket
Module.BedSize = Vector3.new(3.6, 1.85, 7)
-- One without shadows shines through the walls. The light of these two ends at the
-- walls of the house, or it would lie on the snow at night.
Module.HouseLamps = {
	{ At = Vector3.new(-6.5, 0, 0), Range = 34, Brightness = 1.3, HasShadows = true },
	{ At = Vector3.new(12.8, 0, -8.9), Range = 10.5, Brightness = 2 },
	{ At = Vector3.new(12, 0, 5.5), Range = 12, Brightness = 2 },
} :: { HouseLamp }

--[[
	The frame of a plot's farm. The buildings stand square on the plot, so the
	way in through the gate is turned to the nearest quarter.
]]
function Module.getFrame(plot: MapCatalog.Plot): CFrame
	local way = Roads.at(plot.Lane, Roads.getLength(plot.Lane)).Way
	local square = if math.abs(way.X) > math.abs(way.Y)
		then Vector3.new(math.sign(way.X), 0, 0)
		else Vector3.new(0, 0, math.sign(way.Y))
	return CFrame.lookAlong(Vector3.new(plot.Middle.X, plot.Height, plot.Middle.Y), square)
end

--[[
	The yard of a plot as the item system wants it: its size runs along the X and
	the Z of the farm's frame, and not of the map as in MapCatalog.
]]
function Module.getYard(plot: MapCatalog.Plot): ItemServerService.Yard
	local frame = Module.getFrame(plot)
	local size = frame:VectorToObjectSpace(Vector3.new(plot.Yard.X, 0, plot.Yard.Y))
	return { Middle = frame, Size = Vector2.new(math.abs(size.X), math.abs(size.Z)) }
end

-- Both count in the frame of the house, and at is the middle of the box's foot.
local function isInside(place: Vector3, at: CFrame, size: Vector3): boolean
	local from = at:PointToObjectSpace(place)
	return math.abs(from.X) < size.X / 2
		and math.abs(from.Z) < size.Z / 2
		and from.Y > 0
		and from.Y < size.Y
end

--[[
	Whether a place in the farm's frame is inside something that stands in the house. A
	save can have a thing there from before that stood in this place, and a wheel in a
	bed is stuck. What lies on top of it is not inside.
]]
function Module.isInFurniture(place: Vector3): boolean
	local inHouse = Module.House:PointToObjectSpace(place)
	for _, bed in Module.Beds do
		if isInside(inHouse, bed, Module.BedSize) then
			return true
		end
	end
	return false
end

--[[
	The id of a box or of the engine stand in the records, such as
	"4ldqpds.motor". Its first half is the farm, as in every ThingId, so two farms
	never share one.
]]
function Module.getHolderId(farmId: string, name: string): string
	return `{farmId}.{name}`
end

return Module
