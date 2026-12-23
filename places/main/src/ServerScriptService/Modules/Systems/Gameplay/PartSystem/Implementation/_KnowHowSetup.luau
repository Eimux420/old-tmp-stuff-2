--!strict

const KnowHowDrawer = require("./KnowHowDrawer")
const PartServerService = require("../SystemPackage/PartServerService")

-- Tells the part system where a player's Know-how is kept.
local Module = {}

function Module:Init()
	PartServerService:UseKnowHow(KnowHowDrawer)
end

return Module
