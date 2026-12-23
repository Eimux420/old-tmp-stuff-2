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

	it("glows for three seconds when a player gets warm, and not for a whole drive", function()
		local glowsNow = FrostRules.newGlow()
		expect(glowsNow(-9, 100)).toBe(false)
		expect(glowsNow(14, 101)).toBe(false)
		expect(glowsNow(15, 102)).toBe(true)
		expect(glowsNow(40, 104.9)).toBe(true)
		expect(glowsNow(40, 105)).toBe(false)
		expect(glowsNow(40, 300)).toBe(false)
		-- A little less warmth in between is no reason to start again.
		expect(glowsNow(10, 301)).toBe(false)
		expect(glowsNow(20, 302)).toBe(false)
	end)

	it("glows again after the cold", function()
		local glowsNow = FrostRules.newGlow()
		glowsNow(20, 0)
		glowsNow(-5, 10)
		expect(glowsNow(20, 20)).toBe(true)
	end)
end)
