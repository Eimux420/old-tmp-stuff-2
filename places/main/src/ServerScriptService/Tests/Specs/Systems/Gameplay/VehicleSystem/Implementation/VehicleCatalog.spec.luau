--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DrivingAssists = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingAssists"
)
const TestCar = require("@game/ServerScriptService/Tests/Specs/Shared/Sim/TestCar")
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const VehicleTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleTypes"
)

const KETTU, VALKO = VehicleCatalog.Kettu, VehicleCatalog.Valko
-- N·m times rpm for one metric horsepower
const HORSEPOWER = 7023.5

const ALL_ON: DrivingAssists.Settings = {
	Steering = "Strong",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}

local function getPower(vehicle: VehicleTypes.Vehicle): number
	local most = 0
	for _, point in vehicle.Engine.TorqueCurve do
		most = math.max(most, point.Torque * point.Rpm / HORSEPOWER)
	end
	return most
end

-- Seconds from a standstill to 60 km/h at full throttle.
local function getSprint(vehicle: VehicleTypes.Vehicle, surface: string): number
	local car = TestCar.new({
		Vehicle = vehicle,
		Surface = surface,
		Tyre = "Winter",
		Settings = ALL_ON,
	})
	car.Controls.Throttle = 1
	local seconds = 0
	while car:GetSpeed() < 60 and seconds < 30 do
		car:Step(1 / 60)
		seconds += 1 / 60
	end
	return seconds
end

-- The most that the car leans in a hard bend at 60 km/h, in degrees, with a
-- frame of 0.2 s in it.
local function getLean(vehicle: VehicleTypes.Vehicle): number
	local most = 0
	for framesIntoBend = 0, 60, 15 do
		local car = TestCar.new({
			Vehicle = vehicle,
			Surface = "DryAsphalt",
			Tyre = "Summer",
			Speed = 60,
			Gear = 3,
		})
		car.Controls.Steer = 1
		car:Drive(framesIntoBend / 60, 60)

		car:Step(0.2)
		car:Drive(2, 60, function()
			most = math.max(most, car:GetLean())
		end)
	end
	return most
end

describe("VehicleCatalog", function()
	-- Both from file 01, section 13 and section 2.
	it.each({ { Name = "Kettu", Horsepower = 58 }, { Name = "Valko", Horsepower = 68 } })(
		"gives the $Name $Horsepower hp",
		function(row: { Name: string, Horsepower: number })
			expect(math.abs(getPower(VehicleCatalog[row.Name]) - row.Horsepower)).toBeLessThan(1)
		end
	)

	it("brings the Valko near 120 km/h on a flat road and never past it", function()
		local van = TestCar.new({
			Vehicle = VALKO,
			Surface = "DryAsphalt",
			Tyre = "Winter",
			Speed = 100,
			Gear = 4,
			Settings = ALL_ON,
		})
		van.Controls.Throttle = 1
		van:Drive(60, 60)

		expect(van:GetSpeed()).toBeGreaterThan(114)
		expect(van:GetSpeed()).toBeLessThan(120)
	end)

	it.each({ { Surface = "DryAsphalt" }, { Surface = "PackedSnow" } })(
		"makes the Valko slower to pull away than the Kettu on $Surface",
		function(row: { Surface: string })
			local seconds = getSprint(VALKO, row.Surface)

			expect(seconds).toBeGreaterThan(getSprint(KETTU, row.Surface))
			-- It gives up after 30.
			expect(seconds).toBeLessThan(29)
		end
	)

	it("lets the Valko lean more than the Kettu, and never lets it tip over", function()
		local lean = getLean(VALKO)

		expect(lean).toBeGreaterThan(getLean(KETTU))
		expect(lean).toBeLessThan(10)
	end)

	it("keeps a parked Valko still on the steepest slope of packed snow", function()
		local van = TestCar.new({
			Vehicle = VALKO,
			Surface = "PackedSnow",
			Tyre = "Winter",
			Slope = 0.19,
		})
		van.Controls.Brake = 1
		van.Controls.IsHandbrakeOn = true
		local start = van.Position

		van:Drive(10, 60)

		expect((van.Position - start).Magnitude).toBeLessThan(0.02)
	end)
end)
