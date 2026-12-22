--!strict

--[[
	The rules of the server's clock, and of what follows from the hour: the part
	of the day, the street lamps and the air (file 02, sections 2 and 3.1).

	A moment is a number: the hours since the midnight before a server's first
	day. So 7.5 is 07:30 on day 1, and 31 is 07:00 on day 2. An hour of the day
	takes 75 real seconds, and one of the night half as long.

	In Phase 1 it always snows a little. So the air goes from -15 to -7 °C, the
	row for snowfall, the same every day.
]]
local Module = {}

export type Weekday =
	"Monday"
	| "Tuesday"
	| "Wednesday"
	| "Thursday"
	| "Friday"
	| "Saturday"
	| "Sunday"

export type Reading = {
	Day: number, -- 1 for the day the server opened
	Weekday: Weekday,
	Hour: number, -- 0 to 23
	Minute: number, -- 0 to 59
}

export type Phase = "Night" | "Dawn" | "Day" | "Dusk"

const HOURS = 24
const MINUTES = 60
const WEEKDAYS: { Weekday } = {
	"Monday",
	"Tuesday",
	"Wednesday",
	"Thursday",
	"Friday",
	"Saturday",
	"Sunday",
}

-- The clock runs at day speed between these hours, and faster at night.
const SLOW_FROM, SLOW_UNTIL = 6, 22
const SLOW_HOUR, FAST_HOUR = 75, 37.5
-- Real seconds from midnight until each of the two, and of a whole day.
const SLOW_FROM_SECONDS = SLOW_FROM * FAST_HOUR
const SLOW_UNTIL_SECONDS = SLOW_FROM_SECONDS + (SLOW_UNTIL - SLOW_FROM) * SLOW_HOUR
const DAY_SECONDS = SLOW_UNTIL_SECONDS + (HOURS - SLOW_UNTIL) * FAST_HOUR

const DAWN, DAY, DUSK, NIGHT = 7, 8.5, 15.5, 17

const COLDEST, WARMEST = -15, -7
-- How far the air is from the coldest to the warmest at an hour. In between it
-- changes evenly.
const WARMTHS = {
	{ Hour = 0, Warmth = 0.15 },
	{ Hour = 3, Warmth = 0.05 },
	{ Hour = 5, Warmth = 0 },
	{ Hour = 7, Warmth = 0.1 },
	{ Hour = 9, Warmth = 0.4 },
	{ Hour = 11, Warmth = 0.8 },
	{ Hour = 13, Warmth = 1 },
	{ Hour = 15, Warmth = 0.85 },
	{ Hour = 17, Warmth = 0.55 },
	{ Hour = 19, Warmth = 0.35 },
	{ Hour = 21, Warmth = 0.25 },
	{ Hour = 24, Warmth = 0.15 },
}

-- What a new server's clock shows: 07:30 on a Monday.
Module.Opening = 7.5

-- Real seconds from the first midnight until a moment.
local function toSeconds(moment: number): number
	local day, hour = moment // HOURS, moment % HOURS
	local seconds = math.min(hour, SLOW_FROM) * FAST_HOUR
		+ math.clamp(hour - SLOW_FROM, 0, SLOW_UNTIL - SLOW_FROM) * SLOW_HOUR
		+ math.max(hour - SLOW_UNTIL, 0) * FAST_HOUR
	return day * DAY_SECONDS + seconds
end

local function fromSeconds(seconds: number): number
	local day, rest = seconds // DAY_SECONDS, seconds % DAY_SECONDS
	local hour = if rest < SLOW_FROM_SECONDS
		then rest / FAST_HOUR
		elseif rest < SLOW_UNTIL_SECONDS then SLOW_FROM + (rest - SLOW_FROM_SECONDS) / SLOW_HOUR
		else SLOW_UNTIL + (rest - SLOW_UNTIL_SECONDS) / FAST_HOUR
	return day * HOURS + hour
end

--[[
	The moment this many real seconds after another.
]]
function Module.after(moment: number, seconds: number): number
	return fromSeconds(toSeconds(moment) + seconds)
end

--[[
	The real seconds from one moment to another.
]]
function Module.secondsBetween(from: number, to: number): number
	return toSeconds(to) - toSeconds(from)
end

--[[
	The next moment at which the clock shows this hour, such as 7 for the next
	delivery. At 07:00 itself that is tomorrow.
]]
function Module.nextTime(moment: number, hour: number): number
	local today = moment // HOURS * HOURS + hour
	return if today > moment then today else today + HOURS
end

--[[
	What the clock shows.
]]
function Module.read(moment: number): Reading
	-- The small extra keeps a rounding error from turning 08:30 into 08:29.
	local minutes = math.floor(moment * MINUTES + 0.001)
	local day = minutes // (HOURS * MINUTES)
	return {
		Day = day + 1,
		Weekday = WEEKDAYS[day % #WEEKDAYS + 1],
		Hour = minutes // MINUTES % HOURS,
		Minute = minutes % MINUTES,
	}
end

function Module.phaseAt(moment: number): Phase
	local hour = moment % HOURS
	if hour < DAWN or hour >= NIGHT then
		return "Night"
	elseif hour < DAY then
		return "Dawn"
	end
	return if hour < DUSK then "Day" else "Dusk"
end

--[[
	Whether the street lamps are on: from dusk until the morning is light.
]]
function Module.areLampsOn(moment: number): boolean
	return Module.phaseAt(moment) ~= "Day"
end

--[[
	How cold it is outside, in °C.
]]
function Module.airAt(moment: number): number
	local hour = moment % HOURS
	for index = 2, #WARMTHS do
		local before, after = WARMTHS[index - 1], WARMTHS[index]
		if hour <= after.Hour then
			local part = (hour - before.Hour) / (after.Hour - before.Hour)
			local warmth = math.lerp(before.Warmth, after.Warmth, part)
			return math.lerp(COLDEST, WARMEST, warmth)
		end
	end
	return COLDEST
end

return Module
