--!strict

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

--[[
	Puts the row on the screen, once. goal is what stands in the middle.
]]
function Module:Mount(playerGui: Instance, goal: GoalNote.Goal)
	const room = source(0)
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "HudTop",
			ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
			ResetOnSpawn = false,
			DisplayOrder = 1,
			barsPlace,
			create("Frame")({
				Name = "Middle",
				Position = UDim2.fromOffset(LEFT, 0),
				Size = UDim2.new(1, -LEFT - RIGHT, 1, 0),
				BackgroundTransparency = 1,
				Vide.changed("AbsoluteSize", function(size: Vector2)
					room(size.X)
				end),
				GoalNote.goalNote(goal, room),
			} :: any),
			moneyPlace,
		} :: any)
	end, playerGui)
end

return Module
