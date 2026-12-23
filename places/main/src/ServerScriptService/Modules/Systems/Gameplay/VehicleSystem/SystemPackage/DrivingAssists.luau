--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")
const VehicleTypes = require("./VehicleTypes")

-- Pedal travel a second. A key is off or on, so its pedal takes time to move.
const KEY_THROTTLE_RATE = 2.5
const KEY_BRAKE_RATE = 3
const PEDAL_RATE = 12
const RELEASE_RATE = 8

-- Full locks a second. A turned wheel does more at speed, so without steering
-- assist the hands turn it more slowly there: half as fast at this speed in
-- m/s, and ever slower above it.
const LOCK_RATE = 2.2
const HALF_RATE_SPEED = 9
const CENTRE_RATE = 3
const STICK_RATE = 4
-- The same for the hands of the steering assist.
const ASSIST_RATE = 3
const ASSIST_HALF_RATE_SPEED = 40
-- Full locks a second that the front wheels can move at all.
const WHEEL_RATE = 4

-- m/s. The steering assist comes in between these speeds.
const ASSIST_FROM = 2
const ASSIST_FULL = 5
-- The part of the front tyres' best angle that a full turn asks for. Below 1
-- the rear tyres still have grip to spare in a bend.
const TURN_PART = 0.8
-- Radians that the tail may slide out before the assist stops turning into the
-- bend, and that the front wheels turn into the slide at most.
const LIGHT_SLIDE = math.rad(10)
const LIGHT_CATCH = math.rad(15)
const STRONG_SLIDE = math.rad(6)
const STRONG_CATCH = math.rad(30)
-- The part of the tyres' grip that a full turn uses while the car backs up. The
-- front wheels are its tail then, and a harder turn throws them round it.
const BACKING_PART = 0.5
-- How hard the strong assist turns back to the road, for each radian it is
-- off, and at most.
const ROAD_PULL = 2
const MOST_ROAD_PULL = 0.4
-- Radians. A car that points further away from the road than this crosses it.
const CROSSING_TURN = math.rad(40)

-- The automatic gearbox shifts at these parts of the engine's highest rpm.
const SHIFT_UP_PART = 0.89
const SHIFT_DOWN_PART = 0.32
-- A higher gear has to leave the engine this far above shifting down again.
const SHIFT_MARGIN = 1.15
-- m/s. Slower than this counts as stopped, so the car may change direction.
const STOPPED_SPEED = 0.5
-- How far the brake goes down by itself while no pedal is pressed, in reverse and
-- once the car stands
const GENTLE_BRAKE = 0.6

-- How far the driven tyres may slip before the grip helper eases the throttle,
-- as a part of the car's speed, and at least in m/s.
const MOST_SPIN = 0.15
const LEAST_SPIN_SPEED = 0.6
const GRIP_RELEASE_RATE = 10
const GRIP_RETURN_RATE = 2

-- The brake helper lets a wheel go when it turns this much slower than the
-- road, and brakes again when it has caught up.
const LOCK_SLIP = -0.2
const BRAKE_RELEASE_RATE = 14
const BRAKE_RETURN_RATE = 5
-- m/s. Below this the wheels may lock, or the car would never stop.
const BRAKE_HELPER_SPEED = 1.5

export type SteeringAssist = "Off" | "Light" | "Strong"

export type Settings = {
	Steering: SteeringAssist,
	HasAutomaticGearbox: boolean,
	HasGripHelper: boolean,
	HasBrakeHelper: boolean,
}

--[[
	What the driver does. The pedals run from 0 to 1, and Steer from -1 (left)
	to 1 (right).
]]
export type Controls = {
	Throttle: number,
	Brake: number,
	Steer: number,
	IsHandbrakeOn: boolean,
	-- Gears up, or down when below 0, asked for since the last step
	GearChange: number,
	-- True for keys and screen buttons, which steer all the way or not at all
	IsSteerOnOff: boolean,
	IsPedalOnOff: boolean,
}

export type Readings = {
	-- m/s, above 0 forwards
	Speed: number,
	-- Rad/s, the middle of the two rear wheels
	AxleSpin: number,
	-- Radians to the right of the car's nose: where its front axle is going,
	-- and where its middle is going. They differ while the car turns.
	FrontTravel: number,
	Travel: number,
	-- The slip at which the front tyres pull hardest, and how hard that is as a
	-- part of the load on them
	FrontPeakSlip: number,
	FrontGrip: number,
	-- Radians to the right of the car's nose: where the road goes
	RoadTurn: number?,
	Wheels: { Chassis.WheelReading },
	IsEngineRunning: boolean,
}

export type State = {
	-- How far the driver has turned the steering wheel, and how far the front
	-- wheels have turned, both from -1 to 1
	Hand: number,
	Steer: number,
	Throttle: number,
	Brake: number,
	-- The gear the driver or the automatic gearbox wants
	Gear: number,
	-- The part of the throttle that the grip helper holds back
	GripRelease: number,
	-- The part of each wheel's brake that the brake helper lets go
	BrakeRelease: { number },
}

--[[
	The driving assists. They sit between the driver's hands and the car: what
	the driver does goes in, and the pedals, steering and gear for the engine
	and the chassis come out in the new state.
]]
local Module = {}

Module.AllOff = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = false,
	HasBrakeHelper = false,
} :: Settings

function Module.newState(): State
	return {
		Hand = 0,
		Steer = 0,
		Throttle = 0,
		Brake = 0,
		Gear = 1,
		GripRelease = 0,
		BrakeRelease = { 0, 0, 0, 0 },
	}
end

local function approach(value: number, target: number, change: number): number
	return value + math.clamp(target - value, -change, change)
end

local function shiftByHand(gear: number, change: number, stats: EngineSim.Stats): number
	return math.clamp(gear + change, -1, #stats.Gears)
end

local function shiftBySpeed(gear: number, readings: Readings, vehicle: VehicleTypes.Vehicle): number
	if gear < 1 then
		return gear
	end
	local stats = vehicle.Engine
	local upRpm = SHIFT_UP_PART * stats.LimitRpm
	local downRpm = SHIFT_DOWN_PART * stats.LimitRpm
	-- Shifting down goes by the road, so wheelspin never keeps a low gear in.
	local roadSpin = readings.Speed / vehicle.Definition.WheelRadius
	if
		gear < #stats.Gears
		and EngineSim.getRpm(stats, gear, readings.AxleSpin) >= upRpm
		and EngineSim.getRpm(stats, gear + 1, roadSpin) >= downRpm * SHIFT_MARGIN
	then
		return gear + 1
	elseif gear > 1 and EngineSim.getRpm(stats, gear, roadSpin) <= downRpm then
		return gear - 1
	end
	return gear
end

local function isLetGo(controls: Controls): boolean
	return controls.Brake == 0 and controls.Throttle == 0
end

--[[
	With the automatic gearbox, holding the brake backs the car up once it has
	stopped, and the throttle drives it forwards again. The pedals swap over
	while it is in reverse, and with neither pressed the car brakes gently: nobody
	wants to roll on backwards. So does a car that has stopped, because it would
	roll away down a slope. A car that rolls the wrong way down a slope brakes
	first. While the engine is off the brake only brakes, because no gear could
	hold the car.
]]
local function choosePedals(
	state: State,
	controls: Controls,
	settings: Settings,
	readings: Readings,
	vehicle: VehicleTypes.Vehicle
): (number, number, number)
	if not settings.HasAutomaticGearbox then
		local gear = shiftByHand(state.Gear, controls.GearChange, vehicle.Engine)
		return controls.Throttle, controls.Brake, gear
	end

	local gear = if state.Gear == 0 then 1 else state.Gear
	local isStopped = math.abs(readings.Speed) < STOPPED_SPEED
	if not readings.IsEngineRunning then
		gear = math.max(gear, 1)
	elseif gear > 0 then
		local wantsBack = controls.Brake > 0 and controls.Throttle == 0
		if wantsBack and isStopped then
			gear = -1
		end
	elseif readings.Speed > STOPPED_SPEED or (controls.Throttle > 0 and isStopped) then
		gear = 1
	end

	if gear < 0 then
		return controls.Brake, if isLetGo(controls) then GENTLE_BRAKE else controls.Throttle, gear
	end
	local isResting = isLetGo(controls) and readings.Speed < STOPPED_SPEED
	local brake = if isResting then GENTLE_BRAKE else controls.Brake
	return controls.Throttle, brake, shiftBySpeed(gear, readings, vehicle)
end

local function getGripRelease(
	state: State,
	settings: Settings,
	readings: Readings,
	dt: number
): number
	if not settings.HasGripHelper then
		return 0
	end
	local roadSpeed = math.abs(readings.Speed)
	local allowed = math.max(MOST_SPIN * roadSpeed, LEAST_SPIN_SPEED)
	local spin = 0
	for index = 3, 4 do
		local wheel = readings.Wheels[index]
		spin = math.max(spin, math.sqrt(wheel.SpinSpeed ^ 2 + wheel.SideSpeed ^ 2))
	end
	local target = math.clamp((spin - allowed) / allowed, 0, 0.95)
	local rate = if target > state.GripRelease then GRIP_RELEASE_RATE else GRIP_RETURN_RATE
	return approach(state.GripRelease, target, rate * dt)
end

local function getBrakeRelease(
	state: State,
	hasHelper: boolean,
	readings: Readings,
	brake: number,
	dt: number
): { number }
	local isWorking = hasHelper and brake > 0 and math.abs(readings.Speed) > BRAKE_HELPER_SPEED
	local release = table.create(4, 0)
	if isWorking then
		for index, wheel in readings.Wheels do
			-- A wheel that locks slips against the way the car goes.
			local slip = wheel.Slip * math.sign(readings.Speed)
			local isLocking = wheel.Load > 0 and slip < LOCK_SLIP
			local change = if isLocking then BRAKE_RELEASE_RATE else -BRAKE_RETURN_RATE
			release[index] = math.clamp(state.BrakeRelease[index] + change * dt, 0, 1)
		end
	end
	return release
end

--[[
	Steers the front tyres against where they are going and not against the
	car. That keeps them at the angle where they grip well, and turns them into
	a slide by themselves. Backing up, it only turns them less at speed.
]]
local function getAssistedSteer(
	hand: number,
	assist: SteeringAssist,
	readings: Readings,
	definition: Chassis.Definition
): number
	if readings.Speed < 0 then
		local pull = BACKING_PART * readings.FrontGrip * Chassis.RealGravity
		local most = math.atan(pull * definition.WheelBase / readings.Speed ^ 2)
		return hand * math.min(most / definition.SteerAngle, 1)
	end

	local isStrong = assist == "Strong"
	local mostSlide = if isStrong then STRONG_SLIDE else LIGHT_SLIDE
	local catch = if isStrong then STRONG_CATCH else LIGHT_CATCH

	local turn = hand
	if hand * readings.Travel < 0 then
		turn *= math.clamp(2 - math.abs(readings.Travel) / mostSlide, 0, 1)
	end
	local travel = readings.FrontTravel
	if turn * travel <= 0 then
		travel = math.clamp(travel, -catch, catch)
	end
	local angle = travel + turn * TURN_PART * readings.FrontPeakSlip

	local blend = math.clamp((readings.Speed - ASSIST_FROM) / (ASSIST_FULL - ASSIST_FROM), 0, 1)
	return hand + (math.clamp(angle / definition.SteerAngle, -1, 1) - hand) * blend
end

local function getSteer(
	state: State,
	controls: Controls,
	settings: Settings,
	readings: Readings,
	definition: Chassis.Definition,
	dt: number
): (number, number)
	local speed = math.abs(readings.Speed)
	local target = controls.Steer

	if settings.Steering == "Off" then
		local rate = LOCK_RATE / (1 + (speed / HALF_RATE_SPEED) ^ 2)
		if not controls.IsSteerOnOff then
			rate *= STICK_RATE
		elseif target * state.Hand <= 0 then
			rate = math.max(rate * CENTRE_RATE, 1)
		end
		local hand = approach(state.Hand, target, rate * dt)
		return hand, approach(state.Steer, hand, WHEEL_RATE * dt)
	end

	local roadTurn = readings.RoadTurn
	if
		settings.Steering == "Strong"
		and target == 0
		and roadTurn
		and math.abs(roadTurn) < CROSSING_TURN
		and readings.Speed > ASSIST_FULL
	then
		target = math.clamp(roadTurn * ROAD_PULL, -MOST_ROAD_PULL, MOST_ROAD_PULL)
	end
	local rate = ASSIST_RATE / (1 + speed / ASSIST_HALF_RATE_SPEED)
	if not controls.IsSteerOnOff then
		rate *= STICK_RATE
	end
	local hand = approach(state.Hand, target, rate * dt)
	local steer = getAssistedSteer(hand, settings.Steering, readings, definition)
	return hand, approach(state.Steer, steer, WHEEL_RATE * dt)
end

--[[
	Works out one step of dt seconds. The state that comes back is a new one,
	and nothing that goes in is changed.
]]
function Module.step(
	state: State,
	controls: Controls,
	settings: Settings,
	readings: Readings,
	vehicle: VehicleTypes.Vehicle,
	dt: number
): State
	local throttle, brake, gear = choosePedals(state, controls, settings, readings, vehicle)
	-- A pedal held down since before the engine caught pulls the car away gently.
	if not readings.IsEngineRunning then
		throttle = 0
	end
	local throttleRate = if controls.IsPedalOnOff then KEY_THROTTLE_RATE else PEDAL_RATE
	local brakeRate = if controls.IsPedalOnOff then KEY_BRAKE_RATE else PEDAL_RATE
	if throttle < state.Throttle then
		throttleRate = RELEASE_RATE
	end
	if brake < state.Brake then
		brakeRate = RELEASE_RATE
	end

	-- Nobody asked for the brake that comes by itself, so it never locks the wheels.
	local isBrakingItself = settings.HasAutomaticGearbox and isLetGo(controls)
	local hasBrakeHelper = settings.HasBrakeHelper or isBrakingItself

	local hand, steer = getSteer(state, controls, settings, readings, vehicle.Definition, dt)
	return {
		Hand = hand,
		Steer = steer,
		Throttle = approach(state.Throttle, throttle, throttleRate * dt),
		Brake = approach(state.Brake, brake, brakeRate * dt),
		Gear = gear,
		GripRelease = getGripRelease(state, settings, readings, dt),
		BrakeRelease = getBrakeRelease(state, hasBrakeHelper, readings, brake, dt),
	}
end

return Module
