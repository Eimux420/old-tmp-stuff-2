--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const DrivingControls = require("../DrivingControls")
const Theme = require("./Theme")
const touchPad = require("./touchPad")

const cleanup = Vide.cleanup
const create = Vide.create
const source = Vide.source

-- The part of a pedal's height at which it is all the way down.
const FULL_PEDAL_HEIGHT = 0.8
const LEAST_PEDAL = 0.12
-- The controls grow with the screen up to this height, so they stay under the
-- thumbs on a tablet.
const MOST_HEIGHT = 460

-- Each thumb has a pad in its corner of the screen and a row of buttons above
-- it. Steering and the handbrake are on opposite sides, because a handbrake
-- turn needs both at once. Sizes are in parts of the screen's height.
const PAD_SIZE = Vector2.new(0.6, 0.42)
const ROW_HEIGHT = 0.18
const ROW_GAP = 0.025
-- Pixels between the controls and the edges of the screen
const EDGE = Vector2.new(16, 12)

type Props = {
	Controls: DrivingControls.DrivingControls,
	HasGearButtons: () -> boolean,
}

local function rounded(): Instance
	return create("UICorner")({ CornerRadius = UDim.new(0.12, 0) })
end

local function outline(): Instance
	return create("UIStroke")({
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Text,
		Transparency = 0.6,
		Thickness = 2,
	})
end

local function pedal(name: string, text: string, color: Color3, x: number, amount: () -> number)
	return create("Frame")({
		Name = name,
		Position = UDim2.fromScale(x, 0),
		Size = UDim2.fromScale(0.48, 1),
		BackgroundColor3 = Theme.Button,
		BackgroundTransparency = 0.25,

		rounded(),
		outline(),
		create("Frame")({
			Name = "Pressed",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = function()
				return UDim2.fromScale(1, amount())
			end,
			BackgroundColor3 = color,
			BackgroundTransparency = 0.15,

			rounded(),
		}),
		create("TextLabel")({
			Name = "Label",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.BoldFont,
			Text = text,
			TextColor3 = Theme.Text,
			TextSize = 20,
			ZIndex = 2,
		}),
	})
end

local function pedals(controls: DrivingControls.DrivingControls): Frame
	local throttle, brake = source(0), source(0)
	return touchPad({
		Name = "Pedals",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -EDGE.X, 1, -EDGE.Y),
		Size = PAD_SIZE,
		OnThumbs = function(thumbs: { Vector2 })
			local onThrottle, onBrake = 0, 0
			for _, thumb in thumbs do
				local amount = math.clamp(thumb.Y / FULL_PEDAL_HEIGHT, LEAST_PEDAL, 1)
				if thumb.X > 0.5 then
					onThrottle = math.max(onThrottle, amount)
				else
					onBrake = math.max(onBrake, amount)
				end
			end
			throttle(onThrottle)
			brake(onBrake)
			controls:PressPedals(onThrottle, onBrake)
		end,
		Children = {
			pedal("Brake", "BRAKE", Theme.Brake, 0, brake),
			pedal("Gas", "GAS", Theme.Gas, 0.52, throttle),
		},
	})
end

local function steering(controls: DrivingControls.DrivingControls): Frame
	local steer = source(0)
	local function arrow(name: string, text: string, side: number, x: number): TextLabel
		return create("TextLabel")({
			Name = name,
			Position = UDim2.fromScale(x, 0),
			Size = UDim2.fromScale(0.48, 1),
			BackgroundColor3 = function()
				return if steer() == side then Theme.Chosen else Theme.Button
			end,
			BackgroundTransparency = 0.25,
			Font = Theme.BoldFont,
			Text = text,
			TextColor3 = Theme.Text,
			TextSize = 44,

			rounded(),
			outline(),
		})
	end

	return touchPad({
		Name = "Steering",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, EDGE.X, 1, -EDGE.Y),
		Size = PAD_SIZE,
		OnThumbs = function(thumbs: { Vector2 })
			local sides = 0
			for _, thumb in thumbs do
				sides += if thumb.X < 0.5 then -1 else 1
			end
			steer(math.sign(sides))
			controls:PressSteer(math.sign(sides))
		end,
		Children = {
			arrow("Left", "◀", -1, 0),
			arrow("Right", "▶", 1, 0.52),
		},
	})
end

local function holdButton(
	props: {
		Name: string,
		Text: string,
		-- In parts of its row
		X: number,
		Width: number,
		IsShown: (() -> boolean)?,
	}
): TextButton
	local isPressed = source(false)
	return create("TextButton")({
		Name = props.Name,
		Position = UDim2.fromScale(props.X, 0),
		Size = UDim2.fromScale(props.Width, 1),
		Visible = props.IsShown or true,
		BackgroundColor3 = function()
			return if isPressed() then Theme.Chosen else Theme.Button
		end,
		BackgroundTransparency = 0.25,
		Font = Theme.BoldFont,
		Text = props.Text,
		TextColor3 = Theme.Text,
		TextSize = 16,
		MouseButton1Down = function()
			isPressed(true)
		end,
		MouseButton1Up = function()
			isPressed(false)
		end,
		MouseLeave = function()
			isPressed(false)
		end,

		rounded(),
		outline(),
	})
end

-- The buttons above a thumb's pad. Side is 0 for the left and 1 for the right.
local function buttonRow(name: string, side: number, buttons: { TextButton }): Frame
	return create("Frame")({
		Name = name,
		AnchorPoint = Vector2.new(side, 1),
		Position = UDim2.new(side, EDGE.X * (1 - 2 * side), 1 - PAD_SIZE.Y - ROW_GAP, -EDGE.Y),
		Size = UDim2.fromScale(PAD_SIZE.X, ROW_HEIGHT),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,

		buttons,
	})
end

--[[
	The driver's pedals, steering buttons and handbrake on a touch screen. A
	pedal goes down as far as the thumb is up on it.
]]
local function touchControls(props: Props): Frame
	local handbrake = holdButton({ Name = "Handbrake", Text = "HANDBRAKE", X = 0, Width = 1 })
	cleanup(props.Controls:BindButton("Handbrake", handbrake))
	local gearDown = holdButton({
		Name = "GearDown",
		Text = "GEAR -",
		X = 0,
		Width = 0.48,
		IsShown = props.HasGearButtons,
	})
	cleanup(props.Controls:BindButton("ShiftDown", gearDown))
	local gearUp = holdButton({
		Name = "GearUp",
		Text = "GEAR +",
		X = 0.52,
		Width = 0.48,
		IsShown = props.HasGearButtons,
	})
	cleanup(props.Controls:BindButton("ShiftUp", gearUp))

	return create("Frame")({
		Name = "TouchControls",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		create("UISizeConstraint")({ MaxSize = Vector2.new(math.huge, MOST_HEIGHT) }),
		steering(props.Controls),
		buttonRow("LeftButtons", 0, { gearDown, gearUp }),
		pedals(props.Controls),
		buttonRow("RightButtons", 1, { handbrake }),
	})
end

return touchControls
