--!strict

const EngineClientService = require("../SystemPackage/EngineClientService")
const VanView = require("@self/VanView")

--[[
	Shows what every engine does on the van it is in: the shaking engine, the
	fan, the smoke, the choke knob and the dials.
]]
local Module = {}

function Module:Init()
	EngineClientService:Follow(VanView.new)
end

return Module
