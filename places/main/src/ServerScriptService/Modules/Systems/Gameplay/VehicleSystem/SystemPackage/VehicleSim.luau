--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const DrivingAssists = require("./DrivingAssists")
const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")
const VehicleTypes = require("./VehicleTypes")

-- m/s. Where the car is going means little below this speed.
const SLOWEST_TRAVEL = 0.5
-- Seconds. A longer frame is worked out in steps of about this length. The
-- assists look at the car once a step, and they have to see a slide start as
-- early on a slow phone as on a PC.
const STEP_SECONDS = 1 / 60
const MOST_STEPS = 6

export type State = {
	Assists: DrivingAssists.State,
	Engine: EngineSim.State,
	Chassis: Chassis.State,
	-- What the chassis worked out about each wheel in the last step
	Wheels: { Chassis.WheelReading },
}

-- What the driver does, and the help they have with it.
export type Driver = {
	Controls: DrivingAssists.Controls,
	Settings: DrivingAssists.Settings,
	-- The way the road goes at the car, or nil away from any road
	Road: Vector3?,
	IsEngineRunning: boolean,
}

--[[
	A whole vehicle, as numbers in and numbers out. The driving assists turn
	what the driver does into pedals, steering and a gear, the engine turns the
	rear axle, and the chassis moves the car.
]]
local Module = {}

function Module.newState(vehicle: VehicleTypes.Vehicle): State
	local wheels: { Chassis.WheelReading } = table.create(4)
	for index = 1, 4 do
		wheels[index] = { Load = 0, SpinSpeed = 0, Slip = 0, SideSpeed = 0, Steer = 0 }
	end
	return {
		Assists = DrivingAssists.newState(),
		Engine = EngineSim.newState(vehicle.Engine),
		Chassis = Chassis.newState(),
		Wheels = wheels,
	}
end

-- Radians to the right of the car's nose.
local function getTravel(velocity: Vector3, rotation: CFrame): number
	local ahead = math.max(velocity:Dot(rotation.LookVector), SLOWEST_TRAVEL)
	return math.atan2(velocity:Dot(rotation.RightVector), ahead)
end

local function getRoadTurn(rotation: CFrame, road: Vector3?): number?
	if not road then
		return nil
	end
	-- A road goes both ways, and the car follows the way its nose points.
	local ahead, right = road:Dot(rotation.LookVector), road:Dot(rotation.RightVector)
	return if ahead < 0 then math.atan2(-right, -ahead) else math.atan2(right, ahead)
end

-- One press of the gear key is one gear, however many steps a frame has.
local function withoutGearChange(driver: Driver): Driver
	local controls = table.clone(driver.Controls)
	controls.GearChange = 0
	return {
		Controls = controls,
		Settings = driver.Settings,
		Road = driver.Road,
		IsEngineRunning = driver.IsEngineRunning,
	}
end

local function stepOnce(
	state: State,
	driver: Driver,
	vehicle: VehicleTypes.Vehicle,
	body: Chassis.Body,
	contacts: { Chassis.Contact },
	dt: number
): (State, Chassis.Output)
	local definition = vehicle.Definition
	local controls = driver.Controls
	local rotation, velocity = body.Rotation, body.Velocity
	local spins = state.Chassis.Spins
	local axleSpin = (spins[3] + spins[4]) / 2
	local toFrontAxle = rotation.LookVector * definition.WheelBase * (1 - definition.FrontWeight)
	local frontVelocity = velocity + body.AngularVelocity:Cross(toFrontAxle)
	local frontLeft, frontRight = contacts[1], contacts[2]

	local assists = DrivingAssists.step(state.Assists, controls, driver.Settings, {
		Speed = velocity:Dot(rotation.LookVector),
		AxleSpin = axleSpin,
		FrontTravel = getTravel(frontVelocity, rotation),
		Travel = getTravel(velocity, rotation),
		FrontPeakSlip = (frontLeft.PeakSlip + frontRight.PeakSlip) / 2,
		FrontGrip = (frontLeft.Grip + frontRight.Grip) / 2,
		RoadTurn = getRoadTurn(rotation, driver.Road),
		Wheels = state.Wheels,
		IsEngineRunning = driver.IsEngineRunning,
	}, vehicle, dt)

	local engine, drive = EngineSim.step(state.Engine, {
		IsRunning = driver.IsEngineRunning,
		Throttle = assists.Throttle * (1 - assists.GripRelease),
		Gear = assists.Gear,
		IsClutchDown = controls.IsHandbrakeOn,
		AxleSpin = axleSpin,
	}, vehicle.Engine, dt)

	local chassis, output = Chassis.step(state.Chassis, {
		Steer = assists.Steer,
		Brake = assists.Brake,
		Handbrake = if controls.IsHandbrakeOn then 1 else 0,
		BrakeRelease = assists.BrakeRelease,
		DriveTorque = drive.Torque,
		DriveInertia = drive.Inertia,
	}, definition, body, contacts, dt)

	return {
		Assists = assists,
		Engine = engine,
		Chassis = chassis,
		Wheels = output.Wheels,
	},
		output
end

--[[
	Works out a frame of dt seconds. The state that comes back is a new one, and
	nothing that goes in is changed. The force and the torque that come back are
	for the whole length of the frame.
]]
function Module.step(
	state: State,
	driver: Driver,
	vehicle: VehicleTypes.Vehicle,
	body: Chassis.Body,
	contacts: { Chassis.Contact },
	dt: number
): (State, Chassis.Output)
	local count = math.clamp(math.round(dt / STEP_SECONDS), 1, MOST_STEPS)
	local length = dt / count
	local after, output = stepOnce(state, driver, vehicle, body, contacts, length)
	if count == 1 then
		return after, output
	end

	local rest = withoutGearChange(driver)
	local force, torque = output.Force, output.Torque
	for _ = 2, count do
		body, contacts = Chassis.move(vehicle.Definition, body, contacts, output, length)
		after, output = stepOnce(after, rest, vehicle, body, contacts, length)
		force += output.Force
		torque += output.Torque
	end
	return after, {
		Force = force / count,
		Torque = torque / count,
		Wheels = output.Wheels,
	}
end

return Module
