--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const VehicleTypes = require("./VehicleTypes")

const RENDER_NAME = "VehicleCamera"

const SEAT_FIELD_OF_VIEW = 75
const CHASE_FIELD_OF_VIEW = 70
-- The part of the car's nodding and leaning that the driver's head follows.
const HEAD_FOLLOWS = 0.6
-- Studs behind and above the car, and the height the camera looks at
const CHASE_BACK = 21
const CHASE_UP = 8
const CHASE_LOOK_UP = 3.5
-- How quickly the chase camera swings behind the car, a second
const CHASE_TURN_RATE = 5
-- Studs per second. Slower than this the chase camera looks where the nose
-- points, because the car is not going anywhere.
const CHASE_LEAST_SPEED = 6

-- Radians for each pixel of a dragged mouse or finger
const LOOK_RATE = 0.005
const MOST_YAW = math.rad(130)
const MOST_PITCH = math.rad(40)
-- How quickly the view turns back to the road once it is let go, a second
const LOOK_RETURN_RATE = 3
const LOOK_HOLD_SECONDS = 1

export type View = "Seat" | "Chase"

--[[
	The driver's two views: from the seat, and from behind the car. It moves the
	camera only while it is on, and puts back what it found.
]]
local Module = {}
Module.__index = Module

export type DrivingCamera = typeof(setmetatable(
	{} :: {
		_View: View,
		_Model: Model,
		_Block: BasePart,
		_Vehicle: VehicleTypes.Vehicle,
		_Yaw: number,
		_Pitch: number,
		_LookedAt: number,
		_ChaseFrame: CFrame,
		_FoundType: Enum.CameraType,
		_FoundFieldOfView: number,
		_Hidden: { BasePart },
		_Connections: { RBXScriptConnection },
	},
	Module
))

local function hideDriver(self: DrivingCamera, isHidden: boolean)
	for _, part in self._Hidden do
		part.LocalTransparencyModifier = 0
	end
	table.clear(self._Hidden)
	local character = Players.LocalPlayer.Character
	if not (isHidden and character) then
		return
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
			table.insert(self._Hidden, part)
		end
	end
end

local function getSeatFrame(self: DrivingCamera): CFrame
	local pivot = self._Model:GetPivot()
	local level = CFrame.lookAlong(pivot.Position, pivot.LookVector * Vector3.new(1, 0, 1))
	local rotation = level.Rotation:Lerp(pivot.Rotation, HEAD_FOLLOWS)
	return CFrame.new(pivot * self._Vehicle.EyePoint)
		* rotation
		* CFrame.Angles(0, -self._Yaw, 0)
		* CFrame.Angles(self._Pitch, 0, 0)
end

local function getChaseFrame(self: DrivingCamera, dt: number): CFrame
	local pivot = self._Model:GetPivot()
	local flat = Vector3.new(1, 0, 1)
	local velocity = self._Block.AssemblyLinearVelocity * flat
	local ahead = (pivot.LookVector * flat).Unit
	-- In a slide the camera looks where the car goes, halfway to its nose.
	if velocity.Magnitude > CHASE_LEAST_SPEED and velocity:Dot(ahead) > 0 then
		ahead = (ahead + velocity.Unit).Unit
	end
	local target = CFrame.lookAlong(Vector3.zero, ahead)
	self._ChaseFrame = self._ChaseFrame:Lerp(target, 1 - math.exp(-CHASE_TURN_RATE * dt))

	local middle = pivot.Position + Vector3.new(0, CHASE_LOOK_UP, 0)
	local swing = self._ChaseFrame.Rotation
		* CFrame.Angles(0, -self._Yaw, 0)
		* CFrame.Angles(self._Pitch, 0, 0)
	local eye = middle + swing * Vector3.new(0, CHASE_UP - CHASE_LOOK_UP, CHASE_BACK)
	return CFrame.lookAt(eye, middle)
end

local function update(self: DrivingCamera, dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	if os.clock() - self._LookedAt > LOOK_HOLD_SECONDS then
		local left = math.exp(-LOOK_RETURN_RATE * dt)
		self._Yaw *= left
		self._Pitch *= left
	end
	local isSeat = self._View == "Seat"
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = if isSeat then SEAT_FIELD_OF_VIEW else CHASE_FIELD_OF_VIEW
	camera.CFrame = if isSeat then getSeatFrame(self) else getChaseFrame(self, dt)
	camera.Focus = self._Block.CFrame
end

-- Dragging with the right mouse button, or a finger beside the controls, looks
-- around.
local function onInputChanged(self: DrivingCamera, input: InputObject, isOnControls: boolean)
	local isMouse = input.UserInputType == Enum.UserInputType.MouseMovement
		and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	local isFinger = input.UserInputType == Enum.UserInputType.Touch and not isOnControls
	if isMouse or isFinger then
		self:Look(input.Delta.X * LOOK_RATE, -input.Delta.Y * LOOK_RATE)
	end
end

function Module.new(model: Model, block: BasePart, vehicle: VehicleTypes.Vehicle): DrivingCamera
	local camera = workspace.CurrentCamera
	local self = setmetatable({
		_View = "Seat" :: View,
		_Model = model,
		_Block = block,
		_Vehicle = vehicle,
		_Yaw = 0,
		_Pitch = 0,
		_LookedAt = 0,
		_ChaseFrame = model:GetPivot().Rotation,
		_FoundType = camera.CameraType,
		_FoundFieldOfView = camera.FieldOfView,
		_Hidden = {},
		_Connections = {},
	}, Module) :: DrivingCamera

	hideDriver(self, true)
	table.insert(
		self._Connections,
		UserInputService.InputChanged:Connect(function(input: InputObject, isOnControls: boolean)
			onInputChanged(self, input, isOnControls)
		end)
	)
	RunService:BindToRenderStep(
		RENDER_NAME,
		Enum.RenderPriority.Camera.Value + 1,
		function(dt: number)
			update(self, dt)
		end
	)
	return self
end

-- Turns the driver's head, in radians to the right and up.
function Module.Look(self: DrivingCamera, right: number, up: number)
	self._Yaw = math.clamp(self._Yaw + right, -MOST_YAW, MOST_YAW)
	self._Pitch = math.clamp(self._Pitch + up, -MOST_PITCH, MOST_PITCH)
	self._LookedAt = os.clock()
end

function Module.SwitchView(self: DrivingCamera)
	self._View = if self._View == "Seat" then "Chase" else "Seat"
	self._Yaw, self._Pitch = 0, 0
	self._ChaseFrame = self._Model:GetPivot().Rotation
	hideDriver(self, self._View == "Seat")
end

function Module.Destroy(self: DrivingCamera)
	RunService:UnbindFromRenderStep(RENDER_NAME)
	for _, connection in self._Connections do
		connection:Disconnect()
	end
	hideDriver(self, false)
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = self._FoundType
		camera.FieldOfView = self._FoundFieldOfView
	end
end

return Module
