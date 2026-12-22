--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ServerCar = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ServerCar"
)

type Car = ServerCar.ServerCar

-- Specs can't make real players, and nothing here asks them for anything.
const anna = (Instance.new("Folder") :: Instance) :: Player
const ben = (Instance.new("Folder") :: Instance) :: Player

local function newCar(driver: Player?, towCar: Car?, heldSeconds: number?): Car
	return ({ Driver = driver, TowCar = towCar, HeldSeconds = heldSeconds or 0 } :: any) :: Car
end

describe("getOwner", function()
	it("gives a car to its driver", function()
		expect(ServerCar.getOwner(newCar(anna))).toBe(anna)
	end)

	it("gives a car that nobody drives to the server", function()
		expect(ServerCar.getOwner(newCar(nil))).toBe(nil)
	end)

	it("gives every car on a tow rope to the driver in front", function()
		local front = newCar(anna)
		local middle = newCar(nil, front)
		local last = newCar(ben, middle)

		expect(ServerCar.getOwner(middle)).toBe(anna)
		expect(ServerCar.getOwner(last)).toBe(anna)
	end)

	it("gives a towed car to the server when nobody drives in front", function()
		expect(ServerCar.getOwner(newCar(ben, newCar(nil)))).toBe(nil)
	end)

	it("leaves every car on the rope to the server while it holds the front one", function()
		local front = newCar(anna, nil, 0.5)

		expect(ServerCar.getOwner(front)).toBe(nil)
		expect(ServerCar.getOwner(newCar(ben, front))).toBe(nil)
	end)
end)

describe("getFront", function()
	it("finds the car that pulls all the others", function()
		local front = newCar(anna)

		expect(ServerCar.getFront(newCar(nil, newCar(nil, front)))).toBe(front)
		expect(ServerCar.getFront(front)).toBe(front)
	end)
end)
