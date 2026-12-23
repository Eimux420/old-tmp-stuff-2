--!strict

const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

const ItemModels = require("./ItemModels")
const ItemServerService = require("../SystemPackage/ItemServerService")
const ItemSharedService = require("../SystemPackage/ItemSharedService")

--[[
	A wheel and a battery in the village street, behind the van that waits there,
	to try the cargo places with. They belong to no farm, so no save keeps them.
	They go when Mirja's shop sells things.
]]
local Module = {}

-- Studs before the middle of the village along the road, and to the right of
-- the road's middle
const THINGS = {
	{ Uid = "try-wheel", Type = "wheel_steel", Before = 27, Right = 9 },
	{ Uid = "try-battery", Type = "battery_std", Before = 27, Right = 13 },
}

function Module:Start()
	for _, thing in THINGS do
		local spot = Roads.at("Loop", MapCatalog.VillageAlong - thing.Before)
		local place = spot.Place + thing.Right * Vector2.new(-spot.Way.Y, spot.Way.X)
		local record = { u = thing.Uid, t = thing.Type, at = ItemSharedService.InWorld, c = 100 }
		ItemServerService:Adopt(record, ItemModels.build(thing.Type))
			:LayAt(Vector3.new(place.X, MapCatalog.VillageHeight + 2, place.Y))
	end
end

return Module
