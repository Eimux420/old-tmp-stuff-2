--!strict

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const SurvivalServerService = require("../SystemPackage/SurvivalServerService")
const WarmthDrawer = require("./WarmthDrawer")
const WarmthTest = require("./WarmthTest")

--[[
	Tells the survival service where a player's bars are kept, and does what the
	test panel's warmth and hunger buttons ask for.
]]
local Module = {}

local function onWarmthTest(player: Player, args: string?)
	local level = tonumber(args)
	local bars = SurvivalServerService:GetBars(player)
	if level and bars and table.find(WarmthTest.Levels, level) then
		SurvivalServerService:Give(player, { Warmth = level - bars.Warmth })
	end
end

local function onHungerTest(player: Player, args: string?)
	local level = tonumber(args)
	local bars = SurvivalServerService:GetBars(player)
	if level and bars and table.find(WarmthTest.HungerLevels, level) then
		SurvivalServerService:Give(player, { Hunger = level - bars.Hunger })
	end
end

function Module:Init()
	SurvivalServerService:Use(WarmthDrawer)
	DevToolsServerService:On(WarmthTest.Command, onWarmthTest)
	DevToolsServerService:On(WarmthTest.HungerCommand, onHungerTest)
end

return Module
