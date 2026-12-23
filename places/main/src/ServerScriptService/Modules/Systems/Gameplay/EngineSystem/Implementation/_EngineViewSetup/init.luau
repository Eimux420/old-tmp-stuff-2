--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const FarBeam = require("@self/FarBeam")
const VanView = require("@self/VanView")

--[[
	Shows what every engine does on the van it is in: the fan, the smoke, the choke
	knob, the key and the dials, how it shakes those inside, and how far its lights
	reach.
]]
local Module = {}

function Module:Init()
	EngineClientService:Follow(VanView.new)
	EngineClientService:Follow(FarBeam.new)
end

return Module
