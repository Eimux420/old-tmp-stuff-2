--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

const SeasonSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonSharedService"
)

-- Seconds. A turn from midnight on takes 3.
const MOST_TURN = 4.5

describe("TurnYear", function()
	afterEach(function()
		for _, name in SeasonSharedService.Attributes do
			workspace:SetAttribute(name, nil)
		end
	end)

	it("lets the year turn again after something went wrong in a turn", function()
		jest.resetModules()
		const service = require(
			"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/SeasonServerService"
		)
		service:SetSeason("Winter")
		service:OnLandChange(function()
			error("a mover of the spec that fails")
		end)

		expect(service:TurnYear(0)).toBe(true)
		expect(service:TurnYear(0)).toBe(false)
		local latest = os.clock() + MOST_TURN
		while service:IsTurning() and os.clock() < latest do
			task.wait(0.1)
		end

		expect(service:IsTurning()).toBe(false)
	end)
end)
