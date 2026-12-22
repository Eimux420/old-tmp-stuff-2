--!strict

const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleServerService = require("../SystemPackage/VehicleServerService")
const buildStandInKettu = require("@self/_buildStandInKettu")
const buildTestGround = require("@self/_buildTestGround")

-- Builds the driving test when the game starts: its ground, and a stand-in
-- Kettu made of simple parts.
local Module = {}

local function addCar()
	local car = buildStandInKettu()
	car:PivotTo(TestGroundCatalog.CarStart)
	car.Parent = workspace
	VehicleServerService:AddCar(car)
	-- One that is driven off the edge of the world comes back at the start.
	car.Destroying:Once(addCar)
end

function Module:Start()
	buildTestGround().Parent = workspace
	addCar()
end

return Module
