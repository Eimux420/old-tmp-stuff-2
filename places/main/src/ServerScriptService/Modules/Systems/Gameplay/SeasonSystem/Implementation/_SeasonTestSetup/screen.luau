--!strict

const Players = game:GetService("Players")

const ScreenFacts = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ScreenFacts"
)
const SeasonSharedService = require("../../SystemPackage/SeasonSharedService")
const SeasonTest = require("../SeasonTest")
const Theme = require("./Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")
const resultsPanel = require("./resultsPanel")

const create = Vide.create
const mount = Vide.mount
const source = Vide.source

type Season = SeasonSharedService.Season
type Weather = SeasonSharedService.Weather

const WIDTH = 270
const BUTTON_HEIGHT = 48
const BUTTONS = 5
const GAP = 8

export type Props = {
	IsShown: () -> boolean,
	Season: () -> Season,
	Weather: () -> Weather,
	IsNight: () -> boolean,
	-- Seconds until the next turn's fade starts, or nil while none is coming
	SecondsLeft: () -> number?,
	-- How the whole test stands, or nil before the first one
	Results: () -> SeasonTest.Results?,
	OnTurn: () -> (),
	OnNight: (isNight: boolean) -> (),
	OnWeather: (weather: Weather) -> (),
	OnRun: () -> (),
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
		Size = UDim2.fromOffset(WIDTH, BUTTONS * BUTTON_HEIGHT + (BUTTONS + 1) * GAP),
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Visible = isOpen,

		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, GAP),
			PaddingBottom = UDim.new(0, GAP),
			PaddingLeft = UDim.new(0, GAP),
			PaddingRight = UDim.new(0, GAP),
		}),
		create("UIListLayout")({
			Padding = UDim.new(0, GAP),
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
			Name = "Run",
			LayoutOrder = 4,
			Text = function()
				local results = props.Results()
				return if results and results.IsRunning
					then "Stop the season test"
					else "Start season test"
			end,
			Activated = props.OnRun,
		}),
		button({
			Name = "Leave",
			LayoutOrder = 5,
			Text = "Back to the start",
			Activated = props.OnLeave,
		}),
	})
end

-- Whether a panel is open, and a function that switches it. It is open while
-- the screen has room for it, until the player decides.
local function newOpener(): (() -> boolean, () -> ())
	local choice = source(nil :: boolean?)
	local function isOpen(): boolean
		local chosen = choice()
		return if chosen == nil then ScreenFacts.isRoomy() else chosen
	end
	return isOpen, function()
		choice(not isOpen())
	end
end

--[[
	The season test's screen: its buttons at the top left, and the pass list at
	the top right once the whole test has started. On a small screen each hides
	behind one button.
]]
local function mountAsync(props: Props)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	mount(function()
		local isOpen, switchButtons = newOpener()
		local isListOpen, switchList = newOpener()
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
					Padding = UDim.new(0, GAP),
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
					-- In first person the mouse is locked, and a visible Modal
					-- button frees it.
					Modal = true,
					Activated = switchButtons,

					create("UICorner")({ CornerRadius = Theme.Corner }),
				}),
				panel(props, isOpen),
			}),
			resultsPanel({
				Results = props.Results,
				IsOpen = isListOpen,
				OnHeadline = switchList,
			}),
		})
	end, playerGui)
end

return mountAsync
