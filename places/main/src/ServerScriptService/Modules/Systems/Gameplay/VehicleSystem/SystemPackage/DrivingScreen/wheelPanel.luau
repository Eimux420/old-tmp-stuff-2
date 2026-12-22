--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const ScreenFacts = require("../ScreenFacts")
const Theme = require("./Theme")
const VehicleTypes = require("../VehicleTypes")

const NO_WHEEL: VehicleTypes.WheelReading =
	{ Material = "Air", Surface = "Air", Grip = 0, Slide = 0 }
const GAP = 6

-- What one wheel stands on, how well it grips, and how much of that grip it
-- uses.
local function wheelCell(props: {
	Name: string,
	LayoutOrder: number,
	Reading: () -> VehicleTypes.WheelReading,
}): Frame
	local function isSliding(): boolean
		return props.Reading().Slide > 1
	end

	return create("Frame")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder,
		BackgroundColor3 = Theme.Plate,
		BackgroundTransparency = Theme.PlateTransparency,

		create("UICorner")({ CornerRadius = UDim.new(0, 8) }),
		create("TextLabel")({
			Name = "Surface",
			Position = UDim2.fromOffset(8, 2),
			Size = UDim2.new(1, -16, 0.5, 0),
			BackgroundTransparency = 1,
			Font = Theme.BoldFont,
			Text = function()
				return props.Reading().Surface
			end,
			TextColor3 = Theme.Text,
			TextSize = function()
				return if ScreenFacts.isRoomy() then 19 else 15
			end,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		create("TextLabel")({
			Name = "Grip",
			Position = UDim2.new(0, 8, 0.45, 0),
			Size = UDim2.new(1, -16, 0.4, 0),
			BackgroundTransparency = 1,
			Font = Theme.Font,
			Text = function()
				local reading = props.Reading()
				if reading.Material == "Air" then
					return "off the ground"
				end
				return string.format("%s   grip %.2f", reading.Material, reading.Grip)
			end,
			TextColor3 = Theme.QuietText,
			TextSize = function()
				return if ScreenFacts.isRoomy() then 16 else 13
			end,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
		create("Frame")({
			Name = "Slide",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 8, 1, -4),
			Size = function()
				local part = math.clamp(props.Reading().Slide, 0, 1)
				return UDim2.new(part, -16 * part, 0, 4)
			end,
			BackgroundColor3 = function()
				return if isSliding() then Theme.Warning else Theme.Gas
			end,
		}),
		create("UIStroke")({
			Color = Theme.Warning,
			Thickness = 2,
			Enabled = isSliding,
		}),
	})
end

--[[
	The material each wheel's ray sees and the grip it gets, laid out like the
	car seen from above. A wheel that slides gets an orange frame.
]]
local function wheelPanel(props: { Readings: () -> VehicleTypes.Readings }): Frame
	local function readWheel(index: number): () -> VehicleTypes.WheelReading
		return function()
			return props.Readings().Wheels[index] or NO_WHEEL
		end
	end

	return create("Frame")({
		Name = "Wheels",
		AnchorPoint = function()
			return if ScreenFacts.isRoomy() then Vector2.new(0.5, 0) else Vector2.zero
		end,
		Position = function()
			return if ScreenFacts.isRoomy()
				then UDim2.new(0.5, 0, 0, 8)
				else UDim2.fromOffset(16, 6)
		end,
		Size = function()
			if ScreenFacts.isRoomy() then
				return UDim2.fromOffset(400, 122)
			end
			return UDim2.fromOffset(if ScreenFacts.isNarrow() then 264 else 292, 86)
		end,
		BackgroundTransparency = 1,

		create("UIGridLayout")({
			CellPadding = UDim2.fromOffset(GAP, GAP),
			CellSize = UDim2.new(0.5, -GAP / 2, 0.5, -GAP / 2),
		}),
		wheelCell({ Name = "FrontLeft", LayoutOrder = 1, Reading = readWheel(1) }),
		wheelCell({ Name = "FrontRight", LayoutOrder = 2, Reading = readWheel(2) }),
		wheelCell({ Name = "RearLeft", LayoutOrder = 3, Reading = readWheel(3) }),
		wheelCell({ Name = "RearRight", LayoutOrder = 4, Reading = readWheel(4) }),
	})
end

return wheelPanel
