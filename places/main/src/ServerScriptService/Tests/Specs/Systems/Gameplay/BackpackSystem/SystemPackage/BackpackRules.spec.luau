--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackpackRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackRules"
)

describe("BackpackRules", function()
	it("takes a whole bread, and it is gone after four slices", function()
		local contents = BackpackRules.add({}, "rye_bread").Contents
		for left = 3, 1, -1 do
			assert(contents, "there is bread left")
			contents = BackpackRules.eat(contents, "rye_bread").Contents
			expect(contents).toEqual({ { id = "rye_bread", left = left } })
		end
		assert(contents, "there is one slice left")
		expect(BackpackRules.eat(contents, "rye_bread").Contents).toEqual({})
	end)

	it("finishes the open bread first", function()
		local contents = {
			{ id = "rye_bread", left = 4 },
			{ id = "meat_pie", left = 1 },
			{ id = "rye_bread", left = 1 },
		}
		expect(BackpackRules.eat(contents, "rye_bread").Contents).toEqual({
			{ id = "rye_bread", left = 4 },
			{ id = "meat_pie", left = 1 },
		})
		-- The old list stays as it was.
		expect(#contents).toBe(3)
	end)

	it("knows with what to learn to eat, until the first bite", function()
		expect(BackpackRules.firstMeal({})).toBeNil()
		expect(BackpackRules.firstMeal({ { id = "coffee_cup", left = 1 } })).toBeNil()
		local contents = {
			{ id = "coffee_cup", left = 1 },
			{ id = "cinnamon_bun", left = 1 },
			{ id = "rye_bread", left = 4 },
		}
		-- The bread lies first on the counter, and so it does in the bag.
		expect(BackpackRules.firstMeal(contents)).toBe("rye_bread")
		contents[3].left = 3
		expect(BackpackRules.firstMeal(contents)).toBeNil()
	end)

	it("has eight places", function()
		local contents: BackpackRules.Contents = {}
		for _ = 1, 8 do
			local answer = BackpackRules.add(contents, "coffee_cup")
			assert(answer.Contents, "there is room")
			contents = answer.Contents
		end
		local answer = BackpackRules.add(contents, "coffee_cup")
		expect(answer.Contents).toBeNil()
		expect(answer.No).toBe("Your backpack is full. Eat something first.")
	end)

	it("tells food from a coffee, and a begun one from a whole one", function()
		const coffee = { { id = "coffee_cup", left = 1 } }
		expect(BackpackRules.hasFood({})).toBe(false)
		expect(BackpackRules.hasFood(coffee)).toBe(false)
		expect(BackpackRules.hasFood({ coffee[1], { id = "rye_bread", left = 1 } })).toBe(true)

		expect(BackpackRules.isBegun(coffee)).toBe(false)
		expect(BackpackRules.isBegun({ { id = "rye_bread", left = 4 } })).toBe(false)
		expect(BackpackRules.isBegun({ coffee[1], { id = "rye_bread", left = 3 } })).toBe(true)
	end)

	it("says so when there is none left", function()
		expect(BackpackRules.eat({}, "meat_pie").No).toBe("You have none left.")
	end)
end)
