--!strict

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A piece of black tape under the right thumb, with a sign and a word, for Run and
	for Jump.
]]
local Module = {}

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
	A component. It fills the button it lies in.
]]
function Module.thumbTape(spec: Spec): Instance
	return create("Frame")({
		Name = "ThumbTape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Rotation = spec.Turn,
		create("UIScale")({
			Scale = function()
				return if spec.IsPressed() then PRESSED_SCALE else 1
			end,
		}),
		Tape.tape({
			Kind = function()
				return "Black" :: Tape.Kind
			end,
			IsSquare = true,
			Dark = function()
				return if spec.IsPressed() then PRESSED_DARK else 0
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
	} :: any)
end

return Module
