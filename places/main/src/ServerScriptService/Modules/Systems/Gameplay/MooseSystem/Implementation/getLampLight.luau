--!strict

const CollectionService = game:GetService("CollectionService")

const ClockSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockSharedService"
)
const LampRules = require("../SystemPackage/LampRules")
const VehicleSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSharedService"
)

-- What a car has as true while its headlights are on (EngineSystem's Headlights)
const LIGHTS = "Lights"

--[[
	How well the headlights of all cars show a thing at a place now, from 0 to 1.
	In daylight nobody sees them.
]]
local function getLampLight(place: Vector3): number
	if not ClockSharedService:AreLampsOn() then
		return 0
	end
	local best = 0
	for _, car in CollectionService:GetTagged(VehicleSharedService.Tag) do
		if car:IsA("Model") and car:GetAttribute(LIGHTS) == true then
			best = math.max(best, LampRules.shareAt(car:GetPivot(), place))
		end
	end
	return best
end

return getLampLight
