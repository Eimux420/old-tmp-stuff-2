--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CarGuard = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarGuard"
)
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

-- A car that a player's device moves, so a guard watches it
local function newGuardedCar(): Car
	local block = Instance.new("Part")
	local model = Instance.new("Model")
	block.Parent = model
	model.PrimaryPart = block
	local car = newCar(anna)
	car.Model = model
	car.Block = block
	car.Guard = CarGuard.new(model:GetPivot(), 30)
	return car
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

-- A car at the origin with this speed, in studs per second
local function newMovingCar(speed: number, isAnchored: boolean?): Car
	local block = Instance.new("Part")
	block.AssemblyLinearVelocity = Vector3.new(speed, 0, 0)
	block.Anchored = isAnchored or false
	local car = newCar(nil)
	car.Block = block
	return car
end

describe("loseDriver", function()
	it("gives the car of a driver who leaves the game to the server", function()
		local car = newCar(anna)

		expect(ServerCar.loseDriver(car, anna)).toBe(true)
		expect(ServerCar.getOwner(car)).toBeNil()
	end)

	it("leaves the car of anybody else alone", function()
		local car = newCar(anna)

		expect(ServerCar.loseDriver(car, ben)).toBe(false)
		expect(ServerCar.getOwner(car)).toBe(anna)
	end)

	it("gives a towed car to the server too when the driver in front leaves", function()
		local front = newCar(anna)
		local towed = newCar(nil, front)
		ServerCar.loseDriver(front, anna)

		expect(ServerCar.getOwner(towed)).toBeNil()
	end)
end)

describe("isComing", function()
	it("says that a car comes to a place close by", function()
		expect(ServerCar.isComing(newMovingCar(5), Vector3.new(20, 0, 0))).toBe(true)
		expect(ServerCar.isComing(newMovingCar(5), Vector3.new(60, 0, 0))).toBe(false)
	end)

	it("sees a fast car from further away", function()
		expect(ServerCar.isComing(newMovingCar(80), Vector3.new(90, 0, 0))).toBe(true)
	end)

	it("leaves out a car that stands, also an anchored one that kept its speed", function()
		expect(ServerCar.isComing(newMovingCar(0), Vector3.new(5, 0, 0))).toBe(false)
		expect(ServerCar.isComing(newMovingCar(20, true), Vector3.new(5, 0, 0))).toBe(false)
	end)
end)

describe("isInOrder", function()
	it("notices a driven car that jumps", function()
		local car = newGuardedCar()

		car.Model:PivotTo(CFrame.new(0, 0, 500))

		expect(ServerCar.isInOrder(car, 0.1)).toBe(false)
	end)

	it("lets the server move a held car anywhere", function()
		local car = newGuardedCar()

		ServerCar.hold(car)
		car.Model:PivotTo(CFrame.new(0, 0, 500))

		expect(ServerCar.isInOrder(car, 0.1)).toBe(true)
	end)
end)

describe("letGo", function()
	it("forgets the guard that knows the car's old place", function()
		local car = newGuardedCar()
		ServerCar.hold(car)
		car.Model:PivotTo(CFrame.new(0, 0, 500))

		ServerCar.letGo(car)

		expect(car.IsHeld).toBe(false)
		expect(car.Guard).toBe(nil)
		expect(car.Block.Anchored).toBe(false)
	end)
end)

describe("getFront", function()
	it("finds the car that pulls all the others", function()
		local front = newCar(anna)

		expect(ServerCar.getFront(newCar(nil, newCar(nil, front)))).toBe(front)
		expect(ServerCar.getFront(front)).toBe(front)
	end)
end)
