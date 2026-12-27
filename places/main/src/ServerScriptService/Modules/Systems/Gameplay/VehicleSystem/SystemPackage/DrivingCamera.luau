--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")
const UserInputService = game:GetService("UserInputService")

const HandWay = require("./HandWay")
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)

const SteeringHands = require("./SteeringHands")
const VehicleSharedService = require("./VehicleSharedService")
const VehicleTypes = require("./VehicleTypes")

const RENDER_NAME = "VehicleCamera"

const SEAT_FIELD_OF_VIEW = 75
const CHASE_FIELD_OF_VIEW = 70
const WALKING_FIELD_OF_VIEW = 70
-- The part of the car's nodding and leaning that a head in it follows. It
-- grows to all of it for a car that goes over, between these two heights of
-- the car's up direction, because nothing is halfway between level and on the
-- roof.
const HEAD_FOLLOWS = 0.6
const TIPPING_UP = 0.7
const TIPPED_UP = 0.2
-- How quickly the chase camera swings behind the car, a second
const CHASE_TURN_RATE = 5
-- Studs per second. Slower than this the chase camera looks where the nose
-- points, because the car is not going anywhere.
const CHASE_LEAST_SPEED = 6

-- Radians for each pixel of a dragged mouse or finger
const LOOK_RATE = 0.005
-- Radians a second with the right stick of a gamepad pushed all the way. At
-- rest it stands a little off its middle, by less than this.
const STICK_RATE = 2.5
const STICK_REST = 0.15
const MOST_YAW = math.rad(130)
const MOST_PITCH = math.rad(40)
-- Looking up from behind the car lowers the camera, and it stays above the road.
const MOST_PITCH_BEHIND = math.rad(15)
-- How quickly the view turns back to the road once it is let go, a second
const LOOK_RETURN_RATE = 3
const LOOK_HOLD_SECONDS = 1

const LEVEL = Vector3.new(1, 0, 1)
-- A nose that points this steeply up or down has no heading.
const LEAST_HEADING = 0.1

export type View = "Seat" | "Chase"

--[[
	The two views of somebody in a car, at the wheel or in another seat: from
	that seat, and from behind the car. The driver's turns back to the road by
	itself, and a passenger's stays where they look. It moves the camera only
	while it is on, and then gives it back to Roblox's own walking camera.
]]
local Module = {}
Module.__index = Module

export type DrivingCamera = typeof(setmetatable(
	{} :: {
		_View: View,
		_Model: Model,
		_Seat: BasePart,
		-- Where the eyes are, from the car's pivot
		_EyePoint: Vector3,
		_Vehicle: VehicleTypes.Vehicle,
		_IsDriver: boolean,
		_Yaw: number,
		_Pitch: number,
		_LookedAt: number,
		-- The finger that looks around
		_Finger: InputObject?,
		_Stick: Vector2,
		_ChaseFrame: CFrame,
		-- Radians that the engine tilts the head to one side now
		_Shake: number,
		_Hidden: { BasePart },
		-- The driver's own, which they see in place of their body
		_Hands: SteeringHands.SteeringHands?,
		_Connections: { RBXScriptConnection },
	},
	Module
))

local function showBody(self: DrivingCamera)
	for _, part in self._Hidden do
		part.LocalTransparencyModifier = 0
	end
	table.clear(self._Hidden)
	if self._Hands then
		self._Hands:Show(false)
	end
end

local function hideBody(self: DrivingCamera)
	showBody(self)
	if self._Hands then
		self._Hands:Show(true)
	end
	local character = Players.LocalPlayer.Character
	if not character then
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
	local rotation = pivot.Rotation
	local heading = pivot.LookVector * LEVEL
	if heading.Magnitude > LEAST_HEADING then
		local over = (TIPPING_UP - pivot.UpVector.Y) / (TIPPING_UP - TIPPED_UP)
		local follows = HEAD_FOLLOWS + (1 - HEAD_FOLLOWS) * math.clamp(over, 0, 1)
		rotation = CFrame.lookAlong(Vector3.zero, heading):Lerp(rotation, follows)
	end
	return CFrame.new(pivot * self._EyePoint)
		* rotation
		* CFrame.Angles(0, -self._Yaw, 0)
		* CFrame.Angles(self._Pitch, 0, self._Shake)
end

local function getChaseFrame(self: DrivingCamera, dt: number): CFrame
	local pivot = self._Model:GetPivot()
	local velocity = self._Seat.AssemblyLinearVelocity * LEVEL
	local heading = pivot.LookVector * LEVEL
	local ahead = if heading.Magnitude > LEAST_HEADING
		then heading.Unit
		else self._ChaseFrame.LookVector
	-- In a slide the camera looks where the car goes, halfway to its nose.
	if velocity.Magnitude > CHASE_LEAST_SPEED and velocity:Dot(ahead) > 0 then
		ahead = (ahead + velocity.Unit).Unit
	end
	local target = CFrame.lookAlong(Vector3.zero, ahead)
	self._ChaseFrame = self._ChaseFrame:Lerp(target, 1 - math.exp(-CHASE_TURN_RATE * dt))

	local chase = self._Vehicle.Chase
	local middle = pivot.Position + Vector3.new(0, chase.LookUp, 0)
	local swing = self._ChaseFrame.Rotation
		* CFrame.Angles(0, -self._Yaw, 0)
		* CFrame.Angles(self._Pitch, 0, 0)
	local eye = middle + swing * Vector3.new(0, chase.Up - chase.LookUp, chase.Back)
	return CFrame.lookAt(eye, middle)
end

-- Turns the head by what a mouse, a finger or a stick did. A player can have
-- up and down the other way round in Roblox's own settings.
local function lookBy(self: DrivingCamera, right: number, up: number)
	local settings = UserSettings():GetService("UserGameSettings")
	self:Look(right, up * settings:GetCameraYInvertValue())
end

local function update(self: DrivingCamera, dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	if self._Stick.Magnitude > STICK_REST then
		lookBy(self, self._Stick.X * STICK_RATE * dt, self._Stick.Y * STICK_RATE * dt)
	end
	if self._IsDriver and os.clock() - self._LookedAt > LOOK_HOLD_SECONDS then
		local left = math.exp(-LOOK_RETURN_RATE * dt)
		self._Yaw *= left
		self._Pitch *= left
	end
	local isSeat = self._View == "Seat"
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = if isSeat then SEAT_FIELD_OF_VIEW else CHASE_FIELD_OF_VIEW
	camera.CFrame = if isSeat then getSeatFrame(self) else getChaseFrame(self, dt)
	camera.Focus = self._Seat.CFrame
	if isSeat and self._Hands then
		self._Hands:Follow(dt)
	end
end

-- Dragging with the right mouse button looks around, and so does a finger that
-- came down beside the controls.
local function onInputBegan(self: DrivingCamera, input: InputObject, isOnControls: boolean)
	if isOnControls then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		-- Roblox reports how far the mouse moves only while it is locked.
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
	elseif input.UserInputType == Enum.UserInputType.Touch then
		self._Finger = input
	end
end

local function onInputChanged(self: DrivingCamera, input: InputObject)
	local isMouse = input.UserInputType == Enum.UserInputType.MouseMovement
		and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition
	if isMouse or input == self._Finger then
		lookBy(self, input.Delta.X * LOOK_RATE, -input.Delta.Y * LOOK_RATE)
	elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
		self._Stick = Vector2.new(input.Position.X, input.Position.Y)
	end
end

local function stopLooking(self: DrivingCamera)
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	self._Finger = nil
	self._Stick = Vector2.zero
end

local function onInputEnded(self: DrivingCamera, input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton2 or input == self._Finger then
		stopLooking(self)
	end
end

function Module.new(model: Model, seat: BasePart, vehicle: VehicleTypes.Vehicle): DrivingCamera
	local eyes = VehicleSharedService:GetEyePoint(model, seat, vehicle)
	local isDriver = seat.Name == VehicleSharedService.DriverSeat
	local colour = ItemSharedService:CrewColour(Players.LocalPlayer)
	local self = setmetatable({
		_View = "Seat" :: View,
		_Model = model,
		_Seat = seat,
		_EyePoint = eyes,
		_Vehicle = vehicle,
		_IsDriver = isDriver,
		_Yaw = 0,
		_Pitch = 0,
		_LookedAt = 0,
		_Finger = nil,
		_Stick = Vector2.zero,
		_ChaseFrame = model:GetPivot().Rotation,
		_Shake = 0,
		_Hidden = {},
		_Hands = if isDriver then SteeringHands.new(model, eyes, colour) else nil,
		_Connections = {},
	}, Module) :: DrivingCamera

	hideBody(self)
	self._Connections = {
		UserInputService.InputBegan:Connect(function(input: InputObject, isOnControls: boolean)
			onInputBegan(self, input, isOnControls)
		end),
		UserInputService.InputChanged:Connect(function(input: InputObject)
			onInputChanged(self, input)
		end),
		UserInputService.InputEnded:Connect(function(input: InputObject)
			onInputEnded(self, input)
		end),
		-- A button that comes up in another window never comes up in this one, and
		-- neither does the stick of a gamepad that goes away.
		UserInputService.WindowFocusReleased:Connect(function()
			stopLooking(self)
		end),
		UserInputService.GamepadDisconnected:Connect(function()
			stopLooking(self)
		end),
	}
	RunService:BindToRenderStep(
		RENDER_NAME,
		Enum.RenderPriority.Camera.Value + 1,
		function(dt: number)
			update(self, dt)
		end
	)
	return self
end

-- Turns the head, in radians to the right and up.
function Module.Look(self: DrivingCamera, right: number, up: number)
	local highest = if self._View == "Seat" then MOST_PITCH else MOST_PITCH_BEHIND
	self._Yaw = math.clamp(self._Yaw + right, -MOST_YAW, MOST_YAW)
	self._Pitch = math.clamp(self._Pitch + up, -MOST_PITCH, highest)
	self._LookedAt = os.clock()
end

-- Tilts the head to one side, in radians, until the next call. Only the view from
-- the seat shows it.
function Module.Shake(self: DrivingCamera, tilt: number)
	self._Shake = tilt
end

-- Takes the driver's right hand off the steering wheel to this thing, until the next call.
function Module.Reach(self: DrivingCamera, thing: HandWay.Thing?)
	if self._Hands then
		self._Hands:Reach(thing)
	end
end

function Module.GetView(self: DrivingCamera): View
	return self._View
end

function Module.SwitchView(self: DrivingCamera)
	self._View = if self._View == "Seat" then "Chase" else "Seat"
	self._Yaw, self._Pitch = 0, 0
	self._ChaseFrame = self._Model:GetPivot().Rotation
	if self._View == "Seat" then
		hideBody(self)
	else
		showBody(self)
	end
end

function Module.Destroy(self: DrivingCamera)
	RunService:UnbindFromRenderStep(RENDER_NAME)
	for _, connection in self._Connections do
		connection:Disconnect()
	end
	showBody(self)
	if self._Hands then
		self._Hands:Destroy()
	end
	stopLooking(self)
	local camera = workspace.CurrentCamera
	if camera then
		-- Not what it had before the drive: another system may have held the
		-- camera at that moment, and the player could never look around again.
		camera.CameraType = Enum.CameraType.Custom
		camera.FieldOfView = WALKING_FIELD_OF_VIEW
	end
end

return Module
