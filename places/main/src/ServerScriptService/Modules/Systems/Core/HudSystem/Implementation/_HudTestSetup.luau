--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const HudClientService = require("../SystemPackage/HudClientService")

--[[
	A button on the test panel that fills the places on the screen which nothing
	fills yet, for as long as you want to look at them.
]]
local Module = {}

const WARNING = "hud-test"

local isOn = false

local function toggle()
	isOn = not isOn
	if isOn then
		HudClientService:SetGoal("Buy a battery", "At Mirja's shop")
		HudClientService:Warn(WARNING, "Weather", "This is where a warning stands")
	else
		HudClientService:SetGoal(nil)
		HudClientService:EndWarning(WARNING)
	end
end

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Screen",
		Text = "Every place",
		OnTap = toggle,
	})
end

return Module
