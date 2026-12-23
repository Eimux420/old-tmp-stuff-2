--!strict

-- Hours of the day
const DUSK, BEDTIME, WAKING, DAYLIGHT = 15.5, 22, 5.5, 8.5
-- How much later the last window goes on than the first, and to bed
const LATER, LONGER = 1.2, 2
-- The part of the windows that stay lit all night, so the village never gets lost
-- in the dark
const NIGHT_PART = 0.4

--[[
	When the windows of a village are lit. Each one has a number of its own from 0 to
	1, so they don't all go on together.
]]
local Module = {}

-- The same number on every device, from where the window is
function Module.getOwn(place: Vector3): number
	return Random.new(math.round(place.X * 7 + place.Y * 131 + place.Z * 17)):NextNumber()
end

-- Whether a window with this number is lit at an hour from 0 to 24
function Module.isLit(own: number, hour: number): boolean
	local from, to = DUSK + LATER * own, DAYLIGHT - own / 2
	if own < NIGHT_PART then
		return hour >= from or hour < to
	end
	-- After midnight the evening goes on past 24.
	local bed = BEDTIME + LONGER * own
	local evening = if hour < WAKING then hour + 24 else hour
	return evening >= from and evening < bed or hour >= WAKING + own and hour < to
end

return Module
