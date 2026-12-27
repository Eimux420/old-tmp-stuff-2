--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const KeepClear = require("@game/ServerScriptService/Modules/Shared/Look/KeepClear")
const MarkPlace = require("@game/ServerScriptService/Modules/Shared/Look/MarkPlace")
const PlaceMark = require("@game/ServerScriptService/Modules/Shared/Look/PlaceMark")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobClientService = require("../SystemPackage/JobClientService")
const JobSharedService = require("../SystemPackage/JobSharedService")
const LogsClientService = require("../SystemPackage/LogsClientService")
const LogsRules = require("../SystemPackage/LogsRules")

const create, source = Vide.create, Vide.source

--[[
	The logs for somebody with that job: a yellow mark over the woodpile while they have
	logs to fetch, and one over the rack at Mirja's back door while a log is on its way.
	Far away from both, as on a farm, there is none, and the marks of Halvor's notes lead.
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
	-- How many studs its place is away
	Studs: number,
	-- Whether that is too far, or another mark is more useful in this spot of the screen
	IsLeftOut: Vide.Source<boolean>,
	-- What the server put over the place, or nil until the map stands
	Over: Attachment?,
	Strip: Frame?,
}

-- Behind the gauges and the buttons, as the marks of the letters are
const ORDER = -1
-- Studs from a place to where its mark comes. The whole village is nearer.
const FAR = 900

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
		Studs = 0,
		IsLeftOut = source(false),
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
			return isWanted(mark) and not mark.IsLeftOut()
		end,
	})
	mark.Strip = strip
	return strip
end

-- Moves a mark to where its place is on the screen, or to the side where they have to
-- turn, and gives the room that it takes there.
local function move(mark: Mark, at: Vector3, look: MarkPlace.Look): Rect
	local camera = workspace.CurrentCamera
	local seen = camera:WorldToViewportPoint(at)
	local isRight = camera.CFrame:PointToObjectSpace(at).X > 0
	local side: PlaceMark.Side? = nil
	if MarkPlace.isUnseen(seen, look.View) then
		side = if isRight then "Right" else "Left"
	end
	local point = MarkPlace.find(seen, isRight, look)
	mark.Point(point)
	mark.Side(side)
	local half, height = Vector2.new(look.Size.X / 2, 0), Vector2.new(0, look.Size.Y)
	return Rect.new(point - half - height, point + half)
end

-- What the marks keep off: the gauges and buttons, and the envelopes over the mailboxes
local function findTaken(): { Rect }
	local taken = ScreenThings.find(MarkPlace.KeptOff, screen)
	local letters = screen.Parent and screen.Parent:FindFirstChild(JobSharedService.LetterMarks)
	local envelopes: { Instance } = if letters then letters:GetChildren() else {}
	for _, envelope in envelopes do
		if envelope:IsA("GuiObject") and envelope.Visible then
			local corner = envelope.AbsolutePosition - screen.AbsolutePosition
			table.insert(taken, Rect.new(corner, corner + envelope.AbsoluteSize))
		end
	end
	return taken
end

-- The marks that are there now, with the nearest place first
local function getWanted(): { Mark }
	local wanted: { Mark } = {}
	local from = workspace.CurrentCamera.CFrame.Position
	for _, mark in marks do
		if mark.Over and mark.Strip and isWanted(mark) then
			mark.Studs = (mark.Over.WorldPosition - from).Magnitude
			table.insert(wanted, mark)
		end
	end
	table.sort(wanted, function(mark: Mark, other: Mark): boolean
		return mark.Studs < other.Studs
	end)
	return wanted
end

-- Moves the marks with the camera.
local function follow()
	if LogsClientService.Brought() == nil then
		return
	end
	local taken = findTaken()
	local letters = JobClientService.Left()
	local hasLetters = letters ~= nil and #letters > 0
	local shown: { Rect } = {}
	for _, mark in getWanted() do
		local over, strip = mark.Over :: Attachment, mark.Strip :: Frame
		if mark.Studs > FAR then
			mark.IsLeftOut(true)
			continue
		end
		local room = move(mark, over.WorldPosition, {
			View = workspace.CurrentCamera.ViewportSize,
			IsInSeat = UseClientService:GetState() == "Sitting",
			Size = strip.AbsoluteSize,
			Taken = taken,
		})
		-- Envelopes wait at the same edges of the screen.
		local isBehindLetters = hasLetters and mark.Side() ~= nil
		local isLeftOut = isBehindLetters or not KeepClear.isFree(room, shown)
		mark.IsLeftOut(isLeftOut)
		if not isLeftOut then
			table.insert(shown, room)
		end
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
