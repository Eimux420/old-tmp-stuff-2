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
Module.Gap = 12

function Module.find(): Place
	local view = Screen.view()
	return if math.min(view.X, view.Y) <= LARGEST_PHONE then ON_PHONE else ON_TABLET
end

return Module
