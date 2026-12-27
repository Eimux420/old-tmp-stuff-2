--!strict

const NetClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobSharedService = require("./JobSharedService")
const LogsRules = require("./LogsRules")

const source = Vide.source

--[[
	What this player's device knows of the logs for Mirja's shop, and of what is on her
	board. The server tells it.
]]
local Module = {}

-- How many logs this player has brought, or nil without the job
Module.Brought = source(nil :: number?)
-- How many logs of the job are in hands or on a van
Module.Loaded = source(0)
-- Whether one is in this player's own hands
Module.HoldsLog = source(false)
-- What the board has for this player
Module.HasLetters = source(true)
Module.HasLogs = source(false)
-- What the clock shows when they find work again, or nil while there is some
Module.NextWork = source(nil :: string?)

--[[
	Whether there are logs left on the woodpile for this player.
]]
function Module:IsPileNeeded(): boolean
	local brought = Module.Brought()
	return brought ~= nil and LogsRules.marks(brought, Module.Loaded(), false).Pile
end

--[[
	Whether the board has no letters, but there are logs for this player: on the board, or
	still to bring.
]]
function Module:HasOnlyLogs(): boolean
	return not Module.HasLetters() and (Module.HasLogs() or Module.Brought() ~= nil)
end

function Module:Init()
	NetClientService:Listen("Delta", function(name: string, first: any, second: any, third: any)
		if name == JobSharedService.LogsMessage then
			Module.Loaded(second)
			Module.HoldsLog(third)
			Module.Brought(first)
		elseif name == JobSharedService.BoardMessage then
			Module.HasLetters(first)
			Module.HasLogs(second)
			Module.NextWork(third)
		end
	end)
end

return Module
