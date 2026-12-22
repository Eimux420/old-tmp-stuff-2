--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const getDarkness = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/getDarkness"
)

describe("getDarkness", function()
	it("gets dark in the first second", function()
		expect(getDarkness(-1, nil)).toBe(0)
		expect(getDarkness(0.5, nil)).toBeCloseTo(0.5)
		expect(getDarkness(1, nil)).toBe(1)
	end)

	it("comes back after the dark second when the season was ready early", function()
		expect(getDarkness(2, 1.2)).toBe(1)
		expect(getDarkness(2.5, 1.2)).toBeCloseTo(0.5)
		expect(getDarkness(3, 1.2)).toBe(0)
	end)

	it("stays dark until the season is ready", function()
		expect(getDarkness(6, nil)).toBe(1)
		expect(getDarkness(6, 6)).toBe(1)
		expect(getDarkness(6.5, 6)).toBeCloseTo(0.5)
		expect(getDarkness(7, 6)).toBe(0)
	end)
end)
