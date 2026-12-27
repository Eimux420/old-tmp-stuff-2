--!strict

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const KeyHint =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/KeyHint")
const PenRing = require("@game/ServerScriptService/Modules/Shared/Look/PenRing")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const Inputs = require("./_Inputs")

const create, source = Vide.create, Vide.source

--[[
	A fixed button of PartSystem: a piece of tape with a sign and a few words from
	the marker pen. A flat one has them side by side, and a stacked one has the sign
	above the word.
]]
local Module = {}

export type Spec = {
	Name: string,
	Order: number,
	-- In units
	Size: () -> Vector2,
	-- In degrees
	Turn: number,
	Kind: () -> Tape.Kind,
	Icon: () -> Icon.Name,
	Text: () -> string,
	-- Of a flat one, where its words are long
	WordSize: number?,
	-- A second, smaller line of a flat one
	Note: (() -> string)?,
	Keys: KeyHint.Keys?,
	IsStacked: boolean?,
	-- Whether the red pen is around it
	IsPicked: (() -> boolean)?,
	-- How far the yellow pen has filled it, from 0 to 1
	Filled: (() -> number)?,
	IsShown: () -> boolean,
	Tap: (() -> ())?,
	Press: ((input: InputObject) -> ())?,
}

const PRESSED_SCALE, PRESSED_DARK = 0.96, 0.18
-- On black tape a little darker shows nothing.
const PRESSED_BLACK = 0.45
const WORDS, NOTE = 18, 15
-- What the words of a flat one are written with, unless WordSize says otherwise
Module.WordSize = WORDS
const SIGN, NOTE_HEIGHT = 22, 15
-- A strip hides less than the finger can hit, as on the one button on a thing.
const MOST_STRIP = 54
-- How big sign and word of a stacked one are, in parts of its height, and the
-- smallest word
const STACKED_SIGN, STACKED_WORD, LEAST_WORD = 0.46, 0.22, 14

export type SignSpec = {
	Icon: () -> Icon.Name,
	Colour: () -> Color3,
	Size: () -> number,
	IsShown: (() -> boolean)?,
}

--[[
	A component, a sign for a list layout. What lies right in one isn't drawn
	turned, and some signs are others turned, so it has a frame round it.
]]
function Module.sign(spec: SignSpec): Instance
	return create("Frame")({
		Name = "Sign",
		Size = function()
			local size = spec.Size()
			return UDim2.fromOffset(size, size)
		end,
		BackgroundTransparency = 1,
		Visible = spec.IsShown or true,
		Icon.icon({ Icon = spec.Icon, Colour = spec.Colour, Size = spec.Size }),
	} :: any)
end

local function words(spec: Spec, order: number, size: () -> number): Instance
	return create("TextLabel")({
		Name = "Words",
		LayoutOrder = order,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = function()
			return UDim2.fromOffset(0, size() + 4)
		end,
		BackgroundTransparency = 1,
		Font = Theme.Marker,
		TextSize = size,
		TextColor3 = function()
			return Tape.wordsOn(spec.Kind())
		end,
		Text = spec.Text,
	} :: any)
end

-- One label, or none
local function note(spec: Spec): { Instance }
	local text = spec.Note
	if text == nil then
		return {}
	end
	local label = create("TextLabel")({
		Name = "Note",
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, NOTE_HEIGHT),
		BackgroundTransparency = 1,
		Font = Theme.Hand,
		TextSize = NOTE,
		TextColor3 = function()
			return Tape.wordsOn(spec.Kind())
		end,
		Text = text,
	} :: any)
	return { label }
end

local function list(direction: Enum.FillDirection, gap: number): Instance
	return create("UIListLayout")({
		FillDirection = direction,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
	})
end

local function sign(spec: Spec, size: () -> number, isShown: (() -> boolean)?): Instance
	return Module.sign({
		Icon = spec.Icon,
		Colour = function()
			return Tape.wordsOn(spec.Kind())
		end,
		Size = size,
		IsShown = isShown,
	})
end

local function stacked(spec: Spec): { Instance }
	return {
		list(Enum.FillDirection.Vertical, 0),
		sign(spec, function()
			return math.round(spec.Size().Y * STACKED_SIGN)
		end),
		words(spec, 1, function()
			return math.max(LEAST_WORD, math.round(spec.Size().Y * STACKED_WORD))
		end),
	}
end

local function flat(spec: Spec): { Instance }
	return {
		list(Enum.FillDirection.Horizontal, Theme.Gap),
		-- The key says enough, but a lock is news.
		sign(spec, function()
			return SIGN
		end, function()
			return spec.Keys == nil or Screen.isTouch() or spec.Kind() == "Grey"
		end),
		if spec.Keys
			then KeyHint.keyHint(spec.Keys, function()
				return spec.Kind() ~= "Grey"
			end, true)
			else nil,
		create("Frame")({
			Name = "Lines",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			list(Enum.FillDirection.Vertical, 0),
			words(spec, 1, function()
				return spec.WordSize or WORDS
			end),
			note(spec),
		} :: { any }),
	} :: { any }
end

--[[
	A component.
]]
function Module.tapeButton(spec: Spec): Instance
	const isPressed = source(false)
	return create("TextButton")({
		Name = spec.Name,
		Size = function()
			local size = spec.Size()
			return UDim2.fromOffset(size.X, size.Y)
		end,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		-- The gamepad has a button of its own for each of them.
		Selectable = false,
		Text = "",
		Visible = spec.IsShown,
		LayoutOrder = spec.Order,
		Activated = function()
			if spec.Tap then
				spec.Tap()
			end
		end,
		InputBegan = function(input: InputObject)
			local isPointer = input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			if spec.Press and isPointer and Inputs.isPress(input) then
				spec.Press(input)
			end
		end,
		Vide.changed("GuiState", function(state: Enum.GuiState)
			isPressed(state == Enum.GuiState.Press)
		end),
		-- What lies in a list layout isn't drawn turned, so the piece of tape is one
		-- step further in.
		create("Frame")({
			Name = "Piece",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = function()
				local height = spec.Size().Y
				return UDim2.new(
					1,
					0,
					0,
					if spec.IsStacked then height else math.min(height, MOST_STRIP)
				)
			end,
			BackgroundTransparency = 1,
			Rotation = spec.Turn,
			create("UIScale")({
				Scale = function()
					return if isPressed() then PRESSED_SCALE else 1
				end,
			}),
			Tape.tape({
				Kind = spec.Kind,
				IsSquare = spec.IsStacked,
				Dark = function()
					if not isPressed() then
						return 0
					end
					return if spec.Kind() == "Black" then PRESSED_BLACK else PRESSED_DARK
				end,
				Filled = spec.Filled,
			}),
			create("Frame")({
				Name = "On",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				if spec.IsStacked then stacked(spec) else flat(spec),
			} :: any),
			if spec.IsPicked then PenRing.penRing(spec.IsPicked) else nil,
		} :: any),
	} :: any)
end

return Module
