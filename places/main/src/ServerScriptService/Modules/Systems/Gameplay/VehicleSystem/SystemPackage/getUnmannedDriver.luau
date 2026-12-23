--!strict

const DrivingAssists = require("./DrivingAssists")
const TowRope = require("./TowRope")
const Units = require("./Units")
const VehicleSim = require("./VehicleSim")
const VehicleTypes = require("./VehicleTypes")

-- Studs. A car on a slack rope brakes, and with this much slack as hard as it
-- can.
const FREE_SLACK = 0.5
const FULL_BRAKE_SLACK = 5
-- Studs ahead on its loop that a robot car steers for
const LOOK_AHEAD = 22
-- m/s. A robot this much too slow gives full throttle.
const FULL_THROTTLE_GAP = 2

const PARKED: VehicleSim.Driver = {
	Controls = {
		Throttle = 0,
		-- The handbrake alone holds only the rear wheels. A car that still
		-- rolls would swing round on it, and one on an icy slope would slide.
		Brake = 1,
		Steer = 0,
		IsHandbrakeOn = true,
		GearChange = 0,
		IsSteerOnOff = false,
		IsPedalOnOff = false,
	},
	Settings = DrivingAssists.AllOff,
	Road = nil,
	IsEngineRunning = true,
}

const TOWED_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = false,
	HasGripHelper = false,
	HasBrakeHelper = true,
}
const ROBOT_SETTINGS: DrivingAssists.Settings = {
	Steering = "Off",
	HasAutomaticGearbox = true,
	HasGripHelper = true,
	HasBrakeHelper = true,
}

local function steerFor(frame: CFrame, way: Vector3, vehicle: VehicleTypes.Vehicle): number
	local angle = math.atan2(way:Dot(frame.RightVector), way:Dot(frame.LookVector))
	return math.clamp(angle / vehicle.Definition.SteerAngle, -1, 1)
end

local function getTowedDriver(
	frame: CFrame,
	pull: Vector3,
	vehicle: VehicleTypes.Vehicle,
	gear: number
): VehicleSim.Driver
	local slack = TowRope.Length - pull.Magnitude - FREE_SLACK
	return {
		Controls = {
			Throttle = 0,
			Brake = math.clamp(slack / FULL_BRAKE_SLACK, 0, 1),
			Steer = steerFor(frame, pull, vehicle),
			IsHandbrakeOn = false,
			-- Into neutral
			GearChange = -gear,
			IsSteerOnOff = false,
			IsPedalOnOff = false,
		},
		Settings = TOWED_SETTINGS,
		Road = nil,
		IsEngineRunning = true,
	}
end

local function getRobotDriver(
	frame: CFrame,
	velocity: Vector3,
	loop: Vector3,
	wantedSpeed: number,
	vehicle: VehicleTypes.Vehicle
): VehicleSim.Driver
	local place = frame.Position
	local angle = math.atan2(place.Z - loop.Z, place.X - loop.X) + LOOK_AHEAD / loop.Y
	local target =
		Vector3.new(loop.X + math.cos(angle) * loop.Y, place.Y, loop.Z + math.sin(angle) * loop.Y)
	local speed = velocity:Dot(frame.LookVector) * Units.MetresPerStud
	return {
		Controls = {
			Throttle = math.clamp((wantedSpeed - speed) / FULL_THROTTLE_GAP, 0, 1),
			Brake = 0,
			Steer = steerFor(frame, target - place, vehicle),
			IsHandbrakeOn = false,
			GearChange = 0,
			IsSteerOnOff = false,
			IsPedalOnOff = false,
		},
		Settings = ROBOT_SETTINGS,
		Road = nil,
		IsEngineRunning = true,
	}
end

--[[
	What a car does that nobody drives, in the gear it is in. It follows its tow
	rope, goes round a loop by itself, or stands with its brakes on. Whether its
	engine runs makes no difference, except to the one that goes round.

	A robot car has its loop in the RobotLoop attribute, with the loop's middle
	in X and Z and its radius in Y, in studs, and its speed in m/s in
	RobotSpeed. So the server and a device come to the same, with nothing sent.
]]
local function getUnmannedDriver(
	model: Model,
	block: BasePart,
	vehicle: VehicleTypes.Vehicle,
	gear: number
): VehicleSim.Driver
	local pull = TowRope.getPull(model)
	if pull then
		return getTowedDriver(block.CFrame, pull, vehicle, gear)
	end
	local loop, speed = model:GetAttribute("RobotLoop"), model:GetAttribute("RobotSpeed")
	if typeof(loop) == "Vector3" and typeof(speed) == "number" then
		return getRobotDriver(block.CFrame, block.AssemblyLinearVelocity, loop, speed, vehicle)
	end
	return PARKED
end

return getUnmannedDriver
