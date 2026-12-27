--!strict

const CollectionService = game:GetService("CollectionService")

const ClockSharedService = require("../../SystemPackage/ClockSharedService")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)

const LOOKS_A_SECOND = 2
const GLOW = Color3.fromRGB(255, 220, 160)
const DARK_GLASS = Color3.fromRGB(150, 152, 156)

--[[
	Switches the street lamps on at dusk and off when the morning is light.
]]
local Module = {}

local function show(head: BasePart, isOn: boolean)
	head.Material = if isOn then Enum.Material.Neon else Enum.Material.SmoothPlastic
	head.Color = if isOn then GLOW else DARK_GLASS
	for _, light in head:GetChildren() do
		if light:IsA("Light") then
			light.Enabled = isOn
		end
	end
end

function Module.start()
	-- All of them each time, because lamps come and go with the map around the
	-- player, and a lamp's light can come after its head.
	SchedulerSharedService:Every("StreetLamps", LOOKS_A_SECOND, function()
		local isOn = ClockSharedService:AreLampsOn()
		for _, head in CollectionService:GetTagged(MapSharedService.StreetLampTag) do
			if head:IsA("BasePart") then
				show(head, isOn)
			end
		end
	end)
end

return Module
