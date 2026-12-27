--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WarningPlace = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_WarningPlace"
)

-- What is free on the smallest phone, 568 x 320 with a notch, and the things there
const SMALLEST = Vector2.new(474, 262)
const JUMP, RUN = Rect.new(379, 172, 449, 242), Rect.new(297, 172, 367, 242)
const STICK = Rect.new(33, 172, 101, 240)
const NEEDS = Rect.new(8, 7, 78, 138)
const BAG, VIEW = Rect.new(289, 10, 364, 72), Rect.new(372, 16, 462, 72)
const HANDBRAKE = Rect.new(338, 87, 458, 133)
const GAP = 6

local function onFoot(at: Vector2, size: Vector2, taken: { Rect }): Vector2
	return WarningPlace.find(at, {
		Place = "OnFoot",
		Size = size,
		Screen = SMALLEST,
		Taken = taken,
	})
end

local function inCar(at: Vector2, size: Vector2, taken: { Rect }): Vector2
	return WarningPlace.find(at, {
		Place = "InCar",
		Size = size,
		Screen = SMALLEST,
		Taken = taken,
	})
end

describe("_WarningPlace.find", function()
	const long = Vector2.new(346, 62)
	const normal = Vector2.new(237, 135)

	it("should stay where nothing is in its way", function()
		expect(onFoot(normal, long, {})).toEqual(normal)
		expect(onFoot(normal, long, { Rect.new(150, 0, 350, 52) })).toEqual(normal)
	end)

	it("should go over the button whose press it answers", function()
		const button = Rect.new(259, 94, 459, 147)
		const at = onFoot(normal, long, { button, JUMP, RUN, STICK, BAG, VIEW, NEEDS })
		expect(at.Y).toBe(94 - GAP - 62 / 2)
	end)

	it("should go under a button that is high on the screen", function()
		const at = onFoot(Vector2.new(237, 80), long, { Rect.new(100, 20, 300, 72) })
		expect(at).toEqual(Vector2.new(237, 72 + GAP + 62 / 2))
	end)

	it("should keep off the gauges too when there is room for that", function()
		const small = Vector2.new(200, 40)
		const button = Rect.new(140, 110, 340, 160)
		const at = onFoot(Vector2.new(170, 130), small, { button, JUMP, RUN, STICK, NEEDS })
		expect(at.Y).toBe(110 - GAP - 40 / 2)
		expect(at.X - 100).toBeGreaterThanOrEqual(NEEDS.Max.X + GAP)
	end)

	it("should rather lie on the gauges than on Bag", function()
		const middle = Vector2.new(270, 62)
		const button = Rect.new(100, 94, 300, 147)
		const at = onFoot(normal, middle, { button, JUMP, RUN, STICK, BAG, VIEW, NEEDS })
		expect(at.X + 270 / 2).toBeLessThanOrEqual(BAG.Min.X - GAP)
		expect(at.X - 270 / 2).toBeGreaterThanOrEqual(0)
		expect(at.Y).toBe(94 - GAP - 62 / 2)
	end)

	it("should rather lie on the gauges than on Drop", function()
		-- Right after a jerrycan was bought. Both hands are full, so Jump and Run are gone.
		const words = Vector2.new(266, 64)
		const buy, drop = Rect.new(89, 86, 387, 156), Rect.new(131, 181, 341, 251)
		const at = onFoot(normal, words, { buy, drop, STICK, BAG, VIEW, NEEDS })
		expect(at.Y).toBe(86 - GAP - 64 / 2)
		expect(at.X + 266 / 2).toBeLessThanOrEqual(BAG.Min.X - GAP)
	end)

	it("should end before the handbrake in a car", function()
		const size = Vector2.new(207, 54)
		const at = inCar(Vector2.new(237, 113), size, { HANDBRAKE })
		expect(at).toEqual(Vector2.new(338 - GAP - 207 / 2, 113))
	end)

	it("should never go up or down in a car", function()
		-- It has no room beside the handbrake.
		const size = Vector2.new(400, 54)
		expect(inCar(Vector2.new(237, 113), size, { HANDBRAKE })).toEqual(Vector2.new(237, 113))
	end)
end)
