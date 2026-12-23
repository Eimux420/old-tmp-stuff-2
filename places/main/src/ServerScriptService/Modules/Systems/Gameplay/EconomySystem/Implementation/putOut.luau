--!strict

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

-- How high above the counter a thing comes, so that it lands on it
const DROP = 0.5

--[[
	Gives a buyer the part they bought, straight into their hands. The button under
	the sample needs empty hands, so the same key can't buy a second one by mistake.
	Where they can't take it, it stands on this spot of the counter. What a guest buys
	belongs to the farm that they play on, and stays there when they leave. Once that
	farm's owner has gone, it belongs to their own, or it would be lost.
]]
return function(buyer: Player, partType: string, spot: CFrame)
	local farm = FarmServerService:GetFarmOf(buyer)
	local farmId = if farm and not SaveServerService:HasLeft(farm.Id)
		then farm.Id
		else ThingId.farmOfPlayer(buyer.UserId)
	local uid = ItemServerService:Add(farmId, {
		Type = partType,
		At = spot * CFrame.new(0, DROP, 0),
	})
	ItemServerService:PickUp(buyer, uid)
end
