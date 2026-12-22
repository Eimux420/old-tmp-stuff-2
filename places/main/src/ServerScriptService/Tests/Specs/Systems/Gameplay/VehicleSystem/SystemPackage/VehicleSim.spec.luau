--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DrivingAssists = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingAssists"
)
const TestCar = require("@game/ServerScriptService/Tests/Specs/Shared/Sim/TestCar")

const ALL_ON: DrivingAssists.Settings = {
	Steering = "Strong",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}

-- Metres that the car takes to stop from 50 km/h on packed snow.
local function getStop(fps: number): number
	local car = TestCar.new({
		Surface = "PackedSnow",
		Tyre = "Winter",
		Speed = 50,
		Settings = ALL_ON,
	})
	car.Controls.Brake = 1
	while car:GetSpeed() > 1 do
		car:Step(1 / fps)
	end
	return car.Position.Magnitude
end

-- The most that the car slides while it weaves at full throttle on ice, in
-- degrees.
local function getWeaveSlide(fps: number): number
	local car = TestCar.new({
		Surface = "Ice",
		Tyre = "Studded",
		Speed = 50,
		Settings = ALL_ON,
	})
	car.Controls.Throttle = 1
	local most = 0
	for turn = 1, 8 do
		car.Controls.Steer = if turn % 2 == 0 then 1 else -1
		car:Drive(2, fps, function()
			most = math.max(most, math.abs(car:GetSlide()))
		end)
	end
	return most
end

describe("VehicleSim", function()
	it.each({ { fps = 30 }, { fps = 15 } })(
		"stops as soon at $fps frames a second as at 60, with every assist on",
		function(row: { fps: number })
			local atSixty = getStop(60)

			expect(math.abs(getStop(row.fps) - atSixty)).toBeLessThan(atSixty * 0.05)
		end
	)

	it.each({ { fps = 60 }, { fps = 30 }, { fps = 15 } })(
		"weaves over ice at full throttle without a spin at $fps frames a second",
		function(row: { fps: number })
			expect(getWeaveSlide(row.fps)).toBeLessThan(45)
		end
	)

	it("shifts one gear for one press, however long the frame is", function()
		local car = TestCar.new({ Surface = "DryAsphalt", Tyre = "Winter", Speed = 30 })
		car.Controls.GearChange = 1

		car:Step(0.1)

		expect(car.State.Assists.Gear).toBe(2)
	end)

	it("changes nothing that goes in, so a frame can be worked out again", function()
		local car = TestCar.new({ Surface = "PackedSnow", Tyre = "Winter", Speed = 50 })
		car.Controls.Throttle = 1
		car.Controls.Steer = 1
		car:Drive(1, 60)
		local state, position, rotation = car.State, car.Position, car.Rotation
		local velocity, spin = car.Velocity, car.Spin

		car:Step(0.1)
		local first = car.Velocity
		car.State, car.Position, car.Rotation = state, position, rotation
		car.Velocity, car.Spin = velocity, spin
		car:Step(0.1)

		expect(car.Velocity).toBe(first)
	end)
end)
