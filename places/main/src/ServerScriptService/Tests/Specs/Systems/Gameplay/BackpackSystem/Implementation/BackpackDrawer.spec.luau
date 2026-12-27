--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackpackDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/Implementation/BackpackDrawer"
)

describe("BackpackDrawer", function()
	it("has one whole bread in it for a new player", function()
		const first = BackpackDrawer.Blank()
		expect(first).toEqual({ places = { { id = "rye_bread", left = 4 } } })
		expect(BackpackDrawer.Problem(first)).toBeNil()
		expect(BackpackDrawer.Blank()).never.toBe(first)
	end)

	it("can be empty", function()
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
