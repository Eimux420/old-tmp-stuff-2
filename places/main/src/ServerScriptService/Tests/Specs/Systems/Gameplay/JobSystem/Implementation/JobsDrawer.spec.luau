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
		expect(JobsDrawer.Problem({ starter = { n = 0, back = 0, due = 1797994215 } })).toBeNil()
		expect(JobsDrawer.Problem({ logs = { n = 0, back = 1797994215, did = 5 } })).toBeNil()
	end)

	it("leaves a job alone that only a newer version knows", function()
		expect(JobsDrawer.Problem({ rescue = { n = 1, back = 5 } })).toBeNil()
	end)

	it("finds what is wrong", function()
		local wrongs: { any } = {
			{ starter = { n = 0.5, back = 0 } } :: any,
			{ starter = { n = 1, back = 0, due = "soon" } },
			{ logs = { n = 1, back = 0, did = -1 } },
			{ starter = { n = 1, back = 0 / 0 } },
			{ starter = { n = 1 } },
			{ starter = 1 },
		}
		for _, wrong in wrongs do
			expect(typeof(JobsDrawer.Problem(wrong))).toBe("string")
		end
	end)
end)
