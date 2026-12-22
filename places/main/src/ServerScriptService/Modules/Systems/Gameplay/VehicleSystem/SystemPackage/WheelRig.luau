--!strict

const Chassis = require("@game/ServerScriptService/Modules/Shared/Sim/Chassis")
const Units = require("./Units")
const VehicleSim = require("./VehicleSim")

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

function Module.Update(
	self: WheelRig,
	contacts: { Chassis.Contact },
	state: VehicleSim.State,
	dt: number
)
	for index, motor in self._Motors do
		local turned = (self._Turned[index] + state.Chassis.Spins[index] * dt) % (2 * math.pi)
		self._Turned[index] = turned
		motor.Transform = CFrame.new(0, contacts[index].Compression / Units.MetresPerStud, 0)
			* CFrame.Angles(0, -state.Wheels[index].Steer, 0)
			* CFrame.Angles(-turned, 0, 0)
	end
end

return Module
