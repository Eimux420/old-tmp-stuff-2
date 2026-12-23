--!strict

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

--[[
	What a use looks like. Its tape says by its colour what it is, and by a sign
	and in words too. A refusal has an X on the place.
]]
local Module = {}

export type Look =
	"Action" -- it does something
	| "Fits" -- what the player carries goes here
	| "Blocked" -- something else comes first
	| "Refused" -- no, and the words say why

-- The tape its button is on
Module.Tapes = {
	Action = "Cream",
	Fits = "Cream",
	Blocked = "Grey",
	Refused = "Red",
} :: { [Look]: Tape.Kind }

-- The sign beside the words
Module.Signs = {
	Action = "Hand",
	Fits = "Tick",
	Blocked = "Lock",
	Refused = "Cross",
} :: { [Look]: Icon.Name }

-- The dot, a small scrap of tape on a thing that is not the nearest
Module.Dots = {
	Action = Theme.Tape,
	Fits = Theme.YellowPen,
	Blocked = Theme.GreyTape,
	Refused = Theme.RedTape,
} :: { [Look]: Color3 }

-- The see-through part on its place, still in the old colours
Module.Colours = {
	Action = Color3.fromRGB(86, 156, 255),
	Fits = Theme.Green,
	Blocked = Theme.Amber,
	Refused = Theme.Red,
} :: { [Look]: Color3 }

return Module
