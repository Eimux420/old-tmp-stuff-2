--!strict

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const WarningRules = require("../WarningRules")

const create = Vide.create

--[[
	The one warning. On foot it stands a little below the middle, because the
	button of UseSystem floats above the thing that the player looks at. In a car
	it stands higher, between the row of buttons and the dashboard. It takes no
	taps.
]]
local Module = {}

const ON_TOP = 40
const ON_FOOT = UDim2.fromScale(0.5, 0.55)
const IN_CAR = UDim2.fromScale(0.5, 0.33)
const MARK = 32
const WIDEST = 420

type Look = { Colour: Color3, Mark: string }

const WATCH_OUT: Look = { Colour = Theme.Amber, Mark = "!" }
const LOOKS: { [WarningRules.Kind]: Look } = {
	Down = { Colour = Theme.Red, Mark = "!" },
	CrewDown = { Colour = Theme.Red, Mark = "!" },
	Weather = WATCH_OUT,
	Saving = WATCH_OUT,
	Hunger = WATCH_OUT,
	PullOver = WATCH_OUT,
	Frozen = WATCH_OUT,
	News = { Colour = Theme.Words, Mark = "i" },
	Refusal = { Colour = Theme.Red, Mark = "X" },
}

--[[
	Puts it on the screen, once. warning is the one to show, or nil for none.
]]
function Module:Mount(
	playerGui: Instance,
	warning: () -> WarningRules.Warning?,
	isInCar: () -> boolean
)
	local function look(): Look
		local now = warning()
		return if now then LOOKS[now.Kind] else WATCH_OUT
	end
	Vide.mount(function()
		return create("ScreenGui")({
			Name = "HudWarning",
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ResetOnSpawn = false,
			DisplayOrder = ON_TOP,
			Enabled = function()
				return warning() ~= nil
			end,
			create("UIScale")({ Scale = Screen.scale }),
			create("Frame")({
				Name = "Warning",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = function()
					return if isInCar() then IN_CAR else ON_FOOT
				end,
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = Theme.Panel,
				BackgroundTransparency = function()
					return Screen.seeThrough(0.1)
				end,
				create("UICorner")({ CornerRadius = Theme.Corner }),
				create("UIStroke")({
					Thickness = 2,
					Color = function()
						return look().Colour
					end,
				}),
				create("UIPadding")({
					PaddingTop = UDim.new(0, Theme.Edge),
					PaddingBottom = UDim.new(0, Theme.Edge),
					PaddingLeft = UDim.new(0, Theme.Edge),
					PaddingRight = UDim.new(0, 2 * Theme.Edge),
				}),
				create("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, Theme.Edge),
				}),
				create("TextLabel")({
					Name = "Mark",
					LayoutOrder = 1,
					Size = UDim2.fromOffset(MARK, MARK),
					BackgroundColor3 = function()
						return look().Colour
					end,
					Font = Theme.Bold,
					Text = function()
						return look().Mark
					end,
					TextColor3 = Theme.DarkWords,
					TextSize = 22,
					create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
				} :: any),
				create("TextLabel")({
					Name = "Words",
					LayoutOrder = 2,
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					Font = Theme.Bold,
					Text = function()
						local now = warning()
						return if now then now.Words else ""
					end,
					TextColor3 = Theme.Words,
					TextSize = 20,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					create("UISizeConstraint")({ MaxSize = Vector2.new(WIDEST, math.huge) }),
				} :: any),
			} :: any),
		} :: any)
	end, playerGui)
end

return Module
