--!strict

const DevToolsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Tooling/DevToolsSystem/SystemPackage/DevToolsServerService"
)
const SurvivalServerService = require("../SystemPackage/SurvivalServerService")
const SurvivalSharedService = require("../SystemPackage/SurvivalSharedService")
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

local function onRookieTest(player: Player)
	local isRookie = player:GetAttribute(SurvivalSharedService.RookieAttribute) == true
	SurvivalServerService:SetPlayed(
		player,
		if isRookie then SurvivalSharedService.RookieSeconds else 0
	)
end

function Module:Init()
	SurvivalServerService:Use(WarmthDrawer)
	DevToolsServerService:On(WarmthTest.Command, onWarmthTest)
	DevToolsServerService:On(WarmthTest.HungerCommand, onHungerTest)
	DevToolsServerService:On(WarmthTest.RookieCommand, onRookieTest)
end

return Module
