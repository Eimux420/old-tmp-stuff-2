--!strict

const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)

-- How high above the counter a thing comes, so that it lands on it
const DROP = 0.5

--[[
	Gives a buyer the part they bought, straight into their hands, wherever at the
	counter they stand. The button under the sample needs empty hands, so the same key
	can't buy a second one by mistake. Where they can't take it, it stands on this spot
	of the counter. What a guest buys belongs to the farm that they play on, and stays
	there when they leave (FarmServerService:GetKeeperOf).
]]
return function(buyer: Player, partType: string, spot: CFrame)
	local uid = ItemServerService:Add(FarmServerService:GetKeeperOf(buyer), {
		Type = partType,
		At = spot * CFrame.new(0, DROP, 0),
	})
	ItemServerService:Give(buyer, uid)
end
