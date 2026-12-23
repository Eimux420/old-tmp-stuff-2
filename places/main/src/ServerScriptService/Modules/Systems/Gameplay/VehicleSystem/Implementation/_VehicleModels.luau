--!strict

const VehicleServerService = require("../SystemPackage/VehicleServerService")
const buildStandInValko = require("./buildStandInValko")

-- Says who builds the vehicles that VehicleServerService:Put brings.
local Module = {}

function Module:Init()
	VehicleServerService:SetModel("Valko", buildStandInValko)
end

return Module
