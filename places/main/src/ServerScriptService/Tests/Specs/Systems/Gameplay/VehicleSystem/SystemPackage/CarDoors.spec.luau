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

local block: Part
local left: Motor6D
local right: Motor6D

local function newDoor(name: string, x: number): Motor6D
	local door = Instance.new("Motor6D")
	door.Name = name
	door.C0 = CFrame.new(x, 0, -3)
	door.Parent = block
	return door
end

local function newSeat(door: string?): Seat
	local seat = Instance.new("Seat")
	seat:SetAttribute("SeatDoor", door)
	seat.Parent = block
	return seat
end

beforeEach(function()
	block = Instance.new("Part")
	left, right = newDoor("door_l", -3), newDoor("door_r", 3)
end)

afterEach(function()
	jest.useRealTimers()
	block:Destroy()
end)

describe("CarDoors", function()
	it("finds the door that a seat names", function()
		expect(CarDoors.find(newSeat("door_l"), block)).toBe(left)
		expect(CarDoors.find(newSeat("door_r"), block)).toBe(right)
	end)

	it("finds none for a seat without a door, or on a car whose doors stay shut", function()
		expect(CarDoors.find(newSeat(nil), block)).toBeNil()
		left:Destroy()
		expect(CarDoors.find(newSeat("door_l"), block)).toBeNil()
	end)

	it("swings the rear edge of both doors outwards", function()
		-- From the hinges back to the rear edge of a shut door
		local rear = Vector3.new(0, 0, 3)
		for door, side in { [left] = -1, [right] = 1 } do
			expect(CarDoors.getSwing(door)).toEqual(CFrame.identity)

			door:SetAttribute(CarDoors.OpenAttribute, true)

			local edge = CarDoors.getSwing(door) * rear
			expect(edge.X * side).toBeGreaterThan(2.5)
			-- Not as far as the mirror in front of it
			expect(edge.Z).toBeGreaterThan(0)
			expect(edge.Y).toBeCloseTo(0)
		end
	end)

	it("opens for a while and shuts by itself", function()
		jest.useFakeTimers()
		CarDoors.openFor(left, 1)
		expect(CarDoors.isOpen(left)).toBe(true)
		expect(CarDoors.isOpen(right)).toBe(false)

		jest.advanceTimersByTime(900)
		expect(CarDoors.isOpen(left)).toBe(true)

		jest.advanceTimersByTime(200)
		expect(CarDoors.isOpen(left)).toBe(false)
	end)

	it("never shuts a door that somebody opened again", function()
		jest.useFakeTimers()
		CarDoors.openFor(right, 1)
		jest.advanceTimersByTime(900)
		CarDoors.openFor(right, 1)

		jest.advanceTimersByTime(900)
		expect(CarDoors.isOpen(right)).toBe(true)

		jest.advanceTimersByTime(200)
		expect(CarDoors.isOpen(right)).toBe(false)
	end)
end)
