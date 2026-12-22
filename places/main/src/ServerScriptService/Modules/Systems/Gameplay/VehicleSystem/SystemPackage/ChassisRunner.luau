--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const DrivingAssists = require("./DrivingAssists")
const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")
const GripCatalog = require("./GripCatalog")
const VehicleTypes = require("./VehicleTypes")

-- The chassis works in metres, kilograms and newtons. These are one stud, one
-- unit of Roblox mass, and one Roblox unit of force and of torque in them.
const METRES = 0.28
const KILOGRAMS = 21.952
const NEWTONS = KILOGRAMS * METRES
const NEWTON_METRES = NEWTONS * METRES
const REAL_GRAVITY = 9.81

-- m. A ray starts this far above the wheel's middle, so a kerb that comes up
-- through the wheel is still under it.
const RAY_ABOVE = 0.6
-- m/s. Where the car is going means little below this speed.
const SLOWEST_TRAVEL = 0.5
-- Roblox units of force and of torque. The car weighs about 7,500 of them, so a
-- smaller change does nothing. The server would still send it to every player.
const LEAST_CHANGE = 0.5

const PARKED_CONTROLS: DrivingAssists.Controls = {
	Throttle = 0,
	-- The handbrake alone holds only the rear wheels. A car that still rolls
	-- would swing round on it, and one on an icy slope would slide.
	Brake = 1,
	Steer = 0,
	IsHandbrakeOn = true,
	GearChange = 0,
	IsSteerOnOff = false,
	IsPedalOnOff = false,
}
const PARKED_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = false,
	HasBrakeHelper = false,
}

--[[
	Drives one car model: casts its wheel rays, runs the engine and the chassis,
	and puts the forces on the model's MassBlock. Whoever owns the car's physics
	runs it, the driver's device or the server.
]]
local Module = {}
Module.__index = Module

export type ChassisRunner = typeof(setmetatable(
	{} :: {
		-- What the chassis worked out last, for the wheels that players see
		Contacts: { Chassis.Contact },
		Wheels: { Chassis.WheelReading },
		Spins: { number },
		_Model: Model,
		_Vehicle: VehicleTypes.Vehicle,
		_Block: BasePart,
		_Force: VectorForce,
		_Torque: Torque,
		_RayParams: RaycastParams,
		-- What each wheel's ray hit: a material's name, or "Air"
		_Materials: { string },
		_Surfaces: { GripCatalog.Surface? },
		_Speed: number,
		_Assists: DrivingAssists.State,
		_Chassis: Chassis.State,
	},
	Module
))

-- The engine's state lives on the car and not in here, so the car could run
-- under Server Authority. Until then only the driver's device sees it change:
-- an attribute that a client writes does not reach the server.
local function writeEngine(model: Model, engine: EngineSim.State)
	model:SetAttribute("Rpm", engine.Rpm)
	model:SetAttribute("Gear", engine.Gear)
	model:SetAttribute("ShiftLeft", engine.ShiftLeft)
end

local function readEngine(model: Model): EngineSim.State
	return {
		Rpm = model:GetAttribute("Rpm") :: number,
		Gear = model:GetAttribute("Gear") :: number,
		ShiftLeft = model:GetAttribute("ShiftLeft") :: number,
	}
end

--[[
	The model holds a MassBlock with the VectorForce and the Torque that the
	chassis drives.
]]
function Module.new(model: Model, vehicle: VehicleTypes.Vehicle): ChassisRunner
	local block = model:FindFirstChild("MassBlock")
	assert(block and block:IsA("BasePart"), "A car needs a MassBlock")
	local force = block:FindFirstChildOfClass("VectorForce")
	local torque = block:FindFirstChildOfClass("Torque")
	assert(force and torque, "A MassBlock needs a VectorForce and a Torque")

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { model }
	rayParams.IgnoreWater = true
	-- A wheel rolls through whatever the car itself can drive through.
	rayParams.RespectCanCollide = true

	local contacts: { Chassis.Contact } = table.create(4)
	local wheels: { Chassis.WheelReading } = table.create(4)
	for index = 1, 4 do
		contacts[index] = {
			IsTouching = false,
			Compression = 0,
			Point = Vector3.zero,
			Normal = Vector3.yAxis,
			Grip = 0,
			PeakSlip = 1,
			SlideGrip = 1,
			Drag = 0,
		}
		wheels[index] = { Load = 0, SpinSpeed = 0, Slip = 0, SideSpeed = 0, Steer = 0 }
	end

	writeEngine(model, EngineSim.newState(vehicle.Engine))
	return setmetatable({
		Contacts = contacts,
		Wheels = wheels,
		Spins = table.create(4, 0),
		_Model = model,
		_Vehicle = vehicle,
		_Block = block,
		_Force = force,
		_Torque = torque,
		_RayParams = rayParams,
		_Materials = table.create(4, "Air"),
		_Surfaces = {},
		_Speed = 0,
		_Assists = DrivingAssists.newState(),
		_Chassis = Chassis.newState(),
	}, Module)
end

local function castWheel(self: ChassisRunner, index: number, tyre: GripCatalog.Tyre)
	local definition = self._Vehicle.Definition
	local frame = self._Block.CFrame
	local down = -frame.UpVector
	local droop = Chassis.getDroop(definition, index)
	local atRest = RAY_ABOVE + definition.WheelRadius
	local mount = Chassis.getWheelOffset(definition, index) + Vector3.new(0, RAY_ABOVE, 0)
	local origin = frame * (mount / METRES)

	local contact = self.Contacts[index]
	local result = workspace:Raycast(origin, down * ((atRest + droop) / METRES), self._RayParams)
	contact.IsTouching = result ~= nil
	if not result then
		contact.Compression = -droop
		contact.Point = (origin - frame.Position) * METRES + down * (atRest + droop)
		self._Materials[index] = "Air"
		self._Surfaces[index] = nil
		return
	end

	local surface = GripCatalog.getSurface(result.Material, result.Instance:GetAttribute("Surface"))
	contact.Compression = atRest - result.Distance * METRES
	contact.Point = (result.Position - frame.Position) * METRES
	contact.Normal = result.Normal
	contact.Grip = surface.Grip[tyre]
	contact.PeakSlip = surface.PeakSlip
	contact.SlideGrip = surface.SlideGrip
	contact.Drag = surface.Drag
	self._Materials[index] = result.Material.Name
	self._Surfaces[index] = surface
end

-- Radians to the right of the car's nose.
local function getTravel(velocity: Vector3, frame: CFrame): number
	local ahead = math.max(velocity:Dot(frame.LookVector), SLOWEST_TRAVEL)
	return math.atan2(velocity:Dot(frame.RightVector), ahead)
end

local function getRoadTurn(frame: CFrame, road: Vector3?): number?
	if not road then
		return nil
	end
	-- A road goes both ways, and the car follows the way its nose points.
	local ahead, right = road:Dot(frame.LookVector), road:Dot(frame.RightVector)
	return if ahead < 0 then math.atan2(-right, -ahead) else math.atan2(right, ahead)
end

--[[
	Drives the car for a frame of dt seconds. Road is the way the road goes at
	the car, for the steering assist, or nil away from any road.
]]
function Module.Step(
	self: ChassisRunner,
	controls: DrivingAssists.Controls,
	settings: DrivingAssists.Settings,
	tyre: GripCatalog.Tyre,
	road: Vector3?,
	dt: number
)
	for index = 1, 4 do
		castWheel(self, index, tyre)
	end

	local vehicle = self._Vehicle
	local definition = vehicle.Definition
	local frame = self._Block.CFrame
	local velocity = self._Block.AssemblyLinearVelocity * METRES
	local angularVelocity = self._Block.AssemblyAngularVelocity
	local speed = velocity:Dot(frame.LookVector)
	local axleSpin = (self.Spins[3] + self.Spins[4]) / 2
	local toFrontAxle = frame.LookVector * definition.WheelBase * (1 - definition.FrontWeight)
	local frontLeft, frontRight = self.Contacts[1], self.Contacts[2]

	local assists = DrivingAssists.step(self._Assists, controls, settings, {
		Speed = speed,
		AxleSpin = axleSpin,
		FrontTravel = getTravel(velocity + angularVelocity:Cross(toFrontAxle), frame),
		Travel = getTravel(velocity, frame),
		FrontPeakSlip = (frontLeft.PeakSlip + frontRight.PeakSlip) / 2,
		FrontGrip = (frontLeft.Grip + frontRight.Grip) / 2,
		RoadTurn = getRoadTurn(frame, road),
		Wheels = self.Wheels,
	}, vehicle.Engine, definition, dt)

	local engine, drive = EngineSim.step(readEngine(self._Model), {
		Throttle = assists.Throttle * (1 - assists.GripRelease),
		Gear = assists.Gear,
		IsClutchDown = controls.IsHandbrakeOn,
		AxleSpin = axleSpin,
	}, vehicle.Engine, dt)

	local chassis, output = Chassis.step(
		self._Chassis,
		{
			Steer = assists.Steer,
			Brake = assists.Brake,
			Handbrake = if controls.IsHandbrakeOn then 1 else 0,
			BrakeRelease = assists.BrakeRelease,
			DriveTorque = drive.Torque,
			DriveInertia = drive.Inertia,
		},
		definition,
		{
			Rotation = frame.Rotation,
			Velocity = velocity,
			AngularVelocity = angularVelocity,
			Gravity = workspace.Gravity * METRES,
		},
		self.Contacts,
		dt
	)

	local force, torque = output.Force / NEWTONS, output.Torque / NEWTON_METRES
	if (force - self._Force.Force).Magnitude > LEAST_CHANGE then
		self._Force.Force = force
	end
	if (torque - self._Torque.Torque).Magnitude > LEAST_CHANGE then
		self._Torque.Torque = torque
	end

	self._Speed = speed
	self._Assists = assists
	writeEngine(self._Model, engine)
	self._Chassis = chassis
	self.Spins = chassis.Spins
	self.Wheels = output.Wheels
end

-- What the driving screen shows, as it is now.
function Module.GetReadings(self: ChassisRunner): VehicleTypes.Readings
	local wheels: { VehicleTypes.WheelReading } = table.create(4)
	for index, wheel in self.Wheels do
		local contact = self.Contacts[index]
		local surface = self._Surfaces[index]
		local slip = math.sqrt(wheel.SpinSpeed ^ 2 + wheel.SideSpeed ^ 2)
		wheels[index] = {
			Material = self._Materials[index],
			Surface = if surface then surface.Name else "Air",
			Grip = if surface then contact.Grip else 0,
			Load = wheel.Load / REAL_GRAVITY,
			Slide = slip / (contact.PeakSlip * math.max(math.abs(self._Speed), 1)),
		}
	end
	local engine = readEngine(self._Model)
	return {
		Speed = self._Speed * 3.6,
		Rpm = engine.Rpm,
		Gear = engine.Gear,
		Wheels = wheels,
	}
end

--[[
	Holds up a car that nobody drives for a frame of dt seconds, with its brakes
	on.
]]
function Module.Hold(self: ChassisRunner, dt: number)
	self:Step(PARKED_CONTROLS, PARKED_SETTINGS, "Winter", nil, dt)
end

return Module
