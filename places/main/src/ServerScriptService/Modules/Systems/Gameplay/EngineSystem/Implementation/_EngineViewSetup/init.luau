--!strict

const DriverHand = require("@self/DriverHand")
const EngineClientService = require("../SystemPackage/EngineClientService")
const FarBeam = require("@self/FarBeam")
const VanView = require("@self/VanView")
const WindscreenFrost = require("@self/WindscreenFrost")

-- Studs from the camera from which on nobody sees the smoke, and the headlights
const VAN_SEEN = 300
const LIGHT_SEEN = 500
-- The camera of somebody who sits in the van is never farther away.
const SAT_IN = 60

--[[
	Shows what every engine does on the van it is in: the fan, the smoke, the choke
	knob, the key and the dials, the driver's hand on them, how it shakes those inside,
	how far its lights reach, and the frost that its heater melts.
]]
local Module = {}

function Module:Init()
	EngineClientService:Follow(VAN_SEEN, VanView.new)
	EngineClientService:Follow(SAT_IN, DriverHand.new)
	EngineClientService:Follow(LIGHT_SEEN, FarBeam.new)
	EngineClientService:Follow(SAT_IN, WindscreenFrost.new)
end

return Module
