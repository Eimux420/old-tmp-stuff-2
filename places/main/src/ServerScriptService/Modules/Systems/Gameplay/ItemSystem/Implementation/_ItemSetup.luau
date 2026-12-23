--!strict

const ItemModels = require("./ItemModels")
const ItemServerService = require("../SystemPackage/ItemServerService")

-- Gives the item system the looks of the Kettu's parts.
local Module = {}

function Module:Init()
	ItemServerService:SetModels(ItemModels.build)
end

return Module
