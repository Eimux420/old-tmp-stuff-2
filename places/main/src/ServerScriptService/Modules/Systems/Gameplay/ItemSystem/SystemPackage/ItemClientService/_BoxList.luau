--!strict

const GuiService = game:GetService("GuiService")

const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ItemSharedService = require("../ItemSharedService")

const create, source = Vide.create, Vide.source

--[[
	The list of what is inside a box, over the middle of the screen. One tap on a
	thing takes it out. It draws what it is told, and passes on what is pressed.
]]
local Module = {}

export type Handlers = {
	Take: (uid: string) -> (),
	Close: () -> (),
}

const CLOSE_KEYS: KeyHint.Keys = { Key = Enum.KeyCode.Q, PadKey = Enum.KeyCode.ButtonB }

-- One thing's button, in units. It is a little higher than a finger needs.
const CELL = Vector2.new(204, 52)
const MOST_COLUMNS = 3
const HEAD = Theme.Finger
const EDGE, GAP = Theme.Edge, Theme.Gap
const STATE_COLOURS: { [ItemSharedService.State]: Color3 } = {
	good = Theme.Green,
	worn = Theme.Yellow,
	broken = Theme.Red,
}

const title = source("")
const inside = source({} :: { ItemSharedService.Inside })
const isOpen = source(false)

local function corner(): Instance
	return create("UICorner")({ CornerRadius = Theme.Corner })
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

local function words(
	name: string,
	order: number,
	size: number,
	text: () -> string,
	colour: () -> Color3
)
	return create("TextLabel")({
		Name = name,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, size + 4),
		BackgroundTransparency = 1,
		Font = Theme.Bold,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = colour,
		Text = text,
	} :: any)
end

local function thingButton(
	thing: () -> ItemSharedService.Inside,
	index: number,
	handlers: Handlers
): Instance
	return create("TextButton")({
		Name = "Thing",
		LayoutOrder = index,
		Text = "",
		BackgroundColor3 = Theme.Raised,
		Activated = function()
			handlers.Take(thing().Uid)
		end,
		corner(),
		create("UIPadding")({ PaddingLeft = UDim.new(0, EDGE), PaddingRight = UDim.new(0, EDGE) }),
		create("UIListLayout")({
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		words("Name", 1, 17, function()
			return ItemSharedService:NameOf(thing().Type)
		end, function()
			return if thing().State == "broken" then Theme.Quiet else Theme.Words
		end),
		words("State", 2, 14, function()
			return thing().State
		end, function()
			return STATE_COLOURS[thing().State]
		end),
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
			Font = Theme.Bold,
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = Theme.Words,
			Text = function()
				return `Inside the box {title()}`
			end,
		}),
		create("TextButton")({
			Name = "Close",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, 116, 1, 0),
			BackgroundColor3 = Theme.Raised,
			Text = "",
			-- In first person the mouse is locked, and a visible Modal button
			-- frees it.
			Modal = true,
			-- The gamepad has a button of its own for it.
			Selectable = false,
			Activated = handlers.Close,
			corner(),
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, GAP),
			}),
			KeyHint.keyHint(CLOSE_KEYS),
			create("TextLabel")({
				Name = "Words",
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromScale(0, 1),
				BackgroundTransparency = 1,
				Font = Theme.Bold,
				TextSize = 17,
				TextColor3 = Theme.Words,
				Text = "Close",
			}),
		}),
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
				BackgroundColor3 = Theme.Panel,
				BackgroundTransparency = function()
					return Screen.seeThrough(0.1)
				end,
				-- A tap beside a button goes no further.
				Active = true,
				corner(),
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
