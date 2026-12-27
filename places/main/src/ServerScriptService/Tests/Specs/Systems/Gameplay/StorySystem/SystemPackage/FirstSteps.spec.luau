--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FirstSteps = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/StorySystem/SystemPackage/FirstSteps"
)

-- A new player on foot whose stove burns, with food in the closed bag. changes is what
-- is different.
local function pick(changes: { [string]: any }): string
	local look: { [string]: any } = {
		IsNew = true,
		IsFree = true,
		Note = "wheels",
		Place = "Barn",
		Hunger = 75,
		HasFood = true,
		IsBagOpen = false,
		HasEaten = false,
	}
	for name, value in changes do
		look[name] = value
	end
	return FirstSteps.pick(look :: any) or "None"
end

describe("FirstSteps.pick", function()
	it("shows the house first, until they are in it", function()
		expect(pick({ Note = "stove", Place = "House" })).toBe("House")
		expect(pick({ Note = "stove", Place = "Stove" })).toBe("None")
	end)

	it("shows the bag once the stove burns, and then the food in it", function()
		expect(pick({})).toBe("Bag")
		expect(pick({ IsBagOpen = true })).toBe("Food")
		expect(pick({ IsBagOpen = true, HasEaten = true })).toBe("None")
	end)

	it("waits until there is food, and until they can eat it", function()
		expect(pick({ HasFood = false })).toBe("None")
		expect(pick({ Hunger = 95 })).toBe("None")
	end)

	it("is only for new players, and never beside a warning or with full hands", function()
		expect(pick({ IsNew = false })).toBe("None")
		expect(pick({ IsFree = false })).toBe("None")
		expect(pick({ IsFree = false, Note = "stove", Place = "House" })).toBe("None")
	end)
end)
