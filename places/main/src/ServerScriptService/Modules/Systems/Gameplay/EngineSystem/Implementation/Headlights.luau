--!strict

const RearLamps = require("./RearLamps")

const POINTS = { "headlight_l", "headlight_r" }
const ATTRIBUTE = RearLamps.LightsAttribute

--[[
	The headlights of a van. The server turns them on and off, and everybody sees
	it.
]]
local Module = {}

-- The CarControl control: 1 for on and 0 for off.
Module.Control = "lights"

function Module.isOn(model: Model): boolean
	return model:GetAttribute(ATTRIBUTE) == true
end

function Module.set(model: Model, isOn: boolean)
	model:SetAttribute(ATTRIBUTE, isOn)
	for _, name in POINTS do
		local point = model:FindFirstChild(name, true)
		local light = point and point:FindFirstChildOfClass("SpotLight")
		if light then
			light.Enabled = isOn
		end
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Name == "Headlight" then
			part.Material = if isOn then Enum.Material.Neon else Enum.Material.SmoothPlastic
		end
	end
	RearLamps.refresh(model)
end

return Module
