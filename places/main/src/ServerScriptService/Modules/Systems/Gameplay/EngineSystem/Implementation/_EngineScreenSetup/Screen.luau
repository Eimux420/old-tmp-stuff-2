--!strict

const GuiService = game:GetService("GuiService")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const Vide = require("@game/ReplicatedStorage/Packages/vide")

-- Sizes are written for a screen this high, and grow on bigger ones.
const DESIGN_HEIGHT = 1080
const MOST_SCALE = 3
-- A screen whose short side is under this many units is held in two hands.
const PHONE_SIZE = 600

--[[
	The screen this player has, as sources for the layout.
]]
local Module = {}

local viewport = Vide.source(Vector2.new(1920, DESIGN_HEIGHT))
Module.Input = Vide.source(UserInputService.PreferredInput)
-- Whether the player has asked Roblox for less movement, and what they want
-- every see-through background multiplied by.
Module.IsCalm = Vide.source(GuiService.ReducedMotionEnabled)
Module.Transparency = Vide.source(GuiService.PreferredTransparency)

--[[
	How many pixels one unit of the layout is.
]]
function Module.scale(): number
	local size = viewport()
	return math.clamp(math.min(size.X, size.Y) / DESIGN_HEIGHT, 1, MOST_SCALE)
end

function Module.isPhone(): boolean
	local size = viewport() / Module.scale()
	return math.min(size.X, size.Y) < PHONE_SIZE
end

function Module.isTouch(): boolean
	return Module.Input() == Enum.PreferredInput.Touch
end

function Module.isGamepad(): boolean
	return Module.Input() == Enum.PreferredInput.Gamepad
end

--[[
	The key to show for an action, or nothing on a touch screen, where the
	control itself is the button.
]]
function Module.keyHint(pc: string, gamepad: string): string
	if Module.isTouch() then
		return ""
	end
	return if Module.isGamepad() then gamepad else pc
end

if RunService:IsRunning() then
	local connection: RBXScriptConnection? = nil
	local function watchCamera()
		if connection then
			connection:Disconnect()
		end
		local camera = workspace.CurrentCamera
		local function read()
			-- A camera that has not drawn yet reports a size of 1 by 1.
			if camera.ViewportSize.X > 1 then
				viewport(camera.ViewportSize)
			end
		end
		connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(read)
		read()
	end
	watchCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		Module.Input(UserInputService.PreferredInput)
	end)
	GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
		Module.IsCalm(GuiService.ReducedMotionEnabled)
	end)
	GuiService:GetPropertyChangedSignal("PreferredTransparency"):Connect(function()
		Module.Transparency(GuiService.PreferredTransparency)
	end)
end

return Module
