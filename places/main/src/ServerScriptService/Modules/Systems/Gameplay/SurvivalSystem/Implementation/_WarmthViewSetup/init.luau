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
const HungerWarnings = require("../SystemPackage/HungerWarnings")
const NeedsView = require("@self/NeedsView")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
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
const WARNING_SECONDS = 8
const HUNGER_WARNING = "hunger"
-- How often it looks which words about hunger are due
const LOOKS_A_SECOND = 2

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

-- The bread pulses, too, but nobody new knows what that means. The words get no
-- seconds, because those would run on while a warning about the cold covers them.
local function warnWhenHungry(player: Player)
	const hear = HungerWarnings.new()
	local current: string? = nil
	SchedulerSharedService:Every("HungerWarnings", LOOKS_A_SECOND, function(seconds: number)
		const hunger = SurvivalClientService.Hunger()
		local words: string? = nil
		if hunger and not SurvivalClientService.IsOut() then
			words = hear({
				Stage = SurvivalClientService.HungerStage(),
				Hunger = hunger,
				IsRookie = player:GetAttribute(SurvivalSharedService.RookieAttribute) == true,
				IsShown = HudClientService:IsShowing(HUNGER_WARNING),
				Seconds = seconds,
			})
		end
		if words == current then
			return
		end
		current = words
		if words then
			HudClientService:Warn(HUNGER_WARNING, "Hunger", words)
		else
			HudClientService:EndWarning(HUNGER_WARNING)
		end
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
	end, function()
		return not NeedsView.isLarge(state())
	end)
	Vide.mount(FrostView, playerGui)
	Vide.mount(FaintView, playerGui)
	warnWhenCold(Players.LocalPlayer)
	warnWhenHungry(Players.LocalPlayer)
end

return Module
