--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PumpRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_PetrolPumpSetup/PumpRules"
)

const PRICE = 2.5

describe("PumpRules", function()
	it("fills the tank for whole dalers when the money is enough", function()
		local answer = PumpRules.sell("tank", 25, PRICE, 300)

		expect(answer).toEqual({ Litres = 25, Cost = 63 })
		expect(PumpRules.describe(answer)).toBe("25 L of petrol for 63 D")
	end)

	it("takes a daler at least", function()
		expect(PumpRules.sell("tank", 0.5, 0.4, 300).Cost).toBe(1)
	end)

	it("asks before it takes the last money for a part of a tank", function()
		local answer = PumpRules.sell("tank", 25, PRICE, 40)

		expect(answer).toEqual({
			Litres = 16,
			Cost = 40,
			Ask = "A full tank costs 63 D, and you have 40 D. Press again for 16 L.",
		})
	end)

	it("talks about the can to whoever fills one", function()
		expect(PumpRules.sell("jerrycan", 10, PRICE, 10).Ask).toBe(
			"A full jerrycan costs 25 D, and you have 10 D. Press again for 4 L."
		)
		expect(PumpRules.sell("jerrycan", 0, PRICE, 10).No).toBe("The jerrycan is full.")
	end)

	it("gives what the money is worth, whatever somebody has", function()
		for cash = 1, 130 do
			local answer = PumpRules.sell("tank", 50, PRICE, cash)
			expect(answer.Cost).toBeLessThanOrEqual(cash)
			expect(answer.Litres).toBeLessThanOrEqual(50)
			expect(math.abs(PRICE * answer.Litres - answer.Cost)).toBeLessThanOrEqual(0.5)
		end
	end)

	it("says why it sells nothing", function()
		local function why(room: number, cash: number?): string?
			local answer = PumpRules.sell("tank", room, PRICE, cash)
			expect(answer.Litres).toBe(0)
			expect(answer.Cost).toBe(0)
			return answer.No
		end

		expect(why(25, nil)).toBe("One moment, please.")
		expect(why(0.4, 300)).toBe("The tank is full.")
		expect(why(25, 0)).toBe("Not enough money. Petrol costs 2.5 D a litre.")
	end)
end)
