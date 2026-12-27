--!strict

const Icon = require("./Icon")
const Motion = require("./Motion")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("./Tape")
const Theme = require("../Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const create = Vide.create

--[[
	A strip of yellow tape with the name of a place, over that place. It points down to
	one that the player sees. For another one it has an arrow to the side where they
	have to turn. It takes no taps.
]]
local Module = {}

export type Side = "Left" | "Right"

export type Spec = {
	Word: () -> string,
	-- Where its point is (MarkPlace), in pixels
	At: () -> Vector2,
	-- Where they have to turn, or nil while they see the place
	Side: () -> Side?,
	IsShown: () -> boolean,
}

const HEIGHT, POINT = 34, 8
const TURN = -2
const WORD, ARROW = 20, 18

local function yellow(): number
	return 1
end

local function arrow(spec: Spec, side: Side, order: number): Instance
	return Icon.icon({
		Icon = function()
			return side
		end,
		Colour = function()
			return Theme.Ink
		end,
		Size = ARROW,
		LayoutOrder = order,
		IsShown = function()
			return spec.Side() == side
		end,
	})
end

local function strip(spec: Spec): Instance
	const scale = Instance.new("UIScale")
	const made = create("Frame")({
		Name = "Strip",
		Size = UDim2.fromOffset(0, HEIGHT),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		scale :: Instance,
		Tape.tape({
			Kind = function()
				return "Cream" :: Tape.Kind
			end,
			Filled = yellow,
		}),
		create("Frame")({
			Name = "Signs",
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			create("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}),
			create("UIPadding")({
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
			}),
			arrow(spec, "Left", 1),
			create("TextLabel")({
				Name = "Word",
				LayoutOrder = 2,
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				Font = Theme.Marker,
				Text = spec.Word,
				TextColor3 = Theme.Ink,
				TextSize = WORD,
			}),
			arrow(spec, "Right", 3),
		} :: any),
	} :: any) :: Frame
	-- The next place is news.
	Vide.effect(function()
		if spec.IsShown() and spec.Word() ~= "" then
			Vide.untrack(function()
				Motion.pressOn(made, scale, TURN)
			end)
		end
	end)
	return made
end

--[[
	A component, for a ScreenGui with ScreenInsets.DeviceSafeInsets. How large it is, in
	pixels, is up to its word.
]]
function Module.placeMark(spec: Spec): Frame
	return create("Frame")({
		Name = "PlaceMark",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = function()
			local at = spec.At()
			return UDim2.fromOffset(at.X, at.Y)
		end,
		Size = UDim2.fromOffset(0, HEIGHT + POINT),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Visible = spec.IsShown,
		create("UIScale")({ Scale = Screen.scale }),
		create("Frame")({
			Name = "Point",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, HEIGHT - 4),
			Size = UDim2.fromOffset(16, 16),
			Rotation = 45,
			BackgroundColor3 = Theme.YellowPen,
			BorderSizePixel = 0,
			Visible = function()
				return spec.Side() == nil
			end,
		}),
		strip(spec),
	} :: any) :: Frame
end

return Module
