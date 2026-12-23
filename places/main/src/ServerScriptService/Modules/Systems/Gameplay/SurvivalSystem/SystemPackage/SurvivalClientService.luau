--!strict

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const SurvivalSharedService = require("./SurvivalSharedService")

const source = Vide.source

-- Who says that the player is down
const WHO = "Survival"

--[[
	What this player's device knows of their own bars. The server tells it.
	Each of these is a Vide source, to read and not to write.
]]
local Module = {}

-- In %, or nil until the server has said it
Module.Warmth = source(nil :: number?)
-- How fast it changes, in % a minute
Module.Change = source(0)
Module.Hunger = source(nil :: number?)
-- Whether the player has fainted and isn't home yet
Module.IsOut = source(false)
-- Whether the last time was from hunger. It stays while the screen clears.
Module.IsStarved = source(false)

--[[
	How hungry the player is. It is a source as well.
]]
function Module.HungerStage(): Needs.HungerStage
	local bars = Needs.forNewPlayer()
	local hunger = Module.Hunger()
	if hunger then
		-- The server rounds up, so 19.9% comes as 20, and that is below 20 as well.
		bars.Hunger = hunger - 0.5
	end
	return Needs.hungerStage(bars)
end

function Module:Init()
	NetClientService:Listen("Delta", function(name: string, value: number)
		if name == SurvivalSharedService.WarmthMessage then
			Module.Warmth(value)
		elseif name == SurvivalSharedService.ChangeMessage then
			Module.Change(value)
		elseif name == SurvivalSharedService.FaintMessage then
			local isOut = value ~= SurvivalSharedService.Awake
			-- So no key does anything behind the white screen.
			UseClientService:SetState(WHO, if isOut then "Down" else nil)
			if isOut then
				Module.IsStarved(value == SurvivalSharedService.FaintCodes.Hunger)
			end
			Module.IsOut(isOut)
		elseif name == SurvivalSharedService.HungerMessage then
			Module.Hunger(value)
		end
	end)
end

return Module
