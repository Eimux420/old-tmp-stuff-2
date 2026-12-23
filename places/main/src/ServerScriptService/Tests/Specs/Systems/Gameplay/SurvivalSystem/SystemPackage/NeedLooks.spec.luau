--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const NeedLooks = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/NeedLooks"
)
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")

const SLICES: { { any } } = {
	{ 100, "Bread4" },
	{ 75, "Bread4" },
	{ 74, "Bread3" },
	{ 50, "Bread3" },
	{ 49, "Bread2" },
	{ 25, "Bread2" },
	{ 24, "Bread1" },
	{ 0, "Bread1" },
}

describe("slice", function()
	it.each(SLICES)("should be at %s %% the picture %s", function(hunger: number, picture: string)
		expect(NeedLooks.slice(hunger)).toBe(picture)
		expect(Sheet.Pictures[picture]).toBeDefined()
	end)
end)

describe("word", function()
	it("should say nothing to somebody who is warm", function()
		expect(NeedLooks.word("Warm", -20)).toBeNil()
	end)

	it("should say that somebody is cold, also when it gets no worse", function()
		expect(NeedLooks.word("Chilly", -20)).toBe("cold")
		expect(NeedLooks.word("Frostnip", 0)).toBe("cold")
	end)

	it("should stop once they get warmer", function()
		expect(NeedLooks.word("Shivering", 5)).toBeNil()
	end)
end)

describe("scale", function()
	it("should shrink only where the thumbstick is close", function()
		expect(NeedLooks.scale(320, false)).toBe(1)
		expect(NeedLooks.scale(320, true)).toBeLessThan(1)
		expect(NeedLooks.scale(1080, true)).toBe(1)
	end)
end)
