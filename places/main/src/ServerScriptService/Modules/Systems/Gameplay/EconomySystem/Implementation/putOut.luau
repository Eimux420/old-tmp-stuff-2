--!strict

const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

-- How high above the counter a thing comes, so that it lands on it
const DROP = 0.5

--[[
	Gives a buyer the part they bought, straight into their hands. The button under
	the sample needs empty hands, so the same key can't buy a second one by mistake.
	Where they can't take it, it stands on this spot of the counter.
]]
return function(buyer: Player, partType: string, spot: CFrame)
	local uid = ItemServerService:Add(ThingId.farmOfPlayer(buyer.UserId), {
		Type = partType,
		At = spot * CFrame.new(0, DROP, 0),
	})
	ItemServerService:PickUp(buyer, uid)
end
