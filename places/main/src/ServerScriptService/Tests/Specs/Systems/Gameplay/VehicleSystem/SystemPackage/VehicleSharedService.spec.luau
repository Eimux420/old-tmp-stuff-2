--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)
const buildStandInValko = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInValko"
)

-- Somewhere in the world, turned and on a slope
const PLACE = CFrame.new(40, 100, -20) * CFrame.Angles(0.3, 2, 0)

local function getEyePoint(car: Model, seat: string): Vector3
	return VehicleSharedService:GetEyePoint(
		car,
		car:FindFirstChild(seat) :: Seat,
		VehicleCatalog.Kettu
	)
end

describe("VehicleSharedService", function()
	it("gives the driver the eye point of the vehicle", function()
		local car = buildStandInKettu()
		car:PivotTo(PLACE)

		local eyes = getEyePoint(car, "DriverSeat")

		expect((eyes - VehicleCatalog.Kettu.EyePoint).Magnitude).toBeLessThan(0.001)
	end)

	it.each({
		{ Seat = "PassengerSeat" },
		{ Seat = "RearSeatLeft" },
		{ Seat = "RearSeatRight" },
	})("lets somebody in the $Seat look out over their own seat", function(row)
		local car = buildStandInKettu()
		car:PivotTo(PLACE)
		local function fromSeat(seat: string): Vector3
			local eyes = car:GetPivot() * getEyePoint(car, seat)
			return (car:FindFirstChild(seat) :: Seat).CFrame:PointToObjectSpace(eyes)
		end

		local away = fromSeat(row.Seat) - fromSeat("DriverSeat")

		expect(away.Magnitude).toBeLessThan(0.001)
	end)

	it("keeps the eyes of the van's rider over the box, behind the front seats", function()
		local van = buildStandInValko()
		local function eyesIn(name: string): (Vector3, Vector3)
			local seat = van:FindFirstChild(name) :: Seat
			local eyes = VehicleSharedService:GetEyePoint(van, seat, VehicleCatalog.Valko)
			return eyes, eyes - seat.Position
		end

		local rider, fromBox = eyesIn("CargoSeat")
		local driver, fromSeat = eyesIn("DriverSeat")
		local _, fromBench = eyesIn("PassengerSeat")

		expect(math.abs(fromBox.X)).toBeLessThan(0.1)
		expect(math.abs(fromBox.Z)).toBeLessThan(0.6)
		expect(rider.Z - driver.Z).toBeGreaterThan(3)
		expect((fromBench - fromSeat).Magnitude).toBeLessThan(0.001)
	end)

	it("guesses a slow engine at its idle, and more with gas", function()
		local valko = VehicleCatalog.Valko
		expect(VehicleSharedService:GuessRpm(valko, 0, 0)).toBe(valko.Engine.IdleRpm)
		expect(VehicleSharedService:GuessRpm(valko, 0, 1)).toBe(valko.Engine.LaunchRpm)
	end)

	it("guesses a higher gear as the car gets faster, and never revs past the limit", function()
		local valko = VehicleCatalog.Valko
		local fell = 0
		local before = 0
		for speed = 1, valko.TopSpeed do
			local rpm = VehicleSharedService:GuessRpm(valko, speed, 0)
			expect(rpm).toBeLessThan(valko.Engine.LimitRpm)
			if rpm < before then
				fell += 1
			end
			before = rpm
		end
		-- Four gears change up three times.
		expect(fell).toBe(3)
	end)

	it("lets a car drive whose engine nobody tells about", function()
		local cold, plain = Instance.new("Model"), Instance.new("Model")
		VehicleSharedService:SetEngineReader(function(model: Model): boolean?
			return if model == cold then false else nil
		end)

		expect(VehicleSharedService:IsEngineRunning(cold)).toBe(false)
		expect(VehicleSharedService:IsEngineRunning(plain)).toBe(true)
	end)
end)
