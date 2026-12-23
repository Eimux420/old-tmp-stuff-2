--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const isFirstDrive = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MooseSystem/Implementation/isFirstDrive"
)

describe("isFirstDrive", function()
	it("is true until something from the shop is there", function()
		expect(isFirstDrive({ note = "stove", facts = {} })).toBe(true)
		expect(isFirstDrive({ note = "shop", facts = {} })).toBe(true)
		expect(isFirstDrive({ note = "shop", facts = { food = true } })).toBe(false)
		expect(isFirstDrive({ note = "shop", facts = { bought_battery_std = true } })).toBe(false)
	end)

	it("is false for a farm that is further on, and for a note that it doesn't know", function()
		expect(isFirstDrive({ note = "letters", facts = {} })).toBe(false)
		expect(isFirstDrive({ note = "nothing", facts = {} })).toBe(false)
	end)
end)
