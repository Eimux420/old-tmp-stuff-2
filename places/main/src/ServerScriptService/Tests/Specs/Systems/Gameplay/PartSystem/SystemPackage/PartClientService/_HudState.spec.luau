--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HudState = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_HudState"
)

afterEach(function()
	HudState.Bolts(0)
	HudState.TightBolts(0)
	HudState.Fits(0)
	HudState.Way("Tighten")
	HudState.Message("")
	HudState.IsRefusal(false)
end)

describe("HudState.tightWords", function()
	it("counts the tight bolts", function()
		HudState.Bolts(4)
		HudState.TightBolts(2)
		expect(HudState.tightWords()).toBe("2 of 4 tight")
	end)

	it("says when all of them are", function()
		HudState.Bolts(4)
		HudState.TightBolts(4)
		expect(HudState.tightWords()).toBe("all tight")
	end)

	it("tells of a part without bolts", function()
		expect(HudState.tightWords()).toBe("no bolts")
	end)
end)

describe("HudState.IsDone", function()
	it("waits for the last bolt", function()
		HudState.Bolts(4)
		HudState.TightBolts(3)
		expect(HudState.IsDone()).toBe(false)
		HudState.TightBolts(4)
		expect(HudState.IsDone()).toBe(true)
	end)

	it("is no word for who came to loosen a tight part", function()
		HudState.Bolts(4)
		HudState.TightBolts(4)
		HudState.Way("Loosen")
		expect(HudState.IsDone()).toBe(false)
	end)

	it("needs bolts", function()
		expect(HudState.IsDone()).toBe(false)
	end)
end)

describe("The locked Tighten all", function()
	it("says how many of the part come first", function()
		expect(HudState.lockedWords()).toBe("first fit 3 of these")
		expect(HudState.lockedAnswer()).toBe("First fit 3 of these yourself")
	end)

	it("counts down with each one", function()
		HudState.Fits(1)
		expect(HudState.lockedWords()).toBe("first fit 2 more")
		expect(HudState.lockedAnswer()).toBe("First fit 2 more of these yourself")

		HudState.Fits(2)
		expect(HudState.lockedWords()).toBe("first fit 1 more")
		expect(HudState.lockedAnswer()).toBe("First fit 1 more of these yourself")
	end)
end)

describe("HudState messages", function()
	it("are red only while they refuse something", function()
		HudState:Refuse("Loosen all its bolts first")
		expect(HudState.Message()).toBe("Loosen all its bolts first")
		expect(HudState.IsRefusal()).toBe(true)

		HudState:Say("All bolts are tight")
		expect(HudState.IsRefusal()).toBe(false)
	end)
end)
