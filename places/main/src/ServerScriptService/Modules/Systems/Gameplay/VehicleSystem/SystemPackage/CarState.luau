--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const VehicleSim = require("./VehicleSim")

const ENGINE = "Engine"
const HANDS = "Hands"
const FEET = "Feet"
const REAR_SLIDE = "RearSlide"
const WHEELS = { "WheelFl", "WheelFr", "WheelRl", "WheelRr" }
-- Brings the engine's speed to the size of the other numbers
const RPM_SCALE = 1000

--[[
	Keeps what a car remembers from one step to the next in attributes on its
	model. Under Server Authority Roblox takes the car back in time when the
	server disagrees with the driver's device, and its attributes go back with
	it. It can't see a table in a script.

	Numbers that change together share a Vector3, because each attribute that
	changes is sent by itself. Roblox also lets a Vector3 differ by a hair
	between the server and a device, and a single number by almost nothing.
]]
local Module = {}

function Module.save(model: Model, state: VehicleSim.State)
	local assists, engine = state.Assists, state.Engine
	model:SetAttribute(
		ENGINE,
		Vector3.new(engine.Rpm / RPM_SCALE, engine.Gear, engine.ShiftSecondsLeft)
	)
	model:SetAttribute(HANDS, Vector3.new(assists.Hand, assists.Steer, assists.Throttle))
	model:SetAttribute(FEET, Vector3.new(assists.Brake, assists.GripRelease, assists.Gear))

	local slides = table.create(4, 0)
	for index, wheel in state.Wheels do
		slides[index] = math.sqrt(wheel.SpinSpeed ^ 2 + wheel.SideSpeed ^ 2)
		-- A wheel in the air has no slip that the brake helper goes by.
		local slip = if wheel.Load > 0 then wheel.Slip else 0
		model:SetAttribute(
			WHEELS[index],
			Vector3.new(state.Chassis.Spins[index], assists.BrakeRelease[index], slip)
		)
	end
	-- The grip helper looks at the driven wheels only.
	model:SetAttribute(REAR_SLIDE, Vector2.new(slides[3], slides[4]))
end

--[[
	What the car remembers, or nil for a model that was never saved. Of what the
	wheels did it holds only what the driving assists look at in the next step.
]]
function Module.load(model: Model): VehicleSim.State?
	local engine = model:GetAttribute(ENGINE) :: Vector3?
	local hands = model:GetAttribute(HANDS) :: Vector3?
	local feet = model:GetAttribute(FEET) :: Vector3?
	local rearSlide = model:GetAttribute(REAR_SLIDE) :: Vector2?
	if not (engine and hands and feet and rearSlide) then
		return nil
	end

	local spins: { number }, release: { number } = table.create(4, 0), table.create(4, 0)
	local wheels: { Chassis.WheelReading } = table.create(4)
	for index, name in WHEELS do
		local wheel = model:GetAttribute(name) :: Vector3?
		if not wheel then
			return nil
		end
		spins[index], release[index] = wheel.X, wheel.Y
		wheels[index] = { Load = 1, SpinSpeed = 0, Slip = wheel.Z, SideSpeed = 0, Steer = 0 }
	end
	wheels[3].SpinSpeed, wheels[4].SpinSpeed = rearSlide.X, rearSlide.Y

	return {
		Assists = {
			Hand = hands.X,
			Steer = hands.Y,
			Throttle = hands.Z,
			Brake = feet.X,
			GripRelease = feet.Y,
			Gear = feet.Z,
			BrakeRelease = release,
		},
		Engine = {
			Rpm = engine.X * RPM_SCALE,
			Gear = engine.Y,
			ShiftSecondsLeft = engine.Z,
		},
		Chassis = { Spins = spins },
		Wheels = wheels,
	}
end

return Module
