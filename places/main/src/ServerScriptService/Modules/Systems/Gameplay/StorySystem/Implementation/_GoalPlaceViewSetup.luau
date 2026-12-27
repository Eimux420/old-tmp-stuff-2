--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const GoalPlaces = require("../SystemPackage/GoalPlaces")
const MarkPlace = require("@game/ServerScriptService/Modules/Shared/Look/MarkPlace")
const PlaceMark = require("@game/ServerScriptService/Modules/Shared/Look/PlaceMark")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The yellow mark over the place where a new player goes next. The server says which
	one that is, and for everybody else there is none.
]]
local Module = {}

-- Behind the gauges and the buttons, as the marks of the letters are
const ORDER = -1

const localPlayer = Players.LocalPlayer
const placeName = source(nil :: GoalPlaces.Name?)
-- Whether they look at the world, and not at a page or at bolts
const isLooking = source(false)
-- Whether the big button is on the car that the mark is over
const isAtCar = source(false)
const point = source(Vector2.zero)
const side = source(nil :: PlaceMark.Side?)

const screen = create("ScreenGui")({
	Name = "GoalPlace",
	DisplayOrder = ORDER,
	ResetOnSpawn = false,
	-- The space WorldToViewportPoint answers in
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
}) :: ScreenGui

local function isShown(): boolean
	return placeName() ~= nil and isLooking() and not isAtCar()
end

local function newMark(): Frame
	return PlaceMark.placeMark({
		Word = function()
			local name = placeName()
			return if name then GoalPlaces.Words[name] else ""
		end,
		At = point,
		Side = side,
		IsShown = isShown,
	})
end

-- Moves the mark with the camera.
local function follow(mark: Frame)
	local name, at = placeName(), localPlayer:GetAttribute(GoalPlaces.PositionAttribute)
	if name == nil or typeof(at) ~= "Vector3" then
		return
	end
	isAtCar(GoalPlaces.isAtCar(name, at, UseClientService:GetButtonPlace()))
	if not isShown() then
		return
	end
	local camera = workspace.CurrentCamera
	local look: MarkPlace.Look = {
		View = camera.ViewportSize,
		IsInSeat = UseClientService:GetState() == "Sitting",
		Size = mark.AbsoluteSize,
		Taken = ScreenThings.find(MarkPlace.KeptOff, screen),
	}
	local seen = camera:WorldToViewportPoint(at)
	local isRight = camera.CFrame:PointToObjectSpace(at).X > 0
	point(MarkPlace.find(seen, isRight, look))
	if MarkPlace.isUnseen(seen, look.View) then
		side(if isRight then "Right" else "Left")
	else
		side(nil)
	end
end

local function onName()
	local name: GoalPlaces.Name? = localPlayer:GetAttribute(GoalPlaces.NameAttribute)
	placeName(name)
end

local function onState()
	local state = UseClientService:GetState()
	isLooking(state == "Walking" or state == "Carrying" or state == "Sitting")
end

function Module:Start()
	localPlayer:GetAttributeChangedSignal(GoalPlaces.NameAttribute):Connect(onName)
	onName()
	UseClientService.StateChanged:Connect(onState)
	onState()
	task.spawn(function()
		screen.Parent = localPlayer:WaitForChild("PlayerGui")
		Vide.mount(function()
			const mark = newMark()
			ScreenThings.add("PlaceMark", mark)
			RunService.PreRender:Connect(function()
				follow(mark)
			end)
			return mark
		end, screen)
	end)
end

return Module
