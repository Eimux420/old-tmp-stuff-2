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

	it("lets a car drive whose engine nobody tells about", function()
		local cold, plain = Instance.new("Model"), Instance.new("Model")
		VehicleSharedService:SetEngineReader(function(model: Model): boolean?
			return if model == cold then false else nil
		end)

		expect(VehicleSharedService:IsEngineRunning(cold)).toBe(false)
		expect(VehicleSharedService:IsEngineRunning(plain)).toBe(true)
	end)
end)
