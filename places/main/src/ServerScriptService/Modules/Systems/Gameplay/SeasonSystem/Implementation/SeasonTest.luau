--!strict

const RunService = game:GetService("RunService")

--[[
	What the season test's server and its screens have to agree on. Its buttons
	go through the Dev remote.
]]
local Module = {}

-- A player with this attribute is on the season map.
Module.IsThere = "IsOnSeasonMap"

-- What the Dev remote carries, from a player's device to the server
Module.Commands = {
	Turn = "SeasonTurn",
	Hour = "SeasonHour",
	Weather = "SeasonWeather",
	Leave = "SeasonLeave",
}

-- The hours that the day and night button switches between
Module.Day = 12
Module.Night = 0

--[[
	Whether a player may use the buttons that change the map for everybody:
	anybody in Studio, and only the owner of the game outside it.
]]
function Module.isTester(player: Player): boolean
	local isOwner = game.CreatorType == Enum.CreatorType.User and game.CreatorId == player.UserId
	return isOwner or RunService:IsStudio()
end

return Module
