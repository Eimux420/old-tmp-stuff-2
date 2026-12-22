--!strict

--[[
	The colours and fonts of the part system's screen.
]]
local Module = {}

-- What a marker or a ghost says by its colour. A marker says it in words too,
-- and a refusal has an X.
export type Look = "Action" | "Fits" | "Blocked" | "Refused"

Module.Panel = Color3.fromRGB(22, 26, 34)
Module.Raised = Color3.fromRGB(48, 55, 70)
Module.Words = Color3.fromRGB(245, 247, 250)
-- For what is not possible yet.
Module.Quiet = Color3.fromRGB(176, 184, 198)

-- A bolt or a part that is partly tight, and one that is tight.
Module.Yellow = Color3.fromRGB(255, 205, 64)
Module.Green = Color3.fromRGB(94, 214, 112)

-- Buttons: the chosen or main one, and the one that takes back.
Module.Blue = Color3.fromRGB(62, 124, 222)
Module.Red = Color3.fromRGB(206, 66, 56)

Module.Looks = {
	Action = Color3.fromRGB(86, 156, 255),
	Fits = Module.Green,
	Blocked = Color3.fromRGB(255, 160, 56),
	Refused = Color3.fromRGB(240, 84, 76),
} :: { [Look]: Color3 }

Module.Bold = Enum.Font.GothamBold
Module.Plain = Enum.Font.GothamMedium

return Module
