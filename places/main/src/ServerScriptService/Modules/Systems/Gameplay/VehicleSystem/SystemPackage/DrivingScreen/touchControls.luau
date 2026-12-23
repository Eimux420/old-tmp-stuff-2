--!strict

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const cleanup = Vide.cleanup
const create = Vide.create
const source = Vide.source

const DrivingControls = require("../DrivingControls")
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const PedalPad = require("./PedalPad")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const touchPad = require("./touchPad")

-- Each thumb has a pad in its corner of the screen and a row of buttons above
-- it. Steering and the handbrake are on opposite sides, because a handbrake
-- turn needs both at once. Sizes are in parts of the screen's height.
const PAD_SIZE = PedalPad.Size
const EDGE = PedalPad.Edge
const ROW_HEIGHT = 0.16
const ROW_GAP = 0.025
const HALF_WIDTH = PedalPad.HalfWidth
const RIGHT_HALF = 0.52
-- The brake is a little lower than the gas, so a thumb feels at home on both.
const BRAKE_HEIGHT = 0.87
-- The lines across a pedal: how many, and the part of its height they take
const TREADS, TREAD_TOP, TREAD_BOTTOM = 5, 0.14, 0.6
const PRESSED_SCALE, PRESSED_DARK = 0.95, 0.45
const ARROW_SIZE = 48

type Props = {
	Controls: DrivingControls.DrivingControls,
	HasGearButtons: () -> boolean,
	-- While the driver starts the engine only the gas is there.
	IsMoving: () -> boolean,
	-- Hears which Frame is the gas pedal
	OnGas: (gas: Frame) -> (),
}

local function chalk(): Color3
	return Theme.Chalk
end

-- Black tape as the ground of a button, with what is written on it. It gives in
-- as far as a thumb presses it, from 0 to 1, and the button itself keeps its size.
local function thumbTape(props: {
	Turn: number,
	IsStrip: boolean?,
	Pressed: () -> number,
	Children: { any },
}): Frame
	return create("Frame")({
		Name = "Tape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Rotation = props.Turn,

		create("UIScale")({
			Scale = function()
				return 1 - (1 - PRESSED_SCALE) * props.Pressed()
			end,
		}),
		Tape.tape({
			Kind = function()
				return "Black" :: Tape.Kind
			end,
			IsSquare = not props.IsStrip,
			Dark = function()
				return PRESSED_DARK * props.Pressed()
			end,
		}),
		props.Children,
	} :: any)
end

-- The lines on a pedal. Those that the pedal is down to are bright.
local function treads(pressed: () -> number): { Frame }
	local lines = {}
	for i = 1, TREADS do
		local part = (i - 1) / (TREADS - 1)
		table.insert(
			lines,
			create("Frame")({
				Name = "Tread",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, TREAD_TOP + part * (TREAD_BOTTOM - TREAD_TOP)),
				Size = UDim2.new(0.7, 0, 0, 3),
				BackgroundColor3 = Theme.Chalk,
				BackgroundTransparency = function()
					return if pressed() >= 1 - i / (TREADS + 1) then 0 else 0.45
				end,
				BorderSizePixel = 0,
			})
		)
	end
	return lines
end

local function pedal(props: {
	Name: string,
	Text: string,
	X: number,
	Height: number,
	Turn: number,
	Pressed: () -> number,
	IsShown: (() -> boolean)?,
}): Frame
	return create("Frame")({
		Name = props.Name,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(props.X, 1),
		Size = UDim2.fromScale(HALF_WIDTH, props.Height),
		Visible = props.IsShown or true,
		BackgroundTransparency = 1,

		thumbTape({
			Turn = props.Turn,
			Pressed = props.Pressed,
			Children = {
				treads(props.Pressed),
				create("TextLabel")({
					Name = "Label",
					Position = UDim2.fromScale(0, 0.66),
					Size = UDim2.fromScale(1, 0.26),
					BackgroundTransparency = 1,
					Font = Theme.Marker,
					Text = props.Text,
					TextColor3 = Theme.Chalk,
					TextSize = 21,
				}),
			} :: { any },
		}),
	})
end

local function pedals(props: Props): Frame
	local throttle, brake = source(0), source(0)
	local gas = pedal({
		Name = "Gas",
		Text = "GAS",
		X = RIGHT_HALF,
		Height = 1,
		Turn = 1,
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
				X = 0,
				Height = BRAKE_HEIGHT,
				Turn = -1,
				Pressed = brake,
				IsShown = props.IsMoving,
			}),
			gas,
		},
	})
end

local function arrow(props: {
	Name: "Left" | "Right",
	X: number,
	Turn: number,
	IsPressed: () -> boolean,
}): Frame
	return create("Frame")({
		Name = props.Name,
		Position = UDim2.fromScale(props.X, 0),
		Size = UDim2.fromScale(HALF_WIDTH, 1),
		BackgroundTransparency = 1,

		thumbTape({
			Turn = props.Turn,
			Pressed = function()
				return if props.IsPressed() then 1 else 0
			end,
			Children = {
				create("Frame")({
					Name = "Sign",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(ARROW_SIZE, ARROW_SIZE),
					BackgroundTransparency = 1,

					Icon.icon({
						Icon = function()
							return props.Name
						end,
						Colour = chalk,
						Size = ARROW_SIZE,
					}),
				} :: any),
			},
		}),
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
				X = 0,
				Turn = -1,
				IsPressed = function()
					return steer() < 0
				end,
			}),
			arrow({
				Name = "Right",
				X = RIGHT_HALF,
				Turn = 1,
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
		Icon: Icon.Name?,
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
		BackgroundTransparency = 1,
		Text = "",
		MouseButton1Down = function()
			isPressed(true)
		end,
		MouseButton1Up = function()
			isPressed(false)
		end,
		MouseLeave = function()
			isPressed(false)
		end,

		thumbTape({
			Turn = 1,
			IsStrip = true,
			Pressed = function()
				return if isPressed() then 1 else 0
			end,
			Children = {
				create("Frame")({
					Name = "Words",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,

					create("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 8),
					}),
					if props.Icon
						then Icon.icon({
							Icon = function(): Icon.Name
								return props.Icon :: Icon.Name
							end,
							Colour = chalk,
							Size = 30,
						})
						else nil,
					create("TextLabel")({
						Name = "Word",
						LayoutOrder = 1,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromScale(0, 1),
						BackgroundTransparency = 1,
						Font = Theme.Marker,
						Text = props.Text,
						TextColor3 = Theme.Chalk,
						TextSize = 18,
					}),
				} :: any),
			},
		}),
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
	local handbrake = holdButton({
		Name = "Handbrake",
		Text = "HANDBRAKE",
		Icon = "Handbrake",
		X = 0,
		Width = 1,
	})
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
