--!strict

const PartSharedService = require("../SystemPackage/PartSharedService")

--[[
	The Kettu's own places for the part system: what is worked on together, the
	words for slots that take the same part, and from where to look at those
	whose bolts face up.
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

const VIEWS: { [string]: Vector3? } = {
	-- Through the left door, under the seat
	seat_d = Vector3.new(-1, 0.21, 0.1),
	-- Over the nose
	battery = Vector3.new(0.15, 0.75, -1),
}

function Module:Init()
	PartSharedService:SetAreas(AREAS)
	PartSharedService:SetSides(SIDES)
	PartSharedService:SetViews(VIEWS)
end

return Module
