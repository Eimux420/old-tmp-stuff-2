--!strict

const TestGroundCatalog = require("./TestGroundCatalog")
const VehicleSharedService = require("../SystemPackage/VehicleSharedService")

-- Tells the steering assist where the lanes of the test ground go.
local Module = {}

function Module:Init()
	VehicleSharedService:SetRoadFinder(TestGroundCatalog.getRoad)
end

return Module
