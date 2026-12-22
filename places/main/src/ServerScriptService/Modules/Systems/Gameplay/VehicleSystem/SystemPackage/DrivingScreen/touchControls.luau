--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const cleanup = Vide.cleanup
const create = Vide.create
const source = Vide.source

const DrivingControls = require("../DrivingControls")
const PedalPad = require("./PedalPad")
const Theme = require("./Theme")
const touchPad = require("./touchPad")

-- Each thumb has a pad in its corner of the screen and a row of buttons above
-- it. Steering and the handbrake are on opposite sides, because a handbrake
-- turn needs both at once. Sizes are in parts of the screen's height.
const PAD_SIZE = PedalPad.Size
const EDGE = PedalPad.Edge
const ROW_HEIGHT = 0.18
const ROW_GAP = 0.025
const HALF_WIDTH = PedalPad.HalfWidth
const RIGHT_HALF = 0.52

type Props = {
	Controls: DrivingControls.DrivingControls,
	HasGearButtons: () -> boolean,
	-- While the driver starts the engine only the gas is there.
	IsMoving: () -> boolean,
	-- Hears which Frame is the gas pedal
	OnGas: (gas: Frame) -> (),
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

local function pedal(props: {
	Name: string,
	Text: string,
	Colour: Color3,
	X: number,
	Pressed: () -> number,
	IsShown: (() -> boolean)?,
}): Frame
	return create("Frame")({
		Name = props.Name,
		Position = UDim2.fromScale(props.X, 0),
		Size = UDim2.fromScale(HALF_WIDTH, 1),
		Visible = props.IsShown or true,
		BackgroundColor3 = Theme.Button,
		BackgroundTransparency = 0.25,

		rounded(),
		outline(),
		create("Frame")({
			Name = "Pressed",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = function()
				return UDim2.fromScale(1, props.Pressed())
			end,
			BackgroundColor3 = props.Colour,
			BackgroundTransparency = 0.45,

			rounded(),
		}),
		create("TextLabel")({
			Name = "Label",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Theme.BoldFont,
			Text = props.Text,
			TextColor3 = Theme.Text,
			TextSize = 20,
			ZIndex = 2,
		}),
	})
end

local function pedals(props: Props): Frame
	local throttle, brake = source(0), source(0)
	local gas = pedal({
		Name = "Gas",
		Text = "GAS",
		Colour = Theme.Gas,
		X = RIGHT_HALF,
		Pressed = throttle,
	})
	props.OnGas(gas)
	return touchPad({
		Name = "Pedals",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -EDGE.X, 1, -EDGE.Y),
		Size = PAD_SIZE,
		OnThumbs = function(thumbs: { Vector2 })
			local onThrottle, onBrake = 0, 0
			for _, thumb in thumbs do
				local amount = PedalPad.press(thumb.Y)
				if thumb.X > 0.5 then
					onThrottle = math.max(onThrottle, amount)
				elseif props.IsMoving() then
					onBrake = math.max(onBrake, amount)
				end
			end
			throttle(onThrottle)
			brake(onBrake)
			props.Controls:PressPedals(onThrottle, onBrake)
		end,
		Children = {
			pedal({
				Name = "Brake",
				Text = "BRAKE",
				Colour = Theme.Brake,
				X = 0,
				Pressed = brake,
				IsShown = props.IsMoving,
			}),
			gas,
		},
	})
end

local function arrow(props: {
	Name: string,
	Text: string,
	X: number,
	IsPressed: () -> boolean,
}): TextLabel
	return create("TextLabel")({
		Name = props.Name,
		Position = UDim2.fromScale(props.X, 0),
		Size = UDim2.fromScale(HALF_WIDTH, 1),
		BackgroundColor3 = function()
			return if props.IsPressed() then Theme.Chosen else Theme.Button
		end,
		BackgroundTransparency = 0.25,
		Font = Theme.BoldFont,
		Text = props.Text,
		TextColor3 = Theme.Text,
		TextSize = 44,

		rounded(),
		outline(),
	})
end

local function steering(props: { Controls: DrivingControls.DrivingControls }): Frame
	local steer = source(0)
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
			props.Controls:PressSteer(math.sign(sides))
		end,
		Children = {
			arrow({
				Name = "Left",
				Text = "◀",
				X = 0,
				IsPressed = function()
					return steer() < 0
				end,
			}),
			arrow({
				Name = "Right",
				Text = "▶",
				X = RIGHT_HALF,
				IsPressed = function()
					return steer() > 0
				end,
			}),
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
local function buttonRow(props: { Name: string, Side: number, Buttons: { TextButton } }): Frame
	local side = props.Side
	return create("Frame")({
		Name = props.Name,
		AnchorPoint = Vector2.new(side, 1),
		Position = UDim2.new(side, EDGE.X * (1 - 2 * side), 1 - PAD_SIZE.Y - ROW_GAP, -EDGE.Y),
		Size = UDim2.fromScale(PAD_SIZE.X, ROW_HEIGHT),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,

		props.Buttons,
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
		Width = HALF_WIDTH,
		IsShown = props.HasGearButtons,
	})
	cleanup(props.Controls:BindButton("ShiftDown", gearDown))
	local gearUp = holdButton({
		Name = "GearUp",
		Text = "GEAR +",
		X = RIGHT_HALF,
		Width = HALF_WIDTH,
		IsShown = props.HasGearButtons,
	})
	cleanup(props.Controls:BindButton("ShiftUp", gearUp))

	return create("Frame")({
		Name = "TouchControls",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		create("UISizeConstraint")({ MaxSize = Vector2.new(math.huge, PedalPad.MostHeight) }),
		create("Frame")({
			Name = "Moving",
			Size = UDim2.fromScale(1, 1),
			Visible = props.IsMoving,
			BackgroundTransparency = 1,

			steering({ Controls = props.Controls }),
			buttonRow({ Name = "LeftButtons", Side = 0, Buttons = { gearDown, gearUp } }),
			buttonRow({ Name = "RightButtons", Side = 1, Buttons = { handbrake } }),
		}),
		pedals(props),
	})
end

return touchControls
