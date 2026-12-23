--!strict

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const SurvivalSharedService = require("./SurvivalSharedService")

const source = Vide.source

-- Who says that the player is down
const WHO = "Survival"

--[[
	What this player's device knows of their own warmth. The server tells it.
	Each of these is a Vide source, to read and not to write.
]]
local Module = {}

-- In %, or nil until the server has said it
Module.Warmth = source(nil :: number?)
-- How fast it changes, in % a minute
Module.Change = source(0)
-- Whether the player has fainted and isn't home yet
Module.IsOut = source(false)

function Module:Init()
	NetClientService:Listen("Delta", function(name: string, value: number)
		if name == SurvivalSharedService.WarmthMessage then
			Module.Warmth(value)
		elseif name == SurvivalSharedService.ChangeMessage then
			Module.Change(value)
		elseif name == SurvivalSharedService.FaintMessage then
			-- So no key does anything behind the white screen.
			UseClientService:SetState(WHO, if value == 1 then "Down" else nil)
			Module.IsOut(value == 1)
		end
	end)
end

return Module
