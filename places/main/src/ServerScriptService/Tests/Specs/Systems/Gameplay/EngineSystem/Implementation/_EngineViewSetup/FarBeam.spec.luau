--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarBeam = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/FarBeam"
)

describe("FarBeam", function()
	it("lets the lamps shine as far as they can on a free road", function()
		expect(FarBeam.reachOf(nil)).toBe(60)
	end)

	it("ends the light a little behind a wall, and never before it", function()
		for _, toWall in { 0, 1, 8, 25, 45, 59 } do
			local reach = FarBeam.reachOf(toWall)

			expect(reach).toBeGreaterThan(toWall)
			expect(reach).toBeLessThanOrEqual(60)
			expect(reach - toWall).toBeLessThan(17)
		end
		expect(FarBeam.reachOf(1)).toBeLessThan(6)
	end)
end)
