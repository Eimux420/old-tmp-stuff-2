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

const ALL_ON: DrivingAssists.Settings = {
	Steering = "Strong",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}

local function withAssists(changes: { [string]: any }): DrivingAssists.Settings
	local settings: any = table.clone(DrivingAssists.AllOff)
	for key, value in changes do
		settings[key] = value
	end
	return settings
end

-- A road that goes some degrees to the right of where a new car points.
local function getRoad(degrees: number): Vector3
	return Vector3.new(math.sin(math.rad(degrees)), 0, -math.cos(math.rad(degrees)))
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
			Surface = "DryAsphalt",
			Tyre = "Winter",
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})

		car.Controls.Throttle = 1
		car:Drive(20, 60)
		expect(car.State.Engine.Gear).toBe(4)

		car.Controls.Throttle = 0
		car.Controls.Brake = 0.4
		car:Drive(1, 60, function() end)
		while car:GetSpeed() > 12 do
			car:Drive(0.1, 60)
		end
		expect(car.State.Engine.Gear).toBe(1)
	end)

	it("backs up when the brake stays down after a stop, until the throttle", function()
		local car = TestCar.new({
			Surface = "PackedSnow",
			Tyre = "Winter",
			Speed = 20,
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})

		car.Controls.Brake = 1
		car:Drive(5, 60)
		expect(car:GetSpeed()).toBeLessThan(-5)

		car.Controls.Brake = 0
		car.Controls.Throttle = 1
		car:Drive(5, 60)
		expect(car:GetSpeed()).toBeGreaterThan(5)
	end)

	it.each({ { name = "a forward gear", gear = 1 }, { name = "reverse", gear = -1 } })(
		"holds a car on a slope with the brake while its engine is off, from $name",
		function(row: { name: string, gear: number })
			local car = TestCar.new({
				Surface = "PackedSnow",
				Tyre = "Winter",
				Slope = 0.1,
				Gear = row.gear,
				Settings = withAssists({ HasAutomaticGearbox = true }),
			})
			car.IsEngineRunning = false
			car.Controls.Brake = 1

			car:Drive(5, 60)

			expect(math.abs(car:GetSpeed())).toBeLessThan(0.5)
			expect(car.State.Engine.Gear).toBe(1)
		end
	)

	it("keeps a car where it stands on a slope while no pedal is pressed", function()
		local car = TestCar.new({
			Surface = "PackedSnow",
			Tyre = "Winter",
			Slope = 0.1,
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})

		car:Drive(10, 60)
		expect(math.abs(car:GetSpeed())).toBeLessThan(0.1)

		car.Controls.Throttle = 1
		car:Drive(5, 60)
		expect(car:GetSpeed()).toBeGreaterThan(3)
	end)

	it("brakes a car that rolls back down a slope before it backs up", function()
		local car = TestCar.new({
			Surface = "PackedSnow",
			Tyre = "Winter",
			Slope = 0.1,
			Speed = -10,
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})
		car.Controls.Brake = 1

		local slowest = math.huge
		car:Drive(2, 60, function()
			slowest = math.min(slowest, math.abs(car:GetSpeed()))
		end)

		expect(slowest).toBeLessThan(2)
	end)

	it("stops a car soon that backs up once the driver lets go of the brake", function()
		local car = TestCar.new({
			Surface = "PackedSnow",
			Tyre = "Winter",
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})
		car.Controls.Brake = 1
		car:Drive(5, 60)
		expect(car.State.Engine.Gear).toBe(-1)
		expect(car:GetSpeed()).toBeLessThan(-10)

		car.Controls.Brake = 0
		car:Drive(5, 60)

		expect(math.abs(car:GetSpeed())).toBeLessThan(1)
	end)

	it("keeps the wheels turning on ice while a car in reverse stops by itself", function()
		local car = TestCar.new({
			Surface = "Ice",
			Tyre = "Winter",
			Speed = -20,
			Gear = -1,
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})

		local locked, steps = 0, 0
		car:Drive(1.5, 60, function()
			steps += 1
			for _, wheel in car.State.Wheels do
				locked += if math.abs(wheel.Slip) > 0.9 then 1 / 4 else 0
			end
		end)

		expect(car:GetSpeed()).toBeGreaterThan(-15)
		expect(locked / steps).toBeLessThan(0.1)
	end)

	it("lets a car that goes forward roll on when the driver lets go of the gas", function()
		local car = TestCar.new({
			Surface = "PackedSnow",
			Tyre = "Winter",
			Speed = 40,
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})

		car:Drive(1, 60)

		expect(car.State.Assists.Brake).toBe(0)
	end)

	-- The brakes hold on this slope, with 0.18 of grip on all four wheels. The
	-- engine can't: it only turns the rear ones.
	it("keeps braking when reverse gear can't hold the car on an icy slope", function()
		local car = TestCar.new({
			Surface = "Ice",
			Tyre = "Winter",
			Slope = -0.1,
			Speed = 10,
			Settings = withAssists({ HasAutomaticGearbox = true }),
		})
		car.Controls.Brake = 1

		car:Drive(15, 60)

		expect(car:GetSpeed()).toBeLessThan(3)
	end)

	it("leaves the gears to the driver when the automatic gearbox is off", function()
		local car = TestCar.new({ Surface = "PackedSnow", Tyre = "Winter", Speed = 20 })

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
				Surface = "Ice",
				Tyre = "Winter",
				Settings = withAssists({ HasGripHelper = hasGripHelper }),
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
				Surface = "PackedSnow",
				Tyre = "Winter",
				Speed = 60,
				Settings = withAssists({ Steering = "Light", HasBrakeHelper = hasBrakeHelper }),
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
				Surface = "PackedSnow",
				Tyre = "Winter",
				Speed = -30,
				Gear = -1,
				Settings = withAssists({
					Steering = "Light",
					HasAutomaticGearbox = true,
					HasBrakeHelper = hasBrakeHelper,
				}),
			})
			car.Controls.Steer = 1
			-- In reverse the brake pedal drives, and the throttle brakes.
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
				Surface = row.surface,
				Tyre = row.tyre,
				Speed = -30,
				Gear = -1,
				Settings = ALL_ON,
			})
			car.Controls.Brake = 1
			car.Controls.Steer = 1

			expect(getMostSlide(car, 3)).toBeLessThan(25)
			expect(car:GetSpeed()).toBeLessThan(-20)
		end
	)

	it("still turns tightly while it backs up at walking pace", function()
		local car = TestCar.new({
			Surface = "PackedSnow",
			Tyre = "Winter",
			Speed = -6,
			Gear = -1,
			Settings = ALL_ON,
		})
		-- In reverse the brake is the gas. Without it the car would stop.
		car.Controls.Brake = 0.1
		car.Controls.Steer = 1

		-- A car this long turns at 6 km/h with its wheels at 35 degrees by
		-- 1.67 / 2.4 × tan(35°) = 0.49 radians a second.
		car:Drive(1.5, 60)

		expect(car:GetHeading()).toBeLessThan(-25)
	end)

	it.each({ { turn = 20 }, { turn = 45 } })(
		"turns the car back along a road $turn degrees away once the driver lets go",
		function(row: { turn: number })
			local car = TestCar.new({
				Surface = "DryAsphalt",
				Tyre = "Winter",
				Speed = 40,
				Road = getRoad(row.turn),
				Settings = ALL_ON,
			})

			car:Drive(5, 60)

			expect(math.abs(car:GetHeading() - row.turn)).toBeLessThan(2)
		end
	)

	it("lets the car drive straight across a road", function()
		local car = TestCar.new({
			Surface = "DryAsphalt",
			Tyre = "Winter",
			Speed = 40,
			Road = getRoad(60),
			Settings = ALL_ON,
		})

		car:Drive(5, 60)

		expect(math.abs(car:GetHeading())).toBeLessThan(1)
	end)

	it.each({ { surface = "PackedSnow" }, { surface = "FreshSnow" }, { surface = "Ice" } })(
		"keeps the car from spinning at full throttle and full steering on $surface",
		function(row: { surface: string })
			local car = TestCar.new({
				Surface = row.surface,
				Tyre = "Winter",
				Speed = 40,
				Settings = ALL_ON,
			})
			car.Controls.Throttle = 1
			car.Controls.Steer = 1

			expect(getMostSlide(car, 4)).toBeLessThan(25)
		end
	)

	it.each({
		{ surface = "Slush" },
		{ surface = "PackedSnow" },
		{ surface = "FreshSnow" },
		{ surface = "Ice" },
	})(
		"keeps the car from spinning on $surface with only the grip helper",
		function(row: { surface: string })
			local car = TestCar.new({
				Surface = row.surface,
				Tyre = "Winter",
				Speed = 40,
				Gear = 2,
				Settings = withAssists({ HasGripHelper = true }),
			})
			car.Controls.Throttle = 1
			car.Controls.Steer = 1

			expect(getMostSlide(car, 4)).toBeLessThan(30)
		end
	)
end)
