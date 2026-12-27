--!strict

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

const SurvivalTypes = require("../SystemPackage/SurvivalTypes")

type Contents = SurvivalTypes.Contents

const FULL = 100

-- NaN fails the comparison, whichever way it is written.
local function isWithin(value: any, most: number): boolean
	return typeof(value) == "number" and value >= 0 and value <= most
end

--[[
	What a player's record holds of their bars.
]]
local Module: SaveTypes.Drawer<Contents> = {
	Record = "Player",
	Name = "needs",
	IsAlwaysThere = true,
	Blank = function(): Contents
		local bars = Needs.forNewPlayer()
		return { warmth = bars.Warmth, hunger = bars.Hunger, played = 0 }
	end,
	Problem = function(contents: Contents): string?
		if not isWithin(contents.warmth, FULL) then
			return `its warmth is {contents.warmth}`
		elseif not isWithin(contents.hunger, FULL) then
			return `its hunger is {contents.hunger}`
		elseif not isWithin(contents.played, 2 ^ 53) then
			return `its played time is {contents.played}`
		end
		return nil
	end,
}

return Module
