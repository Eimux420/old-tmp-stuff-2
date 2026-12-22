--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

const batch, source = Vide.batch, Vide.source

-- Strict mode runs each binding twice, which shows the impure ones.
Vide.strict = RunService:IsStudio()

--[[
	The facts about this player's screen. The window, the device and the
	controls can all change while the game runs, so the functions read Vide
	sources, and a property bound to one of them follows it.

	Pixels on the screen are real ones. Sizes of what we draw are in pixels of
	a phone or a 1080p screen, and scale makes them grow on larger ones.
]]
local Module = {}

const REFERENCE_SHORT_SIDE = 1080
const LARGEST_SCALE = 3
const FALLBACK_VIEW = Vector2.new(1920, 1080)

-- Between a button and the edge of the screen, and between two buttons.
Module.Edge = 10
Module.Gap = 6

const LEAST_HEIGHT = 48
-- Roblox's jump button on a phone.
const FINGER_HEIGHT = 70
const BUTTONS_IN_COLUMN = 4

const viewSize = source(FALLBACK_VIEW)
const topBarHeight = source(0)
const preferredInput = source(Enum.PreferredInput.KeyboardAndMouse :: Enum.PreferredInput)
const preferredTransparency = source(1)
const hasLessMotion = source(false)

local sizeConnection: RBXScriptConnection? = nil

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
		hasLessMotion(GuiService.ReducedMotionEnabled)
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

--[[
	The size of the view, in real pixels.
]]
function Module.view(): Vector2
	return viewSize()
end

--[[
	How much larger everything is drawn on this screen.
]]
function Module.scale(): number
	local view = viewSize()
	return math.clamp(math.min(view.X, view.Y) / REFERENCE_SHORT_SIDE, 1, LARGEST_SCALE)
end

--[[
	How high Roblox's own bar at the top is, in real pixels.
]]
function Module.topBar(): number
	return topBarHeight()
end

function Module.isTouch(): boolean
	return preferredInput() == Enum.PreferredInput.Touch
end

function Module.isGamepad(): boolean
	return preferredInput() == Enum.PreferredInput.Gamepad
end

--[[
	How high a button is. Under a finger it is as high as four of them in a
	column allow, up to the size of Roblox's own (file 04, section 10.3).
]]
function Module.buttonHeight(): number
	if not Module.isTouch() then
		return LEAST_HEIGHT
	end
	local free = (viewSize().Y - topBarHeight()) / Module.scale()
	local gaps = 2 * Module.Edge + (BUTTONS_IN_COLUMN - 1) * Module.Gap
	return math.clamp(math.floor((free - gaps) / BUTTONS_IN_COLUMN), LEAST_HEIGHT, FINGER_HEIGHT)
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

if RunService:IsRunning() then
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	for _, property in { "TopbarInset", "PreferredTransparency", "ReducedMotionEnabled" } do
		GuiService:GetPropertyChangedSignal(property):Connect(refresh)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)
end

return Module
