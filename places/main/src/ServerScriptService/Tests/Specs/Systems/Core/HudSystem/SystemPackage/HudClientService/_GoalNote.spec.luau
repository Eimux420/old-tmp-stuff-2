--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GoalNote = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_GoalNote"
)

describe("scaleIn", function()
	it("should be as drawn on a phone with room for it", function()
		expect(GoalNote.scaleIn(300, true, 1)).toBe(1)
	end)

	it("should shrink where the bar has less room", function()
		expect(GoalNote.scaleIn(150, true, 1)).toBeCloseTo(0.75)
	end)

	it("should be larger on a PC, and grow with its screen", function()
		expect(GoalNote.scaleIn(1200, false, 1)).toBeGreaterThan(1)
		expect(GoalNote.scaleIn(2400, false, 2)).toBe(2 * GoalNote.scaleIn(1200, false, 1))
	end)
end)
