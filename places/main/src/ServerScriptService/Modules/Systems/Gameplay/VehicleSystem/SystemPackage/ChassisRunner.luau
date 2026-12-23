--!strict

const CollectionService = game:GetService("CollectionService")

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const CarHull = require("./CarHull")
const CrashLimit = require("./CrashLimit")
const GripCatalog = require("./GripCatalog")
const Units = require("./Units")
const VehicleSharedService = require("./VehicleSharedService")
const VehicleSim = require("./VehicleSim")
const VehicleTypes = require("./VehicleTypes")
const getUnmannedDriver = require("./getUnmannedDriver")

-- One Roblox unit of force in N, and one of torque in N·m.
const METRES = Units.MetresPerStud
const NEWTONS = Units.KilogramsPerMassUnit * METRES
const NEWTON_METRES = NEWTONS * METRES

-- m. A ray starts this far above the wheel's middle, so a kerb that comes up
-- through the wheel is still under it.
const RAY_ABOVE = 0.6
-- Roblox units of force and of torque. The car weighs about 7,500 of them, so a
-- smaller change does nothing. The server would still send it to every player.
const LEAST_CHANGE = 0.5
-- Studs below a car in a crash where the ground is looked for
const GROUND_REACH = 30

--[[
	Drives one car model: casts its wheel rays, works out the vehicle, and puts
	the forces on the model's MassBlock. Whoever owns the car's physics runs it,
	the driver's device or the server.
]]
local Module = {}
Module.__index = Module

type Box = { Place: CFrame, Size: Vector3 }

export type ChassisRunner = typeof(setmetatable(
	{} :: {
		-- What the wheels stand on and what they do, for the wheels that
		-- players see
		Contacts: { Chassis.Contact },
		State: VehicleSim.State,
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
		_Crash: CrashLimit.State,
		-- Around what can touch another car, seen from the block
		_Box: Box?,
	},
	Module
))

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
	end

	return setmetatable({
		Contacts = contacts,
		State = VehicleSim.newState(vehicle),
		_Model = model,
		_Vehicle = vehicle,
		_Block = block,
		_Force = force,
		_Torque = torque,
		_RayParams = rayParams,
		_Materials = table.create(4, "Air"),
		_Surfaces = {},
		_Speed = 0,
		_Crash = CrashLimit.newState(),
		_Box = nil,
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

	local named = result.Instance:GetAttribute("Surface") or VehicleSharedService:ReadGround(result)
	local surface = GripCatalog.getSurface(result.Material, named)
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

local function measure(self: ChassisRunner): Box
	local place, size = CarHull.getBox(self._Model, self._Block)
	const box: Box = { Place = place, Size = size }
	self._Box = box
	return box
end

-- The ground under the car, however many cars lie between them
local function findGround(box: Box, middle: CFrame): CrashLimit.Ground?
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = CollectionService:GetTagged(VehicleSharedService.Tag)
	params.IgnoreWater = true
	params.RespectCanCollide = true
	local hit = workspace:Raycast(middle.Position, -GROUND_REACH * Vector3.yAxis, params)
	return if hit then { Normal = hit.Normal, Lift = hit.Distance - box.Size.Y / 2 } else nil
end

-- Keeps the car on its wheels when another car touches it.
local function limitCrash(self: ChassisRunner, dt: number)
	local block = self._Block
	if block.Anchored then
		return
	end
	const box = self._Box or measure(self)
	local middle = block.CFrame * box.Place
	const body: CrashLimit.Body = {
		Rotation = block.CFrame.Rotation,
		Velocity = block.AssemblyLinearVelocity,
		Spin = block.AssemblyAngularVelocity,
	}
	local isTouching = CarHull.touchesCar(self._Model, middle, box.Size)
	if not CrashLimit.step(self._Crash, isTouching, body, dt) then
		return
	end
	local velocity, spin = CrashLimit.limit(self._Crash, body, findGround(box, middle))
	block.AssemblyLinearVelocity = velocity
	block.AssemblyAngularVelocity = spin
end

-- Drives the car for a frame of dt seconds.
function Module.Step(
	self: ChassisRunner,
	driver: VehicleSim.Driver,
	tyre: GripCatalog.Tyre,
	dt: number
)
	limitCrash(self, dt)
	for index = 1, 4 do
		castWheel(self, index, tyre)
	end

	local block = self._Block
	local velocity = block.AssemblyLinearVelocity * METRES
	self._Speed = velocity:Dot(block.CFrame.LookVector)
	local state, output = VehicleSim.step(self.State, driver, self._Vehicle, {
		Rotation = block.CFrame.Rotation,
		Velocity = velocity,
		AngularVelocity = block.AssemblyAngularVelocity,
		Gravity = workspace.Gravity * METRES,
	}, self.Contacts, dt)
	self.State = state

	local force, torque = output.Force / NEWTONS, output.Torque / NEWTON_METRES
	if (force - self._Force.Force).Magnitude > LEAST_CHANGE then
		self._Force.Force = force
	end
	if (torque - self._Torque.Torque).Magnitude > LEAST_CHANGE then
		self._Torque.Torque = torque
	end
end

--[[
	Holds up a car that nobody drives for a frame of dt seconds. It stands with
	its brakes on, follows its tow rope, or goes round by itself.
]]
function Module.Hold(self: ChassisRunner, dt: number)
	local gear = self.State.Assists.Gear
	local driver = getUnmannedDriver(self._Model, self._Block, self._Vehicle, gear)
	self:Step(driver, "Winter", dt)
end

-- Looks what the wheels stand on, for a car that another device moves.
function Module.Look(self: ChassisRunner)
	for index = 1, 4 do
		castWheel(self, index, "Winter")
	end
end

--[[
	Whether any wheel touches the ground now, by rays of this side's own.
]]
function Module.HasGround(self: ChassisRunner): boolean
	for index = 1, 4 do
		castWheel(self, index, "Winter")
		if self.Contacts[index].IsTouching then
			return true
		end
	end
	return false
end

-- What the driving screen shows, as it is now.
function Module.GetReadings(self: ChassisRunner): VehicleTypes.Readings
	local wheels: { VehicleTypes.WheelReading } = table.create(4)
	for index, wheel in self.State.Wheels do
		local contact = self.Contacts[index]
		local surface = self._Surfaces[index]
		local slip = math.sqrt(wheel.SpinSpeed ^ 2 + wheel.SideSpeed ^ 2)
		wheels[index] = {
			Material = self._Materials[index],
			Surface = if surface then surface.Name else "Air",
			Grip = if surface then contact.Grip else 0,
			Slide = slip / (contact.PeakSlip * math.max(math.abs(self._Speed), 1)),
		}
	end
	local engine, stats = self.State.Engine, self._Vehicle.Engine
	return {
		Speed = self._Speed * 3.6,
		Revs = engine.Rpm / stats.LimitRpm,
		Gear = engine.Gear,
		HasHigherGear = engine.Gear < #stats.Gears,
		IsEngineRunning = VehicleSharedService:IsEngineRunning(self._Model),
		IsBraking = self.State.Assists.Brake > 0,
		Wheels = wheels,
	}
end

return Module
