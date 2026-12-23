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

const BUTTON_HEIGHT = 48
const BUTTONS = 5
const GAP = 8
const TOP = 8
-- Below the speed box, which has this corner while the player drives
const TOP_IN_CAR = 96
-- One under the other, the five buttons are higher than a phone held sideways.
const ROOMY_GRID = { Columns = 1, ButtonWidth = 254 }
const SMALL_GRID = { Columns = 2, ButtonWidth = 170 }

export type Props = {
	IsShown: () -> boolean,
	Season: () -> Season,
	Weather: () -> Weather,
	IsNight: () -> boolean,
	-- Seconds until the next turn's fade starts, or nil while none is coming
	SecondsLeft: () -> number?,
	-- How the whole test stands, or nil before the first one
	Results: () -> SeasonTest.Results?,
	IsSeated: () -> boolean,
	OnTurn: () -> (),
	OnNight: (isNight: boolean) -> (),
	OnWeather: (weather: Weather) -> (),
	OnRun: () -> (),
	OnLeave: () -> (),
}

-- The buttons or the pass list, which the player opens and closes
type Panel = {
	IsOpen: () -> boolean,
	SetOpen: (isOpen: boolean) -> (),
}

local function getGrid(): typeof(ROOMY_GRID)
	return if ScreenFacts.isRoomy() then ROOMY_GRID else SMALL_GRID
end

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

local function buttonPanel(props: Props, isOpen: () -> boolean): Frame
	local function nextSeason(): string
		return if props.Season() == "Winter" then "summer" else "winter"
	end

	return create("Frame")({
		Name = "Buttons",
		LayoutOrder = 2,
		Size = function()
			local grid = getGrid()
			local rows = math.ceil(BUTTONS / grid.Columns)
			return UDim2.fromOffset(
				grid.Columns * grid.ButtonWidth + (grid.Columns + 1) * GAP,
				rows * BUTTON_HEIGHT + (rows + 1) * GAP
			)
		end,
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
		create("UIGridLayout")({
			CellPadding = UDim2.fromOffset(GAP, GAP),
			CellSize = function()
				return UDim2.fromOffset(getGrid().ButtonWidth, BUTTON_HEIGHT)
			end,
			FillDirectionMaxCells = function()
				return getGrid().Columns
			end,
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

-- A panel is open while the screen has room for it, until the player decides.
local function newPanel(): Panel
	local choice = source(nil :: boolean?)
	return {
		IsOpen = function(): boolean
			local chosen = choice()
			return if chosen == nil then ScreenFacts.isRoomy() else chosen
		end,
		SetOpen = function(isOpen: boolean)
			choice(isOpen)
		end,
	}
end

-- Opens a panel, or closes it. A small screen has room for one of the two.
local function switch(panel: Panel, other: Panel)
	local isOpening = not panel.IsOpen()
	panel.SetOpen(isOpening)
	if isOpening and not ScreenFacts.isRoomy() then
		other.SetOpen(false)
	end
end

--[[
	The season test's screen: its buttons at the top left, lower in a car, and the
	pass list at the top right once the whole test has started. On a small screen
	each hides behind one button, and on a phone both are gone while the player
	sits in a car, where the driving buttons need the whole screen.
]]
local function mountAsync(props: Props)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	mount(function()
		local buttons, list = newPanel(), newPanel()
		return create("ScreenGui")({
			Name = "SeasonTestScreen",
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			ResetOnSpawn = false,
			Enabled = function()
				local isPhone = ScreenFacts.isTouch() and not ScreenFacts.isRoomy()
				return props.IsShown() and not (isPhone and props.IsSeated())
			end,

			create("UIScale")({ Scale = ScreenFacts.uiScale }),
			create("Frame")({
				Name = "TopLeft",
				Position = function()
					return UDim2.fromOffset(16, if props.IsSeated() then TOP_IN_CAR else TOP)
				end,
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
						return if buttons.IsOpen() then "Hide the buttons" else "Season test"
					end,
					TextColor3 = Theme.Text,
					TextSize = 17,
					-- In first person the mouse is locked, and a visible Modal
					-- button frees it.
					Modal = true,
					Activated = function()
						switch(buttons, list)
					end,

					create("UICorner")({ CornerRadius = Theme.Corner }),
				}),
				buttonPanel(props, buttons.IsOpen),
			}),
			resultsPanel({
				Results = props.Results,
				IsOpen = list.IsOpen,
				OnHeadline = function()
					switch(list, buttons)
				end,
			}),
		})
	end, playerGui)
end

return mountAsync
