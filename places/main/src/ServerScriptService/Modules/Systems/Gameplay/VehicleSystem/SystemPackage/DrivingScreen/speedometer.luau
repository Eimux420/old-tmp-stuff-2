--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ScreenFacts = require("../ScreenFacts")
const Theme = require("./Theme")
const VehicleTypes = require("../VehicleTypes")

const create = Vide.create

const FULL_RPM = 6500
-- With the gearbox by hand, the screen says when to shift.
const SHIFT_UP_RPM = 5000
const SHIFT_DOWN_RPM = 1300
const TOP_GEAR = 4
-- Fits between the thumbs on the smallest phones.
const NARROW_SCALE = 0.84

export type Props = {
	Readings: () -> VehicleTypes.Readings,
	LastStop: () -> number?,
	HasAutomaticGearbox: () -> boolean,
}

local function nameGear(gear: number): string
	if gear == 0 then
		return "N"
	end
	return if gear < 0 then "R" else tostring(gear)
end

local function getShiftHint(readings: VehicleTypes.Readings): string
	local up, down = "E", "Q"
	if ScreenFacts.isTouch() then
		up, down = "GEAR +", "GEAR -"
	elseif ScreenFacts.isGamepad() then
		up, down = "RB", "LB"
	end

	if readings.Gear < 0 then
		return `{up}: forward gears`
	elseif readings.Gear == 0 then
		return `{up}: first gear    {down}: reverse`
	elseif readings.Gear < TOP_GEAR and readings.Rpm > SHIFT_UP_RPM then
		return `{up}: gear up`
	elseif readings.Gear > 1 and readings.Rpm < SHIFT_DOWN_RPM then
		return `{down}: gear down`
	end
	return ""
end

--[[
	The car's speed, gear and engine speed, how far it needed to stop, and when
	to shift by hand.
]]
local function speedometer(props: Props): Frame
	local function getHint(): string
		return if props.HasAutomaticGearbox() then "" else getShiftHint(props.Readings())
	end

	return create("Frame")({
		Name = "Speedometer",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromOffset(212, 108),
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,

		create("UICorner")({ CornerRadius = Theme.Corner }),
		create("UIScale")({
			Scale = function()
				return if ScreenFacts.isNarrow() then NARROW_SCALE else 1
			end,
		}),
		create("TextLabel")({
			Name = "Speed",
			Position = UDim2.fromOffset(8, 6),
			Size = UDim2.fromOffset(88, 54),
			BackgroundTransparency = 1,
			Font = Theme.BoldFont,
			Text = function()
				return string.format("%.0f", math.abs(props.Readings().Speed))
			end,
			TextColor3 = Theme.Text,
			TextSize = 50,
			TextXAlignment = Enum.TextXAlignment.Right,
		}),
		create("TextLabel")({
			Name = "Unit",
			Position = UDim2.fromOffset(102, 28),
			Size = UDim2.fromOffset(46, 26),
			BackgroundTransparency = 1,
			Font = Theme.Font,
			Text = "km/h",
			TextColor3 = Theme.QuietText,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		create("TextLabel")({
			Name = "Gear",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 10),
			Size = UDim2.fromOffset(46, 46),
			BackgroundColor3 = Theme.Button,
			Font = Theme.BoldFont,
			Text = function()
				return nameGear(props.Readings().Gear)
			end,
			TextColor3 = Theme.Text,
			TextSize = 34,

			create("UICorner")({ CornerRadius = Theme.Corner }),
		}),
		create("Frame")({
			Name = "Rpm",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -34),
			Size = UDim2.new(1, -20, 0, 8),
			BackgroundColor3 = Theme.Button,

			create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			create("Frame")({
				Name = "Turned",
				Size = function()
					return UDim2.fromScale(math.clamp(props.Readings().Rpm / FULL_RPM, 0, 1), 1)
				end,
				BackgroundColor3 = function()
					return if props.Readings().Rpm > SHIFT_UP_RPM then Theme.Warning else Theme.Gas
				end,

				create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			}),
		}),
		create("TextLabel")({
			Name = "LastStop",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.new(1, -20, 0, 22),
			BackgroundTransparency = 1,
			Font = Theme.Font,
			Text = function()
				local metres = props.LastStop()
				return if metres
					then string.format("50 to 0 km/h in %.1f m", metres)
					else "50 to 0 km/h in -- m"
			end,
			TextColor3 = Theme.QuietText,
			TextSize = 16,
		}),
		create("TextLabel")({
			Name = "ShiftHint",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0, -6),
			Size = UDim2.fromOffset(280, 32),
			Visible = function()
				return getHint() ~= ""
			end,
			BackgroundColor3 = Theme.Chosen,
			Font = Theme.BoldFont,
			Text = getHint,
			TextColor3 = Theme.Text,
			TextSize = 20,

			create("UICorner")({ CornerRadius = Theme.Corner }),
		}),
	})
end

return speedometer
