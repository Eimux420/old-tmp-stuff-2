--!strict

const BOARD = Color3.fromRGB(38, 52, 74)
const POST = Color3.fromRGB(134, 98, 64)
const YELLOW = Color3.fromRGB(255, 208, 84)
const WORDS = Color3.fromRGB(255, 244, 222)

const BOARD_SIZE = Vector3.new(28, 13, 0.5)
const BOARD_BOTTOM = 4.6
const COLUMNS, ROWS = 11, 5
-- Of the board's height, from the top: the title, the tiles, and the line. The
-- line is next to the buttons, where a phone still shows it from close by.
const TITLE_PART, LINE_PART = 0.13, 0.13
const GAP = 0.004

const BUTTON_SIZE = Vector3.new(7, 3, 1)
const BUTTON_GAP = 1.6
-- Studs in front of the board.
const BUTTONS_AHEAD = 4
const PRESS_DEPTH = 0.4
const PRESS_SECONDS = 0.15
const PRESS_DISTANCE = 32

export type Look = "Plain" | "Same" | "Different"
export type ButtonName = "Save" | "MixUp" | "Load"

const LOOKS: { [string]: Color3 } = {
	Plain = Color3.fromRGB(70, 84, 108),
	Same = Color3.fromRGB(56, 142, 80),
	Different = Color3.fromRGB(150, 44, 40),
}

const BUTTONS: { { Name: ButtonName, Text: string, Color: Color3 } } = {
	{ Name = "Save", Text = "SAVE", Color = Color3.fromRGB(56, 142, 80) },
	{ Name = "MixUp", Text = "MIX UP", Color = Color3.fromRGB(206, 122, 36) },
	{ Name = "Load", Text = "LOAD", Color = Color3.fromRGB(46, 110, 190) },
}

-- Short pieces of two recordings the bolt test uses too (docs/specs/bolt-test.md).
const CLICK = { Asset = "rbxassetid://9118047781", From = 0.485, To = 0.53, Volume = 0.8 }
const DONE = { Asset = "rbxassetid://9126073318", From = 0.1, To = 0.9, Volume = 1.6 }

--[[
	The board of the save test: a line of words, a tile for each of the 55
	parts, and three buttons to press with the mouse or a finger. It only
	shows what it is told.
]]
local Module = {}
Module.__index = Module

type Tile = { Frame: Frame, State: TextLabel }

export type Board = typeof(setmetatable(
	{} :: {
		Line: TextLabel,
		Tiles: { Tile },
		Buttons: { [string]: Part },
		Done: Sound,
	},
	Module
))

local function newPart(parent: Instance, name: string, size: Vector3, place: CFrame, color: Color3)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = place
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function newSurface(part: Part, pixelsPerStud: number): SurfaceGui
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = pixelsPerStud
	surface.LightInfluence = 0
	-- Lets the mouse and the finger through to the button behind the words.
	surface.Active = false
	surface.Parent = part
	return surface
end

local function newLabel(parent: Instance, name: string, place: UDim2, size: UDim2, color: Color3)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = place
	label.Size = size
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = color
	label.Text = ""
	label.Parent = parent
	return label
end

local function newSound(parent: Instance, clip: typeof(CLICK)): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = clip.Asset
	sound.Volume = clip.Volume
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = NumberRange.new(clip.From, clip.To)
	sound.Parent = parent
	return sound
end

local function newTile(parent: Instance, number: number, name: string): Tile
	local column, row = (number - 1) % COLUMNS, (number - 1) // COLUMNS
	local width, height = 1 / COLUMNS, (1 - TITLE_PART - LINE_PART) / ROWS
	local frame = Instance.new("Frame")
	frame.Name = `Tile{number}`
	frame.Position = UDim2.fromScale(column * width + GAP, TITLE_PART + row * height + GAP)
	frame.Size = UDim2.fromScale(width - 2 * GAP, height - 2 * GAP)
	frame.BackgroundColor3 = LOOKS.Plain
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local title =
		newLabel(frame, "Name", UDim2.fromScale(0.04, 0.04), UDim2.fromScale(0.92, 0.46), WORDS)
	title.Text = name
	local state = newLabel(
		frame,
		"State",
		UDim2.fromScale(0.04, 0.5),
		UDim2.fromScale(0.92, 0.46),
		Color3.new(1, 1, 1)
	)
	state.Font = Enum.Font.Gotham
	return { Frame = frame, State = state }
end

local function newButton(parent: Instance, place: CFrame, text: string, color: Color3): Part
	local button = newPart(parent, text, BUTTON_SIZE, place, color)
	local label = newLabel(
		newSurface(button, 50),
		"Words",
		UDim2.fromScale(0.06, 0.12),
		UDim2.fromScale(0.88, 0.76),
		Color3.new(1, 1, 1)
	)
	label.Text = text
	newSound(button, CLICK).Name = "Click"
	return button
end

--[[
	Builds the board. It stands on the ground at place and looks along it, and
	tileNames are the words on the tiles, in order.
]]
function Module.new(parent: Instance, place: CFrame, tileNames: { string }): Board
	local centre = place * CFrame.new(0, BOARD_BOTTOM + BOARD_SIZE.Y / 2, 0)
	local wall = newPart(parent, "Board", BOARD_SIZE, centre, BOARD)
	for _, side in { -1, 1 } do
		local height = BOARD_BOTTOM + BOARD_SIZE.Y
		local x = side * (BOARD_SIZE.X / 2 + 0.4)
		local post = place * CFrame.new(x, height / 2, 0)
		newPart(parent, "Post", Vector3.new(0.8, height, 0.8), post, POST)
	end

	local surface = newSurface(wall, 50)
	local title = newLabel(
		surface,
		"Title",
		UDim2.fromScale(0.02, 0.015),
		UDim2.fromScale(0.96, TITLE_PART - 0.02),
		YELLOW
	)
	title.Text = "SAVE TEST"
	local line = newLabel(
		surface,
		"Line",
		UDim2.fromScale(0.02, 1 - LINE_PART + 0.015),
		UDim2.fromScale(0.96, LINE_PART - 0.03),
		WORDS
	)
	local tiles = {}
	for number, name in tileNames do
		tiles[number] = newTile(surface, number, name)
	end

	local buttons: { [string]: Part } = {}
	for number, button in BUTTONS do
		-- Seen from the front, the first button is on the left.
		local x = (2 - number) * (BUTTON_SIZE.X + BUTTON_GAP)
		local spot = place * CFrame.new(x, BUTTON_SIZE.Y / 2 + 0.5, -BUTTONS_AHEAD)
		buttons[button.Name] = newButton(parent, spot, button.Text, button.Color)
	end
	return setmetatable({
		Line = line,
		Tiles = tiles,
		Buttons = buttons,
		Done = newSound(wall, DONE),
	}, Module)
end

function Module.Say(self: Board, words: string)
	self.Line.Text = words
end

function Module.ShowTile(self: Board, number: number, state: string, look: Look)
	local tile = self.Tiles[number]
	tile.State.Text = state
	tile.Frame.BackgroundColor3 = LOOKS[look]
end

function Module.PlayDone(self: Board)
	self.Done:Play()
end

-- Calls pressed for every click or tap on a button. The button moves with it.
function Module.OnPressed(self: Board, name: ButtonName, pressed: () -> ())
	local button = self.Buttons[name]
	local rest = button.CFrame
	local click = button:FindFirstChild("Click") :: Sound
	local detector = Instance.new("ClickDetector")
	detector.MaxActivationDistance = PRESS_DISTANCE
	detector.MouseClick:Connect(function()
		click:Play()
		button.CFrame = rest * CFrame.new(0, 0, PRESS_DEPTH)
		task.delay(PRESS_SECONDS, function()
			button.CFrame = rest
		end)
		pressed()
	end)
	detector.Parent = button
end

return Module
