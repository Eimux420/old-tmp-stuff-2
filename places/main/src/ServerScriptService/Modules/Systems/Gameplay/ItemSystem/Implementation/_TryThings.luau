--!strict

const ItemModels = require("./ItemModels")
const ItemServerService = require("../SystemPackage/ItemServerService")
const ItemSharedService = require("../SystemPackage/ItemSharedService")

--[[
	A wheel and a battery beside the back of the van in the village, to try the
	cargo places with. They belong to no farm, so no save keeps them. They go when
	Mirja's shop sells things.
]]
local Module = {}

-- From the van, whose back is at +Z
const THINGS = {
	{ Uid = "try-wheel", Type = "wheel_steel", Beside = Vector3.new(-3, 2, 12) },
	{ Uid = "try-battery", Type = "battery_std", Beside = Vector3.new(3, 2, 12) },
}

function Module.layBeside(van: Model)
	local block = van.PrimaryPart
	assert(block, "a van needs a PrimaryPart")
	for _, thing in THINGS do
		if ItemServerService:Find(thing.Uid) then
			continue
		end
		local record = { u = thing.Uid, t = thing.Type, at = ItemSharedService.InWorld, c = 100 }
		ItemServerService:Adopt(record, ItemModels.build(thing.Type))
			:LayAt(block.CFrame:PointToWorldSpace(thing.Beside))
	end
end

return Module
