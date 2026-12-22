--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PassList = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/_SeasonTest/_PassList"
)

local function statesOf(list: PassList.PassList): { string }
	local states: { string } = {}
	for index, line in list:GetLines() do
		states[index] = line.State
	end
	return states
end

describe("PassList", function()
	it("waits with green until the test is over", function()
		local list = PassList.new({ "Ground", "People" })
		list:Check(1, true, "")
		list:Check(2, true, "")
		expect(statesOf(list)).toEqual({ "Waiting", "Waiting" })

		list:Finish()
		expect(statesOf(list)).toEqual({ "Green", "Green" })
	end)

	it("turns a line red at once, and says why", function()
		local list = PassList.new({ "Ground", "People" })
		list:Check(2, false, "Robot 1 swims")
		list:Check(2, true, "")
		list:Check(2, false, "Robot 2 swims")

		expect(statesOf(list)).toEqual({ "Waiting", "Red" })
		expect(list:GetLines()[2].Text).toBe("Robot 1 swims (and 1 more)")
		expect(list:GetProblems()).toEqual({ "line 2: Robot 1 swims", "line 2: Robot 2 swims" })
	end)

	it("has no green for a line that nobody checked", function()
		local list = PassList.new({ "Ground", "Joining" })
		list:Skip(2, "Needs 2 players")
		list:Finish()

		expect(statesOf(list)).toEqual({ "Red", "Skipped" })
	end)
end)
