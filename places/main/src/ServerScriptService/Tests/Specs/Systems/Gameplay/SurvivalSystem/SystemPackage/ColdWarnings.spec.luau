--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ColdWarnings = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/ColdWarnings"
)

const FREEZING = "You are freezing. Warm up at a stove or in a running van"
const STIFF = "Your fingers are stiff. You can't run until you are warm"

describe("ColdWarnings", function()
	it("warns when a player starts to shiver, and at frostnip", function()
		local hear = ColdWarnings.new()
		expect(hear("Warm")).toBeNil()
		expect(hear("Chilly")).toBeNil()
		expect(hear("Shivering")).toBe(FREEZING)
		expect(hear("Frostnip")).toBe(STIFF)
	end)

	it("says nothing on the way up, or twice at the edge of a stage", function()
		local hear = ColdWarnings.new()
		hear("Shivering")
		expect(hear("Chilly")).toBeNil()
		expect(hear("Shivering")).toBeNil()
		expect(hear("Frostnip")).toBe(STIFF)
		expect(hear("Shivering")).toBeNil()
	end)

	it("warns again after the player was warm", function()
		local hear = ColdWarnings.new()
		hear("Shivering")
		hear("Warm")
		expect(hear("Shivering")).toBe(FREEZING)
	end)
end)
