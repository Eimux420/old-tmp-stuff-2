--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const Units = require("./Units")
const VehicleSim = require("./VehicleSim")

const FULL_TURN = 2 * math.pi
-- Studs. A car that goes farther in one frame was put there, and did not roll.
const FARTHEST_ROLL = 20
-- In metres. Higher up, a tyre would come through the wing of the finished cars.
const MOST_LIFT = 0.08

--[[
	The four wheels that a player sees. They hold nothing up: each hangs on a
	Motor6D of the MassBlock, named after its slot, and follows what the chassis
	worked out.
]]
local Module = {}
Module.__index = Module

export type WheelRig = typeof(setmetatable(
	{} :: {
		_Motors: { Motor6D },
		_Turned: { number },
	},
	Module
))

-- In the order of the chassis's wheels
Module.Slots = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" }

function Module.new(model: Model): WheelRig
	local block = model:FindFirstChild("MassBlock")
	assert(block, "A car needs a MassBlock")
	local motors = {}
	for index, slot in Module.Slots do
		local motor = block:FindFirstChild(slot)
		assert(motor and motor:IsA("Motor6D"), "A MassBlock needs a Motor6D for each wheel")
		motors[index] = motor
	end
	return setmetatable({
		_Motors = motors,
		_Turned = table.create(4, 0),
	}, Module)
end

local function place(self: WheelRig, index: number, compression: number, steer: number)
	self._Motors[index].Transform = CFrame.new(
		0,
		math.min(compression, MOST_LIFT) / Units.MetresPerStud,
		0
	) * CFrame.Angles(0, -steer, 0) * CFrame.Angles(-self._Turned[index], 0, 0)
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
end

return Module
