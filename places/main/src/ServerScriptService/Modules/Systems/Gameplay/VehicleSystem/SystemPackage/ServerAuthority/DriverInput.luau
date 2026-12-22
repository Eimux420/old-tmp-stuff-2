--!strict

const DrivingAssists = require("../DrivingAssists")
const GripCatalog = require("../GripCatalog")

const CONTEXT = "DriverInput"
const PEDALS = "Pedals"
const SETUP = "Setup"
const LEAVE = "Leave"

const STEERING: { DrivingAssists.SteeringAssist } = { "Off", "Light", "Strong" }

-- Where each thing sits in the setup number, in bits
const HANDBRAKE = 0
const STEER_ON_OFF = 1
const PEDAL_ON_OFF = 2
const AUTOMATIC_GEARBOX = 3
const GRIP_HELPER = 4
const BRAKE_HELPER = 5
const STEERING_ASSIST = 6
const TYRE = 8
const MOST_SETUP = 2 ^ 10 - 1
-- Nobody presses a key this often. A larger number has no room for the ones.
const MOST_PRESSES = 1e6
-- The server looks at the actions once a step, so it misses a press that ends
-- in the frame it began.
const PRESS_SECONDS = 0.15

--[[
	Tells the server's simulation what a driver does. The server makes these
	input actions under each player. Roblox carries their state from the
	player's device to the server for the very step it belongs to, and plays it
	again when a step has to be worked out once more.

	No key is bound to them. The device feeds them from its own controls, so the
	keys, the gamepad and the screen buttons work the same in both ways to
	drive.
]]
local Module = {}
Module.__index = Module

-- On the driver's device
export type DriverInput = typeof(setmetatable(
	{} :: {
		_Pedals: InputBinding,
		_Setup: InputBinding,
		_Leave: InputBinding,
		-- How often the driver ever shifted, up less down, and put a car upright.
		-- The simulation looks at how much they grew, so it never misses a press.
		_Shifts: number,
		_Uprights: number,
	},
	Module
))

-- What the simulation gets for one step
export type Reading = {
	-- Throttle, brake and steering
	Pedals: Vector3,
	-- The assists, the tyres and the handbrake in one number
	Setup: number,
	Shifts: number,
	Uprights: number,
}

-- What a reading means
export type Wishes = {
	Controls: DrivingAssists.Controls,
	Settings: DrivingAssists.Settings,
	Tyre: GripCatalog.Tyre,
}

local function clean(value: number, least: number, most: number): number
	return if value == value then math.clamp(value, least, most) else 0
end

local function newAction(context: InputContext, name: string, kind: Enum.InputActionType)
	local action = Instance.new("InputAction")
	action.Name = name
	action.Type = kind
	local binding = Instance.new("InputBinding")
	binding.Name = "Device"
	binding.Type = Enum.InputBindingType.Scriptable
	binding.Parent = action
	action.Parent = context
	return action
end

--[[
	For the server: gives a player their input actions. Calls back when they
	want to get out of a seat.
]]
function Module.addPlayer(player: Player, onLeave: (player: Player) -> ())
	local context = Instance.new("InputContext")
	context.Name = CONTEXT
	newAction(context, PEDALS, Enum.InputActionType.Direction3D)
	newAction(context, SETUP, Enum.InputActionType.Direction3D)
	local leave = newAction(context, LEAVE, Enum.InputActionType.Bool)
	leave.Pressed:Connect(function()
		onLeave(player)
	end)
	context.Parent = player
end

-- For the player's device. Waits until the server has made the actions.
function Module.newAsync(player: Player): DriverInput
	local context = player:WaitForChild(CONTEXT)
	local function getBinding(name: string): InputBinding
		return context:WaitForChild(name):WaitForChild("Device") :: InputBinding
	end
	return setmetatable({
		_Pedals = getBinding(PEDALS),
		_Setup = getBinding(SETUP),
		_Leave = getBinding(LEAVE),
		_Shifts = 0,
		_Uprights = 0,
	}, Module)
end

-- The assists, the tyres and the handbrake as one number.
function Module.packSetup(
	controls: DrivingAssists.Controls,
	settings: DrivingAssists.Settings,
	tyre: GripCatalog.Tyre
): number
	local function bit(isOn: boolean, place: number): number
		return if isOn then 2 ^ place else 0
	end
	local steering = table.find(STEERING, settings.Steering) or 1
	local tyreIndex = table.find(GripCatalog.Tyres, tyre) or 1
	return bit(controls.IsHandbrakeOn, HANDBRAKE)
		+ bit(controls.IsSteerOnOff, STEER_ON_OFF)
		+ bit(controls.IsPedalOnOff, PEDAL_ON_OFF)
		+ bit(settings.HasAutomaticGearbox, AUTOMATIC_GEARBOX)
		+ bit(settings.HasGripHelper, GRIP_HELPER)
		+ bit(settings.HasBrakeHelper, BRAKE_HELPER)
		+ (steering - 1) * 2 ^ STEERING_ASSIST
		+ (tyreIndex - 1) * 2 ^ TYRE
end

-- Sends what the driver does now. Send it once a frame.
function Module.Send(
	self: DriverInput,
	controls: DrivingAssists.Controls,
	settings: DrivingAssists.Settings,
	tyre: GripCatalog.Tyre
)
	self._Shifts += controls.GearChange
	self._Pedals:Fire(Vector3.new(controls.Throttle, controls.Brake, controls.Steer))
	local setup = Module.packSetup(controls, settings, tyre)
	self._Setup:Fire(Vector3.new(setup, self._Shifts, self._Uprights))
end

function Module.PutUpright(self: DriverInput)
	self._Uprights += 1
end

function Module.Leave(self: DriverInput)
	self._Leave:Fire(true)
	task.delay(PRESS_SECONDS, function()
		self._Leave:Fire(false)
	end)
end

-- Makes a reading of what came in. It comes from somebody's device, so it can
-- hold any numbers. Half a press would put the car into gear 2.5.
function Module.toReading(pedals: Vector3, setup: Vector3): Reading
	return {
		Pedals = Vector3.new(clean(pedals.X, 0, 1), clean(pedals.Y, 0, 1), clean(pedals.Z, -1, 1)),
		Setup = math.floor(clean(setup.X, 0, MOST_SETUP)),
		Shifts = math.round(clean(setup.Y, -MOST_PRESSES, MOST_PRESSES)),
		Uprights = math.round(clean(setup.Z, 0, MOST_PRESSES)),
	}
end

-- What a player does in this step of the simulation, on both sides.
function Module.read(player: Player): Reading?
	local context = player:FindFirstChild(CONTEXT)
	local pedals = context and context:FindFirstChild(PEDALS)
	local setup = context and context:FindFirstChild(SETUP)
	if not (pedals and pedals:IsA("InputAction") and setup and setup:IsA("InputAction")) then
		return nil
	end
	return Module.toReading(pedals:GetState() :: Vector3, setup:GetState() :: Vector3)
end

-- What the pedals and the setup number of a reading mean.
function Module.unpack(pedals: Vector3, setup: number): Wishes
	local function isOn(place: number): boolean
		return bit32.extract(setup, place) == 1
	end
	return {
		Controls = {
			Throttle = pedals.X,
			Brake = pedals.Y,
			Steer = pedals.Z,
			IsHandbrakeOn = isOn(HANDBRAKE),
			GearChange = 0,
			IsSteerOnOff = isOn(STEER_ON_OFF),
			IsPedalOnOff = isOn(PEDAL_ON_OFF),
		},
		Settings = {
			Steering = STEERING[bit32.extract(setup, STEERING_ASSIST, 2) + 1] or "Off",
			HasAutomaticGearbox = isOn(AUTOMATIC_GEARBOX),
			HasGripHelper = isOn(GRIP_HELPER),
			HasBrakeHelper = isOn(BRAKE_HELPER),
		},
		Tyre = GripCatalog.Tyres[bit32.extract(setup, TYRE, 2) + 1] or "Winter",
	}
end

return Module
