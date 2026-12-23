--!strict

const TweenService = game:GetService("TweenService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

--[[
	How tape and paper move. With less motion on the device nothing does.
]]
local Module = {}

const PRESS_ON = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
-- How a strip comes in: smaller, and turned further
const FROM_SCALE, FROM_TURN = 0.8, -8

--[[
	Pulls a strip of tape on and presses it down. scale lies in the strip, and turn
	is how far it is turned once it sticks.
]]
function Module.pressOn(strip: GuiObject, scale: UIScale, turn: number)
	if Screen.isCalm() then
		scale.Scale, strip.Rotation = 1, turn
		return
	end
	scale.Scale, strip.Rotation = FROM_SCALE, turn + FROM_TURN
	TweenService:Create(scale, PRESS_ON, { Scale = 1 }):Play()
	TweenService:Create(strip, PRESS_ON, { Rotation = turn }):Play()
end

return Module
