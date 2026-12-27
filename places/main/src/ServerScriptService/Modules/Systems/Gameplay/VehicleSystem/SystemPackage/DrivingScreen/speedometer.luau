--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const ScreenFacts = require("../ScreenFacts")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const VehicleTypes = require("../VehicleTypes")
const nameGear = require("../nameGear")

-- With the gearbox by hand, the screen says when to shift: at these parts of
-- the engine's highest rpm.
const SHIFT_UP_REVS = 0.8
const SHIFT_DOWN_REVS = 0.2
-- km/h. A driver who brakes in a car slower than this wants to back up.
const STANDING_SPEED = 1
-- The picture of the small display is drawn for this size, and its glass lies in it.
const SIZE = Sheet.sizeOf("Display")
const GLASS = { Position = UDim2.fromOffset(14, 6), Size = UDim2.fromOffset(100, 34) }
const GLASS_COLOUR = Color3.fromRGB(169, 183, 154)
const TAPE_WIDTH, TAPE_TURN = 18, 4
-- Without thumbs beside it there is more room.
const ROOMY_SCALE = 1.35

export type Props = {
	-- Whether the display is there. The strips of tape over it come without it, too.
	IsShown: () -> boolean,
	Readings: () -> VehicleTypes.Readings,
	LastStop: () -> number?,
	-- With them it tells the last stop, too.
	HasTestTools: () -> boolean,
	HasAutomaticGearbox: () -> boolean,
}

local function getShiftHint(readings: VehicleTypes.Readings): string
	if not readings.IsEngineRunning then
		return ""
	end
	local up, down = "E", "Q"
	if ScreenFacts.isTouch() then
		up, down = "GEAR +", "GEAR -"
	elseif ScreenFacts.isPlayStation() then
		up, down = "R1", "L1"
	elseif ScreenFacts.isGamepad() then
		up, down = "RB", "LB"
	end

	if readings.Gear < 0 then
		return `{up}: forward gears`
	elseif readings.Gear == 0 then
		return `{up}: first gear    {down}: reverse`
	elseif readings.Gear == 1 and readings.IsBraking and readings.Speed < STANDING_SPEED then
		return `{down} twice: reverse`
	elseif readings.HasHigherGear and readings.Revs > SHIFT_UP_REVS then
		return `{up}: gear up`
	elseif readings.Gear > 1 and readings.Revs < SHIFT_DOWN_REVS then
		return `{down}: gear down`
	end
	return ""
end

-- A strip of tape over the display that tells something
local function strip(props: {
	Name: string,
	Font: Enum.Font,
	Text: () -> string,
	IsShown: () -> boolean,
}): Frame
	return create("Frame")({
		Name = props.Name,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 26),
		BackgroundTransparency = 1,
		Visible = props.IsShown,

		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
		}),
		create("TextLabel")({
			Name = "Words",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			BackgroundTransparency = 1,
			Font = props.Font,
			Text = props.Text,
			TextColor3 = Theme.Ink,
			TextSize = 16,

			create("UIPadding")({
				PaddingLeft = UDim.new(0, 14),
				PaddingRight = UDim.new(0, 14),
			}),
		}),
	} :: any)
end

-- One of the two pieces of tape that hold the display
local function holdingTape(side: number): Frame
	return create("Frame")({
		Name = "Tape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(side, 7 * (1 - 2 * side), 0.5, 0),
		Size = UDim2.fromOffset(TAPE_WIDTH, SIZE.Y * 0.66),
		BackgroundTransparency = 1,
		Rotation = TAPE_TURN * (1 - 2 * side),
		ZIndex = 2,

		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
			IsSquare = true,
		}),
	} :: any)
end

-- The display with the two pieces of tape that hold it
local function display(props: Props): Frame
	return create("Frame")({
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = props.IsShown,

		create("ImageLabel")({
			Name = "Display",
			Position = UDim2.fromOffset(
				-Sheet.Pictures.Display.Edge / Sheet.PixelsPerUnit,
				-Sheet.Pictures.Display.Edge / Sheet.PixelsPerUnit
			),
			Size = UDim2.fromOffset(
				Sheet.Pictures.Display.Width / Sheet.PixelsPerUnit,
				Sheet.Pictures.Display.Height / Sheet.PixelsPerUnit
			),
			BackgroundTransparency = 1,
			Sheet.show("Display"),
		} :: any),
		holdingTape(0),
		holdingTape(1),
		create("Frame")({
			Name = "Glass",
			Position = GLASS.Position,
			Size = GLASS.Size,
			BackgroundColor3 = GLASS_COLOUR,
			BorderSizePixel = 0,

			create("TextLabel")({
				Name = "Speed",
				Size = UDim2.new(0, 42, 1, -3),
				BackgroundTransparency = 1,
				Font = Theme.Bold,
				Text = function()
					return string.format("%.0f", math.abs(props.Readings().Speed))
				end,
				TextColor3 = Theme.Ink,
				TextSize = 28,
				TextXAlignment = Enum.TextXAlignment.Right,
			}),
			create("TextLabel")({
				Name = "Unit",
				Position = UDim2.fromOffset(45, 8),
				Size = UDim2.fromOffset(32, 20),
				BackgroundTransparency = 1,
				Font = Theme.Bold,
				Text = "km/h",
				TextColor3 = Theme.Ink,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			create("TextLabel")({
				Name = "Gear",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -2, 0, 3),
				Size = UDim2.fromOffset(20, 24),
				BackgroundColor3 = Theme.Ink,
				BorderSizePixel = 0,
				Font = Theme.Bold,
				Text = function()
					return nameGear(props.Readings().Gear)
				end,
				TextColor3 = GLASS_COLOUR,
				TextSize = 20,
			}),
			-- From outside the car nobody sees its dials.
			create("Frame")({
				Name = "Revs",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = function()
					return UDim2.new(math.clamp(props.Readings().Revs, 0, 1), 0, 0, 4)
				end,
				BackgroundColor3 = function()
					local isHigh = props.Readings().Revs > SHIFT_UP_REVS
					return if isHigh then Theme.RedTape else Theme.Ink
				end,
				BorderSizePixel = 0,
			}),
		}),
	} :: any)
end

--[[
	The car's speed, gear and engine speed on a small display that somebody has
	taped under the dials, how far the car needed to stop, and when to shift by
	hand.
]]
local function speedometer(props: Props): Frame
	local function getHint(): string
		-- On a phone the buttons for the gears say enough.
		local hasRoom = props.HasTestTools() or not ScreenFacts.isTouch()
		if props.HasAutomaticGearbox() or not hasRoom then
			return ""
		end
		return getShiftHint(props.Readings())
	end

	return create("Frame")({
		Name = "Speedometer",
		AnchorPoint = Vector2.new(0.5, 1),
		-- As low as it can be, off the dials
		Position = function()
			return UDim2.new(0.5, 0, 1, ScreenFacts.getStripBelow() - 4)
		end,
		Size = UDim2.fromOffset(SIZE.X, SIZE.Y),
		BackgroundTransparency = 1,

		create("UIScale")({
			Scale = function()
				return if ScreenFacts.isTouch() or ScreenFacts.isNarrow() then 1 else ROOMY_SCALE
			end,
		}),
		display(props),
		create("Frame")({
			Name = "Strips",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, -6),
			Size = UDim2.fromOffset(240, 60),
			BackgroundTransparency = 1,

			create("UIListLayout")({
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			strip({
				Name = "ShiftHint",
				Font = Theme.Marker,
				Text = getHint,
				IsShown = function()
					return getHint() ~= ""
				end,
			}),
			strip({
				Name = "LastStop",
				Font = Theme.Hand,
				Text = function()
					local metres = props.LastStop()
					return if metres
						then string.format("50 to 0 km/h in %.1f m", metres)
						else "50 to 0 km/h in -- m"
				end,
				IsShown = props.HasTestTools,
			}),
		}),
	})
end

return speedometer
