--!strict

const CollectionService = game:GetService("CollectionService")

const EngineSharedService = require("../SystemPackage/EngineSharedService")
const FuelRules = require("../SystemPackage/FuelRules")
const MoneyRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/MoneyRules"
)
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

--[[
	The button of a petrol pump: which vehicle it fills, and what that costs. The server
	and the players' devices both ask here, so the button says what a press does.
]]
local Module = {}

-- What the id of its use begins with
Module.Use = "fillup"
Module.Text = "Fill up"
-- What the pump says without a vehicle that its hose reaches
Module.TooFar = "Bring the van closer"

-- Studs from a pump to the nearest side of a vehicle: about 4 metres. It reaches one that
-- stands in the middle of the lane beside it.
const HOSE = 14

-- Studs from a place to the nearest side of a vehicle
local function getDistance(model: Model, place: Vector3): number
	local frame, size = model:GetBoundingBox()
	local offset = frame:PointToObjectSpace(place)
	return (offset - offset:Max(-size / 2):Min(size / 2)).Magnitude
end

--[[
	The vehicle that a pump at this place fills for a player, or nil: the nearest one with
	an engine that the hose reaches and that they may use.
]]
function Module.findVan(player: Player, place: Vector3): Model?
	local nearest: Model? = nil
	local shortest = HOSE
	for _, model in CollectionService:GetTagged(EngineSharedService.Tag) do
		if model:IsA("Model") then
			local distance = getDistance(model, place)
			local farmId = ThingId.farmOf(EngineSharedService:GetUid(model))
			if distance <= shortest and Permissions:May(player, "Use", farmId) then
				nearest, shortest = model, distance
			end
		end
	end
	return nearest
end

--[[
	What it costs to fill up something with room for so many litres, such as
	"25 L for 63 D", or nil when it is full. price is for a litre.
]]
function Module.offer(room: number, price: number): string?
	if room < FuelRules.Least then
		return nil
	end
	return `{FuelRules.words(room)} for {MoneyRules.words(FuelRules.cost(room, price))}`
end

--[[
	What the button says in small with this vehicle beside the pump, or with none. It is
	nil for one with a full tank, which needs no button.
]]
function Module.note(van: Model?, price: number): string?
	if van == nil then
		return "bring the van closer"
	end
	return Module.offer(FuelRules.Tank - EngineSharedService:ReadFuel(van), price)
end

return Module
