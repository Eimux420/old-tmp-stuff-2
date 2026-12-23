--!strict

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

const TO_GATE = CFrame.Angles(0, math.pi, 0)
const TO_RIGHT = CFrame.Angles(0, -math.pi / 2, 0)

Module.Spawn = CFrame.new(-4, 0, 138)
Module.Van = CFrame.new(4.6, 0, 124)
Module.House = CFrame.new(-42, 0, 5) * TO_RIGHT
Module.Barn = CFrame.new(0, 0, -58) * TO_GATE
-- The width and the depth of each building
Module.HouseSize = Vector2.new(40, 30)
Module.BarnSize = Vector2.new(60, 40)

-- In the barn
Module.Kettu = CFrame.new(0, 0, 1)
Module.EngineStand = CFrame.new(14, 0, 4)
Module.WorkLamp = CFrame.new(9, 0, -9)
Module.Boxes = {
	{ Id = "motor", Text = "MOTOR", Place = CFrame.new(-24, 0, -8) * TO_RIGHT },
	{ Id = "body", Text = "BODY", Place = CFrame.new(-24, 0, 0) * TO_RIGHT },
	{ Id = "seats", Text = "SEATS", Place = CFrame.new(-24, 0, 8) * TO_RIGHT },
}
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

return Module
