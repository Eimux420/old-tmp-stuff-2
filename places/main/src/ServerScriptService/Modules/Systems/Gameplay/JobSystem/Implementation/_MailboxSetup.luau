--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const MarkPlace = require("@game/ServerScriptService/Modules/Shared/Look/MarkPlace")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const TapeNote = require("@game/ServerScriptService/Modules/Shared/Look/TapeNote")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobClientService = require("../SystemPackage/JobClientService")
const JobSharedService = require("../SystemPackage/JobSharedService")
const LogsClientService = require("../SystemPackage/LogsClientService")
const MarkRules = require("../SystemPackage/MarkRules")

const create, source = Vide.create, Vide.source

--[[
	The mailboxes for somebody with letters: a mark over each one that still
	waits, which shows from anywhere in the village, and "Post letter" beside it.
	Nobody else sees any of it.
]]
local Module = {}

const LOOKS_A_SECOND = 5
const OFFER = "Letters"
-- The mark and its point in units, and how many studs it is over the middle of
-- a mailbox
const MARK, POINT = 40, 8
const SIGN_TURN = -4
const ABOVE = 1.6
-- Under what stands at the top of the screen
const PAY_DOWN = 74
-- Seconds that somebody reads that they have letters now
const TAKEN_SECONDS = 6
-- Between the gauges on both sides of a phone and the ones below
const GET_OUT_DOWN = 106
const ORDER = 5
-- In a seat the notes stay behind the gauges and pedals, and the marks do always.
const ORDER_IN_SEAT = -1

type Shows = "Button" | "Mark" | "GetOut"

type Mailbox = {
	At: Attachment,
	-- Where its mark stands on the screen
	Place: Vide.Source<Vector2>,
	-- What the player sees of it: the button, or the mark
	Shows: Vide.Source<Shows>,
	-- Whether a nearer one waits at the same edge of the screen
	IsBehind: Vide.Source<boolean>,
}

-- By the number of the house
local mailboxes: { [number]: Mailbox } = {}
-- Where all the marks are
const marks = create("ScreenGui")({
	Name = JobSharedService.LetterMarks,
	DisplayOrder = ORDER_IN_SEAT,
	ResetOnSpawn = false,
	-- The space WorldToViewportPoint answers in
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
}) :: ScreenGui
const waitSeconds = source(0)
-- How many letters somebody has just got, or 0 once they have read it
const taken = source(0)
const hasToGetOut = source(false)
const isInSeat = source(false)
local countBefore = 0
local takenAt = -math.huge

local function isWaiting(house: number): boolean
	local left = JobClientService.Left()
	return left ~= nil and table.find(left, house) ~= nil
end

-- An envelope: a sheet of paper with a flap that is folded down, drawn with a pen.
local function envelope(): Instance
	local function fold(x: number, turn: number): Instance
		return create("Frame")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, 0.32),
			Size = UDim2.new(0.56, 0, 0, 2),
			Rotation = turn,
			BackgroundColor3 = Theme.Ink,
			BorderSizePixel = 0,
		})
	end
	return create("Frame")({
		Name = "Envelope",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(26, 18),
		BackgroundColor3 = Theme.Page,
		create("UIStroke")({ Color = Theme.Ink, Thickness = 1.5 }),
		fold(0.26, 33),
		fold(0.74, -33),
	} :: any)
end

-- The yellow pen all over a scrap of tape
local function yellow(): number
	return 1
end

local function newMark(house: number, mailbox: Mailbox): Instance
	return create("Frame")({
		Name = `Letter{house}`,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = function()
			local at = mailbox.Place()
			return UDim2.fromOffset(at.X, at.Y)
		end,
		Size = UDim2.fromOffset(MARK, MARK + POINT),
		BackgroundTransparency = 1,
		Visible = function()
			return isWaiting(house) and mailbox.Shows() ~= "Button" and not mailbox.IsBehind()
		end,
		create("UIScale")({ Scale = Screen.scale }),
		create("Frame")({
			Name = "Point",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, MARK - 4),
			Size = UDim2.fromOffset(16, 16),
			Rotation = 45,
			BackgroundColor3 = Theme.YellowPen,
			BorderSizePixel = 0,
		}),
		create("Frame")({
			Name = "Sign",
			Size = UDim2.fromOffset(MARK, MARK),
			BackgroundTransparency = 1,
			Rotation = SIGN_TURN,
			Tape.tape({
				Kind = function()
					return "Cream" :: Tape.Kind
				end,
				IsSquare = true,
				Filled = yellow,
			}),
			envelope(),
		} :: any),
	} :: any)
end

type NoteSpec = {
	Name: string,
	Down: number,
	Text: () -> string,
	IsShown: () -> boolean,
}

local function note(spec: NoteSpec): Instance
	return create("ScreenGui")({
		Name = spec.Name,
		DisplayOrder = function()
			return if isInSeat() then ORDER_IN_SEAT else ORDER
		end,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		create("UIScale")({ Scale = Screen.scale }),
		TapeNote.tapeNote({
			Name = "Note",
			Down = UDim.new(0, spec.Down),
			Text = spec.Text,
			IsShown = spec.IsShown,
		}),
	} :: any)
end

-- For who has just got letters. The board looks as it did before, and the marks
-- can stand at the edge of the screen.
local function takenNote(): Instance
	return note({
		Name = "LettersTaken",
		Down = PAY_DOWN,
		Text = function()
			local count = taken()
			return if count == 1
				then "You have a letter. Follow the yellow mark."
				else `You have {count} letters. Follow the yellow marks.`
		end,
		IsShown = function()
			return taken() > 0
		end,
	})
end

-- For who posted the last letter before the job's shortest time was over
local function payNote(): Instance
	return note({
		Name = "LetterPay",
		Down = PAY_DOWN,
		Text = function()
			return `All posted. Pay in {waitSeconds()} s`
		end,
		IsShown = function()
			return waitSeconds() > 0
		end,
	})
end

-- For who stops the van beside a mailbox. The mark itself can wait at the edge of
-- the screen then, where the gauges are.
local function getOutNote(): Instance
	return note({
		Name = "LetterGetOut",
		Down = GET_OUT_DOWN,
		Text = function()
			return "Get out to post it"
		end,
		IsShown = hasToGetOut,
	})
end

local function addMailbox(at: Instance)
	local house = at:GetAttribute(JobSharedService.HouseAttribute)
	if not at:IsA("Attachment") or typeof(house) ~= "number" then
		return
	end
	local mailbox: Mailbox = {
		At = at,
		Place = source(Vector2.zero),
		Shows = source("Mark" :: Shows),
		IsBehind = source(false),
	}
	mailboxes[house] = mailbox
	Vide.mount(function()
		return newMark(house, mailbox)
	end, marks)
end

-- Marks that wait at the same edge would lie on top of each other, so only the
-- nearest mailbox has one there.
local function hideBehind(waiting: { Mailbox }, from: Vector3)
	local nearest: Mailbox? = nil
	local least = math.huge
	for _, mailbox in waiting do
		local distance = (mailbox.At.WorldPosition - from).Magnitude
		if distance < least then
			nearest, least = mailbox, distance
		end
	end
	for _, mailbox in waiting do
		mailbox.IsBehind(mailbox ~= nearest)
	end
end

-- Moves the marks with the camera.
local function follow()
	if JobClientService.Left() == nil then
		return
	end
	local camera = workspace.CurrentCamera
	local markLook: MarkPlace.Look = {
		View = camera.ViewportSize,
		IsInSeat = isInSeat(),
		Size = Vector2.new(MARK, MARK + POINT) * Screen.scale(),
		Taken = ScreenThings.find(MarkPlace.KeptOff, marks),
	}
	local left: { Mailbox }, right: { Mailbox } = {}, {}
	for house, mailbox in mailboxes do
		if isWaiting(house) then
			local top = mailbox.At.WorldPosition + Vector3.yAxis * ABOVE
			local isRight = camera.CFrame:PointToObjectSpace(top).X > 0
			local point = camera:WorldToViewportPoint(top)
			mailbox.Place(MarkPlace.find(point, isRight, markLook))
			if MarkPlace.isUnseen(point, markLook.View) then
				table.insert(if isRight then right else left, mailbox)
			else
				mailbox.IsBehind(false)
			end
		end
	end
	hideBehind(left, camera.CFrame.Position)
	hideBehind(right, camera.CFrame.Position)
end

local function lookAtCount(count: number)
	if count > 0 and countBefore == 0 then
		takenAt = os.clock()
	end
	countBefore = count
	taken(if os.clock() - takenAt < TAKEN_SECONDS then count else 0)
end

local function look()
	local payAt = JobClientService.PayAt()
	waitSeconds(if payAt then math.max(math.ceil(payAt - os.clock()), 0) else 0)

	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	local left = JobClientService.Left() or {}
	local view = workspace.CurrentCamera.CFrame
	local state: StateRules.State = UseClientService:GetState()
	isInSeat(state == "Sitting")
	lookAtCount(#left)
	local isBesideOne = false
	local uses: { UseClientService.Use } = {}
	for _, house in left do
		local mailbox = mailboxes[house]
		if root == nil or mailbox == nil then
			continue
		end
		local distance = (mailbox.At.WorldPosition - root.Position).Magnitude
		local isAhead = view:PointToObjectSpace(mailbox.At.WorldPosition).Z < 0
		local shows: Shows = MarkRules.shows(distance, isAhead, state)
		mailbox.Shows(shows)
		isBesideOne = isBesideOne or shows == "GetOut"
		if distance <= JobSharedService.Reach then
			table.insert(uses, {
				Key = `letter{house}`,
				Place = mailbox.At,
				Text = "Post letter",
				Note = if #left == 1 then "the last one" else `{#left} left`,
				WithFullHands = true,
				Press = function()
					JobClientService:Post(house)
				end,
			})
		end
	end
	hasToGetOut(isBesideOne)
	UseClientService:Offer(OFFER, uses)
end

-- The board's button while nothing is on it: when there is something again, and nothing
-- to press. Full hands make no difference for that.
local function whileEmpty(use: UseClientService.Use): UseClientService.Use?
	local hour = LogsClientService.NextWork()
	if hour == nil then
		return use
	end
	return {
		Key = use.Key,
		Place = use.Place,
		Text = `New jobs come at {hour}`,
		Look = "Blocked",
		WithFullHands = true,
		Press = function() end,
	}
end

function Module:Start()
	-- Whoever has the letters can't take them again. That there are no more today, the
	-- board says only to somebody who has no logs to bring either.
	UseClientService:HideWhen(JobSharedService.BoardUse, function()
		local left = JobClientService.Left()
		return (left ~= nil and #left > 0) or LogsClientService:HasOnlyLogs()
	end)
	UseClientService:Change(JobSharedService.BoardUse, whileEmpty)
	task.spawn(function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		marks.Parent = playerGui
		CollectionService:GetInstanceAddedSignal(JobSharedService.MailboxTag):Connect(addMailbox)
		for _, at in CollectionService:GetTagged(JobSharedService.MailboxTag) do
			addMailbox(at)
		end
		Vide.mount(takenNote, playerGui)
		Vide.mount(payNote, playerGui)
		Vide.mount(getOutNote, playerGui)
		SchedulerSharedService:Every("Letters", LOOKS_A_SECOND, look)
		RunService.PreRender:Connect(follow)
	end)
end

return Module
