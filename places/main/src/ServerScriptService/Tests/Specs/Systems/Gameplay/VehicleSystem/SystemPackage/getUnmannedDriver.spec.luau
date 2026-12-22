--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TowRope = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/TowRope"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const VehicleSim = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSim"
)
const getUnmannedDriver = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/getUnmannedDriver"
)

-- Far above anything else in the place
const PLACE = Vector3.new(0, 100, 0)
-- Studs, from the middle of a car to its nose
const HALF = 7

local folder: Folder
local car: Model

local function addCar(position: Vector3): Model
	local model = Instance.new("Model")
	local block = Instance.new("Part")
	block.Anchored = true
	block.Size = Vector3.new(6, 3, 2 * HALF)
	block.Position = PLACE + position
	block.Parent = model
	model.PrimaryPart = block
	model.Parent = folder
	return model
end

local function getDriver(gear: number): VehicleSim.Driver
	return getUnmannedDriver(car, car.PrimaryPart :: BasePart, VehicleCatalog.Kettu, gear)
end

describe("getUnmannedDriver", function()
	beforeEach(function()
		folder = Instance.new("Folder")
		folder.Parent = workspace
		car = addCar(Vector3.zero)
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it("stands on both brakes", function()
		local controls = getDriver(1).Controls

		expect({ controls.Throttle, controls.Brake }).toEqual({ 0, 1 })
		expect(controls.IsHandbrakeOn).toBe(true)
	end)

	it("rolls along on a tight tow rope, out of gear, with its wheels to the rope", function()
		TowRope.tie(addCar(Vector3.new(8, 0, -2 * HALF - 16)), car)

		local controls = getDriver(1).Controls

		expect({ controls.Throttle, controls.Brake }).toEqual({ 0, 0 })
		expect(controls.IsHandbrakeOn).toBe(false)
		expect(controls.GearChange).toBe(-1)
		-- 8 studs to the right over 16 studs ahead is 27°, and the wheels turn
		-- 35° at most.
		expect(controls.Steer).toBeCloseTo(26.57 / 35, 2)
	end)

	it("brakes when the car in front stops and the rope hangs", function()
		TowRope.tie(addCar(Vector3.new(0, 0, -2 * HALF - 6)), car)

		expect(getDriver(0).Controls.Brake).toBe(1)
	end)

	it("goes round its loop by itself", function()
		-- The loop goes from +x to +z, so at its near side it leads to +x.
		car:SetAttribute("RobotLoop", Vector3.new(0, 80, 80))
		car:SetAttribute("RobotSpeed", 6)
		car:PivotTo(CFrame.lookAlong(PLACE, Vector3.xAxis))

		local controls = getDriver(1).Controls

		expect(controls.Throttle).toBe(1)
		expect(controls.Brake).toBe(0)
		-- It bends to its right all the time, by a little.
		expect(controls.Steer).toBeGreaterThan(0.05)
		expect(controls.Steer).toBeLessThan(0.4)
	end)
end)
