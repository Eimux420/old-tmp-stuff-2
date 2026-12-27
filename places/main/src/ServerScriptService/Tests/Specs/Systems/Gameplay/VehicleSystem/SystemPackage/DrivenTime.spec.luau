--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DrivenTime = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivenTime"
)

describe("DrivenTime", function()
	it("counts while the car drives", function()
		expect(DrivenTime.step(3, 40, 0.5)).toBe(3.5)
	end)

	it("waits while the car stands with its engine on", function()
		expect(DrivenTime.step(3, 0.4, 0.5)).toBe(3)
	end)
end)
