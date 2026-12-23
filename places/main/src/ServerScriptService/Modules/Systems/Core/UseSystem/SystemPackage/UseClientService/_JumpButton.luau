--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")

--[[
	Where Roblox puts its jump button on a touch screen. Our own buttons stand
	beside it and over it, and never on it.
]]
local Module = {}

-- In pixels, from the bottom right corner to the button's top left one
export type Place = { Size: number, Left: number, Up: number }

-- Roblox has one size for phones and one for tablets.
const ON_PHONE: Place = { Size = 70, Left = 95, Up = 90 }
const ON_TABLET: Place = { Size = 120, Left = 170, Up = 210 }
const LARGEST_PHONE = 500

-- Pixels between the jump button and one of ours.
const GAP = 12
Module.Gap = GAP

function Module.find(): Place
	local view = Screen.view()
	return if math.min(view.X, view.Y) <= LARGEST_PHONE then ON_PHONE else ON_TABLET
end

--[[
	How much of the bottom right corner it takes, together with our Run button
	beside it, in pixels.
]]
function Module.corner(): Vector2
	local jump = Module.find()
	return Vector2.new(jump.Left + GAP + jump.Size, jump.Up)
end

return Module
