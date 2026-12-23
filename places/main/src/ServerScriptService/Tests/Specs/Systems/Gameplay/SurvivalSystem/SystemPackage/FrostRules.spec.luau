--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FrostRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/FrostRules"
)

describe("FrostRules", function()
	it("has no frost on the screen from 50% up, and most when the bar is empty", function()
		expect(FrostRules.frost(100)).toBe(0)
		expect(FrostRules.frost(50)).toBe(0)
		expect(FrostRules.frost(0)).toBe(1)
	end)

	it("creeps in without a jump, and thicker at every stage", function()
		local before = 0
		for warmth = 49, 0, -1 do
			local now = FrostRules.frost(warmth)
			expect(now).toBeGreaterThan(before)
			expect(now - before).toBeLessThan(0.05)
			before = now
		end
	end)

	it("shows one to three arrows, up or down", function()
		local arrows = {}
		for _, change in { 0, 0.4, 4, 5, 14, 16, 80, -4, -12, -31 } do
			table.insert(arrows, FrostRules.arrows(change))
		end
		expect(arrows).toEqual({ 0, 0, 1, 2, 2, 3, 3, -1, -2, -3 })
	end)

	it("says the time left once the bar is low and falls", function()
		expect(FrostRules.timeLeft(24, -12)).toBe("2 min")
		expect(FrostRules.timeLeft(10, -12)).toBe("50 s")
		expect(FrostRules.timeLeft(24, 12)).toBeNil()
		expect(FrostRules.timeLeft(26, -12)).toBeNil()
	end)
end)
