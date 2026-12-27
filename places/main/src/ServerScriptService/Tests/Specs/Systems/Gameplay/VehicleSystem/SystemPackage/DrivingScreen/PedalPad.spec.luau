--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PedalPad = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/PedalPad"
)
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

-- The controls' height on the smallest phone, below Roblox's own bar
const SMALLEST = 262

describe("PedalPad.widthFor", function()
	it("should be the full width where the dials have room", function()
		expect(PedalPad.widthFor(Vector2.new(568, 320), SMALLEST)).toBe(PedalPad.Size.X)
		expect(PedalPad.widthFor(Vector2.new(844, 390), 332)).toBe(PedalPad.Size.X)
		expect(PedalPad.widthFor(Vector2.new(1920, 1080), 460)).toBe(PedalPad.Size.X)
	end)

	it("should leave the dials free on the smallest phone with a notch", function()
		const width = SMALLEST * PedalPad.widthFor(Vector2.new(473, 298), SMALLEST)
		-- What the van's three dials take there, from one side to the other
		const dials = 193
		expect(473 - 2 * (width + PedalPad.Edge.X)).toBeGreaterThanOrEqual(dials)
		expect(width * PedalPad.HalfWidth).toBeGreaterThan(Theme.Finger)
	end)

	it("should never be too narrow for a finger", function()
		const width = 460 * PedalPad.widthFor(Vector2.new(390, 844), 460)
		expect(width * PedalPad.HalfWidth).toBeCloseTo(Theme.Finger)
	end)
end)

describe("PedalPad.press", function()
	it("should be all the way down before the thumb is at the top", function()
		expect(PedalPad.press(0.9)).toBe(1)
		expect(PedalPad.press(0)).toBeGreaterThan(0)
	end)
end)
