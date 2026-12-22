--!strict

export type Season = "Winter" | "Summer"

const SEASON = "Season"
const TURN = "SeasonTurn"
const MIDNIGHT = "SeasonMidnight"
const MUD = "Mud_"

--[[
	The one answer to "which season is it?" (file 06, section 12.1). The server
	keeps it in attributes of the workspace, so a player who joins later reads
	the same answer.
]]
local Module = {}
Module.__index = Module

-- The seconds of the fade that hides the turn: the screens go dark, the land
-- changes, and the screens come back.
Module.FadeOut = 1
Module.Dark = 1
Module.FadeIn = 1
Module.Fade = Module.FadeOut + Module.Dark + Module.FadeIn

function Module:GetSeason(): Season
	return if workspace:GetAttribute(SEASON) == "Summer" then "Summer" else "Winter"
end

-- How many times the year has turned on this server.
function Module:GetTurn(): number
	return (workspace:GetAttribute(TURN) :: number?) or 0
end

-- The server time at which the fade of the last or the coming turn starts.
function Module:GetMidnight(): number?
	return workspace:GetAttribute(MIDNIGHT) :: number?
end

-- How deep the mud is on a kind of ground, from 0 to 3 (file 06, section 4.2).
function Module:GetMud(groundId: string): number
	return (workspace:GetAttribute(MUD .. groundId) :: number?) or 0
end

function Module:OnTurned(handler: () -> ()): RBXScriptConnection
	return workspace:GetAttributeChangedSignal(TURN):Connect(handler)
end

function Module:OnMidnightSet(handler: () -> ()): RBXScriptConnection
	return workspace:GetAttributeChangedSignal(MIDNIGHT):Connect(handler)
end

function Module:OnMudChanged(groundId: string, handler: () -> ()): RBXScriptConnection
	return workspace:GetAttributeChangedSignal(MUD .. groundId):Connect(handler)
end

function Module.other(season: Season): Season
	return if season == "Winter" then "Summer" else "Winter"
end

-- The names of the attributes, for the service that writes them.
Module.Attributes = {
	Season = SEASON,
	Turn = TURN,
	Midnight = MIDNIGHT,
	Mud = MUD,
}

return Module
