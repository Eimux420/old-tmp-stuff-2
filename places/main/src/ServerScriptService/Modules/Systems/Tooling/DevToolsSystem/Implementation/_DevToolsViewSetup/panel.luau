--!strict

const Players = game:GetService("Players")

const DevToolsClientService = require("../../SystemPackage/DevToolsClientService")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create
const mount = Vide.mount
const source = Vide.source

type Button = DevToolsClientService.Button
type Group = DevToolsClientService.Group

export type Props = {
	Groups: { Group },
	Lines: { () -> string },
}

const READS_A_SECOND = 2
const COLUMNS = 2
const COLUMN_WIDTH = 124
const LINE_HEIGHT = 22
const TEXT_SIZE = 17
const WIDTH = COLUMNS * COLUMN_WIDTH + (COLUMNS - 1) * Theme.Gap + 2 * Theme.Edge
-- Over the screens of the game and of the older tests
const ON_TOP = 50

local function corner(): UICorner
	return create("UICorner")({ CornerRadius = Theme.Corner })
end

local function words(order: number, text: string | () -> string, font: Enum.Font): TextLabel
	return create("TextLabel")({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, LINE_HEIGHT),
		BackgroundTransparency = 1,
		Font = font,
		Text = text,
		TextColor3 = Theme.Words,
		TextSize = TEXT_SIZE,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

local function tile(button: Button, order: number): TextButton
	return create("TextButton")({
		Name = button.Text,
		LayoutOrder = order,
		BackgroundColor3 = Theme.Raised,
		Font = Theme.Bold,
		Text = button.Text,
		TextColor3 = Theme.Words,
		TextSize = TEXT_SIZE,
		-- A long one takes two lines.
		TextWrapped = true,
		Activated = button.OnTap,

		corner(),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, Theme.Gap),
			PaddingRight = UDim.new(0, Theme.Gap),
		}),
	})
end

local function groupOf(group: Group, order: number): Frame
	local rows = math.ceil(#group.Buttons / COLUMNS)
	local tiles: { Instance } = {}
	for index, button in group.Buttons do
		table.insert(tiles, tile(button, index))
	end
	return create("Frame")({
		Name = group.Name,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, LINE_HEIGHT + rows * (Theme.Finger + Theme.Gap)),
		BackgroundTransparency = 1,

		words(0, group.Name, Theme.Plain),
		create("Frame")({
			Name = "Buttons",
			Position = UDim2.fromOffset(0, LINE_HEIGHT),
			Size = UDim2.new(1, 0, 1, -LINE_HEIGHT),
			BackgroundTransparency = 1,

			create("UIGridLayout")({
				CellPadding = UDim2.fromOffset(Theme.Gap, Theme.Gap),
				CellSize = UDim2.fromOffset(COLUMN_WIDTH, Theme.Finger),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			tiles,
		}),
	})
end

local function listOf(props: Props, beat: () -> number): { Instance }
	local list: { Instance } = {}
	for index, read in props.Lines do
		table.insert(
			list,
			words(index, function()
				beat()
				return read()
			end, Theme.Bold)
		)
	end
	for index, group in props.Groups do
		table.insert(list, groupOf(group, #props.Lines + index))
	end
	return list
end

--[[
	The button in Roblox's own bar at the top right, and the panel that it
	opens below.
]]
local function mountPanelAsync(props: Props)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local isOpen = source(false)
	local beat = source(0)
	SchedulerSharedService:Every("TestPanel", READS_A_SECOND, function()
		if isOpen() then
			beat(beat() + 1)
		end
	end)

	mount(function()
		return create("ScreenGui")({
			Name = "TestPanelButton",
			ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
			ResetOnSpawn = false,
			DisplayOrder = ON_TOP,

			create("TextButton")({
				Name = "Toggle",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -Theme.Edge, 0.5, 0),
				Size = UDim2.fromOffset(72, Theme.Finger),
				BackgroundColor3 = Theme.Panel,
				BackgroundTransparency = function()
					return Screen.seeThrough(Theme.PanelTransparency)
				end,
				Font = Theme.Bold,
				Text = function()
					return if isOpen() then "Close" else "Test"
				end,
				TextColor3 = Theme.Words,
				TextSize = TEXT_SIZE,
				Activated = function()
					isOpen(not isOpen())
				end,

				corner(),
			}),
		})
	end, playerGui)
	mount(function()
		return create("ScreenGui")({
			Name = "TestPanel",
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ResetOnSpawn = false,
			DisplayOrder = ON_TOP,
			Enabled = isOpen,

			create("UIScale")({ Scale = Screen.scale }),
			create("ScrollingFrame")({
				Name = "Panel",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -Theme.Edge, 0, Theme.Gap),
				Size = UDim2.new(0, WIDTH, 1, -2 * Theme.Gap),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 4,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				BackgroundColor3 = Theme.Panel,
				BackgroundTransparency = function()
					return Screen.seeThrough(Theme.PanelTransparency)
				end,
				BorderSizePixel = 0,
				-- So a touch between two buttons doesn't reach the game.
				Active = true,

				corner(),
				create("UIPadding")({
					PaddingTop = UDim.new(0, Theme.Edge),
					PaddingBottom = UDim.new(0, Theme.Edge),
					PaddingLeft = UDim.new(0, Theme.Edge),
					PaddingRight = UDim.new(0, Theme.Edge),
				}),
				create("UIListLayout")({
					Padding = UDim.new(0, Theme.Gap),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				listOf(props, beat) :: any,
			}),
		})
	end, playerGui)
end

return mountPanelAsync
