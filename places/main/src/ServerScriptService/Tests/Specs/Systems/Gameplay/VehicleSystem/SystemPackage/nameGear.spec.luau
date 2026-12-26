--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const nameGear = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/nameGear"
)

describe("nameGear", function()
	it.each({
		{ Gear = -1, Name = "R" },
		{ Gear = 0, Name = "N" },
		{ Gear = 1, Name = "1" },
		{ Gear = 4, Name = "4" },
	})("calls the gear $Gear $Name", function(row)
		expect(nameGear(row.Gear)).toBe(row.Name)
	end)
end)
