--!strict

--[[
	The look of the cold start's controls.
]]
local Module = {}

Module.Panel = Color3.fromRGB(18, 22, 30)
Module.Raised = Color3.fromRGB(44, 51, 66)
Module.Pressed = Color3.fromRGB(70, 80, 102)
Module.Words = Color3.fromRGB(245, 247, 250)
Module.Quiet = Color3.fromRGB(184, 192, 206)
Module.Dark = Color3.fromRGB(24, 20, 12)
Module.Amber = Color3.fromRGB(255, 188, 66)
Module.Green = Color3.fromRGB(102, 214, 124)
Module.Yellow = Color3.fromRGB(255, 212, 74)
Module.Red = Color3.fromRGB(250, 104, 90)
Module.Bold = Font.fromEnum(Enum.Font.BuilderSansBold)
Module.Plain = Font.fromEnum(Enum.Font.BuilderSansMedium)
-- The smallest side a finger can hit.
Module.Finger = 44

return Module
