--!strict

const Players = game:GetService("Players")
const ReplicatedStorage = game:GetService("ReplicatedStorage")

const HudClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService"
)
const NoteCatalog = require("../SystemPackage/NoteCatalog")
const NoteRules = require("../SystemPackage/NoteRules")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const StateRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/StateRules")
const StorySharedService = require("../SystemPackage/StorySharedService")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const UseClientService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	The goal in the line at the top, and Halvor's note as a card. The card opens
	when the player reads the paper, or with the button Note, which stands under
	View and is blue while there is a note that nobody read here.
]]
local Module = {}

const WHO = "Notes"
-- The keys of UseSystem's button
const USE_KEYS = { Enum.KeyCode.E, Enum.KeyCode.ButtonX }
const PAPER = Color3.fromRGB(240, 232, 208)
const INK = Color3.fromRGB(38, 44, 72)
const CARD = Vector2.new(400, 220)
const BUTTON = Vector2.new(92, Theme.Finger)
-- How high the button View is at most, which stands above: under a finger, and else
const VIEW_FINGER, VIEW = 70, 48

const noteId = source(nil :: string?)
const readId = source(nil :: string?)
const isOpen = source(false)
const isWalking = source(false)
-- Seconds that the open card takes no tap and no E, because the second tap of a
-- double one was for the button Read
const SETTLE = 0.4
local openedAt = 0

local function setOpen(isNowOpen: boolean)
	local opens = isNowOpen and noteId() ~= nil
	if opens and not isOpen() then
		openedAt = os.clock()
	end
	isOpen(opens)
	UseClientService:SetState(WHO, if opens then "Reading" else nil)
	if opens then
		readId(noteId())
	end
end

local function closeByPress()
	if isOpen() and os.clock() - openedAt >= SETTLE then
		setOpen(false)
	end
end

local function words(): string
	local id = noteId()
	local index = if id then NoteRules.indexOf(id) else nil
	return if index then table.concat(NoteCatalog.Notes[index].Lines, "\n") else ""
end

local function closeWords(): string
	if Screen.isTouch() then
		return "Close"
	end
	return if Screen.isGamepad() then "Close  ▶" else "Close  E"
end

local function card(): Instance
	return create("TextButton")({
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(CARD.X, CARD.Y),
		AutoButtonColor = false,
		BackgroundColor3 = PAPER,
		Text = "",
		Visible = isOpen,
		Activated = closeByPress,
		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("TextLabel")({
			Name = "Words",
			Position = UDim2.fromOffset(24, 18),
			Size = UDim2.new(1, -48, 1, -84),
			BackgroundTransparency = 1,
			Font = Enum.Font.IndieFlower,
			Text = words,
			TextColor3 = INK,
			TextSize = 34,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}),
		create("TextLabel")({
			Name = "Name",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 24, 1, -18),
			Size = UDim2.fromOffset(160, 38),
			BackgroundTransparency = 1,
			Font = Enum.Font.IndieFlower,
			Text = "Halvor",
			TextColor3 = INK,
			TextSize = 34,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		create("TextLabel")({
			Name = "Close",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -14, 1, -14),
			Size = UDim2.fromOffset(112, Theme.Finger),
			BackgroundColor3 = Theme.Raised,
			Font = Theme.Bold,
			Text = closeWords,
			TextColor3 = Theme.Words,
			TextSize = 18,
			create("UICorner")({ CornerRadius = Theme.Corner }),
		} :: any),
	} :: any)
end

local function noteButton(): Instance
	return create("TextButton")({
		Name = "Note",
		AnchorPoint = Vector2.new(1, 0),
		Position = function()
			local above = if Screen.isTouch() then VIEW_FINGER else VIEW
			return UDim2.new(1, -Theme.Edge, 0, Theme.Edge + above + Theme.Gap)
		end,
		Size = UDim2.fromOffset(BUTTON.X, BUTTON.Y),
		BackgroundColor3 = function()
			return if noteId() ~= readId() then Theme.Main else Theme.Panel
		end,
		BackgroundTransparency = function()
			return if noteId() ~= readId() then 0 else Screen.seeThrough(Theme.PanelTransparency)
		end,
		Font = Theme.Bold,
		Text = function()
			if Screen.isTouch() then
				return "Note"
			end
			return if Screen.isGamepad() then "Note  ▶" else "Note  N"
		end,
		TextColor3 = Theme.Words,
		TextSize = 18,
		Visible = function()
			return noteId() ~= nil and isWalking() and not isOpen()
		end,
		Activated = function()
			setOpen(true)
		end,
		create("UICorner")({ CornerRadius = Theme.Corner }),
	} :: any)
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
	newKeys("ReadNote", { Enum.KeyCode.N, Enum.KeyCode.DPadRight }, {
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
	local function onNote()
		local id = player:GetAttribute(StorySharedService.NoteAttribute)
		noteId(if typeof(id) == "string" then id else nil)
	end
	local function onLine()
		local line = player:GetAttribute(StorySharedService.LineAttribute)
		HudClientService:SetGoal(if typeof(line) == "string" then line else nil)
	end
	player:GetAttributeChangedSignal(StorySharedService.NoteAttribute):Connect(onNote)
	player:GetAttributeChangedSignal(StorySharedService.LineAttribute):Connect(onLine)
	player:GetAttributeChangedSignal(StorySharedService.ReadsAttribute):Connect(function()
		setOpen(true)
	end)
	onNote()
	onLine()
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
	watch(player)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "StoryNotes",
			ResetOnSpawn = false,
			DisplayOrder = 6,
			create("UIScale")({ Scale = Screen.scale }),
			noteButton(),
			card(),
		} :: any)
	end, player:WaitForChild("PlayerGui"))
end

return Module
