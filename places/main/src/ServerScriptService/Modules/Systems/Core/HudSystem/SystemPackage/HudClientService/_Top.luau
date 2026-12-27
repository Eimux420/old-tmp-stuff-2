--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const GoalNote = require("./_GoalNote")

const create, source = Vide.create, Vide.source

--[[
	The row in Roblox's own bar at the top: the bars at the left, the goal in the
	middle and the money at the right. No other screen draws there, not even a
	driver's on a small phone.
]]
local Module = {}

export type Place = "Bars" | "Money"

-- Two small bars side by side, each as wide as a finger.
const BARS_WIDTH = 2 * Theme.Finger + Theme.Gap
const MONEY_WIDTH = 124
-- The developer's Test button is at the very right (docs/specs/clock-and-panel.md).
const TEST_WIDTH = 72 + Theme.Gap

-- In pixels, because Roblox's bar has the same height on every screen.
const LEFT = Theme.Edge + BARS_WIDTH + Theme.Gap
const RIGHT = Theme.Edge + TEST_WIDTH + MONEY_WIDTH + Theme.Gap

local function newPlace(name: string, across: UDim, anchor: number, width: number): Frame
	return create("Frame")({
		Name = name,
		AnchorPoint = Vector2.new(anchor, 0.5),
		Position = UDim2.new(across, UDim.new(0.5, 0)),
		Size = UDim2.fromOffset(width, Theme.Finger),
		BackgroundTransparency = 1,
	}) :: Frame
end

-- They are there from the start, so a system can fill its place at any time.
const barsPlace = newPlace("Bars", UDim.new(0, Theme.Edge), 0, BARS_WIDTH)
const moneyPlace = newPlace("Money", UDim.new(1, -Theme.Edge - TEST_WIDTH), 1, MONEY_WIDTH)
create("UIListLayout")({
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, Theme.Gap),
	Parent = barsPlace,
})
Module.Places = { Bars = barsPlace, Money = moneyPlace }
-- Whether something stands in that place now
Module.IsTaken = { Bars = source(false), Money = source(false) }

--[[
	Where the room for the goal starts in a bar this wide, and how wide it is. That is
	between the bars and the money. On a small phone a page of this width doesn't fit
	there, and then the place of what isn't there now belongs to the room, too. The page
	stands at the left end of it, because the buttons below the bar are at the right.
]]
function Module.roomFor(
	page: number,
	bar: number,
	hasBars: boolean,
	hasMoney: boolean
): (number, number)
	const isNarrow = bar - LEFT - RIGHT < page
	const left = if isNarrow and not hasBars then Theme.Edge else LEFT
	const right = if isNarrow and not hasMoney then RIGHT - MONEY_WIDTH - Theme.Gap else RIGHT
	const width = bar - left - right
	return left, if isNarrow then math.min(width, page) else width
end

--[[
	Puts the row on the screen, once. goal is what stands in the middle.
]]
function Module:Mount(playerGui: Instance, goal: GoalNote.Goal)
	const bar = source(0)
	local function middle(): (number, number)
		return Module.roomFor(
			GoalNote.width(Screen.isPhone(), Screen.scale()),
			bar(),
			Module.IsTaken.Bars(),
			Module.IsTaken.Money()
		)
	end
	local function room(): number
		const _, width = middle()
		return width
	end
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "HudTop",
			ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
			ResetOnSpawn = false,
			DisplayOrder = 1,
			barsPlace,
			create("Frame")({
				Name = "Row",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Vide.changed("AbsoluteSize", function(size: Vector2)
					bar(size.X)
				end),
				create("Frame")({
					Name = "Middle",
					Position = function()
						const left = middle()
						return UDim2.fromOffset(left, 0)
					end,
					Size = function()
						return UDim2.new(0, room(), 1, 0)
					end,
					BackgroundTransparency = 1,
					GoalNote.goalNote(goal, room),
				} :: any),
			} :: any),
			moneyPlace,
		} :: any)
	end, playerGui)
end

return Module
