--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const PartConfig = require("../PartConfig")

const create, source = Vide.create, Vide.source

--[[
	The fixed buttons and words of walking, carrying and Work mode. The rest of
	the client writes the sources below, and the screen follows them.

	In Work mode the buttons stand in a column at each side, so the middle of
	a small phone stays free for the rings.
]]

export type Mode = "OnFoot" | "Carrying" | "Working"

export type Actions = {
	Back: () -> (),
	Drop: () -> (),
	Undo: () -> (),
	LiftOff: () -> (),
	PickTool: (toolId: string) -> (),
	PressAll: (input: InputObject) -> (),
	SwitchView: () -> (),
}

const PANEL = Color3.fromRGB(22, 26, 34)
const RAISED = Color3.fromRGB(48, 55, 70)
const WORDS = Color3.fromRGB(245, 247, 250)
const QUIET = Color3.fromRGB(176, 184, 198)
const YELLOW = Color3.fromRGB(255, 205, 64)
const GREEN = Color3.fromRGB(94, 214, 112)
const BLUE = Color3.fromRGB(62, 124, 222)
const RED = Color3.fromRGB(206, 66, 56)

const HEIGHT = 48
const WIDTH = 124
const EDGE = 10
const GAP = 6
-- What the two columns take from the screen's width.
const COLUMNS = 2 * (EDGE + WIDTH + GAP)
const WIDEST_TITLE = 320
-- Seconds a message stays: some to notice it, and more for each letter.
const NOTICE_TIME, LETTER_TIME = 1.2, 0.045
const BOLD, PLAIN = Enum.Font.GothamBold, Enum.Font.GothamMedium

local Module = {}

-- How big everything is drawn, from Screen.scale.
Module.Scale = source(1)
Module.Mode = source("OnFoot" :: Mode)
-- Whether to show buttons for fingers instead of keys to press.
Module.IsTouch = source(false)
Module.IsGamepad = source(false)
-- What is carried, or what is worked on.
Module.Title = source("")
Module.State = source("")
Module.Score = source(0)
Module.Tool = source(PartConfig.FirstTool)
Module.IsLoosening = source(false)
-- Whole seconds left to take a fit back.
Module.UndoLeft = source(0)
Module.CanLiftOff = source(false)
-- How often the player has fitted this kind of part.
Module.Fits = source(0)
-- How much of its second the Tighten all button has been held, from 0 to 1.
Module.AllHeld = source(0)
Module.IsTighteningAll = source(false)
-- Which part here is under another one, and what comes off first.
Module.Blocked = source("")
Module.Message = source("")

local messages = 0

--[[
	Shows a message in place of the title, for long enough to read it.
]]
function Module.say(text: string)
	messages += 1
	local this = messages
	Module.Message(text)
	task.delay(NOTICE_TIME + #text * LETTER_TIME, function()
		if this == messages then
			Module.Message("")
		end
	end)
end

function Module.canTightenAll(): boolean
	return Module.Fits() >= PartConfig.FITS_FOR_ALL
end

local function isWorking(): boolean
	return Module.Mode() == "Working"
end

local function isWalking(): boolean
	return not isWorking()
end

local function corner(radius: number): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0, radius) })
end

local function keyHint(pc: string, gamepad: string): string
	if Module.IsTouch() then
		return ""
	end
	return if Module.IsGamepad() then `[{gamepad}] ` else `[{pc}] `
end

type ButtonSpec = {
	Name: string,
	Text: () -> string,
	-- A second, smaller line.
	Note: (() -> string)?,
	Color: () -> Color3,
	IsQuiet: (() -> boolean)?, -- pale words, for what is not possible yet
	-- How much of the button is filled from the left, from 0 to 1.
	Filled: (() -> number)?,
	IsShown: () -> boolean,
	Order: number,
	Width: number?,
	Tap: (() -> ())?,
	Press: ((input: InputObject) -> ())?,
}

local function button(spec: ButtonSpec): Instance
	local note, filled, isQuiet = spec.Note, spec.Filled, spec.IsQuiet
	local inside: { Instance } = {
		corner(12),
		create("TextLabel")({
			Name = "Words",
			Position = UDim2.fromOffset(0, if note then 5 else 0),
			Size = if note then UDim2.new(1, 0, 0, 22) else UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = BOLD,
			TextSize = 16,
			TextColor3 = function()
				return if isQuiet and isQuiet() then QUIET else WORDS
			end,
			Text = spec.Text,
			ZIndex = 2,
		}),
	}
	if note then
		table.insert(
			inside,
			create("TextLabel")({
				Name = "Note",
				Position = UDim2.fromOffset(0, 26),
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Font = PLAIN,
				TextSize = 13,
				TextColor3 = WORDS,
				Text = note,
				ZIndex = 2,
			})
		)
	end
	if filled then
		table.insert(
			inside,
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(filled(), 1)
				end,
				BackgroundColor3 = GREEN,
				BackgroundTransparency = 0.35,
				corner(12),
			})
		)
	end
	return create("TextButton")({
		Name = spec.Name,
		Size = UDim2.fromOffset(spec.Width or WIDTH, HEIGHT),
		BackgroundColor3 = spec.Color,
		BackgroundTransparency = 0.1,
		-- The gamepad has a button of its own for each of them.
		Selectable = false,
		Text = "",
		Visible = spec.IsShown,
		LayoutOrder = spec.Order,
		Activated = function()
			if spec.Tap then
				spec.Tap()
			end
		end,
		InputBegan = function(input: InputObject)
			local isPress = input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			if isPress and spec.Press then
				spec.Press(input)
			end
		end,
		inside,
	} :: any)
end

-- A row or column of buttons that hugs a corner of the screen.
local function stack(name: string, corners: Vector2, children: { Instance }): Instance
	local function inset(at: number): UDim
		return UDim.new(at, if at == 0 then EDGE elseif at == 1 then -EDGE else 0)
	end
	return create("Frame")({
		Name = name,
		AnchorPoint = corners,
		Position = UDim2.new(inset(corners.X), inset(corners.Y)),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		create("UIListLayout")({
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, GAP),
		}),
		children,
	} :: any)
end

-- The name of the part, its bolt score, and a bar of it.
local function titlePanel(): Instance
	local function color(): Color3
		local score = Module.Score()
		return if score >= 1 then GREEN elseif score > 0 then YELLOW else QUIET
	end
	local function words(props: { [any]: any }): Instance
		props.Size = UDim2.fromScale(0, 1)
		props.BackgroundTransparency = 1
		props.Font = BOLD
		props.TextSize = 16
		return create("TextLabel")(props)
	end
	return create("Frame")({
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, EDGE),
		Size = UDim2.new(1, -COLUMNS, 0, HEIGHT),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		Visible = function()
			return isWorking() and Module.Message() == ""
		end,
		corner(12),
		create("UISizeConstraint")({ MaxSize = Vector2.new(WIDEST_TITLE, HEIGHT) }),
		create("Frame")({
			Name = "Line",
			Position = UDim2.fromOffset(14, 6),
			Size = UDim2.new(1, -28, 0, 20),
			BackgroundTransparency = 1,
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
			-- In a narrow window the name gives way, never the state.
			words({
				Name = "Part",
				LayoutOrder = 1,
				TextColor3 = WORDS,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = Module.Title,
				create("UIFlexItem")({ FlexMode = Enum.UIFlexMode.Fill }),
			}),
			words({
				Name = "State",
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.X,
				TextColor3 = color,
				Text = function()
					return `{Module.State()} {math.round(Module.Score() * 100)}%`
				end,
			}),
		} :: any),
		create("Frame")({
			Name = "Bar",
			Position = UDim2.new(0, 14, 1, -16),
			Size = UDim2.new(1, -28, 0, 8),
			BackgroundColor3 = RAISED,
			corner(4),
			create("Frame")({
				Name = "Fill",
				Size = function()
					return UDim2.fromScale(Module.Score(), 1)
				end,
				BackgroundColor3 = color,
				corner(4),
			}),
		}),
	} :: any)
end

-- The test's switch between the three tools.
local function toolButtons(actions: Actions): { Instance }
	local buttons: { Instance } = {}
	for order, tool in PartConfig.Tools do
		table.insert(
			buttons,
			button({
				Name = tool.Id,
				Order = order,
				Text = function()
					local hint = if Module.IsGamepad() then "" else keyHint(tostring(order), "")
					return hint .. tool.Name
				end,
				Note = function()
					return `{tool.BoltSeconds} s a bolt`
				end,
				Color = function()
					return if Module.Tool() == tool.Id then BLUE else PANEL
				end,
				IsShown = isWorking,
				Tap = function()
					actions.PickTool(tool.Id)
				end,
			})
		)
	end
	return buttons
end

local function allButton(actions: Actions): Instance
	return button({
		Name = "TightenAll",
		Order = 1,
		Text = function()
			if Module.IsTighteningAll() then
				return "Stop"
			end
			return `{keyHint("F", "Y")}Tighten all`
		end,
		Note = function()
			if Module.IsTighteningAll() then
				return "press to stop"
			elseif Module.canTightenAll() then
				return "hold 1 second"
			end
			return `after {PartConfig.FITS_FOR_ALL} fits: {Module.Fits()} of {PartConfig.FITS_FOR_ALL}`
		end,
		Color = function()
			return if Module.canTightenAll() then BLUE else PANEL
		end,
		IsQuiet = function()
			return not Module.canTightenAll()
		end,
		Filled = Module.AllHeld,
		IsShown = isWorking,
		Press = actions.PressAll,
	})
end

-- Fingers have one kind of press, so a switch says which way it turns.
local function wayButton(name: string, isLoosening: boolean, order: number): Instance
	return button({
		Name = name,
		Order = order,
		Text = function()
			return name
		end,
		Color = function()
			return if Module.IsLoosening() == isLoosening then BLUE else PANEL
		end,
		IsShown = function()
			return isWorking() and Module.IsTouch()
		end,
		Tap = function()
			Module.IsLoosening(isLoosening)
		end,
	})
end

local function leaveButtons(actions: Actions): { Instance }
	return {
		button({
			Name = "Back",
			Order = 1,
			Text = function()
				return `{keyHint("Q", "B")}Back`
			end,
			Color = function()
				return RAISED
			end,
			IsShown = isWorking,
			Tap = actions.Back,
		}),
		button({
			Name = "Undo",
			Order = 2,
			Text = function()
				return `{keyHint("Z", "Y")}Undo ({Module.UndoLeft()})`
			end,
			Color = function()
				return RED
			end,
			IsShown = function()
				return isWorking() and Module.UndoLeft() > 0
			end,
			Tap = actions.Undo,
		}),
		button({
			Name = "LiftOff",
			Order = 3,
			Text = function()
				return `{keyHint("E", "X")}Lift off`
			end,
			Color = function()
				return BLUE
			end,
			-- Undo does the same while it is there.
			IsShown = function()
				return isWorking() and Module.CanLiftOff() and Module.UndoLeft() == 0
			end,
			Tap = actions.LiftOff,
		}),
	}
end

local function helpLine(): Instance
	return create("TextLabel")({
		Name = "Help",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -4),
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -COLUMNS, 0, 34),
		BackgroundTransparency = 1,
		Font = PLAIN,
		TextSize = 14,
		TextColor3 = WORDS,
		TextStrokeTransparency = 0.5,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		Visible = isWorking,
		Text = function()
			if Module.IsTouch() then
				return "Hold a ring to turn it. Drag to look around."
			elseif Module.IsGamepad() then
				return "Left stick: choose a ring. RT: tighten. LT: loosen. "
					.. "Right stick: look around, press it for the next tool."
			end
			return "Hold left mouse on a ring: tighten. Right mouse: loosen. "
				.. "Scroll: one step. A D W S: look around."
		end,
	} :: any)
end

local function blockedLine(): Instance
	return create("TextLabel")({
		Name = "Blocked",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, EDGE + HEIGHT + GAP),
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -COLUMNS, 0, 34),
		BackgroundTransparency = 1,
		Font = PLAIN,
		TextSize = 14,
		TextColor3 = WORDS,
		TextStrokeTransparency = 0.5,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Visible = function()
			return isWorking() and Module.Blocked() ~= ""
		end,
		Text = function()
			return `🔒 {Module.Blocked()}`
		end,
	} :: any)
end

-- It takes the title's place, as anywhere lower it would cover the rings.
local function message(): Instance
	local side, top = UDim.new(0, 14), UDim.new(0, 4)
	return create("TextLabel")({
		Name = "Message",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, EDGE),
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -COLUMNS, 0, HEIGHT),
		BackgroundColor3 = RAISED,
		BackgroundTransparency = 0.1,
		Font = BOLD,
		TextSize = 16,
		TextColor3 = WORDS,
		TextWrapped = true,
		Visible = function()
			return Module.Message() ~= ""
		end,
		Text = Module.Message,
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

--[[
	Puts the screen up, once, in this PlayerGui.
]]
function Module.mount(playerGui: Instance, actions: Actions)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "PartHud",
			ResetOnSpawn = false,
			DisplayOrder = 5,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			create("UIScale")({ Scale = Module.Scale }),
			titlePanel(),
			helpLine(),
			blockedLine(),
			message(),
			stack("Leave", Vector2.new(0, 0), leaveButtons(actions)),
			stack("Way", Vector2.new(0, 1), {
				wayButton("Tighten", false, 1),
				wayButton("Loosen", true, 2),
			}),
			stack("Tools", Vector2.new(1, 0), toolButtons(actions)),
			stack("All", Vector2.new(1, 1), { allButton(actions) }),
			stack("View", Vector2.new(1, 0), {
				button({
					Name = "SwitchView",
					Order = 1,
					Width = 92,
					Text = function()
						return `{keyHint("V", "Up")}View`
					end,
					Color = function()
						return PANEL
					end,
					IsShown = isWalking,
					Tap = actions.SwitchView,
				}),
			}),
			stack("Carry", Vector2.new(0.5, 1), {
				button({
					Name = "Drop",
					Order = 1,
					Width = 190,
					Text = function()
						return `{keyHint("Q", "B")}Drop {string.lower(Module.Title())}`
					end,
					Color = function()
						return RAISED
					end,
					IsShown = function()
						return Module.Mode() == "Carrying"
					end,
					Tap = actions.Drop,
				}),
			}),
		} :: any)
	end, playerGui)
end

return Module
