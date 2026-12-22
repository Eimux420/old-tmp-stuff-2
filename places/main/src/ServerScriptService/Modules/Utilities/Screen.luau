--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const batch, source = Vide.batch, Vide.source

-- What we draw is made for a screen whose short side has this many pixels.
const REFERENCE_SHORT_SIDE = 1080
const MOST_SCALE = 3
-- A TV is looked at from a couch.
const TV_SCALE = 1.25
-- A screen whose short side has fewer units than this is held in two hands.
const PHONE_SIZE = 600
const FALLBACK_VIEW = Vector2.new(1920, 1080)

--[[
	The screen this player has. The window, the device and the controls can all
	change while the game runs, so these functions read Vide sources, and a
	property bound to one of them follows it.

	We write sizes in units. One unit is a pixel on a phone and on a 1080p
	screen, and more on larger ones: scale goes on a UIScale under each
	ScreenGui.
]]
local Module = {}

const viewSize = source(FALLBACK_VIEW)
const topBarHeight = source(0)
const preferredInput = source(Enum.PreferredInput.KeyboardAndMouse :: Enum.PreferredInput)
const preferredTransparency = source(1)
const isTv = source(false)
const hasLessMotion = source(false)
const hasPlayStationNames = source(false)

local sizeConnection: RBXScriptConnection? = nil

--[[
	How many pixels one unit is on a screen of this size.
]]
function Module.scaleFor(view: Vector2, isOnTv: boolean): number
	local boost = if isOnTv then TV_SCALE else 1
	return math.clamp(math.min(view.X, view.Y) / REFERENCE_SHORT_SIDE * boost, 1, MOST_SCALE)
end

--[[
	Whether a screen of this size, in units, is as small as a phone's.
]]
function Module.isPhoneSize(size: Vector2): boolean
	return math.min(size.X, size.Y) < PHONE_SIZE
end

--[[
	The size of the view, in pixels.
]]
function Module.view(): Vector2
	return viewSize()
end

function Module.scale(): number
	return Module.scaleFor(viewSize(), isTv())
end

--[[
	How high Roblox's own bar at the top is, in pixels.
]]
function Module.topBar(): number
	return topBarHeight()
end

function Module.isPhone(): boolean
	return Module.isPhoneSize(viewSize() / Module.scale())
end

function Module.isTouch(): boolean
	return preferredInput() == Enum.PreferredInput.Touch
end

function Module.isGamepad(): boolean
	return preferredInput() == Enum.PreferredInput.Gamepad
end

--[[
	Whether that gamepad is a PlayStation one, whose buttons have other names.
]]
function Module.isPlayStation(): boolean
	return Module.isGamepad() and hasPlayStationNames()
end

--[[
	Whether the player asked their device for less motion. Then things change
	at once, where they would fly, jump or pulse.
]]
function Module.isCalm(): boolean
	return hasLessMotion()
end

--[[
	How see-through a background is that would be this see-through. Players can
	ask Roblox for more solid ones.
]]
function Module.seeThrough(transparency: number): number
	return transparency * preferredTransparency()
end

local function refresh()
	local camera = workspace.CurrentCamera
	local topLeftInset = GuiService:GetGuiInset()
	batch(function()
		-- Before the first frame the size can be (1, 1).
		if camera and camera.ViewportSize.X > 1 and camera.ViewportSize.Y > 1 then
			viewSize(camera.ViewportSize)
		end
		topBarHeight(topLeftInset.Y)
		preferredInput(UserInputService.PreferredInput)
		preferredTransparency(GuiService.PreferredTransparency)
		isTv(GuiService.ViewportDisplaySize == Enum.DisplaySize.Large)
		hasLessMotion(GuiService.ReducedMotionEnabled)
		hasPlayStationNames(
			UserInputService:GetStringForKeyCode(Enum.KeyCode.ButtonA) == "ButtonCross"
		)
	end)
end

local function watchCamera()
	if sizeConnection then
		sizeConnection:Disconnect()
	end
	local camera = workspace.CurrentCamera
	if camera then
		sizeConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	refresh()
end

if RunService:IsRunning() and RunService:IsClient() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	for _, property in
		{
			"TopbarInset",
			"PreferredTransparency",
			"ReducedMotionEnabled",
			"ViewportDisplaySize",
		}
	do
		GuiService:GetPropertyChangedSignal(property):Connect(refresh)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
	UserInputService.GamepadConnected:Connect(refresh)
end

return Module
