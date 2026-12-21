--!strict

const VehicleTypes = require("./VehicleTypes")

--[[
	The vehicles that can be driven, on both sides. A car in the world is a
	Model with the Vehicle tag and its vehicle's name in the VehicleName
	attribute.
]]
local Module = {}
Module.__index = Module

Module.Tag = "Vehicle"
Module.NameAttribute = "VehicleName"
Module.DriverSeat = "DriverSeat"

const vehicles: { [string]: VehicleTypes.Vehicle? } = {}

function Module:RegisterVehicle(name: string, vehicle: VehicleTypes.Vehicle)
	vehicles[name] = vehicle
end

--[[
	What a car model in the world is made of. Errors for a model that is not a
	registered vehicle.
]]
function Module:GetVehicle(model: Model): VehicleTypes.Vehicle
	local name = model:GetAttribute(Module.NameAttribute)
	local vehicle = if typeof(name) == "string" then vehicles[name] else nil
	if not vehicle then
		error(`{model.Name} is not a registered vehicle`)
	end
	return vehicle
end

return Module
