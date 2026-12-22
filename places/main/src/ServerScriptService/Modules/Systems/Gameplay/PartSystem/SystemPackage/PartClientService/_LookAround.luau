--!strict

const UserInputService = game:GetService("UserInputService")

const Inputs = require("./_Inputs")
const WorkCamera = require("./_WorkCamera")

--[[
	What moves the close camera: one finger or the mouse on empty space turns
	it, two fingers zoom it, and so do the keys and the gamepad's stick.
]]
local Module = {}

-- A drag across the whole screen turns the camera this far, in radians.
const DRAG_TURN = 2.6
-- The keys and the stick turn this far in a second, and zoom this fast.
const KEY_TURN = 1.8
const KEY_ZOOM = 1.6

local camera: WorkCamera.WorkCamera? = nil
-- Where each finger on empty space is, and the mouse while it drags.
const fingers: { [InputObject]: Vector3? } = {}
local mouse: Vector3? = nil

-- What is under the hand moves with it, so the camera goes the other way.
local function drag(current: WorkCamera.WorkCamera, moved: Vector3)
	local turn = DRAG_TURN / workspace.CurrentCamera.ViewportSize.X
	current:Turn(-moved.X * turn, moved.Y * turn)
end

local function otherFinger(input: InputObject): Vector3?
	for finger, place in fingers do
		if finger ~= input then
			return place
		end
	end
	return nil
end

local function onChanged(input: InputObject)
	local current = camera
	if current == nil then
		return
	end
	local last = fingers[input]
	if last then
		fingers[input] = input.Position
		local other = otherFinger(input)
		if other == nil then
			drag(current, input.Position - last)
			return
		end
		local before, after = (last - other).Magnitude, (input.Position - other).Magnitude
		if before > 1 and after > 1 then
			current:Zoom(before / after)
		end
	elseif input.UserInputType == Enum.UserInputType.MouseMovement and mouse then
		drag(current, input.Position - mouse)
		mouse = input.Position
	end
end

local function isMouse(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.MouseButton2
end

local function forgetDrags()
	table.clear(fingers)
	mouse = nil
end

--[[
	Hears drags that begin on this, which fills the screen under the rings.
]]
function Module:SetUp(empty: GuiObject)
	empty.InputBegan:Connect(function(input: InputObject)
		if not Inputs.isPress(input) then
			return
		end
		if input.UserInputType == Enum.UserInputType.Touch then
			fingers[input] = input.Position
		elseif isMouse(input) then
			mouse = input.Position
		end
	end)
	UserInputService.InputChanged:Connect(onChanged)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		fingers[input] = nil
		if isMouse(input) then
			mouse = nil
		end
	end)
	-- Another window hears where the hand lets go.
	UserInputService.WindowFocusReleased:Connect(forgetDrags)
end

--[[
	Sets the camera to move, or none.
]]
function Module:Use(newCamera: WorkCamera.WorkCamera?)
	camera = newCamera
	forgetDrags()
end

-- The keys and the stick, which move the camera for as long as they are held.
function Module:Step(dt: number)
	local current = camera
	if current == nil then
		return
	end
	local actions = Inputs:Actions()
	local orbit = actions.Orbit:GetState()
	if typeof(orbit) == "Vector2" and orbit.Magnitude > 0.05 then
		current:Turn(orbit.X * KEY_TURN * dt, orbit.Y * KEY_TURN * dt)
	end
	local zoom = actions.Zoom:GetState()
	if typeof(zoom) == "number" and zoom ~= 0 then
		current:Zoom(KEY_ZOOM ^ (-zoom * dt))
	end
end

return Module
