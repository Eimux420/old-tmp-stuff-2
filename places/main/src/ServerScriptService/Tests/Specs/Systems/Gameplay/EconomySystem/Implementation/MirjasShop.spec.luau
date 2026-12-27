--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MirjasShop = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MirjasShop"
)

describe("MirjasShop", function()
	it("sells three parts at the plan's prices, and a can of petrol", function()
		expect(MirjasShop.Goods).toEqual({
			{ Id = "battery_std", Name = "Battery", Price = 120 },
			{ Id = "oilpump", Name = "Oil pump", Price = 140 },
			{ Id = "headgasket", Name = "Head gasket", Price = 45 },
			{ Id = "jerrycan", Name = "Jerrycan with petrol", Price = 30 },
		})
	end)
end)
