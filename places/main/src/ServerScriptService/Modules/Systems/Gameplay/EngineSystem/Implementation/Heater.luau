--!strict

const NORMAL, HIGH = 0, 1
const ATTRIBUTE = "Heater"

--[[
	The heater of a van. It blows as long as the engine runs, and the driver can
	turn it up. The server keeps on the van how high it is, so everybody in the van
	hears the fan and sees the slider.
]]
local Module = {}

-- The CarControl control: 0 for normal and 1 for high.
Module.Control = "heater"

function Module.isHigh(model: Model): boolean
	return model:GetAttribute(ATTRIBUTE) == HIGH
end

function Module.set(model: Model, isHigh: boolean)
	model:SetAttribute(ATTRIBUTE, if isHigh then HIGH else NORMAL)
end

return Module
