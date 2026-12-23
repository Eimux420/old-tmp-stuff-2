--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MirjasShop = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MirjasShop"
)

describe("MirjasShop", function()
	it("sells the battery, the oil pump and the head gasket at the plan's prices", function()
		expect(MirjasShop.Goods).toEqual({
			{ Id = "battery_std", Name = "Battery", Price = 120 },
			{ Id = "oilpump", Name = "Oil pump", Price = 140 },
			{ Id = "headgasket", Name = "Head gasket", Price = 45 },
		})
	end)
end)
