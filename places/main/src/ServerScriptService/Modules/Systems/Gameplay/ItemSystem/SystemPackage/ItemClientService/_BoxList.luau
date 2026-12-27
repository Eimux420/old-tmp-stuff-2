--!strict

const GuiService = game:GetService("GuiService")

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ItemSharedService = require("../ItemSharedService")

const create, source = Vide.create, Vide.source

--[[
	The list of what is inside a box, over the middle of the screen: the open box from
	above, with a strip of tape on each thing. One tap on a strip takes the thing out.
	It draws what it is told, and passes on what is pressed.
]]
local Module = {}

export type Handlers = {
	Take: (uid: string) -> (),
	Close: () -> (),
}

const CLOSE_KEYS: KeyHint.Keys = { Key = Enum.KeyCode.Q, PadKey = Enum.KeyCode.ButtonB }

-- One thing's button, in units. It is a little higher than a finger needs.
const CELL = Vector2.new(212, 54)
const MOST_COLUMNS = 3
const HEAD = Theme.Finger
const EDGE, GAP = Theme.Edge, Theme.Gap
-- The room at the torn ends of a strip
const SIDE = 12
const SIGN = 20
-- The wood of the box, and the dark in it
const WOOD, WOOD_WIDTH = Color3.fromRGB(138, 107, 63), 6
const DARK = Color3.fromRGB(48, 36, 25)
-- In degrees. Nobody sticks tape on straight.
const TURNS = { -1, 0.8, -0.6, 1 }
-- How much darker a strip is while it is pressed
const PRESSED_DARK = 0.18
-- The word says the state too. A worn thing works, so it has no sign.
const STATE_SIGNS: { [ItemSharedService.State]: { Icon: Icon.Name, Colour: Color3 }? } = {
	good = { Icon = "Tick", Colour = Theme.Ink },
	broken = { Icon = "Cross", Colour = Theme.RedPen },
}

const title = source("")
const inside = source({} :: { ItemSharedService.Inside })
const isOpen = source(false)

local function cream(): Tape.Kind
	return "Cream"
end

-- How many buttons stand side by side on this screen.
local function columns(): number
	local free = Screen.view().X / Screen.scale() - 4 * EDGE
	local fit = math.clamp(math.floor((free + GAP) / (CELL.X + GAP)), 1, MOST_COLUMNS)
	-- Two leave room for the title and the button beside it.
	return math.min(fit, math.max(#inside(), 2))
end

-- The height of the whole list, or of what the screen has room for.
local function listHeight(): number
	local rows = math.max(math.ceil(#inside() / columns()), 1)
	local free = (Screen.view().Y - Screen.topBar()) / Screen.scale() - HEAD - 4 * EDGE
	return math.min(rows * (CELL.Y + GAP), free)
end

-- A long name gets as small as this before it is cut off.
const LEAST_WORDS = 14

type WordsSpec = { Name: string, Order: number, Font: Enum.Font, Size: number, Text: () -> string }

local function words(spec: WordsSpec): Instance
	return create("TextLabel")({
		Name = spec.Name,
		LayoutOrder = spec.Order,
		Size = UDim2.new(1, 0, 0, spec.Size + 4),
		BackgroundTransparency = 1,
		Font = spec.Font,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = Theme.Ink,
		Text = spec.Text,
		create("UITextSizeConstraint")({ MinTextSize = LEAST_WORDS, MaxTextSize = spec.Size }),
	} :: any)
end

-- The tape and what is on it. What lies in a list layout isn't drawn turned, so a
-- strip is one step further in than its button.
local function strip(turn: number, isPressed: () -> boolean, on: { Instance }): Instance
	return create("Frame")({
		Name = "Strip",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Rotation = turn,
		Tape.tape({
			Kind = cream,
			Dark = function()
				return if isPressed() then PRESSED_DARK else 0
			end,
		}),
		on,
	} :: { any })
end

local function thingButton(
	thing: () -> ItemSharedService.Inside,
	index: number,
	handlers: Handlers
): Instance
	const isPressed, isChosen = source(false), source(false)
	return create("TextButton")({
		Name = "Thing",
		LayoutOrder = index,
		Text = "",
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		-- The red pen shows a gamepad where it is, in place of Roblox's frame.
		SelectionImageObject = create("Frame")({ BackgroundTransparency = 1 }),
		SelectionGained = function()
			isChosen(true)
		end,
		SelectionLost = function()
			isChosen(false)
		end,
		Vide.changed("GuiState", function(state: Enum.GuiState)
			isPressed(state == Enum.GuiState.Press)
		end),
		Activated = function()
			handlers.Take(thing().Uid)
		end,
		strip(TURNS[index % #TURNS + 1], isPressed, {
			create("Frame")({
				Name = "Sign",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, SIDE, 0.5, 0),
				Size = UDim2.fromOffset(SIGN, SIGN),
				BackgroundTransparency = 1,
				Icon.icon({
					Icon = function()
						local sign = STATE_SIGNS[thing().State]
						return if sign then sign.Icon else "Tick"
					end,
					Colour = function()
						local sign = STATE_SIGNS[thing().State]
						return if sign then sign.Colour else Theme.Ink
					end,
					Size = SIGN,
					IsShown = function()
						return STATE_SIGNS[thing().State] ~= nil
					end,
				}),
			} :: any),
			create("Frame")({
				Name = "Lines",
				Position = UDim2.fromOffset(SIDE + SIGN + GAP, 0),
				Size = UDim2.new(1, -2 * SIDE - SIGN - GAP, 1, 0),
				BackgroundTransparency = 1,
				create("UIListLayout")({
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				words({
					Name = "Name",
					Order = 1,
					Font = Theme.Marker,
					Size = 16,
					Text = function()
						return ItemSharedService:NameOf(thing().Type)
					end,
				}),
				words({
					Name = "State",
					Order = 2,
					Font = Theme.Hand,
					Size = 16,
					Text = function()
						return thing().State
					end,
				}),
			} :: any),
			PenRing.penRing(isChosen),
		}),
	} :: any)
end

local function closeButton(handlers: Handlers): Instance
	const isPressed = source(false)
	return create("TextButton")({
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 116, 1, 0),
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Text = "",
		-- In first person the mouse is locked, and a visible Modal button frees it.
		Modal = true,
		-- The gamepad has a button of its own for it.
		Selectable = false,
		Activated = handlers.Close,
		Vide.changed("GuiState", function(state: Enum.GuiState)
			isPressed(state == Enum.GuiState.Press)
		end),
		strip(1, isPressed, {
			create("Frame")({
				Name = "Row",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, GAP),
				}),
				Icon.icon({
					Icon = function()
						return "Cross"
					end,
					Colour = function()
						return Theme.Ink
					end,
					Size = 20,
					IsShown = Screen.isTouch,
				}),
				KeyHint.keyHint(CLOSE_KEYS, nil, true),
				create("TextLabel")({
					Name = "Words",
					LayoutOrder = 2,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromScale(0, 1),
					BackgroundTransparency = 1,
					Font = Theme.Marker,
					TextSize = 18,
					TextColor3 = Theme.Ink,
					Text = "Close",
				}),
			} :: any),
		}),
	} :: any)
end

local function head(handlers: Handlers): Instance
	return create("Frame")({
		Name = "Head",
		Size = UDim2.new(1, 0, 0, HEAD),
		BackgroundTransparency = 1,
		create("TextLabel")({
			Name = "Title",
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(1, -130, 1, 0),
			BackgroundTransparency = 1,
			Font = Theme.Marker,
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = Theme.Chalk,
			Text = function()
				return `Inside the box {title()}`
			end,
		}),
		closeButton(handlers),
	} :: any)
end

--[[
	Shows what is in a box, or what is in it now if the list is up already.
]]
function Module:Show(newTitle: string, things: { ItemSharedService.Inside })
	title(newTitle)
	inside(things)
	isOpen(true)
end

function Module:Hide()
	isOpen(false)
end

--[[
	Puts the list up, once, in this PlayerGui. It is hidden until Show.
]]
function Module:Mount(playerGui: Instance, handlers: Handlers)
	Vide.mount(function()
		local list: Instance = create("ScrollingFrame")({
			Name = "Things",
			Position = UDim2.fromOffset(0, HEAD + GAP),
			Size = function()
				return UDim2.new(1, 0, 0, listHeight())
			end,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 6,
			ScrollBarImageColor3 = Theme.Tape,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			create("UIGridLayout")({
				CellSize = UDim2.fromOffset(CELL.X, CELL.Y),
				CellPadding = UDim2.fromOffset(GAP, GAP),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Vide.indexes(inside, function(thing, index)
				return thingButton(thing, index, handlers)
			end),
		} :: any)
		Vide.effect(function()
			local count = #inside()
			if isOpen() and Screen.isGamepad() and count > 0 then
				-- After the buttons of this list are there. Somebody else can
				-- have taken out the one that was chosen.
				task.defer(function()
					local chosen = GuiService.SelectedObject
					if isOpen() and not (chosen and chosen:IsDescendantOf(list)) then
						GuiService:Select(list)
					end
				end)
			elseif not isOpen() then
				local chosen = GuiService.SelectedObject
				if chosen and chosen:IsDescendantOf(list) then
					GuiService.SelectedObject = nil
				end
			end
		end)
		return create("ScreenGui")({
			Name = "BoxList",
			DisplayOrder = 10,
			ResetOnSpawn = false,
			Enabled = isOpen,
			create("UIScale")({ Scale = Screen.scale }),
			create("Frame")({
				Name = "Panel",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = function()
					local count = columns()
					return UDim2.fromOffset(
						-- The bar for scrolling stands in the last gap.
						count * (CELL.X + GAP) + GAP + 2 * EDGE,
						HEAD + GAP + listHeight() + 2 * EDGE
					)
				end,
				BackgroundColor3 = DARK,
				BorderSizePixel = 0,
				-- A tap beside a button goes no further.
				Active = true,
				create("UIStroke")({
					Color = WOOD,
					Thickness = WOOD_WIDTH,
					LineJoinMode = Enum.LineJoinMode.Miter,
				}),
				create("UIPadding")({
					PaddingLeft = UDim.new(0, EDGE),
					PaddingRight = UDim.new(0, EDGE),
					PaddingTop = UDim.new(0, EDGE),
					PaddingBottom = UDim.new(0, EDGE),
				}),
				head(handlers),
				list,
			}),
		} :: any)
	end, playerGui)
end

return Module
