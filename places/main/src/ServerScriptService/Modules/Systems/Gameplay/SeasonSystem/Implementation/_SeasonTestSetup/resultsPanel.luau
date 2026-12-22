--!strict

const ScreenFacts = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/ScreenFacts"
)
const SeasonTest = require("../SeasonTest")
const Theme = require("./Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create
const indexes = Vide.indexes

const WIDTH = 330
const DOT = 14
-- Under the "View" button of the bolt test. A small screen has no room for the
-- open list there, so it goes to the left of that button.
const BELOW_VIEW = UDim2.new(1, -16, 0, 78)
const BESIDE_VIEW = UDim2.new(1, -110, 0, 8)
-- Green and orange have a different brightness too, for people who can't tell
-- green from red.
const COLOURS: { [string]: Color3 } = {
	Waiting = Color3.fromRGB(150, 160, 176),
	Green = Color3.fromRGB(96, 200, 112),
	Red = Color3.fromRGB(226, 74, 58),
	Skipped = Color3.fromRGB(255, 176, 64),
}

type Row = SeasonTest.Line

-- On a phone held sideways, everything a little smaller, so all lines fit.
local function sized(roomy: number, small: number): () -> number
	return function()
		return if ScreenFacts.isRoomy() then roomy else small
	end
end

local function label(props: {
	LayoutOrder: number,
	Text: string | () -> string,
	Size: () -> number,
	IsBold: boolean?,
	Colour: Color3?,
}): TextLabel
	return create("TextLabel")({
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = if props.IsBold then Theme.BoldFont else Theme.Font,
		Text = props.Text,
		TextColor3 = props.Colour or Theme.Text,
		TextSize = props.Size,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

local function line(row: () -> Row, index: number): Frame
	return create("Frame")({
		Name = "Line",
		LayoutOrder = 10 + index,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,

		create("Frame")({
			Name = "Dot",
			Position = UDim2.fromOffset(0, 3),
			Size = UDim2.fromOffset(DOT, DOT),
			BackgroundColor3 = function()
				return COLOURS[row().State] or COLOURS.Waiting
			end,

			create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
		}),
		create("Frame")({
			Name = "Words",
			Position = UDim2.fromOffset(DOT + 8, 0),
			Size = UDim2.new(1, -DOT - 8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,

			create("UIListLayout")({ SortOrder = Enum.SortOrder.LayoutOrder }),
			label({
				LayoutOrder = 1,
				Size = sized(17, 15),
				IsBold = true,
				Text = function()
					return `{index}. {row().Title}`
				end,
			}),
			label({
				LayoutOrder = 2,
				Size = sized(14, 12),
				Colour = Theme.QuietText,
				Text = function()
					return row().Text
				end,
			}),
		}),
	})
end

--[[
	The pass list of the season test, at the top right. On a small screen only
	its headline shows, until somebody presses that.
]]
local function resultsPanel(props: {
	Results: () -> SeasonTest.Results?,
	IsOpen: () -> boolean,
	OnHeadline: () -> (),
}): Frame
	local spacing = sized(8, 4)
	local function gap(): UDim
		return UDim.new(0, spacing())
	end
	local function lines(): { Row }
		local results = props.Results()
		return if results then results.Lines else {}
	end
	local function extras(): string
		local results = props.Results()
		return if results then table.concat(results.Extras, "\n") else ""
	end

	return create("Frame")({
		Name = "Results",
		AnchorPoint = Vector2.new(1, 0),
		Position = function()
			local isBeside = props.IsOpen() and not ScreenFacts.isRoomy()
			return if isBeside then BESIDE_VIEW else BELOW_VIEW
		end,
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,
		Visible = function()
			return props.Results() ~= nil
		end,

		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIPadding")({
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		create("UIListLayout")({ Padding = gap, SortOrder = Enum.SortOrder.LayoutOrder }),
		create("TextButton")({
			Name = "Headline",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			Font = Theme.BoldFont,
			Text = function()
				local results = props.Results()
				if not results then
					return ""
				end
				local turn = if results.Turn > 0
					then `turn {results.Turn} of {results.Turns}`
					else "start"
				return `Season test, {turn}\n{results.Now}`
			end,
			TextColor3 = Theme.Text,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			Activated = props.OnHeadline,
		}),
		create("Frame")({
			Name = "Lines",
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Visible = props.IsOpen,

			create("UIListLayout")({ Padding = gap, SortOrder = Enum.SortOrder.LayoutOrder }),
			indexes(lines, line),
			label({
				LayoutOrder = 20,
				Size = sized(14, 12),
				Colour = Theme.QuietText,
				Text = extras,
			}),
		}),
	})
end

return resultsPanel
