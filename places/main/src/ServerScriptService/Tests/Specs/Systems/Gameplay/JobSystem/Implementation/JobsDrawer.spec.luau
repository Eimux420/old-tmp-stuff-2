--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const JobsDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/Implementation/JobsDrawer"
)

describe("JobsDrawer", function()
	it("is empty for a new player", function()
		expect(JobsDrawer.Blank()).toEqual({})
		expect(JobsDrawer.Problem({})).toBeNil()
	end)

	it("takes a count and a time for a job there is", function()
		expect(JobsDrawer.Problem({ starter = { n = 2, back = 1797994215 } })).toBeNil()
	end)

	it("finds what is wrong", function()
		local wrongs: { any } = {
			{ letters = { n = 1, back = 0 } } :: any,
			{ starter = { n = 0.5, back = 0 } },
			{ starter = { n = 1, back = 0 / 0 } },
			{ starter = { n = 1 } },
			{ starter = 1 },
		}
		for _, wrong in wrongs do
			expect(typeof(JobsDrawer.Problem(wrong))).toBe("string")
		end
	end)
end)
