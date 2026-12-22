--!strict

const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleClientService = require("../SystemPackage/VehicleClientService")

-- Tells the steering assist where the lanes of the test ground go.
local Module = {}

function Module:Init()
	VehicleClientService:SetRoadFinder(TestGroundCatalog.getRoad)
end

return Module
