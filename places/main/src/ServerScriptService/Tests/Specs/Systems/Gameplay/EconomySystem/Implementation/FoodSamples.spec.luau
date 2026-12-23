--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)
const FoodSamples = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/FoodSamples"
)

describe("FoodSamples", function()
	it("has one to look at for every food on sale", function()
		for _, food in FoodCatalog.List do
			local folder = Instance.new("Folder")
			local piece = FoodSamples[food.Id](folder, CFrame.new())
			expect(piece.Parent).toBe(folder)
		end
	end)
end)
