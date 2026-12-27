--!strict

const WindscreenRules = require("../SystemPackage/WindscreenRules")

--[[
	The commands of the test panel's warmth and hunger buttons, for both sides.
]]
return {
	-- Each sets its bar to one of these, in %.
	Command = "Warmth",
	Levels = { 100, 52, 30, 1 },
	HungerCommand = "Hunger",
	HungerLevels = { 100, 30, 15, 1 },
	-- Makes a new player one who knows the game, and the other way round
	RookieCommand = "NewPlayer",
	-- Freezes or clears the windscreen of every van. Its argument is one of the names.
	WindscreenCommand = "Windscreen",
	Windscreens = {
		{ Name = "Frozen", Hours = WindscreenRules.Longest },
		{ Name = "Clear", Hours = 0 },
	},
}
