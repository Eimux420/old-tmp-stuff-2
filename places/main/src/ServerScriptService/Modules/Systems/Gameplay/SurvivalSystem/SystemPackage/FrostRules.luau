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

-- The change in % a minute from which the edges glow warm, and for how many
-- seconds
const GLOW_FROM, GLOW_SECONDS = 15, 3

-- Changes in % a minute. A smaller one than the first shows no arrow.
const ARROWS = { 0.5, 5, 15 }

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
	Gives a function that says whether the edges glow warm now. They do so for a
	moment when a player comes to a really warm place, and not again until they
	were in the cold. On a long drive in a warm van the glow would hide the sides
	of the road, and the arrows say it too.
]]
function Module.newGlow(): (change: number, now: number) -> boolean
	local startedAt: number? = nil
	return function(change: number, now: number): boolean
		if change < 0 then
			startedAt = nil
		elseif change >= GLOW_FROM and startedAt == nil then
			startedAt = now
		end
		return startedAt ~= nil and now - startedAt < GLOW_SECONDS
	end
end

return Module
