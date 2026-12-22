--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const DrivingAssists = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingAssists"
)
const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")
const GripCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/GripCatalog"
)
const VehicleCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/Implementation/VehicleCatalog"
)

const KETTU = VehicleCatalog.Kettu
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
const NO_HELP: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = false,
	HasBrakeHelper = false,
}

export type Options = {
	Surface: GripCatalog.Surface,
	Tyre: GripCatalog.Tyre,
	-- km/h at the start
	Speed: number?,
	-- m above the ground at the start
	Drop: number?,
	-- How steeply the ground rises ahead of the car: 0.1 is a 10% slope
	Slope: number?,
	Settings: DrivingAssists.Settings?,
}

--[[
	A Kettu that drives on a flat plane without a place around it: the real
	chassis, engine and assists on a simple body, in metres and seconds.
]]
local Module = {}
Module.__index = Module

export type TestCar = typeof(setmetatable(
	{} :: {
		Controls: DrivingAssists.Controls,
		Settings: DrivingAssists.Settings,
		Position: Vector3,
		Rotation: CFrame,
		Velocity: Vector3,
		Spin: Vector3,
		Engine: EngineSim.State,
		_Surface: GripCatalog.Surface,
		_Tyre: GripCatalog.Tyre,
		_Normal: Vector3,
		_Chassis: Chassis.State,
		_Assists: DrivingAssists.State,
		_Wheels: { Chassis.WheelReading },
	},
	Module
))

function Module.new(options: Options): TestCar
	local slope = math.atan(options.Slope or 0)
	local rotation = CFrame.Angles(slope, 0, 0)
	local normal = rotation.UpVector
	local speed = (options.Speed or 0) / 3.6
	local chassis = Chassis.newState()
	local wheels: { Chassis.WheelReading } = {}
	for index = 1, 4 do
		chassis.Spins[index] = speed / KETTU.Definition.WheelRadius
		wheels[index] = { Load = 0, SpinSpeed = 0, Slip = 0, SideSpeed = 0, Steer = 0 }
	end
	return setmetatable({
		Controls = table.clone(NO_CONTROLS),
		Settings = options.Settings or NO_HELP,
		Position = normal * (KETTU.Definition.CentreHeight + (options.Drop or 0)),
		Rotation = rotation,
		Velocity = rotation.LookVector * speed,
		Spin = Vector3.zero,
		Engine = EngineSim.newState(KETTU.Engine),
		_Surface = options.Surface,
		_Tyre = options.Tyre,
		_Normal = normal,
		_Chassis = chassis,
		_Assists = DrivingAssists.newState(),
		_Wheels = wheels,
	}, Module)
end

local function getContacts(self: TestCar): { Chassis.Contact }
	local definition = KETTU.Definition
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
	local definition = KETTU.Definition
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
	local contacts = getContacts(self)
	local spins = self._Chassis.Spins
	local axleSpin = (spins[3] + spins[4]) / 2
	local ahead, right = self.Rotation.LookVector, self.Rotation.RightVector
	local toFront = ahead * KETTU.Definition.WheelBase * (1 - KETTU.Definition.FrontWeight)
	local front = self.Velocity + self.Spin:Cross(toFront)
	self._Assists = DrivingAssists.step(self._Assists, self.Controls, self.Settings, {
		Speed = self:GetSpeed() / 3.6,
		AxleSpin = axleSpin,
		FrontTravel = math.atan2(front:Dot(right), math.max(front:Dot(ahead), 0.5)),
		Travel = math.atan2(self.Velocity:Dot(right), math.max(self.Velocity:Dot(ahead), 0.5)),
		FrontPeakSlip = self._Surface.PeakSlip,
		FrontGrip = self._Surface.Grip[self._Tyre],
		RoadTurn = nil,
		Wheels = self._Wheels,
	}, KETTU.Engine, KETTU.Definition, dt)
	local assists = self._Assists
	local engine, drive = EngineSim.step(self.Engine, {
		Throttle = assists.Throttle * (1 - assists.GripRelease),
		Gear = assists.Gear,
		IsClutchDown = self.Controls.IsHandbrakeOn,
		AxleSpin = axleSpin,
	}, KETTU.Engine, dt)
	self.Engine = engine
	local chassis, output = Chassis.step(
		self._Chassis,
		{
			Steer = assists.Steer,
			Brake = assists.Brake,
			Handbrake = if self.Controls.IsHandbrakeOn then 1 else 0,
			BrakeRelease = assists.BrakeRelease,
			DriveTorque = drive.Torque,
			DriveInertia = drive.Inertia,
		},
		KETTU.Definition,
		{
			Rotation = self.Rotation,
			Velocity = self.Velocity,
			AngularVelocity = self.Spin,
			Gravity = WORLD_GRAVITY,
		},
		contacts,
		dt
	)
	self._Chassis = chassis
	self._Wheels = output.Wheels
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

-- How far the car slides to its right, in degrees from where its nose points, or
-- from where its tail points while it backs up.
function Module.GetSlide(self: TestCar): number
	local along = math.max(math.abs(self:GetSpeed()) / 3.6, 0.5)
	return math.deg(math.atan2(self.Velocity:Dot(self.Rotation.RightVector), along))
end

-- Degrees that the car has turned to the right since the start, up to half a turn.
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
	return self.Position:Dot(self._Normal) - KETTU.Definition.CentreHeight
end

return Module
