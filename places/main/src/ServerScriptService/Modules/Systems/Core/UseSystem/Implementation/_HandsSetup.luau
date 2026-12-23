--!strict

const Players = game:GetService("Players")

const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const ItemWorld =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemWorld")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")

const UseClientService = require("../SystemPackage/UseClientService")

--[[
	Tells the one button what the player holds in their hands, so that it can say
	"Put the battery down first".
]]
local Module = {}

const localPlayer = Players.LocalPlayer

local function nameInHands(): string?
	local character = localPlayer.Character
	local body = if character then character.PrimaryPart else nil
	if body == nil then
		return nil
	end
	local mine = Places.inHands(localPlayer.UserId)
	for _, thing in ItemWorld.things(body.Position) do
		if thing.At == mine then
			return string.lower(ItemSharedService:NameOf(thing.Type))
		end
	end
	return nil
end

function Module:Init()
	UseClientService:SetHandsReader(nameInHands)
end

return Module
