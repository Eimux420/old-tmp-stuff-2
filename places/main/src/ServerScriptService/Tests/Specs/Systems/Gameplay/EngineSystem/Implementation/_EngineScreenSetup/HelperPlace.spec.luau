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
-- What Lights, View and Get out take from the right edge on a touch screen
const THREE_BUTTONS = 204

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

	it("leaves words out of the strips where they don't fit beside the buttons", function()
		expect(HelperPlace.stripsFor(true, 473, true)).toBe("Signs")
		expect(HelperPlace.stripsFor(true, 568, true)).toBe("OneWord")
		expect(HelperPlace.stripsFor(true, 705, true)).toBe("NameAndWord")
		expect(HelperPlace.stripsFor(true, 740, false)).toBe("OneWord")
		expect(HelperPlace.stripsFor(false, 740, false)).toBe("NameAndWord")
	end)

	it("ends before the buttons, however little is free between the notches", function()
		for width = 473, 900 do
			local strips: HelperPlace.Strips = HelperPlace.stripsFor(true, width, true)
			local right = HelperPlace.PhoneLeft
				+ 3 * HelperPlace.PhoneWidths[strips]
				+ 2 * HelperPlace.StripGap
			expect(right).toBeLessThan(width - THREE_BUTTONS)
		end
	end)

	it("has a caption that ends at the screen's edge, and is never a very long line", function()
		expect(HelperPlace.PhoneLeft + HelperPlace.captionWidth(473)).toBe(473 - HelperPlace.Edge)
		expect(HelperPlace.captionWidth(900)).toBe(380)
	end)
end)
