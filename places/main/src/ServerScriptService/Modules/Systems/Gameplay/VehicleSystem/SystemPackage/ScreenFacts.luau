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
const NARROW_WIDTH = 740
const ROOMY_SIZE = Vector2.new(1080, 600)

--[[
	What screen the player has, as Vide sources, so every screen of the driving
	test gives the same answer.
]]
local Module = {}

local viewport = source(Vector2.new(1920, 1080))
local input = source(Enum.PreferredInput.KeyboardAndMouse)
local isTv = source(false)
local hasPlayStationNames = source(false)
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
		hasPlayStationNames(
			UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross"
		)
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

-- Whether that gamepad is a PlayStation one, whose buttons have other names.
function Module.isPlayStation(): boolean
	return Module.isGamepad() and hasPlayStationNames()
end

-- Whether the screen is as narrow as the smallest phones held sideways.
function Module.isNarrow(): boolean
	return viewport().X < NARROW_WIDTH
end

-- Whether there is room for panels beside the road. Phones, small windows and
-- most tablets have none.
function Module.isRoomy(): boolean
	local size = viewport()
	return size.X >= ROOMY_SIZE.X and size.Y >= ROOMY_SIZE.Y
end

if RunService:IsRunning() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(refresh)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
	UserInputService.GamepadConnected:Connect(refresh)
end

return Module
