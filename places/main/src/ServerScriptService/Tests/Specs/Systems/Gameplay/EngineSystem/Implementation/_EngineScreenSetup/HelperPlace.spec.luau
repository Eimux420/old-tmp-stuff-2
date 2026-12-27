--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HelperPlace = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineScreenSetup/HelperPlace"
)

-- Where _WarningView of HudSystem puts a warning in a car, in parts of the height
const WARNING = 0.33
-- Below Roblox's own bar, on a phone of 568 x 320
const SMALLEST_HEIGHT = 262

describe("the place of the start helper", function()
	it("is at the top on phones and in low windows", function()
		expect(HelperPlace.isAtTop(true, SMALLEST_HEIGHT)).toBe(true)
		expect(HelperPlace.isAtTop(false, 600)).toBe(true)
		expect(HelperPlace.isAtTop(false, 762)).toBe(false)
	end)

	it("ends above a warning on the smallest phone", function()
		local bottom = HelperPlace.Top
			+ HelperPlace.PhoneStrip
			+ HelperPlace.PhoneEdges
			+ HelperPlace.PhoneGap
			+ HelperPlace.PhoneWords
		expect(bottom).toBeLessThanOrEqual(WARNING * SMALLEST_HEIGHT)
	end)

	it("leaves only the way out beside it on the smallest phone with a notch", function()
		expect(HelperPlace.isRowShort(true, 473)).toBe(true)
		expect(HelperPlace.isRowShort(true, 568)).toBe(false)
		expect(HelperPlace.isRowShort(false, 500)).toBe(false)
	end)

	it("has one word for each strip where two don't fit beside the buttons", function()
		expect(HelperPlace.isCompact(true, 568, true)).toBe(true)
		expect(HelperPlace.isCompact(true, 705, true)).toBe(false)
		expect(HelperPlace.isCompact(true, 740, false)).toBe(true)
		expect(HelperPlace.isCompact(false, 740, false)).toBe(false)
	end)
end)
