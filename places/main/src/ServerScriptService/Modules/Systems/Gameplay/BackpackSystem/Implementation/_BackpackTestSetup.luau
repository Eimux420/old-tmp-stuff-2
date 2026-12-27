--!strict

const BackpackTest = require("./BackpackTest")
const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const FoodCatalog = require("../SystemPackage/FoodCatalog")

--[[
	The test panel's buttons that put food into the player's bag.
]]
local Module = {}

function Module:Init()
	for _, id in BackpackTest.Foods do
		const food = FoodCatalog.getById(id)
		assert(food, `{id} is no food`)
		DevToolsClientService:AddButton({
			Group = "Bag",
			Text = FoodCatalog.titleOf(food),
			OnTap = function()
				DevToolsClientService:Send(BackpackTest.Command, id)
			end,
		})
	end
end

return Module
