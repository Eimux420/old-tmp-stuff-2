--!strict

const ArrivalSigns = require(
	"@game/ServerScriptService/Modules/Systems/Core/ArrivalSystem/SystemPackage/ArrivalSigns"
)

--[[
	Holds back what a player should read until they stand somewhere again. While
	they arrive, their screen is dark, and that can take longer than the words stay.
]]
local Module = {}

const waiting: { [Player]: RBXScriptConnection? } = {}

--[[
	Drops what still waits for this player.
]]
function Module.forget(player: Player)
	local connection = waiting[player]
	if connection then
		connection:Disconnect()
		waiting[player] = nil
	end
end

--[[
	Runs tell once, as soon as this player has arrived. What waited for them
	before is dropped.
]]
function Module.tell(player: Player, tell: () -> ())
	Module.forget(player)
	local function look()
		if player:GetAttribute(ArrivalSigns.Place) ~= nil then
			Module.forget(player)
			tell()
		end
	end
	waiting[player] = player:GetAttributeChangedSignal(ArrivalSigns.Place):Connect(look)
	look()
end

return Module
