--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const MarkPlace = require("@game/ServerScriptService/Modules/Shared/Look/MarkPlace")
const PlaceMark = require("@game/ServerScriptService/Modules/Shared/Look/PlaceMark")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobSharedService = require("../SystemPackage/JobSharedService")
const LogsClientService = require("../SystemPackage/LogsClientService")
const LogsRules = require("../SystemPackage/LogsRules")

const create, source = Vide.create, Vide.source

--[[
	The logs for somebody with that job: a yellow mark over the woodpile while they have
	logs to fetch, and one over the rack at Mirja's back door while a log is on its way.
	It also leaves the buttons away that are of no use to them now.
]]
local Module = {}

type Name = "Pile" | "Rack"

type Mark = {
	Name: Name,
	Word: () -> string,
	-- Where its point is on the screen, and the side to turn to for a place out of sight
	Point: Vide.Source<Vector2>,
	Side: Vide.Source<PlaceMark.Side?>,
	-- Whether the other one waits at the same edge, and is nearer
	IsBehind: Vide.Source<boolean>,
	-- What the server put over the place, or nil until the map stands
	Over: Attachment?,
	Strip: Frame?,
}

-- Behind the gauges and the buttons, as the marks of the letters are
const ORDER = -1

-- Whether they look at the world, and not at a page or at bolts
const isLooking = source(false)
const isCarrying = source(false)

const screen = create("ScreenGui")({
	Name = "LogMarks",
	DisplayOrder = ORDER,
	ResetOnSpawn = false,
	-- The space WorldToViewportPoint answers in
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
}) :: ScreenGui

local function newMark(name: Name, word: () -> string): Mark
	return {
		Name = name,
		Word = word,
		Point = source(Vector2.zero),
		Side = source(nil :: PlaceMark.Side?),
		IsBehind = source(false),
	}
end

const marks: { Mark } = {
	newMark("Pile", function()
		return "Woodpile"
	end),
	newMark("Rack", function()
		return `Logs {LogsClientService.Brought() or 0} of {LogsRules.Count}`
	end),
}

local function isWanted(mark: Mark): boolean
	local brought = LogsClientService.Brought()
	if brought == nil or not isLooking() then
		return false
	end
	return LogsRules.marks(brought, LogsClientService.Loaded(), isCarrying())[mark.Name]
end

local function draw(mark: Mark): Frame
	local strip = PlaceMark.placeMark({
		Word = mark.Word,
		At = mark.Point,
		Side = mark.Side,
		IsShown = function()
			return isWanted(mark) and not mark.IsBehind()
		end,
	})
	mark.Strip = strip
	return strip
end

-- Moves a mark to where its place is on the screen, and gives how many studs away that is
-- if the player has to turn to see it.
local function move(mark: Mark, over: Attachment, look: MarkPlace.Look): number?
	local camera = workspace.CurrentCamera
	local at = over.WorldPosition
	local seen = camera:WorldToViewportPoint(at)
	local isRight = camera.CFrame:PointToObjectSpace(at).X > 0
	mark.Point(MarkPlace.find(seen, isRight, look))
	if not MarkPlace.isUnseen(seen, look.View) then
		mark.Side(nil)
		return nil
	end
	mark.Side(if isRight then "Right" else "Left")
	return (at - camera.CFrame.Position).Magnitude
end

-- Moves the marks with the camera.
local function follow()
	if LogsClientService.Brought() == nil then
		return
	end
	local taken = ScreenThings.find(MarkPlace.KeptOff, screen)
	-- At one edge of the screen they would lie on each other, so the nearest place counts.
	local nearest: { [string]: { Mark: Mark, Studs: number }? } = {}
	for _, mark in marks do
		local over, strip = mark.Over, mark.Strip
		if over == nil or strip == nil or not isWanted(mark) then
			continue
		end
		local studs = move(mark, over, {
			View = workspace.CurrentCamera.ViewportSize,
			IsInSeat = UseClientService:GetState() == "Sitting",
			Size = strip.AbsoluteSize,
			Taken = taken,
		})
		local side = mark.Side()
		local other = if side then nearest[side] else nil
		if side and studs and (other == nil or studs < other.Studs) then
			nearest[side] = { Mark = mark, Studs = studs }
		end
	end
	for _, mark in marks do
		local side = mark.Side()
		local first = if side then nearest[side] else nil
		mark.IsBehind(first ~= nil and first.Mark ~= mark)
	end
end

local function onState()
	local state = UseClientService:GetState()
	isCarrying(state == "Carrying")
	isLooking(state == "Walking" or state == "Carrying" or state == "Sitting")
end

local function onPlace(over: Instance)
	for _, mark in marks do
		if
			over:IsA("Attachment")
			and over:GetAttribute(JobSharedService.PlaceAttribute) == mark.Name
		then
			mark.Over = over
		end
	end
end

function Module:Start()
	UseClientService:HideWhen(JobSharedService.LogsUse, function()
		return not LogsClientService.HasLogs()
	end)
	UseClientService:HideWhen(JobSharedService.PileUse, function()
		return not LogsClientService:IsPileNeeded()
	end)
	UseClientService:HideWhen(JobSharedService.RackUse, function()
		return not LogsClientService.HoldsLog()
	end)
	UseClientService.StateChanged:Connect(onState)
	onState()
	task.spawn(function()
		screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		CollectionService:GetInstanceAddedSignal(JobSharedService.LogsPlaceTag):Connect(onPlace)
		for _, over in CollectionService:GetTagged(JobSharedService.LogsPlaceTag) do
			onPlace(over)
		end
		for _, mark in marks do
			Vide.mount(function()
				return draw(mark)
			end, screen)
		end
		RunService.PreRender:Connect(follow)
	end)
end

return Module
