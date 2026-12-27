--!strict

const CollectionService = game:GetService("CollectionService")

export type Season = "Winter" | "Summer"
-- Wet is rain in summer and snowfall in winter.
export type Weather = "Clear" | "Wet"

const SEASON = "Season"
const TURN = "SeasonTurn"
const NEXT_TURN = "SeasonNextTurn"
const MIDNIGHT = "SeasonMidnight"
const WEATHER = "SeasonWeather"
const HOUR = "SeasonHour"
const THINGS = "SeasonThingCount"
const MUD = "Mud_"

const NOON = 12
-- Where the light of a room begins, in studs behind the outer face of its walls. A
-- camera that is pressed against the shut door from outside still looks at the yard.
const MIDDLE_OF_WALL = 0.5

--[[
	The one answer to "which season is it?" (file 06, section 12.1), and to what
	goes with it. The server keeps all of it in attributes of the workspace, so
	a player who joins later reads the same answers.
]]
local Module = {}
Module.__index = Module

local getClockHour: (() -> number)? = nil

-- The seconds of the fade that hides the turn: the screens go dark, the land
-- changes, and the screens come back.
Module.FadeOut = 1
Module.Dark = 1
Module.FadeIn = 1
Module.Fade = Module.FadeOut + Module.Dark + Module.FadeIn

-- The names of the attributes, for the service that writes them.
Module.Attributes = {
	Season = SEASON,
	Turn = TURN,
	NextTurn = NEXT_TURN,
	Midnight = MIDNIGHT,
	Weather = WEATHER,
	Hour = HOUR,
	ThingCount = THINGS,
	Mud = MUD,
}

-- The tags of things that belong to one season. A thing with a Things tag
-- leaves the world in the other season. One with a Far tag moves far away
-- instead, because Roblox makes far models only of things that stay.
Module.Tags = {
	Winter = { Things = "WinterThings", Far = "WinterFar" },
	Summer = { Things = "SummerThings", Far = "SummerFar" },
}

-- A part with this tag fills a room from wall to wall. No rain or snow falls
-- there.
Module.RoomTag = "Room"
-- What such a part can say about its room: the colour of the light that its lamps
-- throw back from the walls. In winter nights that light lies on everything they
-- don't shine at. Without it, all that is as blue as the night outside. The room
-- needs walls and a ceiling out of plain blocks that are drawn: Roblox sees no roof
-- in a thin mesh, and lights what is under it with the colour of the sky.
Module.RoomLightAttribute = "RoomLight"
-- That colour for a room with warm bulbs. Roblox also lights the land outside with
-- every colour of it that is brighter than the winter night's own (72, 88, 128), so
-- with more red the snow behind a window would turn violet.
Module.LampLight = Color3.fromRGB(88, 78, 50)

function Module:GetSeason(): Season
	return if workspace:GetAttribute(SEASON) == "Summer" then "Summer" else "Winter"
end

-- How many times the year has turned on this server.
function Module:GetTurn(): number
	return (workspace:GetAttribute(TURN) :: number?) or 0
end

--[[
	The turn whose fade comes next or runs now, and the server time at which
	that fade starts. Nil before the first one is set.
]]
function Module:GetMidnight(): (number?, number)
	return workspace:GetAttribute(MIDNIGHT) :: number?,
		(workspace:GetAttribute(NEXT_TURN) :: number?) or 0
end

function Module:GetWeather(): Weather
	return if workspace:GetAttribute(WEATHER) == "Wet" then "Wet" else "Clear"
end

--[[
	Lets the sky take its hour from a clock on this side, as long as no test
	holds the hour (SeasonServerService:SetHour).
]]
function Module:FollowClock(getHour: () -> number)
	getClockHour = getHour
end

-- The hour that the sky shows, from 0 to 24. Ask on a player's device: the
-- server draws no sky, so it knows only an hour that a test holds.
function Module:GetHour(): number
	local held = workspace:GetAttribute(HOUR) :: number?
	if held then
		return held
	end
	return if getClockHour then getClockHour() else NOON
end

-- How many things with this season's Things tag the server has in the world.
function Module:GetThingCount(): number
	return (workspace:GetAttribute(THINGS) :: number?) or 0
end

-- How deep the mud is on a kind of ground, from 0 to 3 (file 06, section 4.2).
function Module:GetMud(groundId: string): number
	return (workspace:GetAttribute(MUD .. groundId) :: number?) or 0
end

-- inset is how many studs inside the outer face of its walls a room begins.
local function findRoom(position: Vector3, inset: number): BasePart?
	for _, room in CollectionService:GetTagged(Module.RoomTag) do
		if room:IsA("BasePart") then
			local offset = room.CFrame:PointToObjectSpace(position)
			local reach = room.Size / 2 - Vector3.new(inset, 0, inset)
			if
				math.abs(offset.X) <= reach.X
				and math.abs(offset.Y) <= reach.Y
				and math.abs(offset.Z) <= reach.Z
			then
				return room
			end
		end
	end
	return nil
end

function Module:IsIndoors(position: Vector3): boolean
	return findRoom(position, 0) ~= nil
end

-- The light of the room at a place. Nil outdoors, in the outer half of a doorway, and
-- in a room that has none.
function Module:GetRoomLight(position: Vector3): Color3?
	local room = findRoom(position, MIDDLE_OF_WALL)
	return if room then room:GetAttribute(Module.RoomLightAttribute) :: Color3? else nil
end

function Module:OnTurned(handler: () -> ()): RBXScriptConnection
	return workspace:GetAttributeChangedSignal(TURN):Connect(handler)
end

function Module:OnMidnightSet(handler: () -> ()): RBXScriptConnection
	return workspace:GetAttributeChangedSignal(MIDNIGHT):Connect(handler)
end

function Module.other(season: Season): Season
	return if season == "Winter" then "Summer" else "Winter"
end

return Module
