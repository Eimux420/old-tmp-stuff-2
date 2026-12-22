--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

describe("deepCopy", function()
	it("copies the tables inside a table too", function()
		local original = { name = "Kettu", wheels = { { bar = 2 }, { bar = 1.8 } } }

		local copy = deepCopy(original)
		copy.wheels[2].bar = 0

		expect(copy.name).toBe("Kettu")
		expect(copy.wheels[1]).toEqual({ bar = 2 })
		expect(original.wheels[2].bar).toBe(1.8)
	end)

	it("gives back anything else as it is", function()
		expect(deepCopy(12.5)).toBe(12.5)
		expect(deepCopy("8880")).toBe("8880")
		expect(deepCopy(nil)).toBeNil()
	end)
end)
