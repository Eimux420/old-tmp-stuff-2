--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CarState = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarState"
)
const TestCar = require("@game/ServerScriptService/Tests/Specs/Shared/Sim/TestCar")

-- Weaves over packed snow with every assist on, shifts, brakes and drives off
-- again.
local function drive(afterStep: (car: TestCar.TestCar) -> ()): TestCar.TestCar
	local car = TestCar.new({
		Surface = "PackedSnow",
		Tyre = "Winter",
		Speed = 40,
		Settings = {
			Steering = "Light",
			HasAutomaticGearbox = true,
			HasGripHelper = true,
			HasBrakeHelper = true,
		},
	})
	for turn = 1, 6 do
		car.Controls.Throttle = if turn % 3 == 0 then 0 else 1
		car.Controls.Brake = if turn % 3 == 0 then 1 else 0
		car.Controls.Steer = if turn % 2 == 0 then 1 else -1
		for _ = 1, 60 do
			car:Step(1 / 60)
			afterStep(car)
		end
	end
	return car
end

describe("CarState", function()
	it("keeps all that a car needs to drive on the same way", function()
		local model = Instance.new("Model")
		local kept = drive(function() end)

		local loaded = drive(function(car: TestCar.TestCar)
			CarState.save(model, car.State)
			local state = CarState.load(model)
			assert(state, "The state was just saved")
			car.State = state
		end)

		-- The car has come about 60 m, and attributes keep 7 digits.
		expect((loaded.Position - kept.Position).Magnitude).toBeLessThan(0.05)
		expect(math.abs(loaded:GetSpeed() - kept:GetSpeed())).toBeLessThan(0.05)
		expect(loaded.State.Engine.Gear).toBe(kept.State.Engine.Gear)
	end)

	it("knows nothing about a car that was never saved", function()
		expect(CarState.load(Instance.new("Model"))).toBe(nil)
	end)
end)
