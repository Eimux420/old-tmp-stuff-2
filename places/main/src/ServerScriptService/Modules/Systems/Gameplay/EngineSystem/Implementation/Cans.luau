--!strict

const CanRules = require("./CanRules")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

--[[
	The jerrycans on the server: what they tell the devices, and the one that a player
	has in their hands.
]]
local Module = {}

local function findHeld(player: Player): ItemServerService.Item?
	local item = ItemServerService:GetCarried(player)
	return if item and item.Record.t == CanRules.Type then item else nil
end

-- Writes on the model of a can how much is in it.
function Module.show(model: Instance, litres: number)
	model:SetAttribute(CanRules.Attribute, litres)
	model:SetAttribute(ItemSharedService.Note, CanRules.describe(litres))
end

-- The litres in the can that a player holds, or nil for somebody without one.
function Module.read(player: Player): number?
	local can = findHeld(player)
	return if can then CanRules.read(can.Record) else nil
end

-- Makes a can as heavy in its player's hands as what is in it.
function Module.weigh(player: Player)
	local litres = Module.read(player)
	if litres then
		UseServerService:SetHands(player, CanRules.weigh(litres))
	end
end

-- Changes how much is in the can that a player holds.
function Module.write(player: Player, litres: number)
	local can = findHeld(player)
	if can then
		can.Record.x = CanRules.toValues(litres)
		Module.show(can.Model, CanRules.read(can.Record))
		Module.weigh(player)
	end
end

return Module
