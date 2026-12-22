--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const toBase36 = require("@game/ServerScriptService/Modules/Utilities/toBase36")

describe("toBase36", function()
	it("writes a number with digits and letters", function()
		expect(toBase36(0)).toBe("0")
		expect(toBase36(9)).toBe("9")
		expect(toBase36(10)).toBe("a")
		expect(toBase36(35)).toBe("z")
		expect(toBase36(36)).toBe("10")
		expect(toBase36(26_001)).toBe("k29")
	end)

	it("writes the largest user id there can be", function()
		expect(toBase36(2 ^ 53 - 1)).toBe("2gosa7pa2gv")
	end)

	it("turns down what is no whole number from 0 up", function()
		for _, number in { -1, 1.5, 0 / 0, math.huge } do
			expect(function()
				toBase36(number)
			end).toThrow("whole number")
		end
	end)
end)
