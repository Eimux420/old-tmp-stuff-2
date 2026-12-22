--!strict

const VehicleTypes = require("./VehicleTypes")

--[[
	The vehicles that can be driven, on both sides. A car in the world is a
	Model with its vehicle's name in the VehicleName attribute.
]]
local Module = {}
Module.__index = Module

Module.NameAttribute = "VehicleName"
Module.DriverSeat = "DriverSeat"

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

-- Where the eyes of somebody in this seat are, from the car's pivot. They are
-- as far from it as the driver's are from theirs.
function Module:GetEyePoint(model: Model, seat: BasePart, vehicle: VehicleTypes.Vehicle): Vector3
	local driverSeat = model:FindFirstChild(Module.DriverSeat)
	assert(driverSeat and driverSeat:IsA("BasePart"), "A car needs a driver's seat")
	local pivot = model:GetPivot()
	local fromDriver = pivot:VectorToObjectSpace(seat.Position - driverSeat.Position)
	return vehicle.EyePoint + fromDriver
end

return Module
