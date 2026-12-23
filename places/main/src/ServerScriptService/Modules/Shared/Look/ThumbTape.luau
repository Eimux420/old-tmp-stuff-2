--!strict

const Icon = require("./Icon")
const PenRing = require("./PenRing")
const Tape = require("./Tape")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A piece of tape under a thumb, such as Run, Jump or a pedal.
]]
local Module = {}

export type Ground = {
	-- In degrees
	Turn: number,
	-- Black without it
	Kind: (() -> Tape.Kind)?,
	-- Whether it is much wider than high
	IsStrip: boolean?,
	-- How far it is pressed, from 0 to 1
	Pressed: () -> number,
	-- What is written on it
	Children: { any },
}

export type Spec = {
	Icon: Icon.Name,
	Words: string,
	-- In degrees
	Turn: number,
	-- In pixels
	Size: () -> number,
	IsPressed: () -> boolean,
	-- Whether it is switched on, which the red pen shows
	IsOn: (() -> boolean)?,
}

const PRESSED_SCALE, PRESSED_DARK = 0.95, 0.45

--[[
	A component, the tape with whatever is written on it. It fills the button it lies
	in. It gives in as far as the thumb presses, and the button keeps its size.
]]
function Module.ground(ground: Ground): Frame
	return create("Frame")({
		Name = "ThumbTape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Rotation = ground.Turn,
		create("UIScale")({
			Scale = function()
				return 1 - (1 - PRESSED_SCALE) * ground.Pressed()
			end,
		}),
		Tape.tape({
			Kind = ground.Kind or function()
				return "Black" :: Tape.Kind
			end,
			IsSquare = not ground.IsStrip,
			Dark = function()
				return PRESSED_DARK * ground.Pressed()
			end,
		}),
		ground.Children,
	} :: any)
end

--[[
	A component, black tape with a sign and a word below it.
]]
function Module.thumbTape(spec: Spec): Instance
	return Module.ground({
		Turn = spec.Turn,
		Pressed = function()
			return if spec.IsPressed() then 1 else 0
		end,
		Children = {
			create("Frame")({
				Name = "Words",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				create("UIListLayout")({
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Icon.icon({
					Icon = function()
						return spec.Icon
					end,
					Colour = function()
						return Theme.Chalk
					end,
					Size = function()
						return spec.Size() * 0.42
					end,
				}),
				create("TextLabel")({
					Name = "Word",
					LayoutOrder = 1,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromScale(0, 0.3),
					BackgroundTransparency = 1,
					Font = Theme.Marker,
					Text = spec.Words,
					TextColor3 = Theme.Chalk,
					TextSize = function()
						return spec.Size() * 0.24
					end,
				} :: any),
			} :: any),
			if spec.IsOn then PenRing.penRing(spec.IsOn) else nil,
		} :: { any },
	})
end

return Module
