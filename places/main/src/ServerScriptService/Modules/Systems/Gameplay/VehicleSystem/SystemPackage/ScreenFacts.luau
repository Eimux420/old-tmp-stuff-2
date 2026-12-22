--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

const NARROW_WIDTH = 740
const ROOMY_SIZE = Vector2.new(1080, 600)

--[[
	What the driving screen asks about the player's screen: the shared answers of
	Utilities/Screen, and how much room there is beside the road.
]]
local Module = {
	-- How much a whole screen grows. Goes on a UIScale under each ScreenGui.
	uiScale = Screen.scale,
	isTouch = Screen.isTouch,
	isGamepad = Screen.isGamepad,
	isPlayStation = Screen.isPlayStation,
}

-- The height of the screen in the pixels of a screen with uiScale.
function Module.getHeight(): number
	return Screen.view().Y
end

-- Whether the screen is as narrow as the smallest phones held sideways.
function Module.isNarrow(): boolean
	return Screen.view().X < NARROW_WIDTH
end

-- Whether there is room for panels beside the road. Phones, small windows and
-- most tablets have none.
function Module.isRoomy(): boolean
	local size = Screen.view()
	return size.X >= ROOMY_SIZE.X and size.Y >= ROOMY_SIZE.Y
end

-- Whether the test panel with the four wheels fits beside the row of buttons. In
-- a roomy window it stands in the middle, and else at the left.
function Module.hasRoomForWheels(): boolean
	return Screen.view().X >= (if Module.isRoomy() then 1300 else 840)
end

return Module
