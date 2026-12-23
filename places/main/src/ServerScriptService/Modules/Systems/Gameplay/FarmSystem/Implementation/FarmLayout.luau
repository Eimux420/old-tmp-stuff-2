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

const TO_GATE = CFrame.Angles(0, math.pi, 0)
const TO_RIGHT = CFrame.Angles(0, -math.pi / 2, 0)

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
Module.Beds = {
	CFrame.new(2, 0, 10),
	CFrame.new(7, 0, 10),
	CFrame.new(12, 0, 10),
	CFrame.new(17, 0, 10),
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

--[[
	The id of a box or of the engine stand in the records, such as
	"4ldqpds.motor". Its first half is the farm, as in every ThingId, so two farms
	never share one.
]]
function Module.getHolderId(farmId: string, name: string): string
	return `{farmId}.{name}`
end

return Module
