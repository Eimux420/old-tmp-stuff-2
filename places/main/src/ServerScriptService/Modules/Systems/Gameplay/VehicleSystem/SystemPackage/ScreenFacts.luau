--!strict

const GuiService = game:GetService("GuiService")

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

-- The height below Roblox's own bar, in the units of a screen with uiScale.
function Module.getHeight(): number
	return (Screen.view().Y - Screen.topBar()) / Screen.scale()
end

-- The size of what is free for a screen's controls, in units: between the notches of a
-- phone, below Roblox's own bar and above the strip at the bottom.
function Module.getFreeSize(): Vector2
	-- It changes together with the view, which the scale follows.
	local scale = Screen.scale()
	local free = GuiService:GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets)
	return Vector2.new(free.Width, free.Height) / scale
end

-- How deep the strip at the bottom is that a phone keeps free for a finger's
-- gestures, in units. What is only there to read may lie in it.
function Module.getStripBelow(): number
	-- It changes together with the view.
	local scale = Screen.scale()
	local whole = GuiService:GetInsetArea(Enum.ScreenInsets.None)
	local safe = GuiService:GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets)
	return math.max(whole.Max.Y - safe.Max.Y, 0) / scale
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
	local width = Screen.view().X / Screen.scale()
	if not Module.isRoomy() then
		return width >= 840
	end
	-- On a touch screen the row has one more button.
	return width >= if Module.isTouch() then 1450 else 1300
end

return Module
