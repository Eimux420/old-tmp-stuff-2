--!strict

const Players = game:GetService("Players")

const ScreenFacts = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ScreenFacts"
)
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const Theme = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/Theme"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create
const mount = Vide.mount
const source = Vide.source

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

const WIDTH = 270
const BUTTON_HEIGHT = 48

export type Props = {
	IsShown: () -> boolean,
	Season: () -> Season,
	Weather: () -> Weather,
	IsNight: () -> boolean,
	-- Seconds until the next turn's fade starts, or nil while none is coming
	SecondsLeft: () -> number?,
	OnTurn: () -> (),
	OnNight: (isNight: boolean) -> (),
	OnWeather: (weather: Weather) -> (),
	OnLeave: () -> (),
}

local function button(props: {
	Name: string,
	LayoutOrder: number,
	Text: string | () -> string,
	Colour: Color3?,
	Activated: () -> (),
}): TextButton
	return create("TextButton")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT),
		BackgroundColor3 = props.Colour or Theme.Button,
		BackgroundTransparency = 0.1,
		Font = Theme.BoldFont,
		Text = props.Text,
		TextColor3 = Theme.Text,
		TextSize = 19,
		Activated = props.Activated,

		create("UICorner")({ CornerRadius = Theme.Corner }),
	})
end

local function panel(props: Props, isOpen: () -> boolean): Frame
	local function nextSeason(): string
		return if props.Season() == "Winter" then "summer" else "winter"
	end

	return create("Frame")({
		Name = "Buttons",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(WIDTH, 4 * BUTTON_HEIGHT + 3 * 8 + 16),
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Visible = isOpen,

		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
		create("UIListLayout")({
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		button({
			Name = "TurnYear",
			LayoutOrder = 1,
			Colour = Theme.Chosen,
			Text = function()
				local left = props.SecondsLeft()
				return if left
					then `{nextSeason():gsub("^%l", string.upper)} comes in {math.ceil(left)}`
					else `Turn to {nextSeason()}`
			end,
			Activated = props.OnTurn,
		}),
		button({
			Name = "DayNight",
			LayoutOrder = 2,
			Text = function()
				return if props.IsNight() then "Show the day" else "Show the night"
			end,
			Activated = function()
				props.OnNight(not props.IsNight())
			end,
		}),
		button({
			Name = "Weather",
			LayoutOrder = 3,
			Text = function()
				if props.Weather() == "Wet" then
					return "Clear the sky"
				end
				return if props.Season() == "Winter" then "Let it snow" else "Let it rain"
			end,
			Activated = function()
				props.OnWeather(if props.Weather() == "Wet" then "Clear" else "Wet")
			end,
		}),
		button({
			Name = "Leave",
			LayoutOrder = 4,
			Text = "Back to the start",
			Activated = props.OnLeave,
		}),
	})
end

--[[
	The buttons of the season test, at the top left. On a small screen they
	hide behind one button.
]]
local function mountAsync(props: Props)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	mount(function()
		local isOpen = source(ScreenFacts.isRoomy())
		return create("ScreenGui")({
			Name = "SeasonTestScreen",
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ResetOnSpawn = false,
			Enabled = props.IsShown,

			create("UIScale")({ Scale = ScreenFacts.uiScale }),
			create("Frame")({
				Name = "TopLeft",
				Position = UDim2.fromOffset(16, 8),
				Size = UDim2.fromOffset(WIDTH, 0),
				BackgroundTransparency = 1,

				create("UIListLayout")({
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				create("TextButton")({
					Name = "Toggle",
					LayoutOrder = 1,
					Size = UDim2.fromOffset(150, 44),
					BackgroundColor3 = Theme.Button,
					BackgroundTransparency = 0.25,
					Font = Theme.BoldFont,
					Text = function()
						return if isOpen() then "Hide the buttons" else "Season test"
					end,
					TextColor3 = Theme.Text,
					TextSize = 17,
					Activated = function()
						isOpen(not isOpen())
					end,

					create("UICorner")({ CornerRadius = Theme.Corner }),
				}),
				panel(props, isOpen),
			}),
		})
	end, playerGui)
end

return mountAsync
