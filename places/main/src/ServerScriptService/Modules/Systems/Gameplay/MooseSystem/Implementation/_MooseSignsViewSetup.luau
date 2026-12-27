--!strict

const CollectionService = game:GetService("CollectionService")

const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const getLampLight = require("./getLampLight")
const setShine = require("../SystemPackage/setShine")

const LOOKS_A_SECOND = 15
const LOOK: setShine.Look = {
	Colour = Color3.fromRGB(255, 226, 110),
	-- Its lamp stands still, so its light is there in time. More colour hides the red rim.
	FarCover = 0.25,
	Brightness = 2.5,
	Range = 18,
	Lamp = Vector3.new(0, 14, 6),
	Aim = 7,
}

--[[
	Makes the signs that warn of a moose shine back the headlights of a car, on
	every player's device.
]]
local Module = {}

function Module:Start()
	-- All of them each time, because signs come and go with the map around the
	-- player.
	SchedulerSharedService:Every("MooseSigns", LOOKS_A_SECOND, function()
		for _, sign in CollectionService:GetTagged(MapSharedService.MooseSignTag) do
			if sign:IsA("Model") then
				local light, from = getLampLight(sign:GetPivot().Position)
				setShine(sign, light, from, LOOK)
			end
		end
	end)
end

return Module
