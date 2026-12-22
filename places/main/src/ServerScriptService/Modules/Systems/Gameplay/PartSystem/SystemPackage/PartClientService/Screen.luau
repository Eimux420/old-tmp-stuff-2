--!strict

const GuiService = game:GetService("GuiService")

--[[
	How to draw for this player's screen. Sizes are in pixels of a phone or a
	1080p screen, and grow with the screen above that.
]]

const REFERENCE_SHORT_SIDE = 1080
const LARGEST_SCALE = 3

local Module = {}

function Module.scale(): number
	local view = workspace.CurrentCamera.ViewportSize
	return math.clamp(math.min(view.X, view.Y) / REFERENCE_SHORT_SIDE, 1, LARGEST_SCALE)
end

--[[
	Whether the player asked their device for less motion. Then things change
	at once, where they would fly, jump or pulse.
]]
function Module.isCalm(): boolean
	return GuiService.ReducedMotionEnabled
end

return Module
