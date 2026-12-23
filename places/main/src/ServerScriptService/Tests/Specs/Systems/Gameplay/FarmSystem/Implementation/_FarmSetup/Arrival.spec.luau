--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)

-- Up in the air, away from everything the open place holds
const FRAME = CFrame.new(-6000, 900, 4000) * CFrame.Angles(0, math.rad(90), 0)
const VAN = "a.1"

describe("The van's place at the gate", function()
	local cars: { Model }
	local arrival: any

	beforeEach(function()
		cars = {}
		jest.resetModules()
		local vehicles: any = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
		)
		vehicles.GetCars = function()
			return cars
		end
		arrival = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/Arrival"
		)
	end)

	afterEach(function()
		for _, car in cars do
			car:Destroy()
		end
	end)

	local function park(uid: string, place: CFrame)
		local car = Instance.new("Model")
		car:SetAttribute("Uid", uid)
		local body = Instance.new("Part")
		body.Size = Vector3.new(7, 7, 18)
		body.Anchored = true
		body.CFrame = FRAME * place * CFrame.new(0, 4, 0)
		body.Parent = car
		car.PrimaryPart = body
		car.Parent = workspace
		table.insert(cars, car)
	end

	local function numberOf(place: CFrame): number?
		for number, wanted in FarmLayout.VanPlaces do
			if (place.Position - (FRAME * wanted).Position).Magnitude < 0.01 then
				return number
			end
		end
		return nil
	end

	it("is the usual one while no other car stands there", function()
		expect(numberOf(arrival.findVanPlace(FRAME, VAN))).toBe(1)
		-- The van itself may stand there already.
		park(VAN, FarmLayout.Van)
		expect(numberOf(arrival.findVanPlace(FRAME, VAN))).toBe(1)
	end)

	it("is farther in when a friend's van stands there", function()
		park("b.1", FarmLayout.Van * CFrame.Angles(0, math.rad(30), 0))
		expect(numberOf(arrival.findVanPlace(FRAME, VAN))).toBe(2)
	end)

	it("goes past a van that stands across two of them", function()
		park("b.1", FarmLayout.Van * CFrame.new(0, 0, -12))
		expect(numberOf(arrival.findVanPlace(FRAME, VAN))).toBe(3)
	end)
end)
