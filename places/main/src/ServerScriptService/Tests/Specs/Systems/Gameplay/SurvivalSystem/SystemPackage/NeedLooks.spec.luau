--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HelperPlace = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineScreenSetup/HelperPlace"
)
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

	it("should be whole only for somebody who is full", function()
		expect(NeedLooks.slice(100)).toBe(NeedLooks.Whole)
		expect(NeedLooks.slice(1)).never.toBe(NeedLooks.Whole)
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

describe("isLarge", function()
	const PC, PHONE = 1022, 262

	it("should be large on foot, also on a phone", function()
		for _, state in { "Walking", "Carrying", "Reading", "Down" } :: { any } do
			expect(NeedLooks.isLarge(state, false, PC)).toBe(true)
			expect(NeedLooks.isLarge(state, true, PHONE)).toBe(true)
		end
	end)

	it("should stay large for a driver at a PC", function()
		expect(NeedLooks.isLarge("Sitting", false, PC)).toBe(true)
	end)

	it("should be small where a driver's thumbs are", function()
		expect(NeedLooks.isLarge("Sitting", true, PHONE)).toBe(false)
		expect(NeedLooks.isLarge("Sitting", true, PC)).toBe(false)
	end)

	it("should stay large in Work mode at a PC, and be small on a phone", function()
		expect(NeedLooks.isLarge("Bolting", false, PC)).toBe(true)
		expect(NeedLooks.isLarge("Bolting", false, PHONE)).toBe(false)
		expect(NeedLooks.isLarge("Bolting", true, PHONE)).toBe(false)
	end)

	it("should never stand where the start helper is", function()
		for height = 400, 900 do
			local isTaken = HelperPlace.isAtTop(false, height)
			expect(NeedLooks.isLarge("Sitting", false, height)).toBe(not isTaken)
		end
	end)
end)

describe("scale", function()
	it("should shrink only where the thumbstick is close", function()
		expect(NeedLooks.scale(320, false)).toBe(1)
		expect(NeedLooks.scale(320, true)).toBeLessThan(1)
		expect(NeedLooks.scale(1080, true)).toBe(1)
	end)
end)
