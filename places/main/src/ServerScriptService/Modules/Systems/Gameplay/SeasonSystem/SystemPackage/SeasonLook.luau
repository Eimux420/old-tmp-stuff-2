--!strict

const SeasonSharedService = require("./SeasonSharedService")

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

--[[
	How the light, the air and the sky look. Names that start with Air belong to
	the Atmosphere, and those that start with Cloud to the Clouds.
]]
export type Look = {
	Brightness: number,
	Exposure: number,
	Ambient: Color3,
	Outdoors: Color3,
	SunTint: Color3,
	AirDensity: number,
	AirColour: Color3,
	AirDecay: Color3,
	AirHaze: number,
	AirGlare: number,
	CloudCover: number,
	CloudDensity: number,
	CloudColour: Color3,
	Tint: Color3,
	Saturation: number,
}

-- From here on nothing shines through.
const THICK_CLOUDS = 0.8
-- How much of a room's light the land outside takes on, for somebody who looks out.
-- Near its walls some of the light from outside comes in, and it was too blue.
const ROOM_LIGHT_OUTSIDE = 0.3
const rgb = Color3.fromRGB

const HOURS = 24
-- Degrees above the horizon, at noon and at midnight. In summer the sun stays
-- just above the trees all night, and in winter it is up from about 08:15 to
-- 15:45.
const SUN_HEIGHTS = {
	Winter = { Noon = 10, Midnight = -35 },
	Summer = { Noon = 48, Midnight = 8 },
}
-- It is full day with the sun this many degrees up, and full night with it
-- that far up.
const DAY_FROM = { Winter = 6, Summer = 24 }
const NIGHT_FROM = { Winter = -8, Summer = 9 }
const WINTER_BEARING = { Noon = 112, Swing = 40 }
-- The sun of Lighting stands straight up at noon on this latitude.
const SUN_LATITUDE = 23.5
const DEGREES_AN_HOUR = 360 / HOURS

const LOOKS: { [string]: Look } = {
	SummerDay = {
		Brightness = 3,
		Exposure = 0.1,
		Ambient = rgb(92, 98, 104),
		Outdoors = rgb(134, 144, 150),
		SunTint = rgb(255, 236, 200),
		AirDensity = 0.28,
		AirColour = rgb(200, 222, 238),
		AirDecay = rgb(112, 144, 172),
		AirHaze = 2,
		AirGlare = 0.2,
		CloudCover = 0.52,
		CloudDensity = 0.45,
		CloudColour = rgb(255, 255, 255),
		Tint = rgb(255, 252, 244),
		Saturation = 0.12,
	},
	SummerNight = {
		Brightness = 2,
		Exposure = -0.1,
		Ambient = rgb(92, 84, 92),
		Outdoors = rgb(122, 108, 112),
		SunTint = rgb(255, 188, 112),
		AirDensity = 0.32,
		AirColour = rgb(244, 200, 158),
		AirDecay = rgb(180, 128, 116),
		AirHaze = 1.8,
		AirGlare = 0.6,
		CloudCover = 0.46,
		CloudDensity = 0.35,
		CloudColour = rgb(255, 214, 188),
		Tint = rgb(255, 238, 218),
		Saturation = 0.08,
	},
	WinterDay = {
		Brightness = 2.2,
		Exposure = 0,
		Ambient = rgb(104, 114, 130),
		Outdoors = rgb(140, 152, 172),
		SunTint = rgb(255, 222, 184),
		AirDensity = 0.32,
		AirColour = rgb(196, 214, 236),
		AirDecay = rgb(120, 142, 178),
		AirHaze = 2.4,
		AirGlare = 0,
		CloudCover = 0.62,
		CloudDensity = 0.4,
		CloudColour = rgb(232, 238, 248),
		Tint = rgb(244, 248, 255),
		Saturation = -0.06,
	},
	WinterNight = {
		Brightness = 0.6,
		Exposure = 0.2,
		Ambient = rgb(52, 64, 96),
		Outdoors = rgb(72, 88, 128),
		SunTint = rgb(150, 176, 226),
		AirDensity = 0.3,
		AirColour = rgb(40, 54, 92),
		AirDecay = rgb(20, 28, 52),
		AirHaze = 1.6,
		AirGlare = 0,
		CloudCover = 0.4,
		CloudDensity = 0.3,
		CloudColour = rgb(84, 98, 132),
		Tint = rgb(226, 236, 255),
		Saturation = -0.08,
	},
}

local Module = {}

local function mix(a: number, b: number, part: number): number
	return a + (b - a) * part
end

--[[
	How high the sun stands at an hour, in degrees above the horizon.
]]
function Module.getSunHeight(season: Season, hour: number): number
	local heights = SUN_HEIGHTS[season]
	local middle = (heights.Noon + heights.Midnight) / 2
	local swing = (heights.Noon - heights.Midnight) / 2
	return middle - swing * math.cos(2 * math.pi * hour / HOURS)
end

-- Where the sun stands, in degrees round from north over east. In summer it
-- goes round once a day. The winter sun swings along a short arc in the south
-- east, because Lighting can't put a sun this low in the south.
local function getSunBearing(season: Season, hour: number): number
	if season == "Summer" then
		return DEGREES_AN_HOUR * hour
	end
	local swing = math.sin(2 * math.pi * (hour - HOURS / 2) / HOURS)
	return WINTER_BEARING.Noon + WINTER_BEARING.Swing * swing
end

--[[
	The way to the sun. North is -Z. In the direction of +Z, Lighting's sun
	never stands lower than 23.5 degrees.
]]
function Module.getSunDirection(season: Season, hour: number): Vector3
	local height = math.rad(Module.getSunHeight(season, hour))
	local around = math.rad(getSunBearing(season, hour))
	return Vector3.new(
		math.sin(around) * math.cos(height),
		math.sin(height),
		-math.cos(around) * math.cos(height)
	)
end

--[[
	The ClockTime and the GeographicLatitude that put Lighting's sun this way.
	Setting both lets it stand low in the sky at midnight, where the clock alone
	would bring stars and a moon.
]]
function Module.getClockAndLatitude(toSun: Vector3): (number, number)
	local tilt = math.deg(math.asin(math.clamp(toSun.Z, -1, 1)))
	local clock = math.deg(math.atan2(toSun.X, -toSun.Y)) / DEGREES_AN_HOUR
	return clock % HOURS, tilt + SUN_LATITUDE
end

-- From 0 at night to 1 by day.
function Module.getDaylight(season: Season, hour: number): number
	local night, day = NIGHT_FROM[season], DAY_FROM[season]
	return math.clamp((Module.getSunHeight(season, hour) - night) / (day - night), 0, 1)
end

-- Whether stars are out. Left alone, Roblox draws them by day too, and a white
-- night has none.
function Module.hasStars(season: Season, hour: number): boolean
	return season == "Winter" and Module.getDaylight(season, hour) < 0.5
end

-- Whether the sun and the moon can be seen. Roblox draws them in front of the
-- clouds, so in snowfall the moon hung over the trees like a pale dome.
function Module.showsSun(look: Look): boolean
	return look.CloudCover < THICK_CLOUDS
end

-- A look between two others, from 0 (the first) to 1 (the second).
function Module.blend(a: Look, b: Look, part: number): Look
	return {
		Brightness = mix(a.Brightness, b.Brightness, part),
		Exposure = mix(a.Exposure, b.Exposure, part),
		Ambient = a.Ambient:Lerp(b.Ambient, part),
		Outdoors = a.Outdoors:Lerp(b.Outdoors, part),
		SunTint = a.SunTint:Lerp(b.SunTint, part),
		AirDensity = mix(a.AirDensity, b.AirDensity, part),
		AirColour = a.AirColour:Lerp(b.AirColour, part),
		AirDecay = a.AirDecay:Lerp(b.AirDecay, part),
		AirHaze = mix(a.AirHaze, b.AirHaze, part),
		AirGlare = mix(a.AirGlare, b.AirGlare, part),
		CloudCover = mix(a.CloudCover, b.CloudCover, part),
		CloudDensity = mix(a.CloudDensity, b.CloudDensity, part),
		CloudColour = a.CloudColour:Lerp(b.CloudColour, part),
		Tint = a.Tint:Lerp(b.Tint, part),
		Saturation = mix(a.Saturation, b.Saturation, part),
	}
end

-- Rain and snowfall hide the sun, grey the air and shorten the view.
local function wet(look: Look, season: Season): Look
	local air = if season == "Winter" then rgb(214, 222, 234) else rgb(158, 172, 184)
	return {
		Brightness = look.Brightness * 0.45,
		Exposure = look.Exposure,
		Ambient = look.Ambient,
		Outdoors = look.Outdoors,
		SunTint = look.SunTint:Lerp(Color3.new(1, 1, 1), 0.7),
		AirDensity = look.AirDensity + 0.16,
		AirColour = look.AirColour:Lerp(air, 0.6),
		AirDecay = look.AirDecay:Lerp(air, 0.4),
		AirHaze = look.AirHaze + 1.2,
		AirGlare = 0,
		CloudCover = 0.92,
		CloudDensity = 0.75,
		CloudColour = look.CloudColour:Lerp(rgb(150, 158, 170), 0.6),
		Tint = look.Tint,
		Saturation = look.Saturation - 0.08,
	}
end

-- How it looks in a room with a light of its own. night goes from 0 by day to 1. The
-- walls keep the light of the sky out, so by day the room's own light is as strong.
local function indoors(look: Look, roomLight: Color3, night: number): Look
	local inside = table.clone(look)
	inside.Ambient = look.Outdoors:Lerp(roomLight, night)
	inside.Outdoors = look.Outdoors:Lerp(roomLight, night * ROOM_LIGHT_OUTSIDE)
	-- Eyes get used to lamplight, and the blue goes out of it.
	inside.Tint = look.Tint:Lerp(Color3.new(1, 1, 1), night)
	return inside
end

--[[
	How an hour looks. roomLight is the light of the room that the camera is in, if
	it has one (SeasonSharedService.RoomLightAttribute).
]]
function Module.getLook(season: Season, hour: number, weather: Weather, roomLight: Color3?): Look
	local daylight = Module.getDaylight(season, hour)
	local look = Module.blend(LOOKS[season .. "Night"], LOOKS[season .. "Day"], daylight)
	if roomLight then
		-- A white night is light enough by itself.
		look = indoors(look, roomLight, if season == "Winter" then 1 - daylight else 0)
	end
	return if weather == "Wet" then wet(look, season) else look
end

return Module
