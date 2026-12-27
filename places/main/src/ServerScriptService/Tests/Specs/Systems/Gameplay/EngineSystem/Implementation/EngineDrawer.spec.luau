--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EngineDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/EngineDrawer"
)

describe("EngineDrawer", function()
	it("says that a new player never started an engine", function()
		local starts = EngineDrawer.Blank()

		expect(starts.hasStarted).toBe(false)
		expect(EngineDrawer.Problem(starts)).toBeNil()
	end)

	it("finds a drawer that holds something else", function()
		expect(EngineDrawer.Problem({ hasStarted = "yes" } :: any)).toBe("its hasStarted is yes")
	end)
end)
