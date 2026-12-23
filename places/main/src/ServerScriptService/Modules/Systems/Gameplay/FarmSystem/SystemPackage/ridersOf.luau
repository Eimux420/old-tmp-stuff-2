--!strict

const Players = game:GetService("Players")

const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

--[[
	Everybody who sits in a car of this farm, wherever it is and wherever they are
	at home.
]]
local function ridersOf(farmId: string): { Player }
	local riders: { Player } = {}
	for _, car in VehicleServerService:GetCars() do
		local uid = car:GetAttribute("Uid")
		if typeof(uid) ~= "string" or ThingId.farmOf(uid) ~= farmId then
			continue
		end
		for _, seat in car:GetDescendants() do
			local occupant = if seat:IsA("Seat") then seat.Occupant else nil
			local rider = if occupant and occupant.Parent
				then Players:GetPlayerFromCharacter(occupant.Parent :: Model)
				else nil
			if rider then
				table.insert(riders, rider)
			end
		end
	end
	return riders
end

return ridersOf
