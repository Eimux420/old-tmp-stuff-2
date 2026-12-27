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

-- Something that stands, lies or hangs in the house. Its front looks to -Z, as the front
-- of its finished model does.
export type Furniture = {
	-- The name of its finished model
	Model: string,
	-- The middle of its foot, and how high that is over the floor. For something that
	-- hangs on a wall it is the middle of its back.
	At: CFrame,
	-- Its plain block. A solid one ends where somebody stands who jumped on it: on the
	-- top of a table, and not on the backs of its chairs.
	Size: Vector3,
	-- Whether players bump into it
	IsSolid: boolean?,
	IsHanging: boolean?,
}

const TO_GATE = CFrame.Angles(0, math.pi, 0)
const TO_RIGHT = CFrame.Angles(0, -math.pi / 2, 0)
const TO_LEFT = CFrame.Angles(0, math.pi / 2, 0)
const TO_BACK = CFrame.Angles(0, math.pi, 0)

const v = Vector3.new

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
-- docs/specs/house-rooms.md has the same list with words. The curtains hang down to
-- 2.75 over the floor, so nothing under a window is higher.
Module.Furniture = {
	-- The kitchen, along the wall on the right of somebody who comes in
	{
		Model = "kitchen_bench",
		At = CFrame.new(-18.15, 0, 0) * TO_RIGHT,
		Size = v(8, 2.7, 2),
		IsSolid = true,
	},
	{
		Model = "fridge",
		At = CFrame.new(-17.95, 0, -5.4) * TO_RIGHT,
		Size = v(2.4, 5.4, 2.3),
		IsSolid = true,
	},
	{
		Model = "dresser",
		At = CFrame.new(-18.4, 0, -9.4) * TO_RIGHT,
		Size = v(4.2, 6.6, 1.5),
		IsSolid = true,
	},
	{
		Model = "kitchen_table",
		At = CFrame.new(-12, 0, -9.8),
		Size = v(5, 2.6, 6.4),
		IsSolid = true,
	},
	{ Model = "coffee_cup", At = CFrame.new(-11.5, 2.6, -8.7), Size = v(1, 0.7, 0.6) },
	{ Model = "thermos", At = CFrame.new(-12.4, 2.6, -8.9), Size = v(1, 1.72, 0.6) },
	{
		Model = "kitchen_shelf",
		At = CFrame.new(-19.2, 5.6, 6) * TO_RIGHT,
		Size = v(3.6, 2, 0.8),
		IsHanging = true,
	},
	-- At the front door
	{ Model = "shop_mat", At = CFrame.new(0, 0, -11.9), Size = v(6, 0.05, 3.2) },
	{
		Model = "jackets",
		At = CFrame.new(-6, 0, -12.95) * TO_BACK,
		Size = v(5.8, 5.1, 2.4),
		IsSolid = true,
	},
	{ Model = "boots", At = CFrame.new(-6, 0, -13.4) * TO_BACK, Size = v(5, 1.1, 1.1) },
	{
		Model = "house_phone",
		At = CFrame.new(4.3, 4.6, -14.2) * TO_BACK,
		Size = v(1, 1.6, 0.6),
		IsHanging = true,
	},
	{
		Model = "calendar_1995",
		At = CFrame.new(6.05, 5, -11.6) * TO_LEFT,
		Size = v(1.4, 2, 0.1),
		IsHanging = true,
	},
	-- The living room, between the two doorways and at the back wall
	{
		Model = "sofa",
		At = CFrame.new(4.55, 0, -0.35) * TO_LEFT,
		Size = v(6.4, 1.5, 2.8),
		IsSolid = true,
	},
	{
		Model = "photo_crew",
		At = CFrame.new(6.05, 5.7, -2) * TO_LEFT,
		Size = v(3, 2.2, 0.12),
		IsHanging = true,
	},
	{
		Model = "bookshelf",
		At = CFrame.new(5.4, 0, 11.1) * TO_LEFT,
		Size = v(4.4, 5.6, 1.2),
		IsSolid = true,
	},
	{ Model = "sideboard", At = CFrame.new(0, 0, 13.4), Size = v(5, 2.7, 1.5), IsSolid = true },
	{ Model = "house_radio", At = CFrame.new(-0.6, 2.7, 13.3), Size = v(1.7, 1.2, 0.8) },
	-- The owner's room
	{
		Model = "bedside",
		At = CFrame.new(18.45, 0, -9.2) * TO_LEFT,
		Size = v(1.4, 1.7, 1.3),
		IsSolid = true,
	},
	{
		Model = "wardrobe",
		At = CFrame.new(18.35, 0, -12.1) * TO_LEFT,
		Size = v(3.8, 6.6, 1.6),
		IsSolid = true,
	},
	{
		Model = "writing_desk",
		At = CFrame.new(12, 0, -12.5) * TO_BACK,
		Size = v(4.4, 2.7, 3.2),
		IsSolid = true,
	},
	{ Model = "small_rug", At = CFrame.new(9.25, 0, -8.8), Size = v(5.6, 0.06, 3.4) },
	-- The friends' room
	{
		Model = "bedside",
		At = CFrame.new(18.45, 0, 2.85) * TO_LEFT,
		Size = v(1.4, 1.7, 1.3),
		IsSolid = true,
	},
	{
		Model = "bedside",
		At = CFrame.new(18.45, 0, 8.55) * TO_LEFT,
		Size = v(1.4, 1.7, 1.3),
		IsSolid = true,
	},
	{
		Model = "wardrobe",
		At = CFrame.new(9.3, 0, -2.4) * TO_BACK,
		Size = v(3.8, 6.6, 1.6),
		IsSolid = true,
	},
	{ Model = "small_rug", At = CFrame.new(9.2, 0, 8.55) * TO_LEFT, Size = v(5.6, 0.06, 3.4) },
	{
		Model = "photo_kettu",
		At = CFrame.new(6.45, 5.4, 0) * TO_RIGHT,
		Size = v(2.4, 1.8, 0.12),
		IsHanging = true,
	},
	{
		Model = "ice_cup_pennant",
		At = CFrame.new(6.45, 5.6, 11.4) * TO_RIGHT,
		Size = v(2.8, 1.5, 0.1),
		IsHanging = true,
	},
} :: { Furniture }
-- Halvor's papers in the house. Each is the middle of its back, on a wall.
Module.HousePapers = {
	-- In the living room, over the sofa and beside the doorway to the friends' room
	Crew = CFrame.new(6.05, 5.7, 1.45) * TO_LEFT,
	-- Over the head of the owner's bed
	Owner = CFrame.new(19.2, 4.7, -6.4) * TO_LEFT,
}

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
	for _, piece in Module.Furniture do
		if piece.IsSolid and isInside(inHouse, piece.At, piece.Size) then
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
