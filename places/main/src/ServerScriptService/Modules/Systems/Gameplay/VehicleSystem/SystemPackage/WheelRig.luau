--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const Units = require("./Units")
const VehicleSim = require("./VehicleSim")

const FULL_TURN = 2 * math.pi
-- Studs. A car that goes farther in one frame was put there, and did not roll.
const FARTHEST_ROLL = 20
-- In metres. Higher up, a tyre would come through the wing of the finished cars.
const MOST_LIFT = 0.08
-- How far the steering wheel is round once the front wheels are all the way over.
-- A real one goes round twice, and the keys would whirl it.
const STEERING_WHEEL_LOCK = math.rad(150)

--[[
	The four wheels that a player sees, and the steering wheel. They hold nothing
	up: each hangs on a Motor6D of the MassBlock, named after its slot, and follows
	what the chassis worked out.
]]
local Module = {}
Module.__index = Module

export type WheelRig = typeof(setmetatable(
	{} :: {
		_Motors: { Motor6D },
		_Turned: { number },
		_SteeringWheel: Motor6D?,
	},
	Module
))

-- In the order of the chassis's wheels
Module.Slots = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" }

-- The motor of the steering wheel. A car whose own one stands still has none.
Module.SteeringWheel = "steering_wheel"

function Module.new(model: Model): WheelRig
	local block = model:FindFirstChild("MassBlock")
	assert(block, "A car needs a MassBlock")
	local motors = {}
	for index, slot in Module.Slots do
		local motor = block:FindFirstChild(slot)
		assert(motor and motor:IsA("Motor6D"), "A MassBlock needs a Motor6D for each wheel")
		motors[index] = motor
	end
	local steeringWheel = block:FindFirstChild(Module.SteeringWheel)
	return setmetatable({
		_Motors = motors,
		_Turned = table.create(4, 0),
		_SteeringWheel = if steeringWheel and steeringWheel:IsA("Motor6D")
			then steeringWheel
			else nil,
	}, Module)
end

local function place(self: WheelRig, index: number, compression: number, steer: number)
	self._Motors[index].Transform = CFrame.new(
		0,
		math.min(compression, MOST_LIFT) / Units.MetresPerStud,
		0
	) * CFrame.Angles(0, -steer, 0) * CFrame.Angles(-self._Turned[index], 0, 0)
end

-- steer is how far the front wheels are over, from -1 (left) to 1 (right). The
-- motor's +Z looks at the driver, who sees the wheel go clockwise for right.
local function turnSteeringWheel(self: WheelRig, steer: number)
	local motor = self._SteeringWheel
	if motor then
		motor.Transform = CFrame.Angles(0, 0, -steer * STEERING_WHEEL_LOCK)
	end
end

-- The wheels of the car that this device drives, as its chassis has them.
function Module.Update(
	self: WheelRig,
	contacts: { Chassis.Contact },
	state: VehicleSim.State,
	dt: number
)
	for index in self._Motors do
		local turned = self._Turned[index] + state.Chassis.Spins[index] * dt
		self._Turned[index] = turned % FULL_TURN
		place(self, index, contacts[index].Compression, state.Wheels[index].Steer)
	end
	turnSteeringWheel(self, state.Assists.Steer)
end

--[[
	The wheels of a car that another device moves. They roll as far as the car went
	from one place to the next, and steer is the angle of the front ones to the
	right, in radians.
]]
function Module.Roll(
	self: WheelRig,
	definition: Chassis.Definition,
	contacts: { Chassis.Contact },
	from: CFrame,
	to: CFrame,
	steer: number
)
	for index in self._Motors do
		local angle = if index <= 2 then steer else 0
		local wheel = Chassis.getWheelOffset(definition, index) / Units.MetresPerStud
		local moved = to * wheel - from * wheel
		if moved.Magnitude < FARTHEST_ROLL then
			local ahead = moved:Dot((to * CFrame.Angles(0, -angle, 0)).LookVector)
			local turned = ahead * Units.MetresPerStud / definition.WheelRadius
			self._Turned[index] = (self._Turned[index] + turned) % FULL_TURN
		end
		place(self, index, contacts[index].Compression, angle)
	end
	turnSteeringWheel(self, steer / definition.SteerAngle)
end

return Module
