--!strict

const RunService = game:GetService("RunService")

const Screen = require("@game/ServerScriptService/Modules/Utilities/Screen")
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")
const Vide = require("@game/ReplicatedStorage/Packages/vide")

const ButtonPlace = require("./_ButtonPlace")
const JumpButton = require("./_JumpButton")
const KeyHint = require("../KeyHint")
const LongPress = require("../LongPress")
const UseLooks = require("../UseLooks")
const UseSharedService = require("../UseSharedService")
const Uses = require("./_Uses")

const create, source = Vide.create, Vide.source

--[[
	The one button. It floats over the best use in reach and says what it does.
	Everything else in reach has a small dot without words. A place that says no
	has an X on it.
]]
local Module = {}

export type Mark = {
	Use: Uses.Use,
	-- The one that has the button. The others have a dot.
	IsBest: boolean,
	Tap: () -> (),
	-- A finger or the mouse went down on it.
	Down: (input: InputObject) -> (),
}

type Shown = {
	Mark: Vide.Source<Mark>,
	Button: TextButton,
	Cross: Frame?,
	Destroy: () -> (),
}

const RENDER_STEP = "UseButton"
const USE_KEYS: KeyHint.Keys = { Key = Enum.KeyCode.E, PadKey = Enum.KeyCode.ButtonX }

-- How high the button is. Under a finger it is as high as Roblox's jump button
-- on a phone (file 04, section 10.3).
const HEIGHT, FINGER_HEIGHT = 48, 70
const DOT = 16
const CROSS_SIZE = 84
-- How far over the thing the button is, in studs.
const LIFT = Vector3.new(0, 1.5, 0)
-- Kept free at the bottom of the screen, for putting down. On a touch screen the
-- buttons for jumping and running are there too.
const BOTTOM = 96
-- The buttons "View" and "Note" stand below each other in the top right corner, and
-- "Food" beside View. View is as high as ours, and Note as high as a finger needs.
const CORNER_WIDTH = 2 * 92 + Theme.Gap
const NOTE_HEIGHT = Theme.Finger

-- A button that is held fills up from the left. The edge is in the middle, and
-- moving the whole gradient moves it.
const FILLING = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Theme.Main),
	ColorSequenceKeypoint.new(0.499, Theme.Main),
	ColorSequenceKeypoint.new(0.501, Theme.Panel),
	ColorSequenceKeypoint.new(1, Theme.Panel),
})
const WHITE = Color3.new(1, 1, 1)

-- What an open list takes of that corner, before the screen's scale
local listSize = Vector2.zero
const shown: { [string]: Shown? } = {}
local gui: ScreenGui? = nil

-- How full the button is, from 0 to 1.
const filled = source(0)
-- Whether it says how long it has to be held.
const isHinting = source(false)

local function lookOf(mark: Mark): UseLooks.Look
	return mark.Use.Look or "Action"
end

local function colourOf(mark: Mark): Color3
	return UseLooks.Colours[lookOf(mark)]
end

local function height(): number
	return if Screen.isTouch() then FINGER_HEIGHT else HEIGHT
end

-- Two crossed bars on wider dark ones, so the X shows on any paint. Roblox's
-- fonts have no sign for it.
local function newCross(colour: Color3): Frame
	local looks = {
		{ Colour = Theme.Panel, Width = 0.32 },
		{ Colour = colour, Width = 0.18 },
	}
	local bars: { Instance } = {}
	for layer, look in looks do
		for _, turn in { -45, 45 } do
			table.insert(
				bars,
				create("Frame")({
					Name = "Bar",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.86 + look.Width, look.Width),
					Rotation = turn,
					BackgroundColor3 = look.Colour,
					ZIndex = layer,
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
		Parent = gui,
		bars,
	}) :: Frame
end

local function newDot(mark: Vide.Source<Mark>): Instance
	return create("Frame")({
		Name = "Dot",
		Size = UDim2.fromOffset(DOT, DOT),
		BackgroundColor3 = function()
			return colourOf(mark())
		end,
		Visible = function()
			return not mark().IsBest
		end,
		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIStroke")({ Thickness = 3, Color = Theme.Panel, Transparency = 0.2 }),
	} :: any)
end

type WordsSpec = {
	Name: string,
	Order: number,
	Font: Enum.Font,
	Size: number,
	Colour: Color3 | () -> Color3,
	Text: () -> string,
	IsShown: () -> boolean,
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
		Visible = spec.IsShown,
	} :: any)
end

-- The few words in small. A button that has to be held says so there.
local function noteOf(use: Uses.Use): string?
	if use.Hold and isHinting() then
		return `Hold it for {LongPress.words(use.Hold)}`
	elseif use.Hold and use.Note == nil then
		return `hold {LongPress.words(use.Hold)}`
	end
	return use.Note
end

local function newButton(mark: Vide.Source<Mark>): TextButton
	local function isBest(): boolean
		return mark().IsBest
	end
	local function isFilling(): boolean
		return isBest() and filled() > 0
	end
	-- Nothing to press on a place that only says why not.
	local function hasKey(): boolean
		local look = lookOf(mark())
		return isBest() and (look == "Action" or look == "Fits")
	end
	local function side(): UDim
		return UDim.new(0, if isBest() then 16 else 0)
	end
	return create("TextButton")({
		Name = "Use",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = function()
			local size = if isBest() then height() else Theme.Finger
			return UDim2.fromOffset(size, size)
		end,
		AutoButtonColor = true,
		-- The gradient brings its own colours.
		BackgroundColor3 = function()
			return if isFilling() then WHITE else Theme.Panel
		end,
		BackgroundTransparency = function()
			return if isBest() then Screen.seeThrough(0.15) else 1
		end,
		Selectable = false,
		Text = "",
		Visible = false,
		ZIndex = function()
			return if isBest() then 2 else 1
		end,
		Activated = function()
			mark().Tap()
		end,
		InputBegan = function(input: InputObject)
			-- This also fires when a finger that is already down slides onto the
			-- button.
			local isPointer = input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			if isPointer and input.UserInputState == Enum.UserInputState.Begin then
				mark().Down(input)
			end
		end,
		newDot(mark),
		KeyHint.keyHint(USE_KEYS, hasKey),
		words({
			Name = "Words",
			Order = 2,
			Font = Theme.Bold,
			Size = 20,
			Colour = Theme.Words,
			Text = function()
				return mark().Use.Text
			end,
			IsShown = isBest,
		}),
		words({
			Name = "Note",
			Order = 3,
			Font = Theme.Plain,
			Size = 16,
			Colour = function()
				if isFilling() then
					return Theme.Words
				end
				return if mark().Use.Hold and isHinting() then Theme.Amber else Theme.Quiet
			end,
			Text = function()
				return noteOf(mark().Use) or ""
			end,
			IsShown = function()
				return isBest() and noteOf(mark().Use) ~= nil
			end,
		}),
		create("UIGradient")({
			Color = FILLING,
			Enabled = isFilling,
			Offset = function()
				return Vector2.new(filled() - 0.5, 0)
			end,
		}),
		create("UIStroke")({
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 2,
			Color = function()
				return colourOf(mark())
			end,
			Enabled = isBest,
		}),
		create("UIScale")({ Scale = Screen.scale }),
		create("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
		create("UIListLayout")({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		}),
		create("UIPadding")({ PaddingLeft = side, PaddingRight = side }),
		Parent = gui,
	} :: any) :: TextButton
end

local function newShown(mark: Mark): Shown
	local current = source(mark)
	local destroy, button = Vide.root(function(): TextButton
		return newButton(current)
	end)
	return {
		Mark = current,
		Button = button,
		Cross = nil,
		Destroy = function()
			destroy()
			button:Destroy()
		end,
	}
end

local function setCross(current: Shown, mark: Mark)
	local isRefused = mark.Use.Look == "Refused"
	if isRefused and current.Cross == nil then
		current.Cross = newCross(colourOf(mark))
	elseif not isRefused and current.Cross then
		current.Cross:Destroy()
		current.Cross = nil
	end
end

-- What is not free for the button in the top right corner, with a gap around it.
local function cornerSize(): Vector2
	local around = Theme.Edge + Theme.Gap
	local buttons = Vector2.new(CORNER_WIDTH + around, height() + Theme.Gap + NOTE_HEIGHT + around)
	return buttons:Max(listSize)
end

local function roomBelow(): number
	return if Screen.isTouch()
		then JumpButton.find().Up + JumpButton.Gap
		else BOTTOM * Screen.scale()
end

-- The button stays on the screen, because its key works also while the player
-- looks past the thing.
local function placeButton(button: TextButton, point: Vector3)
	local scale = Screen.scale()
	local at = ButtonPlace.find(Vector2.new(point.X, point.Y), button.AbsoluteSize, {
		View = Screen.view(),
		Edge = Theme.Edge * scale,
		Top = Screen.topBar(),
		Bottom = roomBelow(),
		Corner = cornerSize() * scale,
	})
	button.Position = UDim2.fromOffset(at.X, at.Y)
end

-- A dot would take the taps that are meant for jumping and running.
local function isOnThumb(button: TextButton, point: Vector3): boolean
	local at = Vector2.new(point.X, point.Y)
	return Screen.isTouch()
		and ButtonPlace.isInCorner(at, button.AbsoluteSize, Screen.view(), JumpButton.corner())
end

-- Follows the things, once the camera has moved.
local function place()
	local camera = workspace.CurrentCamera
	for _, current in shown do
		if current == nil then
			continue
		end
		local mark, button, cross = current.Mark(), current.Button, current.Cross
		local at = UseSharedService.positionOf(mark.Use.Place)
		local middle, isOnScreen = camera:WorldToViewportPoint(at)
		if cross then
			cross.Visible = isOnScreen
			cross.Position = UDim2.fromOffset(middle.X, middle.Y)
		end
		if mark.IsBest then
			button.Visible = middle.Z > 0
			local over = camera:WorldToViewportPoint(at + LIFT)
			-- The point over it can be behind the camera of a player who looks
			-- straight down at it.
			placeButton(button, if over.Z > 0 then over else middle)
		else
			button.Visible = isOnScreen and not isOnThumb(button, middle)
			button.Position = UDim2.fromOffset(middle.X, middle.Y)
		end
	end
end

--[[
	Makes room for the button, once, in this PlayerGui.
]]
function Module:SetUp(playerGui: Instance)
	gui = create("ScreenGui")({
		Name = "UseButton",
		DisplayOrder = 3,
		ResetOnSpawn = false,
		-- The space WorldToViewportPoint answers in.
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		Parent = playerGui,
	}) :: ScreenGui
end

--[[
	Keeps the button off this much of the top right corner, for a list that is
	open there. Zero leaves only the buttons that always stand in it.
]]
function Module:KeepOff(size: Vector2)
	listSize = size
end

--[[
	Says how full the button is that the player holds, from 0 to 1, and whether it
	tells how long that takes.
]]
function Module:SetHold(newFilled: number, newIsHinting: boolean)
	filled(newFilled)
	isHinting(newIsHinting)
end

--[[
	Shows exactly these.
]]
function Module:Show(marks: { Mark })
	if gui == nil then
		return
	end
	local wasEmpty = next(shown) == nil
	local wanted: { [string]: boolean? } = {}
	for _, mark in marks do
		-- A finger that has held a button to the end is still on it. When the same
		-- thing takes only a tap after that, letting go would be one.
		local key = if mark.Use.Hold then `{mark.Use.Key} held` else mark.Use.Key
		wanted[key] = true
		local current = shown[key]
		if current == nil then
			current = newShown(mark)
			shown[key] = current
		else
			current.Mark(mark)
		end
		setCross(current :: Shown, mark)
	end
	for key, current in shown do
		if current and not wanted[key] then
			if current.Cross then
				current.Cross:Destroy()
			end
			current.Destroy()
			shown[key] = nil
		end
	end
	local isEmpty = next(shown) == nil
	if wasEmpty and not isEmpty then
		-- Not one of the scheduler's loops: the button has to follow the camera
		-- within the same frame.
		RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, place)
	elseif isEmpty and not wasEmpty then
		RunService:UnbindFromRenderStep(RENDER_STEP)
	end
end

return Module
