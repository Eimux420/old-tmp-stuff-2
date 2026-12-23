--!strict

const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")

-- Tells the steering assist where the roads of the map go, and the lanes of the
-- test ground.
local Module = {}

function Module:Init()
	VehicleSharedService:SetRoadFinder(function(position: Vector3): Vector3?
		return MapSharedService:GetWay(position) or TestGroundCatalog.getRoad(position)
	end)
end

return Module
