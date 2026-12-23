--!strict

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const SurvivalServerService = require("../SystemPackage/SurvivalServerService")
const WarmthDrawer = require("./WarmthDrawer")
const WarmthTest = require("./WarmthTest")

--[[
	Tells the survival service where a player's bars are kept, and does what the
	test panel's warmth buttons ask for.
]]
local Module = {}

local function onWarmthTest(player: Player, args: string?)
	local level = tonumber(args)
	local bars = SurvivalServerService:GetBars(player)
	if level and bars and table.find(WarmthTest.Levels, level) then
		SurvivalServerService:Give(player, { Warmth = level - bars.Warmth })
	end
end

function Module:Init()
	SurvivalServerService:Use(WarmthDrawer)
	DevToolsServerService:On(WarmthTest.Command, onWarmthTest)
end

return Module
