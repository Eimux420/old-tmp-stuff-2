--!strict

const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleServerService = require("../SystemPackage/VehicleServerService")
const addTestYard = require("@self/_addTestYard")
const buildStandInKettu = require("./buildStandInKettu")
const buildTestGround = require("@self/_buildTestGround")

-- Builds the driving test when the game starts: its ground, and a stand-in
-- Kettu made of simple parts.
local Module = {}

local testCar: Model

local function addCar()
	local car = buildStandInKettu()
	testCar = car
	car:PivotTo(TestGroundCatalog.CarStart)
	car.Parent = workspace
	VehicleServerService:AddCar(car)
	-- One that is driven off the edge of the world comes back at the start.
	car.Destroying:Once(addCar)
end

function Module:Start()
	local ground = buildTestGround()
	ground.Parent = workspace
	addCar()
	addTestYard(ground, function(): Model
		return testCar
	end)
end

return Module
