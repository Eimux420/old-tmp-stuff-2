--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const Motion = require("@game/ServerScriptService/Modules/Shared/Look/Motion")
const NoteCatalog = require("../SystemPackage/NoteCatalog")
const NoteRules = require("../SystemPackage/NoteRules")
const Page = require("@game/ServerScriptService/Modules/Shared/Look/Page")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const StorySharedService = require("../SystemPackage/StorySharedService")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const ThankYou = require("../SystemPackage/ThankYou")
const ThankYouCard = require("./ThankYouCard")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The goal at the top, and Halvor's note as a card. The card opens when the player
	reads the paper, or with a tap on the goal, which has a red ring at its corner
	while there is a note that nobody read here. The thank-you card takes the place
	of a note when the server says so, and closes the same way.
]]
local Module = {}

const WHO = "Notes"
-- The keys of UseSystem's button
const USE_KEYS = { Enum.KeyCode.E, Enum.KeyCode.ButtonX }
const READ_KEYS = { Key = Enum.KeyCode.N, PadKey = Enum.KeyCode.DPadRight }
const CLOSE_KEYS = { Key = Enum.KeyCode.E, PadKey = Enum.KeyCode.DPadRight }
-- How much larger the card is than a page of the notepad, and the size of the
-- writing on the page
const CARD_SCALE, WRITING = 1.7, 18
const CARD_TURN, NAME_TURN, CLOSE_TURN = -2, -4, 6
const CLOSE_HEIGHT, CLOSE_SIGN = 44, 24
-- What stands at the top while there is a note without a goal
const NO_GOAL = "Halvor's note"

-- The note of the farm where this player is at home
const noteId = source(nil :: string?)
const readId = source(nil :: string?)
-- The note on the card, when it hangs on another farm and is not the same as at home,
-- or the id of the thank-you card (ThankYou)
const foreignId = source(nil :: string?)
const isOpen = source(false)
const isWalking = source(false)
-- Seconds that the open card takes no tap and no E, because the second tap of a
-- double one was for the button Read. The thank-you card comes by itself and only
-- once, so a press that was for something else must not close it.
const SETTLE, THANKS_SETTLE = 0.4, 1
local openedAt = 0

-- paperId is the note of the paper that the player read, or nil for the one at home.
local function setOpen(isNowOpen: boolean, paperId: string?)
	local isForeign = paperId ~= nil and paperId ~= noteId()
	local opens = isNowOpen and (isForeign or noteId() ~= nil)
	if opens then
		if not isOpen() then
			openedAt = os.clock()
		end
		foreignId(if isForeign then paperId else nil)
	end
	isOpen(opens)
	UseClientService:SetState(WHO, if opens then "Reading" else nil)
	if opens and not isForeign then
		readId(noteId())
	end
end

-- The lines of the thank-you card, or nil while the card is a note
local function thanks(): { string }?
	local id = foreignId()
	return if id then ThankYou.linesOf(id) else nil
end

local function closeByPress()
	local settle = if thanks() then THANKS_SETTLE else SETTLE
	if isOpen() and os.clock() - openedAt >= settle then
		setOpen(false)
	end
end

local function words(): string
	local id = foreignId() or noteId()
	local index = if id then NoteRules.indexOf(id) else nil
	return if index then table.concat(NoteCatalog.Notes[index].Lines, "\n") else ""
end

-- The scrap of tape at the corner that closes the card. All of the card does, but half of
-- the scrap hangs over its edge.
local function closeScrap(): Instance
	return create("TextButton")({
		Name = "Close",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(0, CLOSE_HEIGHT),
		AutomaticSize = Enum.AutomaticSize.X,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Rotation = CLOSE_TURN,
		Selectable = false,
		Text = "",
		Activated = closeByPress,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
		}),
		create("Frame")({
			Name = "Signs",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
			}),
			Icon.icon({
				Icon = function()
					return "Cross"
				end,
				Colour = function()
					return Theme.Ink
				end,
				Size = CLOSE_SIGN,
			}),
			KeyHint.keyHint(CLOSE_KEYS, nil, true),
		} :: any),
	} :: any)
end

local function card(): Instance
	const scale = Instance.new("UIScale")
	const button = create("TextButton")({
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = function()
			const size = if thanks() then ThankYouCard.Size else CARD_SCALE * Page.Size
			return UDim2.fromOffset(size.X, size.Y)
		end,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		Visible = isOpen,
		Activated = closeByPress,
		scale :: Instance,
		create("Frame")({
			Name = "Page",
			Size = UDim2.fromOffset(Page.Size.X, Page.Size.Y),
			BackgroundTransparency = 1,
			Visible = function()
				return thanks() == nil
			end,
			create("UIScale")({ Scale = CARD_SCALE }),
			Page.page(),
			Page.writing(words, WRITING),
			create("TextLabel")({
				Name = "Name",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -12, 1, -6),
				Size = UDim2.fromOffset(80, 28),
				BackgroundTransparency = 1,
				Font = Theme.Hand,
				Rotation = NAME_TURN,
				Text = "Halvor",
				TextColor3 = Theme.PenBlue,
				TextSize = 24,
				TextXAlignment = Enum.TextXAlignment.Right,
			} :: any),
		} :: any),
		ThankYouCard.strips(thanks) :: any,
		closeScrap(),
	} :: any) :: TextButton
	Vide.effect(function()
		if isOpen() then
			Motion.pressOn(button, scale, CARD_TURN)
		end
	end)
	return button
end

local function newKeys(
	name: string,
	keys: { Enum.KeyCode },
	states: { StateRules.State },
	press: () -> ()
)
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = 500
	context.Parent = ReplicatedStorage
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = Enum.InputActionType.Bool
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	action.Pressed:Connect(press)
	UseClientService:AddKeys(context, states)
end

local function addKeys()
	newKeys("ReadNote", { READ_KEYS.Key, READ_KEYS.PadKey }, {
		"Walking",
		"Carrying",
		"Reading",
	}, function()
		-- Something else can be on the screen to read, such as the list of a box.
		if isOpen() or isWalking() then
			setOpen(not isOpen())
		end
	end)
	-- The key that opened the card, because everybody presses it again
	newKeys("CloseNote", USE_KEYS, { "Reading" }, closeByPress)
end

local function watch(player: Player)
	local function onLine()
		local line = player:GetAttribute(StorySharedService.LineAttribute)
		local more = player:GetAttribute(StorySharedService.MoreAttribute)
		if typeof(line) == "string" and line ~= "" then
			HudClientService:SetGoal(line, if typeof(more) == "string" then more else nil)
		else
			HudClientService:SetGoal(if noteId() then NO_GOAL else nil)
		end
	end
	local function onNote()
		local id = player:GetAttribute(StorySharedService.NoteAttribute)
		noteId(if typeof(id) == "string" then id else nil)
		onLine()
	end
	player:GetAttributeChangedSignal(StorySharedService.NoteAttribute):Connect(onNote)
	player:GetAttributeChangedSignal(StorySharedService.LineAttribute):Connect(onLine)
	player:GetAttributeChangedSignal(StorySharedService.MoreAttribute):Connect(onLine)
	player:GetAttributeChangedSignal(StorySharedService.ReadsAttribute):Connect(function()
		local paper = player:GetAttribute(StorySharedService.PaperAttribute)
		setOpen(true, if typeof(paper) == "string" then paper else nil)
	end)
	onNote()
end

function Module:Start()
	local player = Players.LocalPlayer
	local function onState()
		local state = UseClientService:GetState()
		isWalking(state == "Walking" or state == "Carrying")
		-- Whoever is knocked out doesn't read on.
		if state == "Down" and isOpen() then
			setOpen(false)
		end
	end
	UseClientService.StateChanged:Connect(onState)
	onState()
	addKeys()
	HudClientService:SetGoalNote({
		CanRead = function()
			return noteId() ~= nil and isWalking() and not isOpen()
		end,
		IsNew = function()
			return noteId() ~= readId()
		end,
		Keys = READ_KEYS,
		Press = function()
			setOpen(true)
		end,
	})
	watch(player)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "StoryNotes",
			ResetOnSpawn = false,
			DisplayOrder = 6,
			create("UIScale")({ Scale = Screen.scale }),
			card(),
		} :: any)
	end, player:WaitForChild("PlayerGui"))
end

return Module
