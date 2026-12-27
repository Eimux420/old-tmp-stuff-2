--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackpackRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackRules"
)
const FoodButtonRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodButtonRules"
)

const BREAD, PIE = { id = "rye_bread", left = 4 }, { id = "meat_pie", left = 1 }
const BUN, COFFEE = { id = "cinnamon_bun", left = 1 }, { id = "coffee_cup", left = 1 }
const OPEN_BREAD = { id = "rye_bread", left = 1 }

-- The id of the food on the button of a hungry player with these things
local function whenHungry(contents: BackpackRules.Contents): string?
	const food = FoodButtonRules.pick({
		Stage = "Hungry",
		Hunger = 39,
		Contents = contents,
		HasJustEaten = false,
	})
	return if food then food.Id else nil
end

-- The same right after a bite, with this much hunger
local function afterBite(hunger: number, contents: BackpackRules.Contents): string?
	const food = FoodButtonRules.pick({
		Stage = "Fed",
		Hunger = hunger,
		Contents = contents,
		HasJustEaten = true,
	})
	return if food then food.Id else nil
end

describe("the food of a hungry player", function()
	it("should be the one whose portion costs least", function()
		expect(whenHungry({ PIE, BUN, BREAD })).toBe("rye_bread")
		expect(whenHungry({ PIE, BUN })).toBe("cinnamon_bun")
		expect(whenHungry({ PIE })).toBe("meat_pie")
	end)

	it("should be the bread that is begun, whichever comes first", function()
		expect(whenHungry({ BUN, BREAD, OPEN_BREAD })).toBe("rye_bread")
		expect(whenHungry({ OPEN_BREAD, BUN })).toBe("rye_bread")
	end)

	it("should never be a coffee, and nothing with an empty bag", function()
		expect(whenHungry({ COFFEE })).toBeNil()
		expect(whenHungry({})).toBeNil()
	end)

	it("should pass over a food that this version doesn't know", function()
		expect(whenHungry({ { id = "moon_cheese", left = 1 }, PIE })).toBe("meat_pie")
	end)
end)

describe("the food of a player who isn't hungry", function()
	it("should not be on the button", function()
		const food = FoodButtonRules.pick({
			Stage = "Fed",
			Hunger = 60,
			Contents = { BREAD },
			HasJustEaten = false,
		})
		expect(food).toBeNil()
	end)

	it("should stay after a bite, as long as the next one fits", function()
		expect(afterBite(88, { BREAD })).toBe("rye_bread")
		expect(afterBite(89, { BREAD })).toBeNil()
		expect(afterBite(60, { PIE })).toBeNil()
	end)

	it("should go with the last portion", function()
		expect(afterBite(51, {})).toBeNil()
	end)
end)
