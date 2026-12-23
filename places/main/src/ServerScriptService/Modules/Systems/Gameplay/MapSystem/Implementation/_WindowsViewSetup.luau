--!strict

const CollectionService = game:GetService("CollectionService")

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const MapSharedService = require("../SystemPackage/MapSharedService")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const WindowRules = require("../SystemPackage/WindowRules")

const LOOKS_A_SECOND = 1
-- Neon shows paler and greener than its colour, so this is deeper than lamp light.
const GLOW = Color3.fromRGB(255, 120, 40)

--[[
	Lights the windows of the houses at dusk, on every player's device.
]]
local Module = {}

local function show(pane: BasePart, isLit: boolean)
	pane.Material = if isLit then Enum.Material.Neon else Enum.Material.SmoothPlastic
	pane.Color = if isLit then GLOW else MapSharedService.DarkGlass
	for _, light in pane:GetChildren() do
		if light:IsA("Light") then
			light.Enabled = isLit
		end
	end
end

function Module:Start()
	-- All of them each time, because houses come and go with the map around the
	-- player.
	SchedulerSharedService:Every("Windows", LOOKS_A_SECOND, function()
		local hour = ClockSharedService:GetHour()
		for _, pane in CollectionService:GetTagged(MapSharedService.WindowTag) do
			if pane:IsA("BasePart") then
				show(pane, WindowRules.isLit(WindowRules.getOwn(pane.Position), hour))
			end
		end
	end)
end

return Module
