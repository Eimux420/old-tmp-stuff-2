--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const ScreenFacts = require("../ScreenFacts")
const Theme = require("./Theme")
const VehicleTypes = require("../VehicleTypes")

-- With the gearbox by hand, the screen says when to shift: at these parts of
-- the engine's highest rpm.
const SHIFT_UP_REVS = 0.8
const SHIFT_DOWN_REVS = 0.2
-- km/h. A driver who brakes in a car slower than this wants to back up.
const STANDING_SPEED = 1
-- Fits between the thumbs on the smallest phones.
const NARROW_SCALE = 0.84

export type Props = {
	Readings: () -> VehicleTypes.Readings,
	LastStop: () -> number?,
	-- With them it stands at the bottom and tells the last stop. Without them it is
	-- small and at the top left, off the dials and the road.
	HasTestTools: () -> boolean,
	HasAutomaticGearbox: () -> boolean,
}

local function nameGear(gear: number): string
	if gear == 0 then
		return "N"
	end
	return if gear < 0 then "R" else tostring(gear)
end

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

--[[
	The car's speed, gear and engine speed, how far it needed to stop, and when
	to shift by hand.
]]
local function speedometer(props: Props): Frame
	local function getHint(): string
		-- On a phone it would lie under the buttons for the gears, which say enough.
		local hasRoom = props.HasTestTools() or not ScreenFacts.isTouch()
		if props.HasAutomaticGearbox() or not hasRoom then
			return ""
		end
		return getShiftHint(props.Readings())
	end

	return create("Frame")({
		Name = "Speedometer",
		AnchorPoint = function()
			return if props.HasTestTools() then Vector2.new(0.5, 1) else Vector2.zero
		end,
		Position = function()
			return if props.HasTestTools()
				then UDim2.new(0.5, 0, 1, -12)
				else UDim2.fromOffset(16, 8)
		end,
		Size = function()
			return UDim2.fromOffset(212, if props.HasTestTools() then 108 else 80)
		end,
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
			Name = "Revs",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = function()
				return UDim2.new(0.5, 0, 1, if props.HasTestTools() then -34 else -8)
			end,
			Size = UDim2.new(1, -20, 0, 8),
			BackgroundColor3 = Theme.Button,

			create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			create("Frame")({
				Name = "Turned",
				Size = function()
					return UDim2.fromScale(math.clamp(props.Readings().Revs, 0, 1), 1)
				end,
				BackgroundColor3 = function()
					local isHigh = props.Readings().Revs > SHIFT_UP_REVS
					return if isHigh then Theme.Warning else Theme.Gas
				end,

				create("UICorner")({ CornerRadius = UDim.new(1, 0) }),
			}),
		}),
		create("TextLabel")({
			Name = "LastStop",
			Visible = props.HasTestTools,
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
			AnchorPoint = function()
				return if props.HasTestTools() then Vector2.new(0.5, 1) else Vector2.zero
			end,
			Position = function()
				return if props.HasTestTools()
					then UDim2.new(0.5, 0, 0, -6)
					else UDim2.new(0, 0, 1, 6)
			end,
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
