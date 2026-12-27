--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenFacts = require("../ScreenFacts")

-- The part of a pedal's height at which it is all the way down.
const FULL_PEDAL_HEIGHT = 0.8
const LEAST_PEDAL = 0.12
-- The seat view shows a car's dials in the middle of the whole screen, this wide in
-- parts of its height.
const DIALS_WIDTH = 0.6
-- Units, for two buttons as wide as a finger
const LEAST_WIDTH = 100

--[[
	Where the thumbs' pads lie on a touch screen, and how far down a thumb presses
	a pedal. Sizes are in parts of the screen's height.
]]
local Module = {}

-- The width is for a screen with room for it.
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

--[[
	How wide a pad is, in units, so that the dials are free between the two. free is
	what a phone leaves free for controls, and wholeHeight is that of its whole screen.
]]
function Module.widthFor(free: Vector2, wholeHeight: number): number
	local wanted = Module.Size.X * math.min(free.Y, Module.MostHeight)
	local room = (free.X - 2 * Module.Edge.X - DIALS_WIDTH * wholeHeight) / 2
	return math.min(wanted, math.max(room, LEAST_WIDTH))
end

function Module.getWidth(): number
	return Module.widthFor(ScreenFacts.getFreeSize(), Screen.view().Y / Screen.scale())
end

-- Pixels from the right edge of the screen that the gas takes. Without touch
-- there is no pedal, and only the edge is left.
function Module.getGasRoom(): number
	if not ScreenFacts.isTouch() then
		return Module.Edge.X
	end
	return Module.Edge.X + Module.HalfWidth * Module.getWidth()
end

return Module
