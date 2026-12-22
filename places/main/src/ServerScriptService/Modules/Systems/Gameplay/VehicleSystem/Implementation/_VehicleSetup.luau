--!strict

const VehicleCatalog = require("./VehicleCatalog")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")

-- Gives the shared chassis this game's vehicles, on both sides.
local Module = {}

function Module:Init()
	for name, vehicle in VehicleCatalog do
		VehicleSharedService:RegisterVehicle(name, vehicle)
	end
end

return Module
