--!strict

const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")
const Units = require("./Units")
const VehicleTypes = require("./VehicleTypes")

-- The gears change up at this part of the engine's highest rpm, as they do in
-- DrivingAssists.
const SHIFT_UP_PART = 0.89

--[[
	The vehicles that can be driven, on both sides. A car in the world is a
	Model with its vehicle's name in the VehicleName attribute.
]]
local Module = {}
Module.__index = Module

Module.NameAttribute = "VehicleName"
Module.DriverSeat = "DriverSeat"
-- The tag of every car in use
Module.Tag = "Vehicle"
-- How far a car's front wheels are turned, from -1 (left) to 1 (right), for the
-- players who don't drive it
Module.SteerAttribute = "Steer"
-- On a car while its driver can ask the server to help it
Module.StuckAttribute = "IsStuck"
-- The server's time from which on a car can be helped again
Module.HelpAttribute = "HelpFrom"
-- What a seat's button says, what it is a seat of, and the door beside it
Module.SeatAttributes = { Action = "SeatAction", Thing = "SeatThing", Door = "SeatDoor" }

type GroundReader = (result: RaycastResult) -> string?

const vehicles: { [string]: VehicleTypes.Vehicle? } = {}
local readGround: GroundReader? = nil
local findRoad: ((position: Vector3) -> Vector3?)? = nil
local readEngine: ((model: Model) -> boolean?)? = nil

function Module:RegisterVehicle(name: string, vehicle: VehicleTypes.Vehicle)
	vehicles[name] = vehicle
end

-- What a car model in the world is made of, or nil for any other model.
function Module:GetVehicle(model: Model): VehicleTypes.Vehicle?
	local name = model:GetAttribute(Module.NameAttribute)
	return if typeof(name) == "string" then vehicles[name] else nil
end

--[[
	Tells the wheels what they stand on where the material alone can't: gravel
	and peat are both Ground. The reader gets what a wheel's ray hit and answers
	with the name of a surface in GripCatalog, or nil.
]]
function Module:SetGroundReader(reader: GroundReader)
	readGround = reader
end

function Module:ReadGround(result: RaycastResult): string?
	return if readGround then readGround(result) else nil
end

--[[
	Tells the strong steering assist which way the road goes at a place, or nil
	where there is none.
]]
function Module:SetRoadFinder(finder: (position: Vector3) -> Vector3?)
	findRoad = finder
end

function Module:FindRoad(position: Vector3): Vector3?
	return if findRoad then findRoad(position) else nil
end

--[[
	Tells the driving whether a car's engine turns its wheels now. The reader
	answers nil for a car without an engine to start, which always drives.
]]
function Module:SetEngineReader(reader: (model: Model) -> boolean?)
	readEngine = reader
end

function Module:IsEngineRunning(model: Model): boolean
	local isRunning = if readEngine then readEngine(model) else nil
	return isRunning ~= false
end

--[[
	About how fast the engine of a car turns that somebody else drives, in rpm:
	what its wheels and its gas make of it, in the gear that suits its speed.
	Speed is in m/s.
]]
function Module:GuessRpm(vehicle: VehicleTypes.Vehicle, speed: number, throttle: number): number
	local stats = vehicle.Engine
	local spin = math.abs(speed) / vehicle.Definition.WheelRadius
	local rpm = 0
	for gear in stats.Gears do
		rpm = EngineSim.getRpm(stats, gear, spin)
		if rpm < SHIFT_UP_PART * stats.LimitRpm then
			break
		end
	end
	return math.max(rpm, stats.IdleRpm + (stats.LaunchRpm - stats.IdleRpm) * throttle)
end

-- The same for a car in the world, or nil for a model that is no car.
function Module:GetEngineRpm(model: Model, throttle: number): number?
	local vehicle, block = Module:GetVehicle(model), model.PrimaryPart
	if not (vehicle and block) then
		return nil
	end
	local speed = block.AssemblyLinearVelocity.Magnitude * Units.MetresPerStud
	return Module:GuessRpm(vehicle, speed, throttle)
end

-- Where the eyes of somebody in this seat are, from the car's pivot. They are
-- as far from it as the driver's are from theirs, unless the vehicle says where.
function Module:GetEyePoint(model: Model, seat: BasePart, vehicle: VehicleTypes.Vehicle): Vector3
	local own = if vehicle.SeatEyes then vehicle.SeatEyes[seat.Name] else nil
	if own then
		return own
	end
	local driverSeat = model:FindFirstChild(Module.DriverSeat)
	assert(driverSeat and driverSeat:IsA("BasePart"), "A car needs a driver's seat")
	local pivot = model:GetPivot()
	local fromDriver = pivot:VectorToObjectSpace(seat.Position - driverSeat.Position)
	return vehicle.EyePoint + fromDriver
end

return Module
