--!strict

--[[
	How far and how bright the headlights of a van are shown, without anything of
	the world in it.
]]
local Module = {}

-- A bright patch on the road, from the lamps to the 143 studs of file 01, section
-- 12.6. At each stop: studs ahead of the lamps, half its width, and how much of
-- its light is there. It is about as wide as the lane, because a wider one would hang in
-- the air behind the snow bank.
export type Stop = { Ahead: number, Half: number, Share: number }
Module.Stops = {
	{ Ahead = 3, Half = 4, Share = 0 },
	{ Ahead = 14, Half = 7, Share = 1 },
	{ Ahead = 34, Half = 9, Share = 0.8 },
	{ Ahead = 62, Half = 10, Share = 0.55 },
	{ Ahead = 98, Half = 10.5, Share = 0.3 },
	{ Ahead = 143, Half = 10.5, Share = 0 },
} :: { Stop }
Module.Reach = 143

-- A light of Roblox reaches this far at most.
const LAMP_REACH = 60
-- The lamps' own light is whole up to the first speed, in km/h, and gone from the
-- second one on.
const SLOW, FAST = 15, 30
-- What stands steeper than this is a wall, and what lies flatter is a hill.
const WALL = 0.5
-- Light goes past what is thinner than this in studs, such as a trunk or a pole.
const THIN = 5
-- The hours at which the patch begins to fade in the morning and has faded, and
-- at which it comes back in the evening. Then a part of it is left by day.
const DAWN, DAY, DUSK, NIGHT = 7, 8.5, 15.5, 17
const BY_DAY = 0.1

--[[
	How far a lamp of the van shines when a wall is this far ahead, or nothing is.
	Where a device draws no shadows, a light goes through every wall. So it ends a
	little behind the wall.
]]
function Module.reachOf(toWall: number?): number
	return if toWall then math.min(1.3 * toWall + 3, LAMP_REACH) else LAMP_REACH
end

--[[
	How much of the lamps' own light there is at a speed in km/h, from 0 to 1. On
	phones Roblox lights the world piece by piece and too slowly for a car that
	drives: the light falls into the cab, or behind the van.
]]
function Module.lampShareAt(speed: number): number
	return math.clamp((FAST - speed) / (FAST - SLOW), 0, 1)
end

--[[
	How strong the patch is at an hour of the clock, from 0 to 1. In daylight
	nobody sees headlights on the snow.
]]
function Module.patchShareAt(hour: number): number
	local light = if hour < 12
		then (hour - DAWN) / (DAY - DAWN)
		else (NIGHT - hour) / (NIGHT - DUSK)
	return math.lerp(1, BY_DAY, math.clamp(light, 0, 1))
end

--[[
	Whether something of this size stops the light.
]]
function Module.isWide(size: Vector3): boolean
	local least = math.min(size.X, size.Y, size.Z)
	local most = math.max(size.X, size.Y, size.Z)
	return size.X + size.Y + size.Z - least - most >= THIN
end

function Module.isSteep(normal: Vector3): boolean
	return math.abs(normal.Y) < WALL
end

return Module
