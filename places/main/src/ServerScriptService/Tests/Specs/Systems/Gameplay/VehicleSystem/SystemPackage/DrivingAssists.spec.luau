--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DrivingAssists = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingAssists"
)
const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const TestCar = require("@game/ServerScriptService/Tests/Specs/Shared/Sim/TestCar")

const SURFACES = GripCatalog.Surfaces
const ALL_HELP: DrivingAssists.Settings = {
	Steering = "Strong",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}

local function withHelp(changes: { [string]: any }): DrivingAssists.Settings
	local settings: any = {
		Steering = "Off",
		HasAutomaticGearbox = false,
		HasGripHelper = false,
		HasBrakeHelper = false,
	}
	for key, value in changes do
		settings[key] = value
	end
	return settings
end

-- The most that the car slid sideways while it drove, in degrees.
local function getMostSlide(car: TestCar.TestCar, seconds: number): number
	local most = 0
	car:Drive(seconds, 60, function()
		most = math.max(most, math.abs(car:GetSlide()))
	end)
	return most
end

describe("DrivingAssists", function()
	it("shifts up through the gears by itself, and down again when the car slows", function()
		local car = TestCar.new({
			Surface = SURFACES.DryAsphalt,
			Tyre = "Winter",
			Settings = withHelp({ HasAutomaticGearbox = true }),
		})

		car.Controls.Throttle = 1
		car:Drive(20, 60)
		expect(car.Engine.Gear).toBe(4)

		car.Controls.Throttle = 0
		car.Controls.Brake = 0.4
		car:Drive(1, 60, function() end)
		while car:GetSpeed() > 12 do
			car:Drive(0.1, 60)
		end
		expect(car.Engine.Gear).toBe(1)
	end)

	it("backs up when the brake stays down after a stop, until the throttle", function()
		local car = TestCar.new({
			Surface = SURFACES.PackedSnow,
			Tyre = "Winter",
			Speed = 20,
			Settings = withHelp({ HasAutomaticGearbox = true }),
		})

		car.Controls.Brake = 1
		car:Drive(5, 60)
		expect(car:GetSpeed()).toBeLessThan(-5)

		car.Controls.Brake = 0
		car.Controls.Throttle = 1
		car:Drive(5, 60)
		expect(car:GetSpeed()).toBeGreaterThan(5)
	end)

	it("leaves the gears to the driver when the automatic gearbox is off", function()
		local car = TestCar.new({ Surface = SURFACES.PackedSnow, Tyre = "Winter", Speed = 20 })

		car.Controls.Brake = 1
		car:Drive(6, 60)
		expect(math.abs(car:GetSpeed())).toBeLessThan(0.1)

		car.Controls.Brake = 0
		car.Controls.GearChange = -2
		car:Drive(1 / 60, 60)
		car.Controls.GearChange = 0
		car.Controls.Throttle = 1
		car:Drive(3, 60)
		expect(car:GetSpeed()).toBeLessThan(-5)
	end)

	it("pulls away faster on ice with the grip helper", function()
		local speeds = {}
		for _, hasGripHelper in { false, true } do
			local car = TestCar.new({
				Surface = SURFACES.Ice,
				Tyre = "Winter",
				Settings = withHelp({ HasGripHelper = hasGripHelper }),
			})
			car.Controls.Throttle = 1
			car:Drive(5, 60)
			table.insert(speeds, car:GetSpeed())
		end

		expect(speeds[2]).toBeGreaterThan(speeds[1])
	end)

	it("lets the car steer round while it brakes hard with the brake helper", function()
		local turns = {}
		for _, hasBrakeHelper in { false, true } do
			local car = TestCar.new({
				Surface = SURFACES.PackedSnow,
				Tyre = "Winter",
				Speed = 60,
				Settings = withHelp({ Steering = "Light", HasBrakeHelper = hasBrakeHelper }),
			})
			car.Controls.Brake = 1
			car.Controls.Steer = 1
			car:Drive(2, 60)
			table.insert(turns, car.Rotation.LookVector.X)
		end

		expect(turns[2]).toBeGreaterThan(turns[1] * 1.5)
	end)

	it("lets the car steer round while it brakes hard backwards with the brake helper", function()
		local turns = {}
		for _, hasBrakeHelper in { false, true } do
			local car = TestCar.new({
				Surface = SURFACES.PackedSnow,
				Tyre = "Winter",
				Speed = -30,
				Settings = withHelp({
					Steering = "Light",
					HasAutomaticGearbox = true,
					HasBrakeHelper = hasBrakeHelper,
				}),
			})
			car.Controls.Steer = 1
			-- In reverse the brake pedal drives, and the throttle brakes.
			car.Controls.Brake = 1
			car:Drive(0.1, 60)
			car.Controls.Brake = 0
			car.Controls.Throttle = 1
			car:Drive(1.5, 60)
			table.insert(turns, math.abs(car:GetHeading()))
		end

		expect(turns[2]).toBeGreaterThan(turns[1] * 1.5)
	end)

	it.each({
		{ surface = "DryAsphalt", tyre = "Winter" },
		{ surface = "PackedSnow", tyre = "Winter" },
		{ surface = "Ice", tyre = "Studded" },
	})(
		"keeps the car from spinning at full steering backwards at 30 km/h on $surface",
		function(row: { surface: string, tyre: GripCatalog.Tyre })
			local car = TestCar.new({
				Surface = SURFACES[row.surface],
				Tyre = row.tyre,
				Speed = -30,
				Settings = ALL_HELP,
			})
			car.Controls.Brake = 1
			car.Controls.Steer = 1

			expect(getMostSlide(car, 3)).toBeLessThan(25)
			expect(car:GetSpeed()).toBeLessThan(-20)
		end
	)

	it("still turns tightly while it backs up at walking pace", function()
		local car = TestCar.new({
			Surface = SURFACES.PackedSnow,
			Tyre = "Winter",
			Speed = -6,
			Settings = ALL_HELP,
		})
		car.Controls.Steer = 1

		-- A car this long turns at 6 km/h with its wheels at 35 degrees by
		-- 1.67 / 2.4 × tan(35°) = 0.49 radians a second.
		car:Drive(1.5, 60)

		expect(car:GetHeading()).toBeLessThan(-25)
	end)

	it.each({ { surface = "PackedSnow" }, { surface = "FreshSnow" }, { surface = "Ice" } })(
		"keeps the car from spinning at full throttle and full steering on $surface",
		function(row: { surface: string })
			local car = TestCar.new({
				Surface = SURFACES[row.surface],
				Tyre = "Winter",
				Speed = 40,
				Settings = ALL_HELP,
			})
			car.Controls.Throttle = 1
			car.Controls.Steer = 1

			expect(getMostSlide(car, 4)).toBeLessThan(25)
		end
	)
end)
