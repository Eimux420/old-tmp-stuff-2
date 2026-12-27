--!strict

const TextService = game:GetService("TextService")

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const NeedLooks = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/NeedLooks"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudState = require("./_HudState")
const NoteCard = require("./_NoteCard")
const TapeButton = require("./_TapeButton")
const ToolBoard = require("./_ToolBoard")

const create, source = Vide.create, Vide.source

--[[
	The fixed buttons and words of walking, carrying and Work mode, on tape. It
	draws what HudState says, and passes on what is pressed.

	In Work mode the buttons stand in a column at each side, so the middle of
	a small phone stays free for the rings.
]]
local Module = {}

export type Handlers = {
	Back: () -> (),
	Drop: () -> (),
	Undo: () -> (),
	LiftOff: () -> (),
	PressAll: (input: InputObject) -> (),
	SwitchView: () -> (),
	-- Hears which one is Halvor's card
	ShowCard: (card: GuiObject) -> (),
}

const Key = Enum.KeyCode
const PUT_AWAY_KEYS: KeyHint.Keys = { Key = Key.Q, PadKey = Key.ButtonB }
const LIFT_OFF_KEYS: KeyHint.Keys = { Key = Key.E, PadKey = Key.ButtonX }
const UNDO_KEYS: KeyHint.Keys = { Key = Key.Z, PadKey = Key.ButtonY }
const ALL_KEYS: KeyHint.Keys = { Key = Key.F, PadKey = Key.ButtonY }
const VIEW_KEYS: KeyHint.Keys = { Key = Key.V, PadKey = Key.DPadUp }

const WIDTH, WIDE = 124, 210
-- The room beside the words of a strip, for its sign or key and the torn ends
const BESIDE_WORDS = 74
-- The strips, and the pieces of black tape under a thumb, which take what the
-- strips leave free
const STRIP = 48
const LEAST_THUMB, MOST_THUMB = 60, 92
const STRIPS_ABOVE_THUMBS, THUMBS = 2, 2
-- Under a finger a button is as high as Roblox's jump button on a phone (file
-- 04, section 10.3), or as four of them in a column allow. The tape on it is lower.
const FINGER_HEIGHT = 70
const VIEW_WIDTH = 92
const EDGE, GAP = Theme.Edge, Theme.Gap
const TITLE_HEIGHT, WIDEST_TITLE = 50, 320
-- The free room left and right on a strip with a sentence, and its sign
const NOTE_SIDE, NOTE_SIGN, NOTE_GAP = 22, 22, 8
-- The room over and under its words. The strip about blocked bolts has less, as the
-- rings begin right under it (Targets).
const NOTE_ROOM, BLOCKED_ROOM, BLOCKED_GAP = 7, 1, 4
const NO_LIMIT = Vector2.new(4096, 4096)
-- What the two columns take from the screen's width where both are at its edges.
const COLUMNS = 2 * (EDGE + WIDTH + GAP)

type Say = () -> string
type Ask = () -> boolean

local function isWorking(): boolean
	return HudState.Mode() == "Working"
end

local function cream(): Tape.Kind
	return "Cream"
end

-- The height below Roblox's own bar, in units.
local function wholeHeight(): number
	return (Screen.view().Y - Screen.topBar()) / Screen.scale()
end

-- The height between the upper and the lower edge, in units.
local function freeHeight(): number
	return wholeHeight() - 2 * EDGE
end

--[[
	Where the column with Back and Undo starts, in units from the left edge. On a PC the
	thermometer and the bread stay there in Work mode, too, so it is beside them. height
	is what a screen has below Roblox's own bar.
]]
function Module.leaveLeft(height: number, isTouch: boolean): number
	return if NeedLooks.isLarge("Bolting", isTouch, height) then Theme.NeedsWidth else EDGE
end

local function leaveLeft(): number
	return Module.leaveLeft(wholeHeight(), Screen.isTouch())
end

-- What has to stay free at the top, so that a strip there hangs in the middle.
local function topColumns(): number
	return 2 * (leaveLeft() + WIDTH + GAP)
end

--[[
	How high a strip in a column can be hit, where this much height is free.
]]
function Module.stripHeight(free: number, isTouch: boolean): number
	if not isTouch then
		return STRIP
	end
	local inColumn = STRIPS_ABOVE_THUMBS + THUMBS
	local each = math.floor((free - (inColumn - 1) * GAP) / inColumn)
	return math.clamp(each, STRIP, FINGER_HEIGHT)
end

--[[
	How wide a strip with these words is. It grows for long ones.
]]
function Module.stripWidth(text: string): number
	local words = TextService:GetTextSize(text, TapeButton.WordSize, Theme.Marker, NO_LIMIT)
	return math.max(WIDE, math.ceil(words.X) + BESIDE_WORDS)
end

local function stripSize(): Vector2
	return Vector2.new(WIDTH, Module.stripHeight(freeHeight(), Screen.isTouch()))
end

local function thumbSize(): Vector2
	local strips = STRIPS_ABOVE_THUMBS * (stripSize().Y + GAP)
	local free = freeHeight() - strips - (THUMBS - 1) * GAP
	return Vector2.new(WIDTH, math.clamp(math.floor(free / THUMBS), LEAST_THUMB, MOST_THUMB))
end

local function footHeight(): number
	return if Screen.isTouch() then FINGER_HEIGHT else STRIP
end

local function footSize(): Vector2
	return Vector2.new(WIDTH, footHeight())
end

-- A column of buttons that hugs a corner of the screen, or an edge. With left it starts
-- that far from the left edge.
local function column(
	name: string,
	at: Vector2,
	buttons: { Instance },
	left: (() -> number)?
): Instance
	local function inset(side: number): UDim
		return UDim.new(side, if side == 0 then EDGE elseif side == 1 then -EDGE else 0)
	end
	return create("Frame")({
		Name = name,
		AnchorPoint = at,
		Position = function()
			return UDim2.new(if left then UDim.new(0, left()) else inset(at.X), inset(at.Y))
		end,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, GAP),
		}),
		buttons,
	} :: any)
end

local function backButton(handlers: Handlers): Instance
	return TapeButton.tapeButton({
		Name = "Back",
		Order = 1,
		Size = stripSize,
		Turn = -1,
		Kind = cream,
		Icon = function()
			return "Back"
		end,
		Text = function()
			return "Back"
		end,
		-- The close view stays when the work is done, and here is the way out.
		IsPicked = HudState.IsDone,
		Keys = PUT_AWAY_KEYS,
		IsShown = isWorking,
		Tap = handlers.Back,
	})
end

local function undoButton(handlers: Handlers, size: () -> Vector2, isHere: Ask): Instance
	return TapeButton.tapeButton({
		Name = "Undo",
		Order = 2,
		Size = size,
		Turn = 1,
		Kind = cream,
		Icon = function()
			return "Undo"
		end,
		Text = function()
			return `Undo {HudState.UndoLeft()} s`
		end,
		Keys = UNDO_KEYS,
		IsShown = function()
			return isHere() and HudState.UndoLeft() > 0
		end,
		Tap = handlers.Undo,
	})
end

-- It stands in Undo's place once that is over.
local function liftOffButton(handlers: Handlers): Instance
	return TapeButton.tapeButton({
		Name = "LiftOff",
		Order = 3,
		Size = stripSize,
		Turn = 1,
		Kind = function()
			return if HudState.CanLiftOff() then "Cream" else "Grey"
		end,
		Icon = function()
			return if HudState.CanLiftOff() then "Up" else "Lock"
		end,
		Text = function()
			return "Lift off"
		end,
		Note = function()
			return if HudState.CanLiftOff() then "all bolts loose" else "loosen first"
		end,
		Keys = LIFT_OFF_KEYS,
		IsShown = function()
			return isWorking() and HudState.UndoLeft() == 0
		end,
		Tap = handlers.LiftOff,
	})
end

-- A finger has one kind of press, so a switch says which way it turns.
local function wayButton(way: HudState.Way, order: number): Instance
	return TapeButton.tapeButton({
		Name = way,
		Order = order,
		Size = thumbSize,
		Turn = 0,
		Kind = function()
			return "Black"
		end,
		Icon = function()
			return way
		end,
		Text = function()
			return way
		end,
		IsStacked = true,
		IsPicked = function()
			return HudState.Way() == way and not HudState.IsDone()
		end,
		IsShown = function()
			return isWorking() and Screen.isTouch()
		end,
		Tap = function()
			HudState.Way(way)
		end,
	})
end

local function allButton(handlers: Handlers): Instance
	return TapeButton.tapeButton({
		Name = "TightenAll",
		Order = 2,
		Size = stripSize,
		Turn = -1,
		Kind = function()
			return if HudState.CanTightenAll() then "Cream" else "Grey"
		end,
		Icon = function()
			if HudState.IsTighteningAll() then
				return "Stop"
			end
			return if HudState.CanTightenAll() then "Tighten" else "Lock"
		end,
		Text = function()
			return if HudState.IsTighteningAll() then "Stop" else "Tighten all"
		end,
		Note = function()
			if HudState.IsTighteningAll() then
				return "press to stop"
			elseif HudState.CanTightenAll() then
				return "hold 1 second"
			end
			return HudState.lockedWords()
		end,
		WordSize = 15,
		Keys = ALL_KEYS,
		Filled = HudState.AllHeld,
		IsShown = isWorking,
		Press = handlers.PressAll,
	})
end

local function board(): Instance
	return ToolBoard.toolBoard(1, function()
		return freeHeight() - stripSize().Y - GAP
	end, isWorking)
end

local function viewButton(handlers: Handlers): Instance
	const button = TapeButton.tapeButton({
		Name = "SwitchView",
		Order = 1,
		Size = function()
			return Vector2.new(VIEW_WIDTH, footHeight())
		end,
		Turn = 1,
		Kind = cream,
		Icon = function()
			return "View"
		end,
		Text = function()
			return "View"
		end,
		Keys = VIEW_KEYS,
		IsShown = function()
			return not isWorking()
		end,
		Tap = handlers.SwitchView,
	})
	ScreenThings.add("View", button :: GuiObject)
	return button
end

local function dropWords(): string
	return `Drop {string.lower(HudState.Title())}`
end

local function dropButton(handlers: Handlers): Instance
	const button = TapeButton.tapeButton({
		Name = "Drop",
		Order = 1,
		Size = function()
			return Vector2.new(Module.stripWidth(dropWords()), footHeight())
		end,
		Turn = -1,
		Kind = cream,
		Icon = function()
			return "Down"
		end,
		Text = dropWords,
		Keys = PUT_AWAY_KEYS,
		IsShown = function()
			return HudState.Mode() == "Carrying"
		end,
		Tap = handlers.Drop,
	})
	ScreenThings.add("Drop", button :: GuiObject)
	return button
end

type NoteSpec = {
	Name: string,
	At: number, -- 0 hangs it under y, and 1 stands it on y
	Y: UDim,
	Turn: number,
	Kind: () -> Tape.Kind,
	Icon: (() -> Icon.Name)?,
	Text: Say,
	Size: number,
	Room: number?, -- over and under the words
	IsShown: Ask,
	AnchorPoint: (() -> Vector2)?,
	Position: (() -> UDim2)?,
}

-- A strip with a sentence, between the two columns. It is as wide as its words, and
-- it takes another line before it gets under a button.
local function note(spec: NoteSpec): Instance
	local side, top = UDim.new(0, NOTE_SIDE), UDim.new(0, spec.Room or NOTE_ROOM)
	-- The free width between the two columns, in pixels
	local room = source(0)
	-- A label that both wraps and finds its own width wraps too early.
	local function wordsWidth(): number
		local sign = if spec.Icon then NOTE_SIGN + NOTE_GAP else 0
		local free = room() / Screen.scale() - 2 * NOTE_SIDE - sign
		local words = TextService:GetTextSize(spec.Text(), spec.Size, Theme.Hand, NO_LIMIT)
		return math.max(math.min(words.X + 2, free), 1)
	end
	local function colour(): Color3
		return Tape.wordsOn(spec.Kind())
	end
	return create("Frame")({
		Name = spec.Name,
		AnchorPoint = spec.AnchorPoint or Vector2.new(0.5, spec.At),
		Position = spec.Position or UDim2.new(UDim.new(0.5, 0), spec.Y),
		Size = function()
			return UDim2.new(1, -(if spec.At == 0 then topColumns() else COLUMNS), 0, 0)
		end,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = spec.IsShown,
		Vide.changed("AbsoluteSize", function(size: Vector2)
			room(size.X)
		end),
		create("Frame")({
			Name = "Strip",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Rotation = spec.Turn,
			Tape.tape({ Kind = spec.Kind }),
			create("Frame")({
				Name = "Row",
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				create("UIPadding")({
					PaddingLeft = side,
					PaddingRight = side,
					PaddingTop = top,
					PaddingBottom = top,
				}),
				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, NOTE_GAP),
				}),
				if spec.Icon
					then TapeButton.sign({
						Icon = spec.Icon,
						Colour = colour,
						Size = function()
							return NOTE_SIGN
						end,
					})
					else nil,
				create("TextLabel")({
					Name = "Words",
					LayoutOrder = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = function()
						return UDim2.fromOffset(wordsWidth(), 0)
					end,
					BackgroundTransparency = 1,
					Font = Theme.Hand,
					TextSize = spec.Size,
					TextColor3 = colour,
					TextWrapped = true,
					Text = spec.Text,
				} :: any),
			} :: any),
		} :: any),
	} :: any)
end

-- The name of the part, and how many of its bolts are tight.
local function titleStrip(): Instance
	return create("Frame")({
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, EDGE),
		Size = function()
			return UDim2.new(1, -topColumns(), 0, TITLE_HEIGHT)
		end,
		BackgroundTransparency = 1,
		Rotation = -1,
		Visible = function()
			return isWorking() and HudState.Message() == ""
		end,
		create("UISizeConstraint")({ MaxSize = Vector2.new(WIDEST_TITLE, TITLE_HEIGHT) }),
		Tape.tape({ Kind = cream }),
		create("TextLabel")({
			Name = "Part",
			Position = UDim2.fromOffset(16, 5),
			Size = UDim2.new(1, -32, 0, 22),
			BackgroundTransparency = 1,
			Font = Theme.Marker,
			TextSize = 19,
			TextColor3 = Theme.Ink,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = HudState.Title,
		}),
		create("TextLabel")({
			Name = "Tight",
			Position = UDim2.fromOffset(16, 27),
			Size = UDim2.new(1, -32, 0, 17),
			BackgroundTransparency = 1,
			Font = Theme.Hand,
			TextSize = 17,
			TextColor3 = Theme.Ink,
			Text = HudState.tightWords,
		}),
	} :: any)
end

-- On a phone the big button can be anywhere but at the bottom, where Undo comes
-- after a fit. So a message for somebody on foot goes there.
local function isMessageLow(): boolean
	return Screen.isTouch() and HudState.Mode() == "OnFoot" and HudState.UndoLeft() == 0
end

-- It takes the title's place, as anywhere lower it would cover the rings.
local function message(): Instance
	return note({
		Name = "Message",
		At = 0,
		Y = UDim.new(0, EDGE),
		AnchorPoint = function()
			return Vector2.new(0.5, if isMessageLow() then 1 else 0)
		end,
		Position = function()
			return if isMessageLow()
				then UDim2.new(0.5, 0, 1, -EDGE)
				else UDim2.new(0.5, 0, 0, EDGE)
		end,
		Turn = -1,
		Kind = function()
			return if HudState.IsRefusal() then "Red" else "Cream"
		end,
		Icon = function()
			return if HudState.IsRefusal() then "Cross" else "Note"
		end,
		Text = HudState.Message,
		Size = 20,
		IsShown = function()
			return HudState.Message() ~= ""
		end,
	})
end

local function helpText(): string
	if Screen.isTouch() then
		return "Hold a bolt to turn it. Drag to look around."
	elseif Screen.isGamepad() then
		return "Left stick: choose a bolt. RT: tighten. LT: loosen. Right stick: look around."
	end
	return "Hold left mouse on a bolt: tighten. Right mouse: loosen. "
		.. "Scroll: one step. A D W S: look around."
end

--[[
	Puts the screen up, once, in this PlayerGui.
]]
function Module:Mount(playerGui: Instance, handlers: Handlers)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "PartHud",
			DisplayOrder = 5,
			Enabled = function()
				return HudState.Mode() ~= "Away"
			end,
			create("UIScale")({ Scale = Screen.scale }),
			titleStrip(),
			message(),
			note({
				Name = "Blocked",
				At = 0,
				Y = UDim.new(0, EDGE + TITLE_HEIGHT + BLOCKED_GAP),
				Room = BLOCKED_ROOM,
				-- Turned, its lower corner would reach into the rings.
				Turn = 0,
				Kind = function()
					return "Grey"
				end,
				Icon = function()
					return "Lock"
				end,
				Text = HudState.Blocked,
				Size = 17,
				IsShown = function()
					return isWorking() and HudState.Blocked() ~= ""
				end,
			}),
			note({
				Name = "Help",
				At = 1,
				Y = UDim.new(1, -4),
				Turn = 0,
				Kind = cream,
				Text = helpText,
				Size = 16,
				IsShown = isWorking,
			}),
			column("Leave", Vector2.new(0, 0), {
				backButton(handlers),
				undoButton(handlers, stripSize, isWorking),
				liftOffButton(handlers),
			}, leaveLeft),
			column("Way", Vector2.new(0, 1), {
				wayButton("Tighten", 1),
				wayButton("Loosen", 2),
			}),
			column("Tools", Vector2.new(1, 0), { board() }),
			column("All", Vector2.new(1, 1), { allButton(handlers) }),
			column("View", Vector2.new(1, 0), { viewButton(handlers) }),
			column("Hands", Vector2.new(0.5, 1), {
				dropButton(handlers),
				undoButton(handlers, footSize, function()
					return HudState.Mode() == "OnFoot"
				end),
			}),
		} :: any)
	end, playerGui)
	Vide.mount(function()
		return NoteCard.view(handlers.ShowCard)
	end, playerGui)
end

return Module
