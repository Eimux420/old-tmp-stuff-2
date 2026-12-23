--!strict

const Players = game:GetService("Players")

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const VanRules = require("./VanRules")
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

--[[
	Whether somebody else needs a farm's van where it is, so that it can't come home
	with this player. A friend from another farm counts too: they may have come along
	in it, and stand in the village without a van of their own.
]]
local function isVanNeeded(farmId: string, except: Player): boolean
	local farm = FarmServerService:GetFarm(farmId)
	local van = if farm then VehicleServerService:Find(farm.VanId) else nil
	if farm == nil or van == nil then
		return false
	end
	local others: { VanRules.Other } = {}
	for _, player in Players:GetPlayers() do
		local body, home = player.Character, FarmServerService:GetFarmOf(player)
		if player == except or body == nil or home == nil then
			continue
		end
		local places = { farm.Frame.Position }
		if home.Id ~= farmId then
			table.insert(places, home.Frame.Position)
			local theirs = VehicleServerService:Find(home.VanId)
			if theirs then
				table.insert(places, theirs:GetPivot().Position)
			end
		end
		table.insert(others, { At = body:GetPivot().Position, Else = places })
	end
	return VanRules.isNeeded(van:GetPivot().Position, others)
end

return isVanNeeded
