--!strict

--[[
	How the screen shows warmth: the frost at its edges, and what stands on the
	bar. File 02, section 13, has the steps.
]]
local Module = {}

-- How much frost there is at each warmth, from none to all of it. Between two
-- of them it changes evenly, so frost creeps and melts.
const STEPS = {
	{ Warmth = 50, Frost = 0 },
	{ Warmth = 35, Frost = 0.35 },
	{ Warmth = 15, Frost = 0.75 },
	{ Warmth = 0, Frost = 1 },
}

-- Changes in % a minute. A smaller one than the first shows no arrow.
const ARROWS = { 0.5, 5, 15 }

const SHOWS_TIME_BELOW = 25
const MINUTE = 60
-- Seconds are said in tens, so the number doesn't flicker.
const SECONDS_STEP = 10

function Module.frost(warmth: number): number
	for index = 2, #STEPS do
		local above, below = STEPS[index - 1], STEPS[index]
		if warmth >= above.Warmth then
			return above.Frost
		elseif warmth > below.Warmth then
			local part = (above.Warmth - warmth) / (above.Warmth - below.Warmth)
			return above.Frost + (below.Frost - above.Frost) * part
		end
	end
	return 1
end

--[[
	How many arrows stand on the bar: above 0 up, below 0 down.
]]
function Module.arrows(change: number): number
	local count = 0
	for _, least in ARROWS do
		if math.abs(change) >= least then
			count += 1
		end
	end
	return if change < 0 then -count else count
end

--[[
	How long the player still lasts here, such as "2 min", or nil while there is
	nothing to worry about.
]]
function Module.timeLeft(warmth: number, change: number): string?
	if warmth >= SHOWS_TIME_BELOW or Module.arrows(change) >= 0 then
		return nil
	end
	local seconds = warmth / -change * MINUTE
	if seconds >= MINUTE then
		return `{seconds // MINUTE} min`
	end
	return `{math.ceil(seconds / SECONDS_STEP) * SECONDS_STEP} s`
end

return Module
