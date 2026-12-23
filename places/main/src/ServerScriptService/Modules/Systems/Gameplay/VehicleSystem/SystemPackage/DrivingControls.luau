--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")
const UserInputService = game:GetService("UserInputService")

const DrivingAssists = require("./DrivingAssists")
const RightTrigger = require("@game/ServerScriptService/Modules/Utilities/RightTrigger")

-- High enough to come before Roblox's own controls. Without that Space makes
-- the driver jump out of the seat.
const PRIORITY = 1000

-- Seconds that the gear keys do nothing after the driver sat down. E sits you
-- down too, and a quick hand presses it two or three times.
const GEAR_PAUSE = 0.5

-- What a key or a button does once each time it is pressed.
export type Event = "ShiftUp" | "ShiftDown" | "SwitchView" | "PutUpright" | "Leave"

-- ButtonSelect is missing here because Roblox keeps it: it picks a button on
-- the screen, which is how a gamepad reaches the setup panel.
const DRIVER_KEYS: { [string]: { Enum.KeyCode } } = {
	ShiftUp = { Enum.KeyCode.E, Enum.KeyCode.ButtonR1 },
	ShiftDown = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 },
	-- X uses things on foot, and nothing in a seat.
	PutUpright = { Enum.KeyCode.R, Enum.KeyCode.ButtonX },
}
const SEAT_KEYS: { [string]: { Enum.KeyCode } } = {
	SwitchView = { Enum.KeyCode.V, Enum.KeyCode.ButtonR3 },
	Leave = { Enum.KeyCode.X, Enum.KeyCode.ButtonY },
}
const STEER_KEYS = {
	{ Left = Enum.KeyCode.A, Right = Enum.KeyCode.D },
	{ Left = Enum.KeyCode.Left, Right = Enum.KeyCode.Right },
}
const TRIGGER_TAKER = "Driving"

--[[
	The driver's controls: keys, a gamepad and the touch screen, all through one
	input context that is on only while driving. The view and getting out have a
	context of their own, because they work in every seat.
]]
local Module = {}
Module.__index = Module

export type DrivingControls = typeof(setmetatable(
	{} :: {
		_Driving: InputContext,
		_Seated: InputContext,
		_Throttle: InputAction,
		_Brake: InputAction,
		_Steer: InputAction,
		_Handbrake: InputAction,
		-- By the name of their event
		_Events: { [string]: InputAction },
		-- What a thumb on the screen presses
		_TouchThrottle: InputBinding,
		_TouchBrake: InputBinding,
		_TouchSteer: InputBinding,
		_GearChange: number,
		_DrivingSince: number,
		_Connections: { RBXScriptConnection },
	},
	Module
))

local function newContext(name: string): InputContext
	local context = Instance.new("InputContext")
	context.Name = name
	context.Priority = PRIORITY
	context.Sink = true
	context.Enabled = false
	return context
end

local function newAction(
	context: InputContext,
	name: string,
	kind: Enum.InputActionType,
	keys: { Enum.KeyCode }
): InputAction
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = kind
	for _, key in keys do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	action.Parent = context
	return action
end

-- A binding that code feeds. Screen buttons can press only on-off actions.
local function newTouchBinding(action: InputAction): InputBinding
	local binding = Instance.new("InputBinding")
	binding.Name = "Touch"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	return binding
end

-- Off and on lets go of every key and button.
local function letGo(context: InputContext)
	if context.Enabled then
		context.Enabled = false
		context.Enabled = true
	end
end

function Module.new(): DrivingControls
	local driving = newContext("Driving")
	local seated = newContext("Seated")

	local direction = Enum.InputActionType.Direction1D
	local throttle = newAction(
		driving,
		"Throttle",
		direction,
		{ Enum.KeyCode.W, Enum.KeyCode.Up, Enum.KeyCode.ButtonR2 }
	)
	local brake = newAction(
		driving,
		"Brake",
		direction,
		{ Enum.KeyCode.S, Enum.KeyCode.Down, Enum.KeyCode.ButtonL2 }
	)
	local steer =
		newAction(driving, "Steer", Enum.InputActionType.Direction2D, { Enum.KeyCode.Thumbstick1 })
	for _, keys in STEER_KEYS do
		local binding = Instance.new("InputBinding")
		binding.Left = keys.Left
		binding.Right = keys.Right
		binding.Parent = steer
	end
	local bool = Enum.InputActionType.Bool
	local handbrake =
		newAction(driving, "Handbrake", bool, { Enum.KeyCode.Space, Enum.KeyCode.ButtonB })
	local events: { [string]: InputAction } = {}
	for name, keys in DRIVER_KEYS do
		events[name] = newAction(driving, name, bool, keys)
	end
	for name, keys in SEAT_KEYS do
		events[name] = newAction(seated, name, bool, keys)
	end
	-- Does nothing by itself. The context keeps Shift from Roblox's shift lock,
	-- which would change unseen while the car has the camera.
	newAction(seated, "Shift", bool, { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift })

	local function letGoOfAll()
		letGo(driving)
		letGo(seated)
	end

	local self = setmetatable({
		_Driving = driving,
		_Seated = seated,
		_Throttle = throttle,
		_Brake = brake,
		_Steer = steer,
		_Handbrake = handbrake,
		_Events = events,
		_TouchThrottle = newTouchBinding(throttle),
		_TouchBrake = newTouchBinding(brake),
		_TouchSteer = newTouchBinding(steer),
		_GearChange = 0,
		_DrivingSince = 0,
		-- A key that comes up in another window never comes up in this one, and
		-- neither does a button of a gamepad with an empty battery. The car
		-- would drive on by itself.
		_Connections = {
			UserInputService.WindowFocusReleased:Connect(letGoOfAll),
			UserInputService.GamepadDisconnected:Connect(letGoOfAll),
		},
	}, Module)
	local function shift(change: number)
		if os.clock() - self._DrivingSince < GEAR_PAUSE then
			return
		end
		self._GearChange += change
	end
	events.ShiftUp.Pressed:Connect(function()
		shift(1)
	end)
	events.ShiftDown.Pressed:Connect(function()
		shift(-1)
	end)
	driving.Parent = ReplicatedStorage
	seated.Parent = ReplicatedStorage
	return self
end

-- Whether the player sits in a car, at the wheel or in another seat.
function Module.SetSeated(self: DrivingControls, isSeated: boolean)
	self._Seated.Enabled = isSeated
end

function Module.SetDriving(self: DrivingControls, isDriving: boolean)
	self._Driving.Enabled = isDriving
	self._DrivingSince = os.clock()
	self._GearChange = 0
	-- An open setup panel would take the click, and the car would get no gas.
	if isDriving then
		RightTrigger:Take(TRIGGER_TAKER)
	else
		RightTrigger:GiveBack(TRIGGER_TAKER)
	end
end

-- Calls back each time the player presses this event's key or button.
function Module.OnPressed(self: DrivingControls, event: Event, callback: () -> ())
	self._Events[event].Pressed:Connect(callback)
end

--[[
	Makes a button on the screen press an event or hold the handbrake. Destroy
	the binding it returns together with the button.
]]
function Module.BindButton(
	self: DrivingControls,
	name: Event | "Handbrake",
	button: GuiButton
): InputBinding
	local binding = Instance.new("InputBinding")
	binding.Name = "Button"
	binding.UIButton = button
	binding.Parent = if name == "Handbrake" then self._Handbrake else self._Events[name]
	return binding
end

-- How far thumbs on the screen press the pedals, each from 0 to 1.
function Module.PressPedals(self: DrivingControls, throttle: number, brake: number)
	self._TouchThrottle:Fire(throttle)
	self._TouchBrake:Fire(brake)
end

-- How far a thumb on the screen steers, from -1 (left) to 1 (right).
function Module.PressSteer(self: DrivingControls, steer: number)
	self._TouchSteer:Fire(Vector2.new(steer, 0))
end

--[[
	What the driver does now. Each gear change comes out of one Read only, so
	read once a step.
]]
function Module.Read(self: DrivingControls): DrivingAssists.Controls
	local gearChange = self._GearChange
	self._GearChange = 0
	local input = UserInputService.PreferredInput
	return {
		Throttle = math.clamp(self._Throttle:GetState(), 0, 1),
		Brake = math.clamp(self._Brake:GetState(), 0, 1),
		Steer = math.clamp(self._Steer:GetState().X, -1, 1),
		IsHandbrakeOn = self._Handbrake:GetState(),
		GearChange = gearChange,
		IsSteerOnOff = input ~= Enum.PreferredInput.Gamepad,
		IsPedalOnOff = input == Enum.PreferredInput.KeyboardAndMouse,
	}
end

function Module.Destroy(self: DrivingControls)
	for _, connection in self._Connections do
		connection:Disconnect()
	end
	self._Driving:Destroy()
	self._Seated:Destroy()
end

return Module
