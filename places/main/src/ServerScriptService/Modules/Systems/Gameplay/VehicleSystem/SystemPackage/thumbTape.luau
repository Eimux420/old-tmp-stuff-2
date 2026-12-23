--!strict

const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

const PRESSED_SCALE, PRESSED_DARK = 0.95, 0.45

export type Props = {
	-- In degrees
	Turn: number,
	-- Black without it
	Kind: (() -> Tape.Kind)?,
	-- Whether it is much wider than high
	IsStrip: boolean?,
	-- From 0 to 1
	Pressed: () -> number,
	Children: { any },
}

--[[
	Tape as the ground of a button under a thumb, with what is written on it. It
	gives in as far as the thumb presses, and the button itself keeps its size.
]]
local function thumbTape(props: Props): Frame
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
			Kind = props.Kind or function()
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

return thumbTape
