--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const DrivingAssists = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingAssists"
)
const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)
const VehicleSim = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleSim"
)
const VehicleTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleTypes"
)

-- m/s², what falls at 196.2 studs per second squared
const WORLD_GRAVITY = 54.936
-- Roblox moves things this often a second, whatever the frame rate.
const PHYSICS_HZ = 240
const RAY_ABOVE = 0.6
-- m, the lowest that the body's underside lets the centre of mass come
const LOWEST_CENTRE = 0.35

const NO_CONTROLS: DrivingAssists.Controls = {
	Throttle = 0,
	Brake = 0,
	Steer = 0,
	IsHandbrakeOn = false,
	GearChange = 0,
	IsSteerOnOff = true,
	IsPedalOnOff = true,
}

export type Options = {
	-- The Kettu unless it is given
	Vehicle: VehicleTypes.Vehicle?,
	-- Its name in GripCatalog
	Surface: string,
	Tyre: GripCatalog.Tyre,
	-- km/h at the start
	Speed: number?,
	-- The gear at the start, first gear unless it is given
	Gear: number?,
	-- m above the ground at the start
	Drop: number?,
	-- How steeply the ground rises ahead of the car: 0.1 is a 10% slope
	Slope: number?,
	-- The way a road goes. Without one there is only open ground.
	Road: Vector3?,
	Settings: DrivingAssists.Settings?,
}

--[[
	A vehicle that drives on a flat plane without a place around it: the real one
	on a simple body, in metres and seconds.
]]
local Module = {}
Module.__index = Module

export type TestCar = typeof(setmetatable(
	{} :: {
		Controls: DrivingAssists.Controls,
		Settings: DrivingAssists.Settings,
		IsEngineRunning: boolean,
		Position: Vector3,
		Rotation: CFrame,
		Velocity: Vector3,
		Spin: Vector3,
		State: VehicleSim.State,
		_Vehicle: VehicleTypes.Vehicle,
		_Road: Vector3?,
		_Surface: GripCatalog.Surface,
		_Tyre: GripCatalog.Tyre,
		_Normal: Vector3,
	},
	Module
))

function Module.new(options: Options): TestCar
	local surface = GripCatalog.Surfaces[options.Surface]
	assert(surface, "GripCatalog has no such surface")
	local slope = math.atan(options.Slope or 0)
	local rotation = CFrame.Angles(slope, 0, 0)
	local normal = rotation.UpVector
	local speed = (options.Speed or 0) / 3.6
	local vehicle = options.Vehicle or VehicleCatalog.Kettu
	local state = VehicleSim.newState(vehicle)
	state.Assists.Gear = options.Gear or state.Assists.Gear
	state.Engine.Gear = state.Assists.Gear
	for index in state.Chassis.Spins do
		state.Chassis.Spins[index] = speed / vehicle.Definition.WheelRadius
	end
	return setmetatable({
		Controls = table.clone(NO_CONTROLS),
		Settings = options.Settings or DrivingAssists.AllOff,
		IsEngineRunning = true,
		Position = normal * (vehicle.Definition.CentreHeight + (options.Drop or 0)),
		Rotation = rotation,
		Velocity = rotation.LookVector * speed,
		Spin = Vector3.zero,
		State = state,
		_Vehicle = vehicle,
		_Road = options.Road,
		_Surface = surface,
		_Tyre = options.Tyre,
		_Normal = normal,
	}, Module)
end

local function getContacts(self: TestCar): { Chassis.Contact }
	local definition = self._Vehicle.Definition
	local down = -self.Rotation.UpVector
	local atRest = RAY_ABOVE + definition.WheelRadius
	local contacts: { Chassis.Contact } = {}
	for index = 1, 4 do
		local offset = Chassis.getWheelOffset(definition, index) + Vector3.new(0, RAY_ABOVE, 0)
		local mount = self.Position + self.Rotation:VectorToWorldSpace(offset)
		local droop = Chassis.getDroop(definition, index)
		local distance = -mount:Dot(self._Normal) / down:Dot(self._Normal)
		local isTouching = distance > 0 and distance < atRest + droop
		contacts[index] = {
			IsTouching = isTouching,
			Compression = if isTouching then atRest - distance else -droop,
			Point = mount + down * distance - self.Position,
			Normal = self._Normal,
			Grip = self._Surface.Grip[self._Tyre],
			PeakSlip = self._Surface.PeakSlip,
			SlideGrip = self._Surface.SlideGrip,
			Drag = self._Surface.Drag,
		}
	end
	return contacts
end

local function move(self: TestCar, output: Chassis.Output, dt: number)
	local definition = self._Vehicle.Definition
	local inertia = definition.Inertia
	local steps = math.max(math.round(dt * PHYSICS_HZ), 1)
	local pace = dt / steps
	for _ = 1, steps do
		self.Velocity += (output.Force / definition.Mass - Vector3.yAxis * WORLD_GRAVITY) * pace

		local torque = self.Rotation:VectorToObjectSpace(output.Torque)
		local spin = self.Rotation:VectorToObjectSpace(self.Spin)
		spin += (torque - spin:Cross(inertia * spin)) / inertia * pace
		self.Spin = self.Rotation:VectorToWorldSpace(spin)

		self.Position += self.Velocity * pace
		if self.Spin.Magnitude > 0 then
			self.Rotation = CFrame.fromAxisAngle(self.Spin.Unit, self.Spin.Magnitude * pace)
				* self.Rotation
		end
	end

	-- The body's underside stops on the ground without bouncing.
	local height = self.Position:Dot(self._Normal)
	if height < LOWEST_CENTRE then
		self.Position += self._Normal * (LOWEST_CENTRE - height)
		self.Velocity -= self._Normal * math.min(self.Velocity:Dot(self._Normal), 0)
	end
end

-- Drives on for one frame of dt seconds.
function Module.Step(self: TestCar, dt: number)
	local state, output = VehicleSim.step(
		self.State,
		{
			Controls = self.Controls,
			Settings = self.Settings,
			Road = self._Road,
			IsEngineRunning = self.IsEngineRunning,
		},
		self._Vehicle,
		{
			Rotation = self.Rotation,
			Velocity = self.Velocity,
			AngularVelocity = self.Spin,
			Gravity = WORLD_GRAVITY,
		},
		getContacts(self),
		dt
	)
	self.State = state
	move(self, output, dt)
end

-- Drives on for some seconds at a frame rate. OnStep runs after each frame.
function Module.Drive(self: TestCar, seconds: number, fps: number, onStep: (() -> ())?)
	for _ = 1, math.round(seconds * fps) do
		self:Step(1 / fps)
		if onStep then
			onStep()
		end
	end
end

-- km/h, above 0 forwards.
function Module.GetSpeed(self: TestCar): number
	return self.Velocity:Dot(self.Rotation.LookVector) * 3.6
end

-- How far the car slides to its right, in degrees from where its nose points,
-- or from where its tail points while it backs up.
function Module.GetSlide(self: TestCar): number
	local along = math.max(math.abs(self:GetSpeed()) / 3.6, 0.5)
	return math.deg(math.atan2(self.Velocity:Dot(self.Rotation.RightVector), along))
end

-- Degrees that the car has turned to the right since the start, up to half a
-- turn.
function Module.GetHeading(self: TestCar): number
	local ahead = self.Rotation.LookVector
	return math.deg(math.atan2(ahead.X, -ahead.Z))
end

-- Degrees that the car leans to one side of the road, whichever side that is.
function Module.GetLean(self: TestCar): number
	return math.deg(math.asin(math.min(math.abs(self.Rotation.RightVector:Dot(self._Normal)), 1)))
end

-- Metres above where the car stands at rest.
function Module.GetHeight(self: TestCar): number
	return self.Position:Dot(self._Normal) - self._Vehicle.Definition.CentreHeight
end

return Module
