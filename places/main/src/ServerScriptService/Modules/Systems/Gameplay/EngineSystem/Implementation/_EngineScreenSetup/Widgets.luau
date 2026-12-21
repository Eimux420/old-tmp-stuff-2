--!strict

const Theme = require("./Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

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
	A line of text in the controls' own style, which the props can change.
]]
function Module.words(props: { [string]: any }): Instance
	return create("TextLabel")({
		BackgroundTransparency = 1,
		FontFace = Theme.Bold,
		TextColor3 = Theme.Words,
		TextSize = 16,
		props,
	} :: any)
end

return Module
