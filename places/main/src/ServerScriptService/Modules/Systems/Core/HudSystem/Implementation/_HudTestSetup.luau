--!strict

const DevToolsClientService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsClientService"
)
const HudClientService = require("../SystemPackage/HudClientService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A button on the test panel that fills the places on the screen which nothing
	fills yet, for as long as you want to look at them.
]]
local Module = {}

const WARNING = "hud-test"

local takeAway: (() -> ())? = nil

local function bars(): Instance
	return create("TextLabel")({
		Name = "TestBars",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = Theme.PanelTransparency,
		Font = Theme.Bold,
		Text = "Bars",
		TextColor3 = Theme.Words,
		TextSize = 16,
		create("UICorner")({ CornerRadius = Theme.Corner }),
	} :: any)
end

local function toggle()
	if takeAway then
		takeAway()
		takeAway = nil
		HudClientService:SetGoal(nil)
		HudClientService:EndWarning(WARNING)
		return
	end
	takeAway = HudClientService:Fill("Bars", bars)
	HudClientService:SetGoal("Buy a battery at Mirja's shop")
	HudClientService:Warn(WARNING, "Weather", "This is where a warning stands")
end

function Module:Init()
	DevToolsClientService:AddButton({
		Group = "Screen",
		Text = "Every place",
		OnTap = toggle,
	})
end

return Module
