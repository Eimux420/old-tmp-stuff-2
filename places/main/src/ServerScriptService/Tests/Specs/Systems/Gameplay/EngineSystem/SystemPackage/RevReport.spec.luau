--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RevReport = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/RevReport"
)

describe("RevReport", function()
	it("sends the first number, a new one, and the same one now and then", function()
		local last = { Rpm = 2000, At = 10 }

		expect(RevReport.isDue(nil, 2000, 10)).toBe(true)
		expect(RevReport.isDue(last, 2010, 10.1)).toBe(false)
		expect(RevReport.isDue(last, 2100, 10.1)).toBe(true)
		expect(RevReport.isDue(last, 1900, 10.1)).toBe(true)
		expect(RevReport.isDue(last, 2000, 10.5)).toBe(true)
	end)

	it("counts for a while, and then no more", function()
		local report = { Rpm = 3000, At = 10 }

		expect(RevReport.read(report, 11)).toBe(3000)
		expect(RevReport.read(report, 12)).toBeNil()
		expect(RevReport.read(nil, 12)).toBeNil()
	end)

	it("lives longer than two reports that get lost", function()
		local repeated = 0.5
		expect(RevReport.read({ Rpm = 1, At = 0 }, 2 * repeated + 0.1)).toBe(1)
	end)
end)
