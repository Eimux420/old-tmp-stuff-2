--!strict

const SpeedRules = require("../SystemPackage/SpeedRules")
const UseSharedService = require("../SystemPackage/UseSharedService")

--[[
	How fast players of Cold Start go on foot, on the server and on each device:
	12 studs a second, 18 running and 10 on ice (file 04, section 10.3).
]]
local Module = {}

-- What two hands and two people do is in file 01, section 3.
const SPEEDS: SpeedRules.Numbers = {
	Walk = 12,
	Run = 18,
	WalkOnIce = 10,
	Least = 5,
	Loads = {
		{ From = 5, SlowDown = { Factor = 0.8, NoRun = true, NoJump = true } },
		{ From = 25, SlowDown = { Factor = 0.7, NoRun = true, NoJump = true } },
	},
}

-- A floor can name itself in its Surface attribute, as it does for the wheels
-- of a car. The roads' packed snow is of the material Glacier, so that one is
-- no ice by itself.
local function isIce(material: Enum.Material, surface: unknown): boolean
	return if typeof(surface) == "string" then surface == "Ice" else material == Enum.Material.Ice
end

function Module:Init()
	UseSharedService:Configure(SPEEDS, isIce)
end

return Module
