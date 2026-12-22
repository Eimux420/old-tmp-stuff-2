--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const VanView = require("@self/VanView")

--[[
	Shows what every engine does on the van it is in: the fan, the smoke, the choke
	knob, the key and the dials, and how it shakes those inside.
]]
local Module = {}

function Module:Init()
	EngineClientService:Follow(VanView.new)
end

return Module
