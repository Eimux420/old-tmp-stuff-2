--!strict

const ScreenFacts = require("../ScreenFacts")

-- The part of a pedal's height at which it is all the way down.
const FULL_PEDAL_HEIGHT = 0.8
const LEAST_PEDAL = 0.12

--[[
	Where the thumbs' pads lie on a touch screen, and how far down a thumb presses
	a pedal. Sizes are in parts of the screen's height.
]]
local Module = {}

Module.Size = Vector2.new(0.6, 0.42)
-- Pixels between the controls and the edges of the screen
Module.Edge = Vector2.new(16, 12)
-- Two buttons side by side, in parts of their pad or row
Module.HalfWidth = 0.48
-- The controls grow with the screen up to this height, so they stay under the
-- thumbs on a tablet.
Module.MostHeight = 460

-- How far down a pedal is for a thumb at a height, both from 0 to 1.
function Module.press(height: number): number
	return math.clamp(height / FULL_PEDAL_HEIGHT, LEAST_PEDAL, 1)
end

-- Pixels from the right edge of the screen that the gas takes. Without touch
-- there is no pedal, and only the edge is left.
function Module.getGasRoom(): number
	if not ScreenFacts.isTouch() then
		return Module.Edge.X
	end
	local height = math.min(ScreenFacts.getHeight(), Module.MostHeight)
	return Module.Edge.X + Module.Size.X * Module.HalfWidth * height
end

return Module
