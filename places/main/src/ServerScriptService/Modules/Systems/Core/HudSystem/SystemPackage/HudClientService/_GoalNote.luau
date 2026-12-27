--!strict

const TweenService = game:GetService("TweenService")

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const Page = require("@game/ServerScriptService/Modules/Shared/Look/Page")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const ScreenThings = require("@game/ServerScriptService/Modules/Shared/Look/ScreenThings")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create, source = Vide.create, Vide.source

--[[
	What to do next, on a small page of Halvor's notepad with a box to tick. A new
	goal is large for a moment. A tap on it opens the note that it comes from, which
	a scrap of tape at its corner shows.
]]
local Module = {}

-- The note behind the goal
export type Reading = {
	-- Whether a tap opens it now
	CanRead: () -> boolean,
	-- Whether nobody has read it here yet
	IsNew: () -> boolean,
	Keys: KeyHint.Keys,
	Press: () -> (),
}

export type Goal = {
	-- The line itself, or nil for no goal
	Words: () -> string?,
	-- The small line below it, or nil for none
	More: () -> string?,
	Reading: () -> Reading?,
}

const SIZE = Page.SmallSize
const TURN = -1
-- On a screen that is not in somebody's hands it is larger.
const SCALE = 1.25
-- A phone's bar can have less room than the page is wide. In pixels, a narrow page stays
-- so high that a goal has two rows of the least words on it.
const LEAST_SCALE, LEAST_HEIGHT = 0.5, 46
-- How large a new one is. A phone has the bars and the money right beside it.
const NEW_SCALE, NEW_ON_PHONE, NEW_SECONDS = 1.4, 1.1, 3
const GROW = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
const SHRINK = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

-- Where the box and the words are on the page. A red line is between them.
const BOX, BOX_AT = 15, Vector2.new(17, 33)
const WORDS_LEFT, WORDS_RIGHT, WORDS_TOP, WORDS_HEIGHT = 40, 6, 14, 38
const WORDS_SIZE = 23
-- In pixels, for a phone. Smaller words can't be read there.
const LEAST_WORDS_SIZE = 14
-- A space where no row ends
const NO_BREAK = "\u{A0}"
-- With a second line the words are in one row, and that line stands on the printed one.
const FIRST_TOP, FIRST_SIZE = 12, 22
const MORE_TOP, MORE_SIZE = 33, 17
const BOX_WITH_MORE = 28
const PRESSED_SCALE = 0.96
const SCRAP_HEIGHT, SCRAP_TURN, SIGN = 30, 4, 20
-- How far it reaches past the page at the right, and lies on it at the bottom
const SCRAP_RIGHT, SCRAP_OVER = 6, 5
-- On a phone it hangs at the left end, this far inside. On a small one the bag's button
-- and the food reach under the page from the right.
const SCRAP_LEFT = 6

--[[
	How wide a whole page is, in pixels.
]]
function Module.width(isPhone: boolean, scale: number): number
	return SIZE.X * (if isPhone then 1 else SCALE * scale)
end

--[[
	How large the page is in a bar with this much room for it, in pixels.
]]
function Module.scaleIn(room: number, isPhone: boolean, scale: number): number
	return math.clamp(room, LEAST_SCALE * SIZE.X, Module.width(isPhone, scale)) / SIZE.X
end

--[[
	How high a page at this scale is, in units. A narrow one is higher than we drew it.
]]
function Module.heightIn(scale: number): number
	return math.max(SIZE.Y, LEAST_HEIGHT / scale)
end

--[[
	Where the middle of a page at this scale is in its room, in pixels from the left.
	One that is wider than its room reaches past the right end, because the bars are at
	the left.
]]
function Module.middleIn(room: number, scale: number): number
	return math.max(room, SIZE.X * scale) / 2
end

--[[
	How large the place is that takes a tap, for a page at this scale. It covers the
	page and its scrap, and a thumb always finds it. finger is the least side.
]]
function Module.tapSize(scale: number, finger: number): Vector2
	const page = Vector2.new(SIZE.X, Module.heightIn(scale))
	const all = scale * (page + Vector2.new(2 * SCRAP_RIGHT, SCRAP_HEIGHT - SCRAP_OVER))
	return all:Max(Vector2.new(finger, finger))
end

--[[
	The words of a goal for a page with two rows. A count such as "0 of 2" stays in one of
	them.
]]
function Module.inRows(words: string): string
	const counted = string.gsub(words, "(%d+) of (%d+)", `%1{NO_BREAK}of{NO_BREAK}%2`)
	return counted
end

--[[
	Whether a second line can be read on a page at this scale.
]]
function Module.hasRoomForMore(scale: number): boolean
	return MORE_SIZE * scale >= LEAST_WORDS_SIZE
end

-- What shows that there is a note to open, and with which key
local function scrap(reading: Reading): Instance
	return create("Frame")({
		Name = "Open",
		AnchorPoint = function()
			return if Screen.isPhone() then Vector2.zero else Vector2.new(1, 0)
		end,
		Position = function()
			return if Screen.isPhone()
				then UDim2.new(0, SCRAP_LEFT, 1, -SCRAP_OVER)
				else UDim2.new(1, SCRAP_RIGHT, 1, -SCRAP_OVER)
		end,
		Size = UDim2.fromOffset(0, SCRAP_HEIGHT),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Rotation = SCRAP_TURN,
		Visible = reading.CanRead,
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
				Padding = UDim.new(0, 4),
			}),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
			Icon.icon({
				Icon = function()
					return "Note"
				end,
				Colour = function()
					return Theme.Ink
				end,
				Size = SIGN,
			}),
			KeyHint.keyHint(reading.Keys, nil, true),
		} :: any),
		PenRing.penRing(reading.IsNew),
	} :: any)
end

-- One row of words, which grows and shrinks with the page
local function row(name: string, top: number, size: number, text: () -> string): Instance
	return create("TextLabel")({
		Name = name,
		Position = UDim2.fromOffset(WORDS_LEFT, top),
		Size = UDim2.new(1, -WORDS_LEFT - WORDS_RIGHT, 0, size),
		BackgroundTransparency = 1,
		Font = Theme.Hand,
		Text = text,
		TextColor3 = Theme.PenBlue,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
	} :: any)
end

-- A goal without a second line has the whole page, also a higher one. A long one stands in
-- two rows, and in smaller words.
local function wholePage(words: () -> string, scale: () -> number): Instance
	return create("TextLabel")({
		Name = "Words",
		Position = UDim2.new(0, WORDS_LEFT, WORDS_TOP / SIZE.Y, 0),
		Size = UDim2.new(1, -WORDS_LEFT - WORDS_RIGHT, WORDS_HEIGHT / SIZE.Y, 0),
		BackgroundTransparency = 1,
		Font = Theme.Hand,
		Text = function()
			return Module.inRows(words())
		end,
		TextColor3 = Theme.PenBlue,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		-- It counts in pixels, which the page's scale doesn't change.
		create("UITextSizeConstraint")({
			MaxTextSize = function()
				return math.max(math.round(WORDS_SIZE * scale()), LEAST_WORDS_SIZE)
			end,
			MinTextSize = LEAST_WORDS_SIZE,
		}),
	} :: any)
end

--[[
	A component. It hangs from the top of its parent, in the middle if it fits. room is
	how wide that is, in pixels.
]]
function Module.goalNote(goal: Goal, room: () -> number): Instance
	const reading = goal.Reading
	local function canRead(): boolean
		const note = reading()
		return note ~= nil and note.CanRead()
	end
	const isPressed = source(false)
	const newScale = Instance.new("UIScale")

	-- The goal is read many times, and only another one is new.
	const words = Vide.derive(function()
		return goal.Words() or ""
	end)
	-- The same goal comes back after Work mode, and is not new then.
	local lastGrown = ""
	local shrink: thread? = nil
	local function stopShrink()
		if shrink then
			-- It may be over already.
			pcall(task.cancel, shrink)
		end
	end
	Vide.cleanup(stopShrink)
	Vide.effect(function()
		const now = words()
		if now == "" or now == lastGrown then
			return
		end
		lastGrown = now
		if Vide.untrack(Screen.isCalm) then
			return
		end
		stopShrink()
		local large = if Vide.untrack(Screen.isPhone) then NEW_ON_PHONE else NEW_SCALE
		TweenService:Create(newScale, GROW, { Scale = large }):Play()
		shrink = task.delay(NEW_SECONDS, function()
			TweenService:Create(newScale, SHRINK, { Scale = 1 }):Play()
		end)
	end)
	local function pageScale(): number
		return Module.scaleIn(room(), Screen.isPhone(), Screen.scale())
	end
	local function place(): UDim2
		return UDim2.fromOffset(Module.middleIn(room(), pageScale()), 0)
	end
	-- From where it grows, across. On a phone that is away from the bars.
	local function grows(): number
		return if Screen.isPhone() then 0 else 0.5
	end
	-- The second line, where there is one and room for it
	local function moreNow(): string?
		return if Module.hasRoomForMore(pageScale()) then goal.More() else nil
	end
	const hasMore = Vide.derive(function()
		return moreNow() ~= nil
	end)

	return create("Frame")({
		Name = "Goal",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = function()
			return words() ~= ""
		end,
		create("Frame")({
			Name = "Place",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = place,
			Size = function()
				return UDim2.fromOffset(SIZE.X, Module.heightIn(pageScale()))
			end,
			BackgroundTransparency = 1,
			create("UIScale")({
				Scale = function()
					return if isPressed() then PRESSED_SCALE * pageScale() else pageScale()
				end,
			}),
			create("Frame")({
				Name = "Note",
				AnchorPoint = function()
					return Vector2.new(grows(), 0)
				end,
				Position = function()
					return UDim2.fromScale(grows(), 0)
				end,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Rotation = TURN,
				newScale :: Instance,
				Page.page(true),
				create("Frame")({
					Name = "Box",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = function()
						const down = if hasMore() then BOX_WITH_MORE else BOX_AT.Y
						return UDim2.new(0, BOX_AT.X, down / SIZE.Y, 0)
					end,
					Size = UDim2.fromOffset(BOX, BOX),
					BackgroundTransparency = 1,
					create("UIStroke")({ Thickness = 2, Color = Theme.PenBlue }),
				}),
				Vide.show(hasMore, function()
					return {
						row("Words", FIRST_TOP, FIRST_SIZE, words),
						row("More", MORE_TOP, MORE_SIZE, function()
							return moreNow() or ""
						end),
					}
				end, function()
					return { wholePage(words, pageScale) }
				end) :: any,
				Vide.show(reading, function(note)
					return scrap(Vide.untrack(note))
				end) :: any,
			} :: any),
		} :: any),
		create("TextButton")({
			Name = "Tap",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = place,
			Size = function()
				const size = Module.tapSize(pageScale(), Theme.Finger * Screen.scale())
				return UDim2.fromOffset(size.X, size.Y)
			end,
			ZIndex = 2,
			BackgroundTransparency = 1,
			Text = "",
			-- The gamepad has a button of its own for it.
			Selectable = false,
			-- Without a note a tap goes through to the game.
			Interactable = canRead,
			Active = canRead,
			Activated = function()
				const note = reading()
				if note and note.CanRead() then
					note.Press()
				end
			end,
			Vide.changed("GuiState", function(state: Enum.GuiState)
				isPressed(state == Enum.GuiState.Press)
			end),
			Vide.action(function(tap: Instance)
				ScreenThings.add("Goal", tap :: GuiObject)
			end),
		} :: any),
	} :: any)
end

return Module
