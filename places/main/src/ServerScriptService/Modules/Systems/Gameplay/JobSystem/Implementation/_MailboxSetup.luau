--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const JobClientService = require("../SystemPackage/JobClientService")
const JobSharedService = require("../SystemPackage/JobSharedService")

const create, source = Vide.create, Vide.source

--[[
	The mailboxes for somebody with letters: a mark over each one that still
	waits, which shows from anywhere in the village, and "Post letter" beside it.
	Nobody else sees any of it.
]]
local Module = {}

const LOOKS_A_SECOND = 5
const OFFER = "Letters"
-- The mark in pixels, and how many studs it is over the middle of a mailbox
const MARK = 40
const POINT = 12
const ABOVE = 3.2

-- By the number of the house
local mailboxes: { [number]: Attachment } = {}
-- The mailbox that got the last letter, where the wait for the pay shows
const lastPosted = source(nil :: number?)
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

local function mark(house: number, at: Attachment): Instance
	return create("BillboardGui")({
		Name = `Letter{house}`,
		Adornee = at,
		AlwaysOnTop = true,
		LightInfluence = 0,
		ResetOnSpawn = false,
		Size = UDim2.fromOffset(MARK, MARK + POINT),
		-- Its point is on the mailbox.
		SizeOffset = Vector2.new(0, 0.5),
		StudsOffsetWorldSpace = Vector3.yAxis * ABOVE,
		Enabled = function()
			return isWaiting(house)
		end,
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
	} :: any)
end

-- Where the last letter went in before the job's shortest time was over
local function payNote(house: number, at: Attachment): Instance
	return create("BillboardGui")({
		Name = `Pay{house}`,
		Adornee = at,
		AlwaysOnTop = true,
		LightInfluence = 0,
		ResetOnSpawn = false,
		Size = UDim2.fromOffset(190, 34),
		StudsOffsetWorldSpace = Vector3.yAxis * ABOVE,
		Enabled = function()
			return lastPosted() == house and waitSeconds() > 0
		end,
		create("TextLabel")({
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Theme.Panel,
			BackgroundTransparency = Theme.PanelTransparency,
			Font = Theme.Bold,
			Text = function()
				return `All posted. Pay in {waitSeconds()} s`
			end,
			TextColor3 = Theme.Words,
			TextSize = 16,
			create("UICorner")({ CornerRadius = Theme.Corner }),
		} :: any),
	} :: any)
end

local function addMailbox(at: Instance, playerGui: Instance)
	local house = at:GetAttribute(JobSharedService.HouseAttribute)
	if not at:IsA("Attachment") or typeof(house) ~= "number" then
		return
	end
	mailboxes[house] = at
	Vide.mount(function()
		return { mark(house, at), payNote(house, at) }
	end, playerGui)
end

local function look()
	local payAt = JobClientService.PayAt()
	waitSeconds(if payAt then math.max(math.ceil(payAt - os.clock()), 0) else 0)

	local character = Players.LocalPlayer.Character
	local root = character and character.PrimaryPart
	local left = JobClientService.Left()
	local uses: { UseClientService.Use } = {}
	if root and left then
		for _, house in left do
			local at = mailboxes[house]
			local reach = JobSharedService.Reach
			if at and (at.WorldPosition - root.Position).Magnitude <= reach then
				table.insert(uses, {
					Key = `letter{house}`,
					Place = at,
					Text = "Post letter",
					Note = if #left == 1 then "the last one" else `{#left} left`,
					WithFullHands = true,
					Press = function()
						lastPosted(house)
						JobClientService:Post(house)
					end,
				})
			end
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
		SchedulerSharedService:Every("Letters", LOOKS_A_SECOND, look)
	end)
end

return Module
