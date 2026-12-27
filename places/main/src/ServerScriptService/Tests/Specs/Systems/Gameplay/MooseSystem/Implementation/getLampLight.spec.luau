--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)
const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)
const getLampLight = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/Implementation/getLampLight"
)

-- Far from everything else that a spec puts out
const PLACE = Vector3.new(9000, 50, 9000)
const NIGHT, NOON = 1, 12

local function setHour(hour: number)
	local midnight = workspace:GetServerTimeNow() - ClockRules.secondsBetween(0, hour)
	workspace:SetAttribute(ClockSharedService.ZeroAttribute, midnight)
end

local function getShare(): number
	local share = getLampLight(PLACE)
	return share
end

describe("getLampLight", function()
	local cars: { Model } = {}

	local function addCar(studsAway: number): Model
		local car = Instance.new("Model")
		car.WorldPivot = CFrame.lookAt(PLACE + Vector3.new(0, 0, studsAway), PLACE)
		car:AddTag(VehicleSharedService.Tag)
		car:SetAttribute("Lights", true)
		car.Parent = workspace
		table.insert(cars, car)
		return car
	end

	beforeEach(function()
		setHour(NIGHT)
	end)

	afterEach(function()
		for _, car in cars do
			car:Destroy()
		end
		cars = {}
		workspace:SetAttribute(ClockSharedService.ZeroAttribute, nil)
	end)

	it("is there at night while a car has its headlights on", function()
		expect(getShare()).toBe(0)
		local car = addCar(100)
		expect(getShare()).toBeCloseTo(1, 3)
		car:SetAttribute("Lights", false)
		expect(getShare()).toBe(0)
	end)

	it("comes from the car that shows the place best", function()
		addCar(250)
		local alone = getShare()
		local near = addCar(200)
		addCar(300)
		local share, from = getLampLight(PLACE)
		expect(share).toBeGreaterThan(alone)
		expect(share).toBeLessThan(1)
		expect((from - near:GetPivot().Position).Magnitude).toBeLessThan(0.01)
	end)

	it("is nothing by day", function()
		setHour(NOON)
		addCar(100)
		expect(getShare()).toBe(0)
	end)
end)
