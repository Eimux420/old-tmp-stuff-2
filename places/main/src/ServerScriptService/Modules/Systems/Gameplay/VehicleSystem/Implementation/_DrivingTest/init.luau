--!strict

const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleServerService = require("../SystemPackage/VehicleServerService")
const addTestYard = require("@self/_addTestYard")
const buildStandInKettu = require("./buildStandInKettu")
const buildStandInValko = require("./buildStandInValko")
const buildTestGround = require("@self/_buildTestGround")

-- Builds the driving test when the game starts: its ground, a stand-in Kettu
-- and a stand-in Valko, both made of simple parts.
local Module = {}

local testKettu: Model

local function addCar(car: Model, start: CFrame, onLost: () -> ())
	car:PivotTo(start)
	car.Parent = workspace
	VehicleServerService:AddCar(car)
	-- One that is driven off the edge of the world comes back at the start.
	car.Destroying:Once(onLost)
end

local function addKettu()
	testKettu = buildStandInKettu()
	addCar(testKettu, TestGroundCatalog.CarStart, addKettu)
end

local function addValko()
	addCar(buildStandInValko(), TestGroundCatalog.VanStart, addValko)
end

function Module:Start()
	local ground = buildTestGround()
	ground.Parent = workspace
	addKettu()
	addValko()
	addTestYard(ground, function(): Model
		return testKettu
	end)
end

return Module
