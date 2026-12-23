--!strict

const VehicleServerService = require("../SystemPackage/VehicleServerService")
const buildStandInValko = require("./buildStandInValko")
const findRoadPlace = require("./findRoadPlace")

-- Says who builds the vehicles that VehicleServerService:Put brings, and where a
-- stuck one is set down.
local Module = {}

function Module:Init()
	VehicleServerService:SetModel("Valko", buildStandInValko)
	VehicleServerService:SetRoadPlaceFinder(findRoadPlace)
end

return Module
