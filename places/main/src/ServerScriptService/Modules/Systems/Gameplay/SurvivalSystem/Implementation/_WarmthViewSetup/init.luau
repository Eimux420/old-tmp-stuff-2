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
const NeedsView = require("@self/NeedsView")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const SurvivalClientService = require("../SystemPackage/SurvivalClientService")
const SurvivalSharedService = require("../SystemPackage/SurvivalSharedService")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)

--[[
	Shows the player how cold and how hungry they are: the thermometer, the
	slice of bread, the frost, and the white screen when they faint. A new
	player doesn't know what helps, so a few warnings say it in words.
]]
local Module = {}

const WARNING = "cold"
const HUNGER_WARNING = "hunger"
const HUNGRY_WORDS = "You are so hungry that you walk slower. Mirja sells food"
const WARNING_SECONDS = 8

-- How cold the player is, as a source. The server writes it on the player.
local function readStage(player: Player): () -> Needs.WarmthStage
	const stage = Vide.source("Warm" :: Needs.WarmthStage)
	local function look()
		const now = player:GetAttribute(SurvivalSharedService.StageAttribute)
		stage((now or "Warm") :: Needs.WarmthStage)
	end
	player:GetAttributeChangedSignal(SurvivalSharedService.StageAttribute):Connect(look)
	look()
	return stage
end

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

-- It pulses long before this. The words come when the player gets slower.
local function warnWhenStarving()
	Vide.root(function()
		local isStarving = Vide.derive(function()
			return SurvivalClientService.HungerStage() == "Starving"
		end)
		Vide.effect(function()
			if isStarving() then
				HudClientService:Warn(HUNGER_WARNING, "Hunger", HUNGRY_WORDS, WARNING_SECONDS)
			else
				HudClientService:EndWarning(HUNGER_WARNING)
			end
		end)
	end)
end

function Module:Start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	const state = Vide.source(UseClientService:GetState() :: StateRules.State)
	UseClientService.StateChanged:Connect(function(new: StateRules.State)
		state(new)
	end)
	const stage = readStage(Players.LocalPlayer)
	Vide.mount(function()
		return NeedsView.large(state, stage)
	end, playerGui)
	HudClientService:Fill("Bars", function()
		return NeedsView.small(state, stage)
	end)
	Vide.mount(FrostView, playerGui)
	Vide.mount(FaintView, playerGui)
	warnWhenCold(Players.LocalPlayer)
	warnWhenStarving()
end

return Module
