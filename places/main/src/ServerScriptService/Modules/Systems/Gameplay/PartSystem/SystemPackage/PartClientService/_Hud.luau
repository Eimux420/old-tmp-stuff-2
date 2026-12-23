--!strict

const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const HudState = require("./_HudState")
const Inputs = require("./_Inputs")
const NoteCard = require("./_NoteCard")
const PartConfig = require("../PartConfig")

const create = Vide.create

--[[
	The fixed buttons and words of walking, carrying and Work mode. It draws
	what HudState says, and passes on what is pressed.

	In Work mode the buttons stand in a column at each side, so the middle of
	a small phone stays free for the rings.
]]
local Module = {}

export type Handlers = {
	Back: () -> (),
	Drop: () -> (),
	Undo: () -> (),
	LiftOff: () -> (),
	PickTool: (toolId: string) -> (),
	PressAll: (input: InputObject) -> (),
	SwitchView: () -> (),
}

const Key = Enum.KeyCode
const PUT_AWAY_KEYS: KeyHint.Keys = { Key = Key.Q, PadKey = Key.ButtonB }
const LIFT_OFF_KEYS: KeyHint.Keys = { Key = Key.E, PadKey = Key.ButtonX }
const UNDO_KEYS: KeyHint.Keys = { Key = Key.Z, PadKey = Key.ButtonY }
const ALL_KEYS: KeyHint.Keys = { Key = Key.F, PadKey = Key.ButtonY }
const VIEW_KEYS: KeyHint.Keys = { Key = Key.V, PadKey = Key.DPadUp }
-- One gamepad button goes through the tools, and the help line names it.
const TOOL_KEYS: { KeyHint.Keys } = { { Key = Key.One }, { Key = Key.Two }, { Key = Key.Three } }

const WIDTH, WIDE = 124, 190
-- Under a finger a button is as high as Roblox's jump button on a phone (file
-- 04, section 10.3), or as four of them in a column allow.
const LEAST_HEIGHT, FINGER_HEIGHT = 48, 70
const BUTTONS_IN_COLUMN = 4
const EDGE, GAP = Theme.Edge, Theme.Gap
const TITLE_HEIGHT, WIDEST_TITLE = 48, 320
-- What the two columns take from the screen's width.
const COLUMNS = 2 * (EDGE + WIDTH + GAP)

local function isWorking(): boolean
	return HudState.Mode() == "Working"
end

local function panelTransparency(): number
	return Screen.seeThrough(0.1)
end

local function buttonHeight(): number
	if not Screen.isTouch() then
		return LEAST_HEIGHT
	end
	local free = (Screen.view().Y - Screen.topBar()) / Screen.scale()
	local gaps = 2 * EDGE + (BUTTONS_IN_COLUMN - 1) * GAP
	return math.clamp(math.floor((free - gaps) / BUTTONS_IN_COLUMN), LEAST_HEIGHT, FINGER_HEIGHT)
end

local function corner(radius: number): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0, radius) })
end

type ButtonSpec = {
	Name: string,
	Order: number,
	Width: number?,
	Text: () -> string,
	Note: (() -> string)?, -- a second, smaller line
	Keys: KeyHint.Keys,
	Colour: () -> Color3,
	IsQuiet: (() -> boolean)?, -- pale words, for what is not possible yet
	-- How much of the button is filled from the left, from 0 to 1.
	Filled: (() -> number)?,
	IsShown: () -> boolean,
	Tap: (() -> ())?,
	Press: ((input: InputObject) -> ())?,
}

-- The key picture and the words of a button, side by side.
local function buttonLine(spec: ButtonSpec): Instance
	local isQuiet = spec.IsQuiet
	return create("Frame")({
		Name = "Line",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, GAP),
		}),
		KeyHint.keyHint(spec.Keys),
		create("TextLabel")({
			Name = "Words",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			TextSize = 16,
			TextColor3 = function()
				return if isQuiet and isQuiet() then Theme.Quiet else Theme.Words
			end,
			Text = spec.Text,
		}),
	} :: any)
end

local function button(spec: ButtonSpec): Instance
	local note, filled = spec.Note, spec.Filled
	local lines: { Instance } = {
		create("UIListLayout")({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		buttonLine(spec),
	}
	if note then
		table.insert(
			lines,
			create("TextLabel")({
				Name = "Note",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Font = Theme.Plain,
				TextSize = 13,
				TextColor3 = Theme.Words,
				Text = note,
			})
		)
	end
	local layers: { Instance } = {
		corner(12),
		create("Frame")({
			Name = "Lines",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 2,
			lines,
		}),
	}
	if filled then
		table.insert(
			layers,
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(filled(), 1)
				end,
				BackgroundColor3 = Theme.Green,
				BackgroundTransparency = 0.35,
				corner(12),
			})
		)
	end
	return create("TextButton")({
		Name = spec.Name,
		Size = function()
			return UDim2.fromOffset(spec.Width or WIDTH, buttonHeight())
		end,
		AutoButtonColor = true,
		BackgroundColor3 = spec.Colour,
		BackgroundTransparency = panelTransparency,
		-- The gamepad has a button of its own for each of them.
		Selectable = false,
		Visible = spec.IsShown,
		LayoutOrder = spec.Order,
		Activated = function()
			if spec.Tap then
				spec.Tap()
			end
		end,
		InputBegan = function(input: InputObject)
			local isPointer = input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			if spec.Press and isPointer and Inputs.isPress(input) then
				spec.Press(input)
			end
		end,
		layers,
	} :: any)
end

-- A column of buttons that hugs a corner of the screen, or an edge.
local function column(name: string, at: Vector2, buttons: { Instance }): Instance
	local function inset(side: number): UDim
		return UDim.new(side, if side == 0 then EDGE elseif side == 1 then -EDGE else 0)
	end
	return create("Frame")({
		Name = name,
		AnchorPoint = at,
		Position = UDim2.new(inset(at.X), inset(at.Y)),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({ Padding = UDim.new(0, GAP) }),
		buttons,
	} :: any)
end

local function backButton(handlers: Handlers): Instance
	return button({
		Name = "Back",
		Order = 1,
		Text = function()
			return "Back"
		end,
		Keys = PUT_AWAY_KEYS,
		Colour = function()
			return Theme.Raised
		end,
		IsShown = isWorking,
		Tap = handlers.Back,
	})
end

local function undoButton(handlers: Handlers, isHere: () -> boolean): Instance
	return button({
		Name = "Undo",
		Order = 2,
		Text = function()
			return `Undo ({HudState.UndoLeft()})`
		end,
		Keys = UNDO_KEYS,
		Colour = function()
			return Theme.TakeBack
		end,
		IsShown = function()
			return isHere() and HudState.UndoLeft() > 0
		end,
		Tap = handlers.Undo,
	})
end

-- It stands in Undo's place once that is over.
local function liftOffButton(handlers: Handlers): Instance
	return button({
		Name = "LiftOff",
		Order = 3,
		Text = function()
			return "Lift off"
		end,
		Note = function()
			return if HudState.CanLiftOff() then "all bolts are loose" else "loosen all bolts"
		end,
		Keys = LIFT_OFF_KEYS,
		Colour = function()
			return if HudState.CanLiftOff() then Theme.Main else Theme.Panel
		end,
		IsQuiet = function()
			return not HudState.CanLiftOff()
		end,
		IsShown = function()
			return isWorking() and HudState.UndoLeft() == 0
		end,
		Tap = handlers.LiftOff,
	})
end

-- A finger has one kind of press, so a switch says which way it turns.
local function wayButton(way: HudState.Way, order: number): Instance
	return button({
		Name = way,
		Order = order,
		Text = function()
			return way
		end,
		Keys = {},
		Colour = function()
			return if HudState.Way() == way then Theme.Main else Theme.Panel
		end,
		IsShown = function()
			return isWorking() and Screen.isTouch()
		end,
		Tap = function()
			HudState.Way(way)
		end,
	})
end

-- The test's switch between the three tools.
local function toolButtons(handlers: Handlers): { Instance }
	local buttons: { Instance } = {}
	for order, tool in PartConfig.Tools do
		table.insert(
			buttons,
			button({
				Name = tool.Id,
				Order = order,
				Text = function()
					return tool.Name
				end,
				Note = function()
					return `{tool.BoltSeconds} s a bolt`
				end,
				Keys = TOOL_KEYS[order],
				Colour = function()
					return if HudState.Tool() == tool.Id then Theme.Main else Theme.Panel
				end,
				IsShown = isWorking,
				Tap = function()
					handlers.PickTool(tool.Id)
				end,
			})
		)
	end
	return buttons
end

local function allButton(handlers: Handlers): Instance
	return button({
		Name = "TightenAll",
		Order = 1,
		Text = function()
			return if HudState.IsTighteningAll() then "Stop" else "Tighten all"
		end,
		Note = function()
			if HudState.IsTighteningAll() then
				return "press to stop"
			elseif HudState.CanTightenAll() then
				return "hold 1 second"
			end
			return `after {PartConfig.FitsForAll} fits: {HudState.Fits()} of {PartConfig.FitsForAll}`
		end,
		Keys = ALL_KEYS,
		Colour = function()
			return if HudState.CanTightenAll() then Theme.Main else Theme.Panel
		end,
		IsQuiet = function()
			return not HudState.CanTightenAll()
		end,
		Filled = HudState.AllHeld,
		IsShown = isWorking,
		Press = handlers.PressAll,
	})
end

local function viewButton(handlers: Handlers): Instance
	return button({
		Name = "SwitchView",
		Order = 1,
		Width = 92,
		Text = function()
			return "View"
		end,
		Keys = VIEW_KEYS,
		Colour = function()
			return Theme.Panel
		end,
		IsShown = function()
			return not isWorking()
		end,
		Tap = handlers.SwitchView,
	})
end

local function dropButton(handlers: Handlers): Instance
	return button({
		Name = "Drop",
		Order = 1,
		Width = WIDE,
		Text = function()
			return `Drop {string.lower(HudState.Title())}`
		end,
		Keys = PUT_AWAY_KEYS,
		Colour = function()
			return Theme.Raised
		end,
		IsShown = function()
			return HudState.Mode() == "Carrying"
		end,
		Tap = handlers.Drop,
	})
end

local function scoreColour(): Color3
	local score = HudState.Score()
	if score >= 1 then
		return Theme.Green
	end
	return if score > 0 then Theme.Yellow else Theme.Quiet
end

-- The name of the part and its bolt score. In a narrow window the name gives
-- way, never the score.
local function titleLine(): Instance
	return create("Frame")({
		Name = "Line",
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(1, -28, 0, 20),
		BackgroundTransparency = 1,
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
		}),
		create("TextLabel")({
			Name = "Part",
			LayoutOrder = 1,
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			TextSize = 16,
			TextColor3 = Theme.Words,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = HudState.Title,
			create("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Fill }),
		}),
		create("TextLabel")({
			Name = "State",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
			Font = Theme.Bold,
			TextSize = 16,
			TextColor3 = scoreColour,
			Text = function()
				return `{HudState.State()} {math.round(HudState.Score() * 100)}%`
			end,
		}),
	} :: any)
end

local function titlePanel(): Instance
	return create("Frame")({
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, EDGE),
		Size = UDim2.new(1, -COLUMNS, 0, TITLE_HEIGHT),
		BackgroundColor3 = Theme.Panel,
		BackgroundTransparency = panelTransparency,
		Visible = function()
			return isWorking() and HudState.Message() == ""
		end,
		corner(12),
		create("UISizeConstraint")({ MaxSize = Vector2.new(WIDEST_TITLE, TITLE_HEIGHT) }),
		titleLine(),
		create("Frame")({
			Name = "Bar",
			Position = UDim2.new(0, 14, 1, -16),
			Size = UDim2.new(1, -28, 0, 8),
			BackgroundColor3 = Theme.Raised,
			corner(4),
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(HudState.Score(), 1)
				end,
				BackgroundColor3 = scoreColour,
				corner(4),
			}),
		}),
	} :: any)
end

-- It takes the title's place, as anywhere lower it would cover the rings.
-- On a phone the big button can be anywhere but at the bottom, where Undo comes
-- after a fit. So a message for somebody on foot goes there.
local function isMessageLow(): boolean
	return Screen.isTouch() and HudState.Mode() == "OnFoot" and HudState.UndoLeft() == 0
end

local function message(): Instance
	local side, top = UDim.new(0, 14), UDim.new(0, 4)
	return create("TextLabel")({
		Name = "Message",
		AnchorPoint = function()
			return Vector2.new(0.5, if isMessageLow() then 1 else 0)
		end,
		Position = function()
			return if isMessageLow()
				then UDim2.new(0.5, 0, 1, -EDGE)
				else UDim2.new(0.5, 0, 0, EDGE)
		end,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -COLUMNS, 0, TITLE_HEIGHT),
		BackgroundColor3 = Theme.Raised,
		BackgroundTransparency = panelTransparency,
		Font = Theme.Bold,
		TextSize = 16,
		TextColor3 = Theme.Words,
		TextWrapped = true,
		Visible = function()
			return HudState.Message() ~= ""
		end,
		Text = HudState.Message,
		corner(12),
		create("UISizeConstraint")({ MaxSize = Vector2.new(WIDEST_TITLE, math.huge) }),
		create("UIPadding")({
			PaddingLeft = side,
			PaddingRight = side,
			PaddingTop = top,
			PaddingBottom = top,
		}),
	} :: any)
end

type LineSpec = {
	Name: string,
	At: number, -- 0 hangs it under y, and 1 stands it on y
	Y: UDim,
	Text: () -> string,
	IsShown: () -> boolean,
}

-- Plain words between the two columns.
local function plainLine(spec: LineSpec): Instance
	return create("TextLabel")({
		Name = spec.Name,
		AnchorPoint = Vector2.new(0.5, spec.At),
		Position = UDim2.new(UDim.new(0.5, 0), spec.Y),
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -COLUMNS, 0, 34),
		BackgroundTransparency = 1,
		Font = Theme.Plain,
		TextSize = 14,
		TextColor3 = Theme.Words,
		TextStrokeTransparency = 0.5,
		TextWrapped = true,
		TextYAlignment = if spec.At == 0
			then Enum.TextYAlignment.Top
			else Enum.TextYAlignment.Bottom,
		Visible = spec.IsShown,
		Text = spec.Text,
	} :: any)
end

local function helpText(): string
	if Screen.isTouch() then
		return "Hold a ring to turn it. Drag to look around."
	elseif Screen.isGamepad() then
		return "Left stick: choose a ring. RT: tighten. LT: loosen. "
			.. "Right stick: look around. Press the left stick for the next tool."
	end
	return "Hold left mouse on a ring: tighten. Right mouse: loosen. "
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
			titlePanel(),
			message(),
			NoteCard.view(),
			plainLine({
				Name = "Blocked",
				At = 0,
				Y = UDim.new(0, EDGE + TITLE_HEIGHT + GAP),
				Text = function()
					return `🔒 {HudState.Blocked()}`
				end,
				IsShown = function()
					return isWorking() and HudState.Blocked() ~= ""
				end,
			}),
			plainLine({
				Name = "Help",
				At = 1,
				Y = UDim.new(1, -4),
				Text = helpText,
				IsShown = isWorking,
			}),
			column("Leave", Vector2.new(0, 0), {
				backButton(handlers),
				undoButton(handlers, isWorking),
				liftOffButton(handlers),
			}),
			column("Way", Vector2.new(0, 1), {
				wayButton("Tighten", 1),
				wayButton("Loosen", 2),
			}),
			column("Tools", Vector2.new(1, 0), toolButtons(handlers)),
			column("All", Vector2.new(1, 1), { allButton(handlers) }),
			column("View", Vector2.new(1, 0), { viewButton(handlers) }),
			column("Hands", Vector2.new(0.5, 1), {
				dropButton(handlers),
				undoButton(handlers, function()
					return HudState.Mode() == "OnFoot"
				end),
			}),
		} :: any)
	end, playerGui)
end

return Module
