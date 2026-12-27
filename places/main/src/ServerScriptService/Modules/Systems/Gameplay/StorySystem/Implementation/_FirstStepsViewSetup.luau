--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const BackpackClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackClientService"
)
const BackpackRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackRules"
)
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const Pointer = require("@game/ServerScriptService/Modules/Shared/Look/Pointer")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const SurvivalClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalClientService"
)
const SurvivalSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalSharedService"
)
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FirstSteps = require("../SystemPackage/FirstSteps")
const GoalPlaces = require("../SystemPackage/GoalPlaces")
const StorySharedService = require("../SystemPackage/StorySharedService")

const create, source = Vide.create, Vide.source

--[[
	The pointer for a new player's first steps (FirstSteps): the tape with its words, and
	the red arrow to the thing on the screen.
]]
local Module = {}

-- Over the open bag, which lies over the warnings
const ORDER = 42

const localPlayer = Players.LocalPlayer
-- What each step points at
const THINGS: { [FirstSteps.Step]: ScreenThings.Name } = {
	House = "PlaceMark",
	Bag = "Bag",
	Food = "Food",
}
const KEPT_OFF: { ScreenThings.Name } = { "Needs", "Card", "Goal", "UseButton", "PlaceMark", "Bag" }

const step = source(nil :: FirstSteps.Step?)
-- On foot, with nothing in their hands
const isWalking = source(false)
const hasEaten = source(false)
const thing = source(nil :: Rect?)
const taken = source({} :: { Rect })
const isBagOpen = source(false)

const screen = create("ScreenGui")({
	Name = "FirstSteps",
	DisplayOrder = ORDER,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
}) :: ScreenGui

-- An attribute of this player, as a source
local function attribute(name: string): () -> any
	const value = source(localPlayer:GetAttribute(name))
	localPlayer:GetAttributeChangedSignal(name):Connect(function()
		value(localPlayer:GetAttribute(name))
	end)
	return value
end

local function words(): Pointer.Words
	local now = step()
	if now == "House" then
		return { Head = "The stove is inside", More = "This is your house" }
	elseif now == "Bag" then
		return { Head = "Open your bag", More = "There is food in it" }
	elseif now == "Food" then
		local how = if Screen.isTouch()
			then "Tap it"
			elseif Screen.isGamepad() then "Press A"
			else "Click on it"
		return { Head = "Eat this", More = how }
	end
	return { Head = "", More = "" }
end

-- Finds the thing of the step again, which may move and hide at any time.
local function follow()
	local now = step()
	if now == nil then
		thing(nil)
		return
	end
	isBagOpen(#ScreenThings.find({ "Food" }, screen) > 0)
	thing(ScreenThings.find({ THINGS[now] }, screen)[1])
	taken(ScreenThings.find(KEPT_OFF, screen))
end

local function build(): Instance
	const isNew = attribute(SurvivalSharedService.RookieAttribute)
	const note = attribute(StorySharedService.NoteAttribute)
	const place = attribute(GoalPlaces.NameAttribute)
	Vide.effect(function()
		if BackpackClientService.Eating() then
			hasEaten(true)
		end
	end)
	Vide.effect(function()
		step(FirstSteps.pick({
			IsNew = isNew() == true,
			IsFree = isWalking() and not HudClientService:HasWarning(),
			Note = note(),
			Place = place(),
			Hunger = SurvivalClientService.Hunger() or 100,
			HasFood = BackpackRules.firstMeal(BackpackClientService.Contents()) ~= nil,
			IsBagOpen = isBagOpen(),
			HasEaten = hasEaten(),
		}))
	end)
	RunService.PreRender:Connect(follow)
	return Pointer.pointer({
		Words = words,
		Thing = thing,
		Taken = taken,
		-- The yellow mark is a sign itself.
		HasRing = function()
			return step() ~= "House"
		end,
	})
end

local function onState()
	isWalking(UseClientService:GetState() == "Walking")
end

function Module:Start()
	UseClientService.StateChanged:Connect(onState)
	onState()
	task.spawn(function()
		screen.Parent = localPlayer:WaitForChild("PlayerGui")
		Vide.mount(build, screen)
	end)
end

return Module
