--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const FarBeam = require("@self/FarBeam")
const VanView = require("@self/VanView")

-- Studs from the camera from which on nobody sees the smoke, and the headlights
const VAN_SEEN = 300
const LIGHT_SEEN = 500

--[[
	Shows what every engine does on the van it is in: the fan, the smoke, the choke
	knob, the key and the dials, how it shakes those inside, and how far its lights
	reach.
]]
local Module = {}

function Module:Init()
	EngineClientService:Follow(VAN_SEEN, VanView.new)
	EngineClientService:Follow(LIGHT_SEEN, FarBeam.new)
end

return Module
