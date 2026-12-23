--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MoneyRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/MoneyRules"
)

const NO_AMOUNTS: { { any } } = {
	{ "nothing", 0 },
	{ "less than nothing", -5 },
	{ "half a daler", 0.5 },
	{ "endless money", math.huge },
	{ "no number", 0 / 0 },
}

const WORDS: { { any } } = {
	{ 0, "0 D" },
	{ 45, "45 D" },
	{ 999, "999 D" },
	{ 1250, "1,250 D" },
	{ 1000000, "1,000,000 D" },
	{ 12345678901, "12,345,678,901 D" },
}

describe("MoneyRules", function()
	it("takes the price off what a player has", function()
		expect(MoneyRules.pay(300, 120)).toBe(180)
	end)

	it("lets a player spend their last daler", function()
		expect(MoneyRules.pay(45, 45)).toBe(0)
	end)

	it("takes nothing from a player who has too little", function()
		expect(MoneyRules.pay(40, 45)).toBeNil()
	end)

	it("puts what a player earns on top", function()
		expect(MoneyRules.earn(40, 80)).toBe(120)
	end)

	it.each(NO_AMOUNTS)("neither pays nor earns %s", function(_, amount)
		expect(function()
			MoneyRules.pay(300, amount)
		end).toThrow("amount")
		expect(function()
			MoneyRules.earn(300, amount)
		end).toThrow("amount")
	end)

	it.each(WORDS)("writes %d dalers", function(cash, words)
		expect(MoneyRules.words(cash)).toBe(words)
	end)
end)
