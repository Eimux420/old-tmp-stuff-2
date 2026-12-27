--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HandWay = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/HandWay"
)

const WHEEL = CFrame.new(0, 0, 0)
const KEY = CFrame.new(1, 0, 0)
const KNOB = CFrame.new(1, 1, 0)

local way: HandWay.HandWay

-- A thing to hold. Where it is doesn't matter to the way.
local function newThing(): HandWay.Thing
	return { Motor = Instance.new("Motor6D"), Out = 0.1, Roll = 0 }
end

beforeEach(function()
	way = HandWay.new()
	way:Go(WHEEL, 0)
end)

describe("the way of a hand", function()
	it("starts on the wheel, and goes along with it at once", function()
		expect(way:IsOnWheel()).toBe(true)
		expect(way:Go(KNOB, 0.01):FuzzyEq(KNOB, 1e-4)).toBe(true)
	end)

	it("takes a moment to a thing, and is quicker at first", function()
		way:Reach(newThing())
		expect(way:Go(KEY, 0).X).toBeCloseTo(0)
		expect(way:IsOnWheel()).toBe(false)

		local half = way:Go(KEY, 0.08).X
		expect(half).toBeGreaterThan(0.6)
		expect(half).toBeLessThan(0.95)

		expect(way:Go(KEY, 0.1):FuzzyEq(KEY, 1e-4)).toBe(true)
	end)

	it("goes on from where it is to the next thing", function()
		way:Reach(newThing())
		local there = way:Go(KEY, 0.05)
		way:Reach(newThing())

		expect(way:Go(KNOB, 0):FuzzyEq(there, 1e-4)).toBe(true)
		expect(way:Go(KNOB, 1):FuzzyEq(KNOB, 1e-4)).toBe(true)
	end)

	it("doesn't start again for the thing that it goes to already", function()
		local thing = newThing()
		way:Reach(thing)
		way:Go(KEY, 1)
		way:Reach(thing)

		expect(way:Go(KEY, 0):FuzzyEq(KEY, 1e-4)).toBe(true)
	end)

	it("is on the wheel again only once it is back", function()
		way:Reach(newThing())
		way:Go(KEY, 1)
		way:Reach(nil)
		way:Go(WHEEL, 0.05)
		expect(way:IsOnWheel()).toBe(false)

		way:Go(WHEEL, 1)
		expect(way:IsOnWheel()).toBe(true)
	end)
end)

describe("HandWay.placeOf", function()
	it("goes along with a thing that slides out to the driver", function()
		local thing = newThing()
		-- Towards +X, as the way to the driver is along the motor's +Z
		thing.Motor.C0 = CFrame.new(5, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
		expect(HandWay.placeOf(thing, 0):FuzzyEq(Vector3.new(5.1, 0, 0), 1e-4)).toBe(true)

		thing.Motor.Transform = CFrame.new(0, 0, 0.3)
		expect(HandWay.placeOf(thing, 0.2):FuzzyEq(Vector3.new(5.6, 0, 0), 1e-4)).toBe(true)
	end)
end)
