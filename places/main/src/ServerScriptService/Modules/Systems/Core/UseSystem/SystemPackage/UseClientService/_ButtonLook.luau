--!strict

const TweenService = game:GetService("TweenService")

const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Sheet = require("@game/ServerScriptService/Modules/Shared/Look/Sheet")
const SheetLoad = require("@game/ServerScriptService/Modules/Shared/Look/SheetLoad")
const Tape = require("@game/ServerScriptService/Modules/Shared/Look/Tape")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const KeyHint = require("../KeyHint")
const LongPress = require("../LongPress")
const UseLooks = require("../UseLooks")
const Uses = require("./_Uses")

const create, source = Vide.create, Vide.source

--[[
	How the one button looks: a strip of tape with a few words from a marker pen,
	stuck on the thing it belongs to. Everything else in reach has a dot, a small scrap of tape.
]]
local Module = {}

export type Spec = {
	Use: () -> Uses.Use,
	-- Whether it is the button. The others are dots.
	IsBest: () -> boolean,
	-- How far it is filled while somebody holds it, from 0 to 1
	Filled: () -> number,
	-- Whether it says how long it has to be held
	IsHinting: () -> boolean,
	Tap: () -> (),
	Down: (input: InputObject) -> (),
	Parent: Instance?,
}

const USE_KEYS: KeyHint.Keys = { Key = Enum.KeyCode.E, PadKey = Enum.KeyCode.ButtonX }

-- How high the button is. Under a finger it is as high as Roblox's jump button
-- on a phone (file 04, section 10.3). The strip on it is lower, so that it hides
-- less of the thing.
const HEIGHT, FINGER_HEIGHT = 48, 70
const STRIP, FINGER_STRIP = 46, 54
const DOT, DOT_EDGE = Vector2.new(20, 12), 6
const CROSS_SIZE = 84
-- Room for the torn ends, and between the words
const SIDE, BETWEEN = 20, 8

-- Nobody sticks tape on straight. Each thing has one of these, in degrees.
const TURNS = { -2, 1.5, -1.2, 2, -1.6 }

const PRESS_ON = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
const PEEL_OFF = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
-- How the strip comes in: smaller, and turned further
const FROM_SCALE, FROM_TURN = 0.8, -8
const PRESSED_SCALE, PRESSED_DARK = 0.97, 0.18
const PEEL_WAY, PEEL_TURN = UDim2.fromOffset(26, 54), 16

function Module.height(): number
	return if Screen.isTouch() then FINGER_HEIGHT else HEIGHT
end

--[[
	How far the tape on this thing is turned. It is the same each time.
]]
function Module.turnOf(key: string): number
	local sum = 0
	for _, byte in { string.byte(key, 1, -1) } do
		sum += byte
	end
	return TURNS[sum % #TURNS + 1]
end

--[[
	The few words in small, or nil. A button that has to be held says so there.
]]
function Module.noteOf(use: Uses.Use, isHinting: boolean): string?
	if use.Hold and isHinting then
		return `Hold it for {LongPress.words(use.Hold)}`
	elseif use.Hold and use.Note == nil then
		return `hold {LongPress.words(use.Hold)}`
	end
	return use.Note
end

--[[
	Two crossed lines of the red pen on wider white ones, so the X shows on any
	paint.
]]
function Module.newCross(parent: Instance?): Frame
	const LINES = {
		{ Colour = Theme.Page, Width = 0.26 },
		{ Colour = Theme.RedPen, Width = 0.15 },
	}
	local bars: { Instance } = {}
	for layer, line in LINES do
		for _, turn in { -42, 47 } do
			table.insert(
				bars,
				create("Frame")({
					Name = "Bar",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.86 + line.Width, line.Width),
					Rotation = turn,
					BackgroundColor3 = line.Colour,
					ZIndex = layer,
					create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
				})
			)
		end
	end
	return create("Frame")({
		Name = "Cross",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(CROSS_SIZE, CROSS_SIZE),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = parent,
		bars,
	}) :: Frame
end

local function lookOf(spec: Spec): UseLooks.Look
	return spec.Use().Look or "Action"
end

-- A dark scrap with a smaller one on it, so that it shows on snow and in the dark.
local function dot(spec: Spec, turn: number): Instance
	local function piece(size: Vector2, layer: number, colour: Color3 | () -> Color3): Instance
		return create("ImageLabel")({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size.X, size.Y),
			ZIndex = layer,
			ImageColor3 = colour,
			BackgroundColor3 = colour,
			BackgroundTransparency = SheetLoad.plain,
			BorderSizePixel = 0,
			Sheet.show("TapeStrip"),
		} :: any)
	end
	return create("Frame")({
		Name = "Dot",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(DOT.X, DOT.Y),
		BackgroundTransparency = 1,
		Rotation = 4 * turn,
		Visible = function()
			return not spec.IsBest()
		end,
		piece(DOT + Vector2.new(DOT_EDGE, DOT_EDGE), 1, Theme.BlackTape),
		piece(DOT, 2, function()
			return UseLooks.Dots[lookOf(spec)]
		end),
	} :: any)
end

type WordsSpec = {
	Name: string,
	Order: number,
	Font: Enum.Font,
	Size: number,
	Colour: () -> Color3,
	Text: () -> string,
	IsShown: (() -> boolean)?,
}

local function words(spec: WordsSpec): Instance
	return create("TextLabel")({
		Name = spec.Name,
		LayoutOrder = spec.Order,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1,
		Font = spec.Font,
		TextSize = spec.Size,
		TextColor3 = spec.Colour,
		Text = spec.Text,
		Visible = spec.IsShown or true,
	} :: any)
end

local function row(spec: Spec): Instance
	local function look(): UseLooks.Look
		return lookOf(spec)
	end
	local function colour(): Color3
		return Tape.wordsOn(UseLooks.Tapes[look()])
	end
	local function note(): string?
		return Module.noteOf(spec.Use(), spec.IsHinting())
	end
	return create("Frame")({
		Name = "Row",
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1,
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, BETWEEN),
		}),
		create("UIPadding")({
			PaddingLeft = UDim.new(0, SIDE),
			PaddingRight = UDim.new(0, SIDE),
		}),
		Icon.icon({
			Icon = function()
				return UseLooks.Signs[look()]
			end,
			Colour = colour,
			Size = 26,
			-- With a key beside the words the hand says nothing new.
			IsShown = function()
				return look() ~= "Action" or Screen.isTouch()
			end,
		}),
		-- Nothing to press on a place that only says why not.
		KeyHint.keyHint(USE_KEYS, function()
			return look() == "Action" or look() == "Fits"
		end, true),
		words({
			Name = "Words",
			Order = 2,
			Font = Theme.Marker,
			Size = 21,
			Colour = colour,
			Text = function()
				return spec.Use().Text
			end,
		}),
		words({
			Name = "Note",
			Order = 3,
			Font = Theme.Hand,
			Size = 20,
			Colour = colour,
			Text = function()
				return note() or ""
			end,
			IsShown = function()
				return note() ~= nil
			end,
		}),
	} :: any)
end

--[[
	A component, the button for one use. It is hidden until something places it.
]]
function Module.newButton(spec: Spec): TextButton
	const turn = Module.turnOf(spec.Use().Key)
	const isPressed = source(false)
	const press = Instance.new("UIScale")
	-- The use is a new one many times a second, and the tape comes in only once.
	const isBest = Vide.derive(spec.IsBest)
	const strip = create("Frame")({
		Name = "Strip",
		-- Placed by hand, because what lies in a list layout can't be turned.
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = function()
			return UDim2.fromOffset(0, if Screen.isTouch() then FINGER_STRIP else STRIP)
		end,
		BackgroundTransparency = 1,
		Rotation = turn,
		Visible = spec.IsBest,
		press :: Instance,
		Tape.tape({
			Kind = function()
				return UseLooks.Tapes[lookOf(spec)]
			end,
			Dark = function()
				return if isPressed() then PRESSED_DARK else 0
			end,
			Filled = function()
				return if spec.IsBest() then spec.Filled() else 0
			end,
		}),
		row(spec),
	} :: any) :: Frame

	Vide.effect(function()
		press.Scale = if isPressed() then PRESSED_SCALE else 1
	end)
	Vide.effect(function()
		if not isBest() or Vide.untrack(Screen.isCalm) then
			return
		end
		press.Scale, strip.Rotation = FROM_SCALE, turn + FROM_TURN
		TweenService:Create(press, PRESS_ON, { Scale = 1 }):Play()
		TweenService:Create(strip, PRESS_ON, { Rotation = turn }):Play()
	end)

	return create("TextButton")({
		Name = "Use",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = function()
			local size = if spec.IsBest() then Module.height() else Theme.Finger
			return UDim2.fromOffset(size, size)
		end,
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Selectable = false,
		Text = "",
		Visible = false,
		ZIndex = function()
			return if spec.IsBest() then 2 else 1
		end,
		Activated = spec.Tap,
		InputBegan = function(input: InputObject)
			-- This also fires when a finger that is already down slides onto the
			-- button.
			local isPointer = input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			if isPointer and input.UserInputState == Enum.UserInputState.Begin then
				spec.Down(input)
			end
		end,
		Vide.changed("GuiState", function(state: Enum.GuiState)
			isPressed(state == Enum.GuiState.Press)
		end),
		dot(spec, turn),
		strip,
		create("UIScale")({ Scale = Screen.scale }),
		Parent = spec.Parent,
	} :: any) :: TextButton
end

--[[
	Lets the tape of a button come off and fall, and destroys it. Nothing may
	change the button any more.
]]
function Module.peelOff(button: TextButton)
	local strip = button:FindFirstChild("Strip")
	if Screen.isCalm() or not button.Visible or strip == nil then
		button:Destroy()
		return
	end
	button.Interactable = false
	button.Name = "Peeling"
	for _, thing in strip:GetDescendants() do
		if thing:IsA("ImageLabel") then
			TweenService:Create(thing, PEEL_OFF, { ImageTransparency = 1 }):Play()
		elseif thing:IsA("TextLabel") then
			TweenService:Create(thing, PEEL_OFF, { TextTransparency = 1 }):Play()
		elseif thing:IsA("UIStroke") then
			TweenService:Create(thing, PEEL_OFF, { Transparency = 1 }):Play()
		end
	end
	TweenService:Create(strip, PEEL_OFF, { Rotation = PEEL_TURN }):Play()
	local fall = TweenService:Create(button, PEEL_OFF, { Position = button.Position + PEEL_WAY })
	fall.Completed:Once(function()
		button:Destroy()
	end)
	fall:Play()
end

return Module
