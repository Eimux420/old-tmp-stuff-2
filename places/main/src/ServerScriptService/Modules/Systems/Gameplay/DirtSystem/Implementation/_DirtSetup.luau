--!strict

const WashConfig = require("@game/ServerScriptService/Modules/Config/WashConfig")

const DirtSharedService = require("../SystemPackage/DirtSharedService")

-- Keep in sync with the tag on Workspace.WashBay.Hatchback.
const VEHICLE_TAG = "DirtVehicle"

local Module = {}

function Module:Init()
	DirtSharedService:Configure(WashConfig.Dirt)
	DirtSharedService:SetVehicleTag(VEHICLE_TAG)
end

return Module
