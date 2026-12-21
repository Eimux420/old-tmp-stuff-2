--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

--[[
	What the cold start test can be set to, for the panel on the screen and for
	the server that obeys it.
]]
local Module = {}

-- The panel's own CarControl controls. Flags are 0 or 1.
Module.AIR = "testAir"
Module.CHARGE = "testCharge"
Module.SUMMER_OIL = "testSummerOil"
Module.FIRST_START = "testFirstStart"
Module.CHOKE_HELPER = "testHelper"
Module.SOONEST_CATCH = "testSoonest"
Module.MAKE_COLD = "testCold"

Module.WarmestAir = 0
Module.ColdestAir = -35
-- Seconds of cranking before the engine may catch, for the panel to compare.
Module.SoonestCatches = { 0, 0.5, 1, 1.5 }

Module.StartAir = -20
Module.StartCharge = 100
Module.StartSetup = {
	Air = Module.StartAir,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 1,
} :: ColdStart.Setup

export type Morning = {
	Name: string,
	-- What to expect, in a few words.
	Hint: string,
	Air: number,
	Charge: number,
	Oil: ColdStart.Oil,
	Choke: number,
}

-- One press on the panel for each kind of start that has to feel different.
Module.Mornings = {
	{ Name = "Easy", Hint = "Starts at once", Air = -5, Charge = 100, Oil = "Winter", Choke = 50 },
	{
		Name = "Normal",
		Hint = "2 to 3 seconds",
		Air = -20,
		Charge = 100,
		Oil = "Winter",
		Choke = 80,
	},
	{ Name = "Hard", Hint = "Often fails", Air = -30, Charge = 65, Oil = "Winter", Choke = 100 },
	{
		Name = "Too slow",
		Hint = "Turns, never fires",
		Air = -20,
		Charge = 30,
		Oil = "Winter",
		Choke = 80,
	},
	{
		Name = "Dead battery",
		Hint = "Only clicks",
		Air = -30,
		Charge = 25,
		Oil = "Winter",
		Choke = 100,
	},
	{
		Name = "Floods",
		Hint = "Too much choke",
		Air = 0,
		Charge = 100,
		Oil = "Winter",
		Choke = 100,
	},
} :: { Morning }

return Module
