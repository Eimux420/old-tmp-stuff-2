--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const CarDoors = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarDoors"
)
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

	-- A car whose driver gets in through a door
	local function addCarWithDoor(): (Seat, Motor6D)
		local car = buildStandInKettu()
		local seat = car:FindFirstChild("DriverSeat") :: Seat
		local door = Instance.new("Motor6D")
		door.Name = "door_l"
		door.Parent = car.PrimaryPart
		seat:SetAttribute("SeatDoor", door.Name)
		car:PivotTo(CFrame.new(PLACE))
		car.Parent = folder
		service:HoldCars()
		service:AddCar(car)
		return seat, door
	end

	-- Presses the seat's button for somebody beside it. A table stands in for the
	-- player, as specs cannot make a real one.
	local function getIn(seat: Seat): Humanoid
		const uses = require(
			"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
		)
		local character = Instance.new("Model")
		local body = Instance.new("Part")
		body.Name = "HumanoidRootPart"
		body.Position = seat.Position + Vector3.new(-4, 1, 0)
		body.Parent = character
		character.PrimaryPart = body
		local humanoid = Instance.new("Humanoid")
		humanoid.Parent = character
		character.Parent = folder
		local player = { Character = character } :: any
		uses:Interact(player, seat:GetAttribute("UseId") :: string)
		return humanoid
	end

	it("opens a seat's door before somebody sits down, and again when they get out", function()
		local seat, door = addCarWithDoor()

		local humanoid = getIn(seat)
		expect(CarDoors.isOpen(door)).toBe(true)
		expect(seat.Occupant).toBeNil()

		task.wait(0.5)
		expect(seat.Occupant).toBe(humanoid)
		task.wait(0.4)
		expect(CarDoors.isOpen(door)).toBe(false)

		local hold = seat:FindFirstChild("SeatWeld") :: Instance
		hold:Destroy()
		task.wait(0.2)
		expect(CarDoors.isOpen(door)).toBe(true)
	end)

	it("seats nobody who fell while the door opened", function()
		local seat = addCarWithDoor()

		getIn(seat).Health = 0
		task.wait(0.5)

		expect(seat.Occupant).toBeNil()
	end)

	it("sets a car down at another place, with what is fixed to it", function()
		service:SetModel("Kettu", buildStandInKettu)
		service:Put("Kettu", "home1", CFrame.new(PLACE))
		local car: Model? = nil
		for _, one in service:GetCars() do
			car = if one:GetAttribute("Uid") == "home1" then one else car
		end
		assert(car and car.PrimaryPart, "Put brings a car with this id")
		local load = Instance.new("Part")
		load.Parent = folder
		load.CFrame = car.PrimaryPart.CFrame * CFrame.new(0, 3, 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = car.PrimaryPart, load
		weld.Parent = load

		local home = CFrame.new(PLACE + Vector3.new(0, 0, 200)) * CFrame.Angles(0, 1, 0)
		expect(service:Move("home1", home)).toBe(true)

		local missed = (car:GetPivot().Position - home.Position).Magnitude
		expect(missed).toBeLessThan(0.1)
		local wanted = car.PrimaryPart.CFrame * CFrame.new(0, 3, 0)
		expect((load.Position - wanted.Position).Magnitude).toBeLessThan(0.1)
		service:TakeAway("home1")
	end)

	it("moves no car that it did not put down", function()
		expect(service:Move("nobody", CFrame.new(PLACE))).toBe(false)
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
