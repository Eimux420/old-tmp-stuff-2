--!strict

const SprayTypes = require("./SprayTypes")

local Module = {}
Module.__index = Module

local settings: SprayTypes.SpraySettings? = nil
local bayZoneTag: string? = nil

--[[
	Sets the spray tuning. A setup calls this in Init, before the services read
	it in Start.
]]
function Module:Configure(newSettings: SprayTypes.SpraySettings)
	settings = newSettings
end

function Module:GetSettings(): SprayTypes.SpraySettings
	assert(settings, "SpraySharedService:Configure was not called during Init")
	return settings
end

--[[
	Sets the CollectionService tag on the parts that mark where a wash bay is.
	A player inside one holds the pressure washer. A setup calls this in Init.
]]
function Module:SetBayZoneTag(tag: string)
	bayZoneTag = tag
end

function Module:GetBayZoneTag(): string
	assert(bayZoneTag, "SpraySharedService:SetBayZoneTag was not called during Init")
	return bayZoneTag
end

return Module
