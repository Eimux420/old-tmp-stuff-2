--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const watchVisit = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/_SeasonTest/_watchVisit"
)

local isBusy, isAnybodyThere, givenBack = false, false, 0
local look: () -> () = function() end

describe("watchVisit", function()
	beforeEach(function()
		isBusy, isAnybodyThere, givenBack = false, false, 0
		look = watchVisit({
			IsBusy = function()
				return isBusy
			end,
			IsAnybodyThere = function()
				return isAnybodyThere
			end,
			GiveBack = function()
				givenBack += 1
			end,
		})
	end)

	it("gives the sky back once when the last visitor is gone", function()
		isAnybodyThere = true
		look()
		expect(givenBack).toBe(0)

		isAnybodyThere = false
		look()
		look()
		expect(givenBack).toBe(1)
	end)

	it("leaves the sky alone while nobody has been there", function()
		look()

		expect(givenBack).toBe(0)
	end)

	it("waits until the year has turned or the whole test is over", function()
		isAnybodyThere = true
		look()
		isAnybodyThere, isBusy = false, true
		look()
		expect(givenBack).toBe(0)

		isBusy = false
		look()
		expect(givenBack).toBe(1)
	end)
end)
