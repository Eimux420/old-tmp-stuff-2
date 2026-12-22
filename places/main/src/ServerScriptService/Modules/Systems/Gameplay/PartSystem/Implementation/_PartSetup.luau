--!strict

const PartSharedService = require("../SystemPackage/PartSharedService")

--[[
	The Kettu's own places for the part system: what is worked on together, and
	the words for slots that take the same part.
]]
local Module = {}

const AREAS = {
	{ "wheel_fl", "corner_fl" },
	{ "wheel_fr", "corner_fr" },
}

const SIDES: { [string]: string? } = {
	corner_fl = "left",
	corner_fr = "right",
	wheel_fl = "front left",
	wheel_fr = "front right",
	wheel_rl = "rear left",
	wheel_rr = "rear right",
}

function Module:Init()
	PartSharedService:SetAreas(AREAS)
	PartSharedService:SetSides(SIDES)
end

return Module
