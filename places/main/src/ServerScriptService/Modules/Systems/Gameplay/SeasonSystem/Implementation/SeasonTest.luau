--!strict

const RunService = game:GetService("RunService")

export type State = "Waiting" | "Green" | "Red" | "Skipped"

-- A line of the pass list
export type Line = {
	Title: string,
	State: State,
	Text: string,
}

-- How the whole test stands, for the list on every screen. The server keeps
-- it as JSON in an attribute.
export type Results = {
	Turn: number,
	Turns: number,
	-- What the test does right now
	Now: string,
	IsRunning: boolean,
	Lines: { Line },
	-- What the pass list has no line for on a PC
	Extras: { string },
}

--[[
	What the season test's server and its screens have to agree on. Its buttons
	and the devices' reports go through the Dev remote.
]]
local Module = {}

-- A player with this attribute is on the season map.
Module.IsThere = "IsOnSeasonMap"
-- A number that goes up each time this player's device shall roll the car it
-- drives and report what the wheels feel (SeasonReport)
Module.Ride = "SeasonTestRide"
-- Tells a player's device to leave a test with several players in Studio.
Module.LeaveGame = "SeasonTestLeaveGame"
-- The workspace's attribute with the Results
Module.Results = "SeasonTestResults"

-- What the Dev remote carries, from a player's device to the server
Module.Commands = {
	Turn = "SeasonTurn",
	Hour = "SeasonHour",
	Weather = "SeasonWeather",
	Leave = "SeasonLeave",
	-- Starts the whole test, or stops it
	Run = "SeasonRun",
	Report = "SeasonReport",
}

-- The hours that the day and night button switches between
Module.Day = 12
Module.Night = 0

-- Studs per second that a car rolls on a ride, and for how long
Module.RollSpeed = 18
Module.RollSeconds = 1
-- Seconds after a turn's fade that the devices read their memory
Module.MemoryAfter = 20

--[[
	Whether a player may use the buttons that change the map for everybody:
	anybody in Studio, and only the owner of the game outside it.
]]
function Module.isTester(player: Player): boolean
	local isOwner = game.CreatorType == Enum.CreatorType.User and game.CreatorId == player.UserId
	return isOwner or RunService:IsStudio()
end

return Module
