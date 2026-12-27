--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const BackpackClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackClientService"
)
const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const MarkPlace = require("@game/ServerScriptService/Modules/Shared/Look/MarkPlace")
const Pointer = require("@game/ServerScriptService/Modules/Shared/Look/Pointer")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const FirstSteps = require("../SystemPackage/FirstSteps")
const GoalPlaces = require("../SystemPackage/GoalPlaces")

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
-- How far outside it the red ring goes. The one of the food passes between the number of
-- its slices and the bag's title, and a yellow mark is a sign itself.
const RINGS: { [FirstSteps.Step]: Vector2? } = { Bag = Vector2.zero, Food = Vector2.new(16, 5) }
const KEPT_OFF: { ScreenThings.Name } =
	{ "Needs", "Card", "Goal", "UseButton", "PlaceMark", "Bag", "View", "Run", "Jump", "Stick" }

const step = source(nil :: FirstSteps.Step?)
-- On foot, with nothing in their hands
const isWalking = source(false)
const thing = source(nil :: Rect?)
const taken = source({} :: { Rect })
const isBagOpen = source(false)
-- Whether the yellow mark waits at an edge, because its place is out of view
const isAside = source(false)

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
		return if isAside()
			then { Head = "Turn this way", More = "Your house is there" }
			else { Head = "The stove is inside", More = "This is your house" }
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

local function isOutOfView(at: unknown): boolean
	local camera = workspace.CurrentCamera
	return typeof(at) == "Vector3"
		and MarkPlace.isUnseen(camera:WorldToViewportPoint(at), camera.ViewportSize)
end

-- Finds the thing of the step again, which may move and hide at any time.
local function follow()
	local now = step()
	if now == nil then
		thing(nil)
		return
	end
	isBagOpen(#ScreenThings.find({ "Food" }, screen) > 0)
	isAside(isOutOfView(localPlayer:GetAttribute(GoalPlaces.PositionAttribute)))
	thing(ScreenThings.find({ THINGS[now] }, screen)[1])
	taken(ScreenThings.find(KEPT_OFF, screen))
end

local function build(): Instance
	const place = attribute(GoalPlaces.NameAttribute)
	const hasToEat = attribute(FirstSteps.EatAttribute)
	Vide.effect(function()
		local isEating = BackpackClientService.Eating() ~= nil
		step(FirstSteps.pick({
			IsFree = isWalking() and not isEating and not HudClientService:HasWarning(),
			Place = place(),
			HasToEat = hasToEat() == true,
			IsBagOpen = isBagOpen(),
		}))
	end)
	RunService.PreRender:Connect(follow)
	return Pointer.pointer({
		Words = words,
		Thing = thing,
		Taken = taken,
		Ring = function()
			local now = step()
			return if now then RINGS[now] else nil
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
