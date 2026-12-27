--!strict

const Units = require("../SystemPackage/Units")
const VehicleTypes = require("../SystemPackage/VehicleTypes")

-- Every vehicle that the shared chassis drives, by name.
local Module: { [string]: VehicleTypes.Vehicle } = {
	Kettu = {
		Definition = {
			Mass = 840,
			-- Of a solid block 3.7 m long, 1.6 m wide and 0.9 m high, which is
			-- what the car's MassBlock is.
			Inertia = Vector3.new(1015, 1137, 236),
			CentreHeight = 0.5,
			FrontWeight = 0.55,
			WheelBase = 2.4,
			Track = 1.32,
			WheelRadius = 0.29,
			WheelInertia = 0.7,
			FrontSpringHertz = 1.4,
			RearSpringHertz = 1.6,
			DampingRatio = 0.35,
			BumpTravel = 0.08,
			FrontAntiRoll = 8000,
			RearAntiRoll = 3000,
			SteerAngle = math.rad(35),
			Drag = 28,
			RollingDrag = 0.012,
			Braking = 0.9,
			FrontBraking = 0.6,
			HandbrakeBraking = 0.5,
		},
		Engine = {
			TorqueCurve = {
				{ Rpm = 1000, Torque = 70 },
				{ Rpm = 2000, Torque = 82 },
				{ Rpm = 3000, Torque = 90 },
				{ Rpm = 3500, Torque = 92 },
				{ Rpm = 4000, Torque = 91 },
				{ Rpm = 5000, Torque = 81 },
				{ Rpm = 5500, Torque = 75 },
				{ Rpm = 6000, Torque = 66 },
				{ Rpm = 6200, Torque = 62 },
			},
			IdleRpm = 850,
			LaunchRpm = 2250,
			LimitRpm = 6200,
			Inertia = 0.12,
			Braking = 0.005,
			Gears = { 3.66, 2.18, 1.43, 1 },
			ReverseGear = 3.66,
			FinalDrive = 4.11,
			Efficiency = 0.85,
			ShiftSeconds = 0.25,
		},
		TopSpeed = 130 / 3.6,
		-- 0.12 m ahead of the middle, which puts 55% on the front wheels
		CentreOfMass = Vector3.new(0, 0.5, -0.12) / Units.MetresPerStud,
		EyePoint = Vector3.new(-1.38, 3.95, -0.15),
		Chase = { Back = 21, Up = 8, LookUp = 3.5 },
	},
	-- Its size, weight, springs, gearing and top speed are from file 01, sections
	-- 13 and 14.4.
	Valko = {
		Definition = {
			Mass = 1250,
			-- Of a solid block 4.1 m long, 1.75 m wide and 1.2 m high, which is
			-- what the van's MassBlock is.
			Inertia = Vector3.new(1901, 2070, 469),
			CentreHeight = 0.68,
			FrontWeight = 0.55,
			WheelBase = 2.6,
			Track = 1.45,
			WheelRadius = 0.31,
			WheelInertia = 1,
			FrontSpringHertz = 1.5,
			RearSpringHertz = 1.7,
			DampingRatio = 0.35,
			BumpTravel = 0.08,
			FrontAntiRoll = 9000,
			RearAntiRoll = 3000,
			SteerAngle = math.rad(35),
			Drag = 39,
			RollingDrag = 0.012,
			Braking = 0.8,
			FrontBraking = 0.6,
			HandbrakeBraking = 0.5,
		},
		Engine = {
			TorqueCurve = {
				{ Rpm = 800, Torque = 100 },
				{ Rpm = 1500, Torque = 118 },
				{ Rpm = 2000, Torque = 127 },
				{ Rpm = 2500, Torque = 132 },
				{ Rpm = 3000, Torque = 131 },
				{ Rpm = 3500, Torque = 126 },
				{ Rpm = 4000, Torque = 118 },
				{ Rpm = 4300, Torque = 111 },
				{ Rpm = 4500, Torque = 106 },
				{ Rpm = 5000, Torque = 92 },
				{ Rpm = 5400, Torque = 79 },
				{ Rpm = 5800, Torque = 65 },
			},
			IdleRpm = 800,
			LaunchRpm = 1900,
			LimitRpm = 5800,
			Inertia = 0.18,
			Braking = 0.006,
			Gears = { 3.66, 2.18, 1.43, 1 },
			ReverseGear = 3.66,
			FinalDrive = 4.3,
			Efficiency = 0.85,
			ShiftSeconds = 0.35,
		},
		TopSpeed = 120 / 3.6,
		-- 0.13 m ahead of the middle, which puts 55% on the front wheels
		CentreOfMass = Vector3.new(0, 0.68, -0.13) / Units.MetresPerStud,
		-- Nearer to the dials than the seat is, so a phone can show them
		EyePoint = Vector3.new(-1.85, 5.1, -2.5),
		-- Over the box in the back, behind the friends' heads
		SeatEyes = { CargoSeat = Vector3.new(1, 5.85, 0.8) },
		-- High enough to see the road over the roof
		Chase = { Back = 25, Up = 11.5, LookUp = 5 },
	},
}

return Module
