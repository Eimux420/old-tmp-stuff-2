--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LettersRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LettersRules"
)

local function postAll(round: LettersRules.Round)
	for house = 1, 6 do
		LettersRules.post(round, house)
	end
end

describe("LettersRules", function()
	it("pays 80 D after 90 seconds, as file 03 says", function()
		expect(LettersRules.Pay).toBe(80)
		expect(LettersRules.MinSeconds).toBe(90)
	end)

	it("gives a letter for each of the six houses", function()
		expect(LettersRules.take(0).Left).toEqual({ 1, 2, 3, 4, 5, 6 })
	end)

	it("posts each letter once, in any order", function()
		local round = LettersRules.take(0)
		expect(LettersRules.post(round, 4)).toBe(true)
		expect(LettersRules.post(round, 4)).toBe(false)
		expect(LettersRules.post(round, 1)).toBe(true)
		expect(LettersRules.post(round, 7)).toBe(false)
		expect(round.Left).toEqual({ 2, 3, 5, 6 })
	end)

	it("pays nothing while a letter is left, however long it takes", function()
		local round = LettersRules.take(0)
		for house = 1, 5 do
			LettersRules.post(round, house)
		end
		expect(LettersRules.secondsToPay(round, 1000)).toBeNil()
	end)

	it("pays at once after 90 seconds, and makes a faster one wait for them", function()
		local round = LettersRules.take(1000)
		postAll(round)
		expect(LettersRules.secondsToPay(round, 1060)).toBe(30)
		expect(LettersRules.secondsToPay(round, 1090)).toBe(0)
		expect(LettersRules.secondsToPay(round, 1200)).toBe(0)
	end)

	it("has the letters for a new player, and then again the next morning", function()
		expect(LettersRules.areBack(nil, 5000)).toBe(true)
		local memory = LettersRules.paid(nil, 5000, 600.5)
		expect(memory).toEqual({ n = 1, back = 5601 })
		expect(LettersRules.areBack(memory, 5600)).toBe(false)
		expect(LettersRules.areBack(memory, 5601)).toBe(true)
		expect(LettersRules.paid(memory, 6000, 100)).toEqual({ n = 2, back = 6100 })
	end)
end)
