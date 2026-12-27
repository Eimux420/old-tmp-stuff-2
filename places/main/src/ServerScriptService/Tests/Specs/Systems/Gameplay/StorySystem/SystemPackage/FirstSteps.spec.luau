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
		IsFree = true,
		Place = nil,
		HasToEat = true,
		IsBagOpen = false,
	}
	for name, value in changes do
		look[name] = value
	end
	return FirstSteps.pick(look :: any) or "None"
end

describe("FirstSteps.pick", function()
	it("shows the house first, until they are in it", function()
		expect(pick({ HasToEat = false, Place = "House" })).toBe("House")
		expect(pick({ HasToEat = false, Place = "Stove" })).toBe("None")
	end)

	it("shows the bag, and then the food in it", function()
		expect(pick({})).toBe("Bag")
		expect(pick({ IsBagOpen = true })).toBe("Food")
		expect(pick({ IsBagOpen = true, HasToEat = false })).toBe("None")
	end)

	it("waits while they are busy", function()
		expect(pick({ IsFree = false })).toBe("None")
		expect(pick({ IsFree = false, Place = "House" })).toBe("None")
	end)
end)

describe("FirstSteps.hasToEat", function()
	it("waits until the stove burns, there is food, and it helps against hunger", function()
		expect(FirstSteps.hasToEat("wheels", 75, "rye_bread")).toBe(true)
		expect(FirstSteps.hasToEat("stove", 75, "rye_bread")).toBe(false)
		expect(FirstSteps.hasToEat("wheels", 95, "rye_bread")).toBe(false)
		expect(FirstSteps.hasToEat("wheels", 20, nil)).toBe(false)
	end)
end)
