--!strict

--[[
	How large the open backpack is, in units.
]]
local Module = {}

-- One food with its picture and its strip of tape
Module.Cell = Vector2.new(78, 112)
-- From the edge of the backpack to the food: at each side, above and below
Module.Side, Module.Top, Module.Bottom = 13, 34, 16

const LEAST_ACROSS, MOST_ACROSS = 2, 4
-- An empty backpack has a line of words in it.
const ACROSS_EMPTY = 3

--[[
	How many foods lie beside each other when there are so many kinds.
]]
function Module.across(kinds: number): number
	return if kinds == 0 then ACROSS_EMPTY else math.clamp(kinds, LEAST_ACROSS, MOST_ACROSS)
end

function Module.width(kinds: number): number
	return Module.across(kinds) * Module.Cell.X + 2 * Module.Side
end

--[[
	How high the room for the food is where the screen has free units for the whole
	bag. The rest scrolls, and one row is always there.
]]
function Module.foodHeight(kinds: number, free: number): number
	const rows = math.max(math.ceil(kinds / Module.across(kinds)), 1)
	const room = free - Module.Top - Module.Bottom
	return math.clamp(rows * Module.Cell.Y, Module.Cell.Y, math.max(room, Module.Cell.Y))
end

return Module
