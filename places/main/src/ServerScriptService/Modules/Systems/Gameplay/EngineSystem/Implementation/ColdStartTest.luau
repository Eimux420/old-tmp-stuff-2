--!strict

const RunService = game:GetService("RunService")

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

--[[
	What the cold start test can be set to, for the panel on the screen and for
	the server that obeys it.
]]
local Module = {}

-- The panel's own CarControl controls. Flags are 0 or 1.
Module.AirControl = "testAir"
Module.ChargeControl = "testCharge"
Module.SummerOilControl = "testSummerOil"
Module.FirstColdStartControl = "testFirstCold"
Module.ChokeHelperControl = "testHelper"
Module.SoonestCatchControl = "testSoonest"
Module.MakeColdControl = "testCold"

Module.WarmestAir = 0
Module.ColdestAir = -35
-- Seconds of cranking before the engine may catch, for the panel to compare.
Module.SoonestCatches = { 0, 0.5, 1, 1.5 }

-- °C until the weather comes
Module.StartAir = -10
Module.StartCharge = 100
-- In Phase 1 the battery never gets weaker than this.
Module.LeastCharge = 50
Module.StartSetup = {
	Air = Module.StartAir,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = true,
	SoonestCatch = 1,
} :: ColdStart.Setup

export type Morning = {
	Name: string,
	Air: number,
	Charge: number,
	Oil: ColdStart.Oil,
	Choke: number,
}

-- One press on the panel for each kind of start that has to feel different.
Module.Mornings = {
	{ Name = "Easy", Air = -5, Charge = 100, Oil = "Winter", Choke = 50 },
	{ Name = "Normal", Air = -20, Charge = 100, Oil = "Winter", Choke = 80 },
	{ Name = "Hard", Air = -30, Charge = 65, Oil = "Winter", Choke = 100 },
	{ Name = "Too slow", Air = -20, Charge = 30, Oil = "Winter", Choke = 80 },
	{ Name = "Dead battery", Air = -30, Charge = 25, Oil = "Winter", Choke = 100 },
	{ Name = "Floods", Air = 0, Charge = 100, Oil = "Winter", Choke = 100 },
} :: { Morning }

--[[
	Whether a player may use the panel: anybody in Studio, and only the owner of
	the game outside it.
]]
function Module.isTester(player: Player): boolean
	local isOwner = game.CreatorType == Enum.CreatorType.User and game.CreatorId == player.UserId
	return isOwner or RunService:IsStudio()
end

return Module
