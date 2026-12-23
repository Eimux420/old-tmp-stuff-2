--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackpackDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/Implementation/BackpackDrawer"
)

describe("BackpackDrawer", function()
	it("is empty for a new player", function()
		expect(BackpackDrawer.Blank()).toEqual({ places = {} })
		expect(BackpackDrawer.Problem({ places = {} })).toBeNil()
	end)

	it("leaves a food alone that only a newer version knows", function()
		expect(BackpackDrawer.Problem({ places = { { id = "porridge", left = 5 } } })).toBeNil()
	end)

	it("finds what is wrong", function()
		local wrongs: { any } = {
			{} :: any,
			{ places = { "meat_pie" } },
			{ places = { { id = 5, left = 1 } } },
			{ places = { { id = "meat_pie", left = 0 } } },
			{ places = { { id = "meat_pie", left = 1.5 } } },
			{ places = { { id = "meat_pie", left = 0 / 0 } } },
		}
		for _, wrong in wrongs do
			expect(typeof(BackpackDrawer.Problem(wrong))).toBe("string")
		end
	end)
end)
