--!strict

const CanRules = require("./CanRules")
const EngineSharedService = require("../SystemPackage/EngineSharedService")
const ItemClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemClientService"
)
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)

type Use = UseClientService.Use

--[[
	What the petrol cap of a van and a petrol pump say to a player with a jerrycan in
	their hands. Nobody else needs these buttons, so nobody else has them.
]]
local Module = {}

-- The litres in the can that this player holds, or nil without one
local function readCan(): number?
	local thing = ItemClientService:GetCarried()
	if thing == nil or thing.Type ~= CanRules.Type then
		return nil
	end
	local litres = thing.Model:GetAttribute(CanRules.Attribute)
	return if typeof(litres) == "number" then litres else nil
end

local function say(use: Use, button: CanRules.Button?): Use?
	if button == nil then
		return nil
	end
	use.Text, use.Note = button.Text, button.Note
	if not button.IsReady then
		-- Nobody has to hold it for seconds to hear why.
		use.Hold = nil
	end
	return use
end

function Module:Init()
	UseClientService:Change(CanRules.PourUse, function(use: Use): Use?
		local litres = readCan()
		local van = use.Place:FindFirstAncestorOfClass("Model")
		if litres == nil or van == nil then
			return nil
		end
		return say(use, CanRules.atVan(litres, EngineSharedService:ReadFuel(van)))
	end)
	UseClientService:Change(CanRules.FillUse, function(use: Use): Use?
		local litres = readCan()
		return if litres then say(use, CanRules.atPump(litres, Prices.Fees.Petrol)) else nil
	end)
end

return Module
