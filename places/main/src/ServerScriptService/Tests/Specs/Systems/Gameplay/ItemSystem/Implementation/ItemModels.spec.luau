--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FitRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/FitRules")
const ItemModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/Implementation/ItemModels"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

describe("ItemModels", function()
	it("has a model with a mount and every bolt for each part type", function()
		local wrong = {}
		for id in Parts.Types do
			local model = ItemModels.build(id)
			local root = model.PrimaryPart
			local points = 0
			for _, child in model:GetDescendants() do
				if child:IsA("Attachment") and string.match(child.Name, "^Bolt%d+$") then
					points += 1
				end
			end
			local hasMount = root ~= nil and root:FindFirstChild("Mount") ~= nil
			if not hasMount or points ~= FitRules.boltCount(id) then
				table.insert(wrong, id)
			end
			model:Destroy()
		end

		expect(wrong).toEqual({})
	end)

	it("refuses a part type that does not exist", function()
		expect(function()
			ItemModels.build("flying_carpet")
		end).toThrow("there is no part type flying_carpet")
	end)
end)
