--!strict

const DirtTypes = require("./DirtTypes")

local Module = {}
Module.__index = Module

-- The server sets this attribute on each vehicle model, so clients can match
-- network messages to models.
Module.VehicleIdAttribute = "DirtVehicleId"

local settings: DirtTypes.DirtSettings? = nil
local vehicleTag: string? = nil

--[[
	Sets the dirt tuning. A setup calls this in Init, before the services read
	it in Start.
]]
function Module:Configure(newSettings: DirtTypes.DirtSettings)
	settings = newSettings
end

function Module:GetSettings(): DirtTypes.DirtSettings
	assert(settings, "DirtSharedService:Configure was not called during Init")
	return settings
end

--[[
	Sets the CollectionService tag that marks a Model as a vehicle that gets
	dirty. A setup calls this in Init.
]]
function Module:SetVehicleTag(tag: string)
	vehicleTag = tag
end

function Module:GetVehicleTag(): string
	assert(vehicleTag, "DirtSharedService:SetVehicleTag was not called during Init")
	return vehicleTag
end

return Module
