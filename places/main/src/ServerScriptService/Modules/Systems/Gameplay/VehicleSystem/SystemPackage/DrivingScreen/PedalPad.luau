--!strict

const ScreenFacts = require("../ScreenFacts")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

-- The part of a pedal's height at which it is all the way down.
const FULL_PEDAL_HEIGHT = 0.8
const LEAST_PEDAL = 0.12
-- The van's dials are in the middle of the view, and this wide in parts of its height.
const DIALS = 0.65

--[[
	Where the thumbs' pads lie on a touch screen, and how far down a thumb presses
	a pedal. Sizes are in parts of the screen's height.
]]
local Module = {}

-- On a narrow phone they are narrower (getSize).
Module.Size = Vector2.new(0.6, 0.42)
-- Pixels between the controls and the edges of the screen
Module.Edge = Vector2.new(16, 12)
-- Two buttons side by side, in parts of their pad or row
Module.HalfWidth = 0.48
-- The controls grow with the screen up to this height, so they stay under the
-- thumbs on a tablet.
Module.MostHeight = 460

--[[
	How wide a pad is on a view of this size in units, where the controls are this high.
	It is in parts of that height. On a narrow phone the two leave the dials between
	them free, for as long as a finger still hits half a pad.
]]
function Module.widthFor(view: Vector2, height: number): number
	const free = (view.X - DIALS * view.Y) / 2 - Module.Edge.X
	const least = Theme.Finger / Module.HalfWidth
	return math.min(math.max(free, least) / height, Module.Size.X)
end

local function getHeight(): number
	return math.min(ScreenFacts.getHeight(), Module.MostHeight)
end

-- The size of a pad on this screen, in parts of the controls' height.
function Module.getSize(): Vector2
	return Vector2.new(Module.widthFor(ScreenFacts.getView(), getHeight()), Module.Size.Y)
end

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
	return Module.Edge.X + Module.getSize().X * Module.HalfWidth * getHeight()
end

return Module
