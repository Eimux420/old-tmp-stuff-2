--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackpackLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackLayout"
)

-- What a phone has free under Roblox's bar, less what stays free below
const ON_PHONE = 196

describe("across", function()
	it("should be at least two, so the head fits, and at most four", function()
		expect(BackpackLayout.across(1)).toBe(2)
		expect(BackpackLayout.across(3)).toBe(3)
		expect(BackpackLayout.across(9)).toBe(4)
	end)

	it("should have room for the words when the backpack is empty", function()
		expect(BackpackLayout.across(0)).toBe(3)
	end)
end)

describe("foodHeight", function()
	it("should be one row for all that Mirja sells, also on a phone", function()
		expect(BackpackLayout.foodHeight(4, ON_PHONE)).toBe(BackpackLayout.Cell.Y)
	end)

	it("should grow with the rows where there is room", function()
		expect(BackpackLayout.foodHeight(8, 800)).toBe(2 * BackpackLayout.Cell.Y)
	end)

	it("should let the rest scroll on a phone", function()
		expect(BackpackLayout.foodHeight(8, ON_PHONE)).toBeLessThan(2 * BackpackLayout.Cell.Y)
		expect(BackpackLayout.foodHeight(8, 10)).toBe(BackpackLayout.Cell.Y)
	end)
end)
