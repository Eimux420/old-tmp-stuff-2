--!strict

const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

--[[
	What the button and the dots say by their colour. The button says it in
	words too, and a refusal has an X on the place.
]]
local Module = {}

export type Look =
	"Action" -- it does something
	| "Fits" -- what the player carries goes here
	| "Blocked" -- something else comes first
	| "Refused" -- no, and the words say why

Module.Colours = {
	Action = Color3.fromRGB(86, 156, 255),
	Fits = Theme.Green,
	Blocked = Theme.Amber,
	Refused = Theme.Red,
} :: { [Look]: Color3 }

return Module
