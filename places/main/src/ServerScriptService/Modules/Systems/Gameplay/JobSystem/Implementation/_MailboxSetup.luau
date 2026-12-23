--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobClientService = require("../SystemPackage/JobClientService")
const JobSharedService = require("../SystemPackage/JobSharedService")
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
const NAME = "LetterMarks"
-- The mark and its point in units, and how many studs it is over the middle of
-- a mailbox
const MARK, POINT = 40, 8
const ABOVE = 1.6
const WORDS_WIDTH = 150
-- Under what stands at the top of the screen
const PAY_DOWN = 64
-- Below the button that floats over things
const ORDER = 5

type Mailbox = {
	At: Attachment,
	-- Where its mark stands on the screen
	Place: Vide.Source<Vector2>,
	-- What the player sees of it: the button, or the mark
	Shows: Vide.Source<"Button" | "Mark" | "GetOut">,
}

-- By the number of the house
local mailboxes: { [number]: Mailbox } = {}
const waitSeconds = source(0)

local function isWaiting(house: number): boolean
	local left = JobClientService.Left()
	return left ~= nil and table.find(left, house) ~= nil
end

-- An envelope: a white sheet with a flap that is folded down.
local function envelope(): Instance
	local function fold(x: number, turn: number): Instance
		return create("Frame")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, 0.32),
			Size = UDim2.new(0.56, 0, 0, 2),
			Rotation = turn,
			BackgroundColor3 = Theme.DarkWords,
			BorderSizePixel = 0,
		})
	end
	return create("Frame")({
		Name = "Envelope",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(26, 18),
		BackgroundColor3 = Theme.Words,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		fold(0.26, 33),
		fold(0.74, -33),
	} :: any)
end

local function mark(house: number, mailbox: Mailbox): Instance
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
			return isWaiting(house) and mailbox.Shows() ~= "Button"
		end,
		create("UIScale")({ Scale = Screen.scale }),
		create("Frame")({
			Name = "Point",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, MARK - 4),
			Size = UDim2.fromOffset(16, 16),
			Rotation = 45,
			BackgroundColor3 = Theme.Amber,
			BorderSizePixel = 0,
		}),
		create("Frame")({
			Name = "Sign",
			Size = UDim2.fromOffset(MARK, MARK),
			BackgroundColor3 = Theme.Amber,
			create("UICorner")({ CornerRadius = Theme.Corner }),
			envelope(),
		} :: any),
		create("TextLabel")({
			Name = "GetOut",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = function()
				local scale = Screen.scale()
				local x = mailbox.Place().X
				local aside = MarkRules.aside(x, WORDS_WIDTH * scale, Screen.view())
				return UDim2.new(0.5, aside / scale, 0, -Theme.Gap)
			end,
			Size = UDim2.fromOffset(WORDS_WIDTH, 28),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = function()
				return Screen.seeThrough(Theme.PanelTransparency)
			end,
			Font = Theme.Bold,
			Text = "Get out to post it",
			TextColor3 = Theme.Words,
			TextSize = 16,
			Visible = function()
				return mailbox.Shows() == "GetOut"
			end,
			create("UICorner")({ CornerRadius = Theme.Corner }),
		} :: any),
	} :: any)
end

local function screenOf(name: string, insets: Enum.ScreenInsets, content: Instance): Instance
	return create("ScreenGui")({
		Name = name,
		DisplayOrder = ORDER,
		ResetOnSpawn = false,
		ScreenInsets = insets,
		content,
	} :: any)
end

-- For who posted the last letter before the job's shortest time was over
local function payNote(): Instance
	local note = create("TextLabel")({
		Name = "Pay",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, PAY_DOWN),
		Size = UDim2.fromOffset(210, 34),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = Theme.PanelTransparency,
		Font = Theme.Bold,
		Text = function()
			return `All posted. Pay in {waitSeconds()} s`
		end,
		TextColor3 = Theme.Words,
		TextSize = 16,
		Visible = function()
			return waitSeconds() > 0
		end,
		create("UIScale")({ Scale = Screen.scale }),
		create("UICorner")({ CornerRadius = Theme.Corner }),
	} :: any)
	return screenOf("LetterPay", Enum.ScreenInsets.CoreUISafeInsets, note)
end

local function addMailbox(at: Instance, playerGui: Instance)
	local house = at:GetAttribute(JobSharedService.HouseAttribute)
	if not at:IsA("Attachment") or typeof(house) ~= "number" then
		return
	end
	local mailbox: Mailbox = {
		At = at,
		Place = source(Vector2.zero),
		Shows = source("Mark" :: "Button" | "Mark" | "GetOut"),
	}
	mailboxes[house] = mailbox
	Vide.mount(function()
		return screenOf(`{NAME}{house}`, Enum.ScreenInsets.None, mark(house, mailbox))
	end, playerGui)
end

-- Moves the marks with the camera.
local function follow()
	if JobClientService.Left() == nil then
		return
	end
	local camera = workspace.CurrentCamera
	local state: StateRules.State = UseClientService:GetState()
	for house, mailbox in mailboxes do
		if isWaiting(house) then
			local top = mailbox.At.WorldPosition + Vector3.yAxis * ABOVE
			local isRight = camera.CFrame:PointToObjectSpace(top).X > 0
			local point = camera:WorldToViewportPoint(top)
			mailbox.Place(MarkRules.place(point, isRight, camera.ViewportSize, state))
		end
	end
end

local function look()
	local payAt = JobClientService.PayAt()
	waitSeconds(if payAt then math.max(math.ceil(payAt - os.clock()), 0) else 0)

	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	local left = JobClientService.Left() or {}
	local view = workspace.CurrentCamera.CFrame
	local state: StateRules.State = UseClientService:GetState()
	local uses: { UseClientService.Use } = {}
	for _, house in left do
		local mailbox = mailboxes[house]
		if root == nil or mailbox == nil then
			continue
		end
		local distance = (mailbox.At.WorldPosition - root.Position).Magnitude
		local isAhead = view:PointToObjectSpace(mailbox.At.WorldPosition).Z < 0
		mailbox.Shows(MarkRules.shows(distance, isAhead, state))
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
	UseClientService:Offer(OFFER, uses)
end

function Module:Start()
	task.spawn(function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		CollectionService:GetInstanceAddedSignal(JobSharedService.MailboxTag)
			:Connect(function(at: Instance)
				addMailbox(at, playerGui)
			end)
		for _, at in CollectionService:GetTagged(JobSharedService.MailboxTag) do
			addMailbox(at, playerGui)
		end
		Vide.mount(payNote, playerGui)
		SchedulerSharedService:Every("Letters", LOOKS_A_SECOND, look)
		RunService.PreRender:Connect(follow)
	end)
end

return Module
