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

const FinishedModels = require("@game/ServerScriptService/Tests/Fixtures/FinishedModels")
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")

describe("FoodSamples", function()
	it("stands the finished food on the shelf as soon as its file is there", function()
		local takeAway = FinishedModels.put()
		local place = CFrame.new(5, 6, 7)
		for _, food in FoodCatalog.List do
			local folder = Instance.new("Folder")
			local piece = FoodSamples[food.Id](folder, place)
			expect((folder:FindFirstChildWhichIsA("Model") :: Model).PrimaryPart).toBe(piece)
			expect(piece.Anchored).toBe(true)
			expect(piece.Position.Y - piece.Size.Y / 2).toBeCloseTo(place.Y, 1)
		end
		takeAway()
	end)

	it("has the prices that are painted on the finished price board", function()
		-- PRICES in assets/models/scripts/part_shop_boards.py. Paint it again with a new one.
		local painted: { [string]: number } = {
			battery_std = 120,
			oilpump = 140,
			headgasket = 45,
			rye_bread = 12,
			meat_pie = 18,
			cinnamon_bun = 6,
			coffee_cup = 5,
		}
		for id, price in painted do
			local thing = Parts.Types[id] or Prices.Items[id]
			expect(thing and thing.Price).toBe(price)
		end
	end)

	it("has one to look at for every food on sale", function()
		for _, food in FoodCatalog.List do
			local folder = Instance.new("Folder")
			local piece = FoodSamples[food.Id](folder, CFrame.new())
			expect(piece.Parent).toBe(folder)
		end
	end)
end)
