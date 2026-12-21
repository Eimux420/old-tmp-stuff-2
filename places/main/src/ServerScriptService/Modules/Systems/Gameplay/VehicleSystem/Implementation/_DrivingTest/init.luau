--!strict

const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleServerService = require("../SystemPackage/VehicleServerService")
const buildStandInKettu = require("@self/_buildStandInKettu")
const buildTestGround = require("@self/_buildTestGround")

-- Builds the driving test when the game starts: its ground, and a stand-in
-- Kettu made of simple parts.
local Module = {}

function Module:Start()
	buildTestGround().Parent = workspace

	local car = buildStandInKettu()
	car:PivotTo(TestGroundCatalog.CarStart)
	car.Parent = workspace
	VehicleServerService:AddCar(car)
end

return Module
