--!strict

const CarGuard = require("./CarGuard")
const ChassisRunner = require("./ChassisRunner")
const VehicleTypes = require("./VehicleTypes")

-- What the server knows about a car in the world, and who may move it.
local Module = {}

export type ServerCar = {
	Model: Model,
	Block: BasePart,
	DriverSeat: Seat,
	Vehicle: VehicleTypes.Vehicle,
	Driver: Player?,
	TowCar: ServerCar?,
	-- Holds the car up while no player's device moves it
	Runner: ChassisRunner.ChassisRunner,
	StillSeconds: number,
	-- The player whose device moves the car now
	Owner: Player?,
	-- Watches the car while it has an owner, and for so many seconds after
	Guard: CarGuard.CarGuard?,
	WatchSeconds: number,
	-- How long the server still keeps a car that it had to put back
	HeldSeconds: number,
}

-- The car at the front of this one's tow rope, or the car itself.
function Module.getFront(car: ServerCar): ServerCar
	return if car.TowCar then Module.getFront(car.TowCar) else car
end

--[[
	The player whose device should move the car: its driver, or the driver of the
	car at the front of its tow rope. Nil when the server should do it.
]]
function Module.getOwner(car: ServerCar): Player?
	if car.HeldSeconds > 0 then
		return nil
	end
	return if car.TowCar then Module.getOwner(car.TowCar) else car.Driver
end

return Module
