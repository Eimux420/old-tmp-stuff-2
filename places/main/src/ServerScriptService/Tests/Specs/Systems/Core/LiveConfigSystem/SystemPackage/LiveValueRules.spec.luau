--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LiveValueRules = require(
	"@game/ServerScriptService/Modules/Systems/Core/LiveConfigSystem/SystemPackage/LiveValueRules"
)
const LiveValues = require("@game/ServerScriptService/Modules/Shared/Data/LiveValues")

const COLD: LiveValues.LiveValue = { Default = 100, Least = 0, Most = 300, Meaning = "" }
const SWITCH: LiveValues.LiveValue = { Default = true, Meaning = "" }

describe("LiveValueRules", function()
	it("takes what the page says", function()
		expect((LiveValueRules.read(COLD, 50))).toBe(50)
		expect((LiveValueRules.read(COLD, 0))).toBe(0)
		expect((LiveValueRules.read(SWITCH, false))).toBe(false)
	end)

	it("takes the usual value for one that is not on the page, without a word", function()
		local value, problem = LiveValueRules.read(COLD, nil)
		expect(value).toBe(100)
		expect(problem).toBeNil()
	end)

	it("takes the usual value for a typing mistake, and says so", function()
		for _, wrong in { "50" :: any, true, -1, 301, 0 / 0, math.huge } do
			local value, problem = LiveValueRules.read(COLD, wrong)
			expect(value).toBe(100)
			expect(problem).never.toBeNil()
		end
		for _, wrong in { "false" :: any, 0 } do
			local value, problem = LiveValueRules.read(SWITCH, wrong)
			expect(value).toBe(true)
			expect(problem).never.toBeNil()
		end
	end)

	it("has usual values that it would take itself", function()
		for _, value in LiveValues do
			local _, problem = LiveValueRules.read(value, value.Default)
			expect(problem).toBeNil()
		end
	end)
end)
