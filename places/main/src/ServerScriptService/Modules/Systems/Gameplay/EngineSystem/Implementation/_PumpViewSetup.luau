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
	tank costs for the van beside it, or why it gives nothing.
]]
local Module = {}

function Module:Init()
	UseClientService:Change(PumpButton.Use, function(use: Use): Use?
		local place = UseSharedService.positionOf(use.Place)
		local van = PumpButton.findVan(Players.LocalPlayer, place)
		use.Note = PumpButton.note(van, Prices.Fees.Petrol)
		return use
	end)
end

return Module
