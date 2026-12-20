--!strict

const WashConfig = require("@game/ServerScriptService/Modules/Config/WashConfig")

const SpraySharedService = require("../SystemPackage/SpraySharedService")

-- Keep in sync with the tag on Workspace.WashBay.Zone.
const BAY_ZONE_TAG = "WashBayZone"

local Module = {}

function Module:Init()
	SpraySharedService:Configure(WashConfig.Spray)
	SpraySharedService:SetBayZoneTag(BAY_ZONE_TAG)
end

return Module
