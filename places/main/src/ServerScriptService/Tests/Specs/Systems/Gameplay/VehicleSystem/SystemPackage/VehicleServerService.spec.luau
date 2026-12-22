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
end)
