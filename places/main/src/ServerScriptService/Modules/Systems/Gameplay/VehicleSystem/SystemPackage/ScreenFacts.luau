--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const batch = Vide.batch
const source = Vide.source

-- The sizes in the screens are made for a short side of this many pixels.
const REFERENCE_SHORT_SIDE = 1080
const MOST_SCALE = 3
-- A TV is looked at from a couch.
const TV_SCALE = 1.25
const SMALL_SHORT_SIDE = 600
const NARROW_WIDTH = 740
const WIDE_WIDTH = 1080

--[[
	What screen the player has, as Vide sources, so every screen of the driving
	test gives the same answer.
]]
local Module = {}

local viewport = source(Vector2.new(1920, 1080))
local input = source(Enum.PreferredInput.KeyboardAndMouse)
local isTv = source(false)
local viewportConnection: RBXScriptConnection? = nil

local function refresh()
	local camera = workspace.CurrentCamera
	batch(function()
		-- The size can read as one pixel before the first frame.
		if camera and camera.ViewportSize.X > 1 and camera.ViewportSize.Y > 1 then
			viewport(camera.ViewportSize)
		end
		input(UserInputService.PreferredInput)
		isTv(GuiService.ViewportDisplaySize == Enum.DisplaySize.Large)
	end)
end

local function watchCamera()
	if viewportConnection then
		viewportConnection:Disconnect()
	end
	local camera = workspace.CurrentCamera
	if camera then
		viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	refresh()
end

-- How much a whole screen grows. Goes on a UIScale under each ScreenGui.
function Module.uiScale(): number
	local size = viewport()
	local boost = if isTv() then TV_SCALE else 1
	return math.clamp(math.min(size.X, size.Y) / REFERENCE_SHORT_SIDE * boost, 1, MOST_SCALE)
end

function Module.isTouch(): boolean
	return input() == Enum.PreferredInput.Touch
end

function Module.isGamepad(): boolean
	return input() == Enum.PreferredInput.Gamepad
end

-- Whether the screen is a phone's size, or a window that small.
function Module.isSmall(): boolean
	local size = viewport()
	return math.min(size.X, size.Y) < SMALL_SHORT_SIDE
end

-- Whether the screen is as narrow as the smallest phones held sideways.
function Module.isNarrow(): boolean
	return viewport().X < NARROW_WIDTH
end

-- Whether there is room for more beside what is in the middle of the screen.
function Module.isWide(): boolean
	return viewport().X >= WIDE_WIDTH
end

if RunService:IsRunning() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(refresh)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
end

return Module
