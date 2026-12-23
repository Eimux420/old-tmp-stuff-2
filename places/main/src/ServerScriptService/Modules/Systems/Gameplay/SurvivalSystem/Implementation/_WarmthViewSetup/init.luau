--!strict

const Players = game:GetService("Players")

const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ColdWarnings = require("../SystemPackage/ColdWarnings")
const FaintView = require("@self/FaintView")
const FrostView = require("@self/FrostView")
const SurvivalSharedService = require("../SystemPackage/SurvivalSharedService")
const WarmthBar = require("@self/WarmthBar")

--[[
	Shows the player how cold they are: the bar at the top left, the frost, and
	the white screen when they faint. A new player doesn't know what helps, so
	two warnings say it in words.
]]
local Module = {}

const WARNING = "cold"
const WARNING_SECONDS = 8

local function warnWhenCold(player: Player)
	local hear = ColdWarnings.new()
	local function look()
		local stage = player:GetAttribute(SurvivalSharedService.StageAttribute)
		if stage == nil then
			return
		end
		if stage == "Warm" then
			HudClientService:EndWarning(WARNING)
		end
		local words = hear(stage :: Needs.WarmthStage)
		if words then
			HudClientService:Warn(WARNING, "Weather", words, WARNING_SECONDS)
		end
	end
	player:GetAttributeChangedSignal(SurvivalSharedService.StageAttribute):Connect(look)
	look()
end

function Module:Start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	HudClientService:Fill("Bars", WarmthBar)
	Vide.mount(FrostView, playerGui)
	Vide.mount(FaintView, playerGui)
	warnWhenCold(Players.LocalPlayer)
end

return Module
