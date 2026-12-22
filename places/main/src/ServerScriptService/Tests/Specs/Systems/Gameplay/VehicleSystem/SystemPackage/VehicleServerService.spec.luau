--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const TowRope = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/TowRope"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const buildStandInKettu = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/buildStandInKettu"
)

type Service =
	typeof(require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
	))

-- Up in the air, away from everything the open place holds
const PLACE = Vector3.new(4000, 1200, 4000)

local service: Service
local folder: Folder

local function addCar(index: number): Model
	local car = buildStandInKettu()
	car:PivotTo(CFrame.new(PLACE + Vector3.new(0, 0, index * 26)))
	car.Parent = folder
	service:AddCar(car)
	return car
end

describe("VehicleServerService", function()
	beforeEach(function()
		-- The service remembers its cars.
		jest.resetModules()
		service = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
		)
		service:RegisterVehicle("Kettu", VehicleCatalog.Kettu)
		folder = Instance.new("Folder")
		folder.Parent = workspace
	end)

	afterEach(function()
		folder:Destroy()
	end)

	it("lets a towed car go when its tow car is gone", function()
		local front, towed = addCar(1), addCar(2)
		service:Tow(front, towed)
		expect(TowRope.getPull(towed)).never.toBe(nil)

		front:Destroy()
		task.wait()

		expect(TowRope.getPull(towed)).toBe(nil)
		service:Tow(addCar(3), towed)
	end)

	it("ties no second rope to a towed car, and no rope in a circle", function()
		local front, middle, last = addCar(1), addCar(2), addCar(3)
		service:Tow(front, middle)
		service:Tow(middle, last)

		expect(function()
			service:Tow(last, middle)
		end).toThrow("A car hangs on one tow rope at most")
		expect(function()
			service:Tow(last, front)
		end).toThrow("A car can't hang on a car that it pulls")
	end)

	it("pulls one car at most", function()
		local front = addCar(1)
		service:Tow(front, addCar(2))
		local other = addCar(3)

		expect(function()
			service:Tow(front, other)
		end).toThrow("A car pulls one car at most")
	end)

	it("leaves no hooks on the cars once the rope is off", function()
		local front, towed = addCar(1), addCar(2)
		service:Tow(front, towed)

		service:Untie(front)

		expect(front:FindFirstChild("TowHook", true)).toBe(nil)
		expect(towed:FindFirstChild("TowHook", true)).toBe(nil)
	end)

	it("lets nothing wake a held car", function()
		local front, towed = addCar(1), addCar(2)
		service:HoldCars()

		service:Tow(front, towed)

		expect((front.PrimaryPart :: BasePart).Anchored).toBe(true)
		expect((towed.PrimaryPart :: BasePart).Anchored).toBe(true)
	end)

	it("holds a car that comes while the others are held", function()
		addCar(1)
		service:HoldCars()

		local late = addCar(2)
		expect((late.PrimaryPart :: BasePart).Anchored).toBe(true)

		service:LetGoOfCars()
		expect((late.PrimaryPart :: BasePart).Anchored).toBe(false)
	end)

	it("takes a car off the ropes on both of its ends", function()
		local front, middle, last = addCar(1), addCar(2), addCar(3)
		service:Tow(front, middle)
		service:Tow(middle, last)

		service:Untie(middle)

		expect(TowRope.getPull(middle)).toBe(nil)
		expect(TowRope.getPull(last)).toBe(nil)
	end)

	it("hands held cars back at rest, where the server put them", function()
		local car = addCar(1)
		local block = car.PrimaryPart :: BasePart
		block.AssemblyLinearVelocity = Vector3.new(0, 0, 40)
		local place = CFrame.new(PLACE + Vector3.new(300, 0, 0))

		service:HoldCars()
		car:PivotTo(place)
		service:LetGoOfCars()

		expect(block.Anchored).toBe(false)
		expect(block.AssemblyLinearVelocity.Magnitude).toBeCloseTo(0)
		expect((car:GetPivot().Position - place.Position).Magnitude).toBeCloseTo(0)
	end)
end)
