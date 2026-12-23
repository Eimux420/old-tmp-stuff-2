--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

-- The smallest text that reads well on a monitor, which is further away than a
-- phone.
const MONITOR_TEXT = 18

--[[
	The small pieces the controls on the screen are made of.
]]
local Module = {}

function Module.corner(radius: number): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0, radius) })
end

function Module.outline(): Instance
	return create("UIStroke")({
		Color = Theme.Words,
		Transparency = 0.82,
		Thickness = 1,
	})
end

--[[
	A text size for a phone, never too small for a monitor.
]]
function Module.textSize(onPhone: number): () -> number
	return function()
		return if Screen.isPhone() then onPhone else math.max(onPhone, MONITOR_TEXT)
	end
end

--[[
	How see-through a background is, less so for players who asked for that.
]]
function Module.glass(transparency: number): () -> number
	return function()
		return Screen.seeThrough(transparency)
	end
end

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

--[[
	A line of text in the controls' own style, which the props can change.
]]
function Module.words(props: { [string]: any }): Instance
	return create("TextLabel")({
		BackgroundTransparency = 1,
		Font = Theme.Bold,
		TextColor3 = Theme.Words,
		TextSize = Module.textSize(16),
		props,
	} :: any)
end

return Module
