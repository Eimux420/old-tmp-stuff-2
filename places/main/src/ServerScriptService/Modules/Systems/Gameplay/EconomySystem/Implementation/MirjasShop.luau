--!strict

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

--[[
	What Mirja sells in Phase 1, from left to right on her counter. Later Oskari
	sells the pump and the gasket. What a part costs is in Data/Parts.
]]
local Module = {}

export type Goods = {
	Id: string, -- the part type
	Name: string,
	Price: number,
}

const PART_TYPES = { "battery_std", "oilpump", "headgasket", "jerrycan" }

Module.Goods = {} :: { Goods }

for _, id in PART_TYPES do
	local partType = Parts.Types[id]
	assert(partType, `there is no part type {id}`)
	local price = partType.Price
	assert(price, `{id} has no price`)
	table.insert(Module.Goods, { Id = id, Name = partType.Name, Price = price })
end

return Module
