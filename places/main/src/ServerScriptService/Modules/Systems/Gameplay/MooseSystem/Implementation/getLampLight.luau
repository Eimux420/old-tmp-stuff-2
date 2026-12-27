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
	How well the headlights of all cars show a thing at a place now, from 0 to 1,
	and where the car is that shows it best. In daylight nobody sees them.
]]
local function getLampLight(place: Vector3): (number, Vector3)
	local best, from = 0, place
	if not ClockSharedService:AreLampsOn() then
		return best, from
	end
	for _, car in CollectionService:GetTagged(VehicleSharedService.Tag) do
		if car:IsA("Model") and car:GetAttribute(LIGHTS) == true then
			local pivot = car:GetPivot()
			local share = LampRules.shareAt(pivot, place)
			if share > best then
				best, from = share, pivot.Position
			end
		end
	end
	return best, from
end

return getLampLight
