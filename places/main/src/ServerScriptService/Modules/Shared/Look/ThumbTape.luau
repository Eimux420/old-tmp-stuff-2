--!strict

const Icon = require("./Icon")
const PenRing = require("./PenRing")
const Tape = require("./Tape")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A piece of black tape under a thumb, with a sign and mostly a word, such as Run,
	Jump or a pedal.
]]
local Module = {}

export type Spec = {
	-- Left and Right are the same arrow, mirrored.
	Icon: Icon.Name,
	-- Without a word the sign is larger.
	Words: string?,
	-- In degrees
	Turn: number,
	-- In pixels, for the sign and the word
	Size: () -> number,
	IsPressed: (() -> boolean)?,
	-- How far it is pressed, from 0 to 1, for a pedal. It wins over IsPressed.
	Pressed: (() -> number)?,
	-- Whether it is switched on, which the red pen shows
	IsOn: (() -> boolean)?,
}

const PRESSED_SCALE, PRESSED_DARK = 0.95, 0.45
-- How large the sign is beside a word and alone, and the word, for each pixel of Size
const SIGN, SIGN_ALONE, WORD = 0.42, 0.6, 0.24

--[[
	A component. It fills the button it lies in.
]]
function Module.thumbTape(spec: Spec): Instance
	local function pressed(): number
		if spec.Pressed then
			return math.clamp(spec.Pressed(), 0, 1)
		end
		return if spec.IsPressed and spec.IsPressed() then 1 else 0
	end
	const sign = if spec.Words then SIGN else SIGN_ALONE
	return create("Frame")({
		Name = "ThumbTape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Rotation = spec.Turn,
		create("UIScale")({
			Scale = function()
				return 1 - (1 - PRESSED_SCALE) * pressed()
			end,
		}),
		Tape.tape({
			Kind = function()
				return "Black" :: Tape.Kind
			end,
			IsSquare = true,
			Dark = function()
				return PRESSED_DARK * pressed()
			end,
		}),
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
					return spec.Size() * sign
				end,
			}),
			if spec.Words
				then create("TextLabel")({
					Name = "Word",
					LayoutOrder = 1,
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromScale(0, 0.3),
					BackgroundTransparency = 1,
					Font = Theme.Marker,
					Text = spec.Words,
					TextColor3 = Theme.Chalk,
					TextSize = function()
						return spec.Size() * WORD
					end,
				} :: any)
				else nil,
		} :: any),
		if spec.IsOn then PenRing.penRing(spec.IsOn) else nil,
	} :: any)
end

return Module
