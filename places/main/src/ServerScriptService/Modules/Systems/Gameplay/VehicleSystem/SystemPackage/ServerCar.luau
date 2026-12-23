--!strict

const CarGuard = require("./CarGuard")
const ChassisRunner = require("./ChassisRunner")
const StuckWatch = require("./StuckWatch")
const VehicleTypes = require("./VehicleTypes")

-- Studs per second
const STILL_SPEED = 0.5
-- A moving car is coming to a place that it can reach in this many seconds, or
-- that is this many studs away.
const COMING_SECONDS = 1
const COMING_DISTANCE = 30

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
	-- How long it has been loose and slow, with nobody at its wheel and no car coming
	LooseSeconds: number,
	-- The player whose device moves the car now
	Owner: Player?,
	-- Watches the car while it has an owner, and for so many seconds after
	Guard: CarGuard.CarGuard?,
	WatchSeconds: number,
	-- How long the server still keeps a car that it had to put back
	HeldSeconds: number,
	-- Where the server set it down when it was stuck, while it keeps it
	HelpedTo: CFrame?,
	Stuck: StuckWatch.StuckWatch,
	-- When it was last stuck, by os.clock
	StuckAt: number,
	-- Whether it stands still until it is let go, whoever sits in it
	IsHeld: boolean,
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

--[[
	Takes the wheel from a player who leaves the game. Answers whether they had it.
	Roblox gives no car to somebody who is gone.
]]
function Module.loseDriver(car: ServerCar, player: Player): boolean
	if car.Driver ~= player then
		return false
	end
	car.Driver = nil
	return true
end

-- An anchored car keeps the speed it had, so that says nothing.
function Module.isStill(car: ServerCar): boolean
	return car.Block.Anchored or car.Block.AssemblyLinearVelocity.Magnitude < STILL_SPEED
end

-- Whether the car drives so close to a place that it can soon bump into what
-- stands there.
function Module.isComing(car: ServerCar, place: Vector3): boolean
	if Module.isStill(car) then
		return false
	end
	local reach = car.Block.AssemblyLinearVelocity.Magnitude * COMING_SECONDS
	return (car.Block.Position - place).Magnitude <= COMING_DISTANCE + reach
end

-- Anchors a car that nobody drives, at rest.
function Module.park(car: ServerCar)
	car.Block.AssemblyLinearVelocity = Vector3.zero
	car.Block.AssemblyAngularVelocity = Vector3.zero
	car.Block.Anchored = true
end

-- Stops the car where it stands. The server may move it until it is let go.
function Module.hold(car: ServerCar)
	car.IsHeld = true
	car.Block.Anchored = true
end

-- Gets a held car ready to move again, at rest at the place where it stands now.
function Module.letGo(car: ServerCar)
	car.IsHeld = false
	-- The driver's device drove on until it heard of the hold, up to a few studs.
	-- Setting the place, even to the same one, sends it there.
	car.Model:PivotTo(car.Model:GetPivot())
	-- An anchored car keeps the speed it had and gets it back once it is free, so
	-- it has to be free before it is stopped.
	car.Block.Anchored = false
	car.Block.AssemblyLinearVelocity = Vector3.zero
	car.Block.AssemblyAngularVelocity = Vector3.zero
	-- The old guard would put the car back to where it was held.
	car.Guard = nil
end

--[[
	Whether the car moved like a car since the last check, dt seconds ago. A held
	car always did, because only the server moves it.
]]
function Module.isInOrder(car: ServerCar, dt: number): boolean
	local guard, block = car.Guard, car.Block
	return not guard
		or car.IsHeld
		or guard:Check(
			car.Model:GetPivot(),
			block.AssemblyLinearVelocity,
			block.AssemblyAngularVelocity,
			dt
		)
end

return Module
