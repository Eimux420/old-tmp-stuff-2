--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

--[[
	What the words on the screen call the driver's keys.
]]
local Module = {}

--[[
	The key to show for an action, or nothing on a touch screen, where the control
	itself is the button.
]]
function Module.keyHint(pc: string, gamepad: string, playStation: string?): string
	if Screen.isTouch() then
		return ""
	elseif Screen.isPlayStation() then
		return playStation or gamepad
	end
	return if Screen.isGamepad() then gamepad else pc
end

return Module
