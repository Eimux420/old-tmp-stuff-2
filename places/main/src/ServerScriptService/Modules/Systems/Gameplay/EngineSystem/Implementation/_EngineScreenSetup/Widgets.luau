--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Screen = require("./Screen")
const Theme = require("./Theme")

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
		return transparency * Screen.Transparency()
	end
end

--[[
	A line of text in the controls' own style, which the props can change.
]]
function Module.words(props: { [string]: any }): Instance
	return create("TextLabel")({
		BackgroundTransparency = 1,
		FontFace = Theme.Bold,
		TextColor3 = Theme.Words,
		TextSize = Module.textSize(16),
		props,
	} :: any)
end

return Module
