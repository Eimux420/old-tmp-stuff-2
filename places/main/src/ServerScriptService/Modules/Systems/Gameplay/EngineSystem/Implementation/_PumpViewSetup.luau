--!strict

const Players = game:GetService("Players")

const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const PumpButton = require("./PumpButton")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const UseSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseSharedService"
)

type Use = UseClientService.Use

--[[
	What the button of a petrol pump says to this player before they press it: what a full
	tank costs for the van beside it, or that there is none. A van with a full tank needs
	no button, and it would lie on the numbers while they run up.
]]
local Module = {}

function Module:Init()
	UseClientService:Change(PumpButton.Use, function(use: Use): Use?
		local place = UseSharedService.positionOf(use.Place)
		local van = PumpButton.findVan(Players.LocalPlayer, place)
		use.Note = PumpButton.note(van, Prices.Fees.Petrol)
		return if use.Note then use else nil
	end)
end

return Module
