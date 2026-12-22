--!strict

const RPM_PER_SPIN = 60 / (2 * math.pi)

-- Rpm below the limit over which the rev limiter closes the throttle.
const LIMITER_RANGE = 150
-- Rpm a second at which a free engine follows the pedal.
const FREE_REV_RATE = 9000
-- Rpm a second at which an engine that is off runs down.
const STOPPING_RATE = 2000

export type TorquePoint = {
	Rpm: number,
	-- N·m
	Torque: number,
}

-- The engine and gearbox of one build of a vehicle.
export type Stats = {
	-- At full throttle, from the lowest rpm to the highest
	TorqueCurve: { TorquePoint },
	IdleRpm: number,
	-- Where the clutch holds the engine as the car pulls away at full throttle
	LaunchRpm: number,
	LimitRpm: number,
	-- kg·m²
	Inertia: number,
	-- N·m for each rpm, with the throttle closed
	Braking: number,
	Gears: { number },
	ReverseGear: number,
	FinalDrive: number,
	-- The part of the engine's torque that reaches the wheels
	Efficiency: number,
	ShiftSeconds: number,
}

export type Input = {
	-- Whether the engine runs. One that is off gives the wheels nothing.
	IsRunning: boolean,
	-- 0 to 1
	Throttle: number,
	-- The gear the driver wants: -1 is reverse and 0 is neutral
	Gear: number,
	IsClutchDown: boolean,
	-- Rad/s, the middle of the two driven wheels
	AxleSpin: number,
}

export type State = {
	Rpm: number,
	Gear: number,
	-- Of a gear change, during which the engine does not drive the car
	ShiftSecondsLeft: number,
}

--[[
	What the engine does to the driven axle. The inertia is the engine's own,
	in kg·m² as the axle feels it, and 0 while the clutch slips.
]]
export type Drive = {
	Torque: number,
	Inertia: number,
}

--[[
	An engine, its clutch and its gearbox, as numbers in and numbers out. The
	clutch works by itself: it slips until the wheels turn as fast as the
	engine, so the engine never stalls at a stop. While the engine is off the
	clutch stays open, so the car rolls on and the wheels can't start it.
]]
local Module = {}

function Module.newState(stats: Stats): State
	return {
		Rpm = stats.IdleRpm,
		Gear = 1,
		ShiftSecondsLeft = 0,
	}
end

--[[
	How many times the engine turns for each turn of the driven wheels: below 0
	in reverse, and 0 in neutral.
]]
function Module.getRatio(stats: Stats, gear: number): number
	if gear == 0 then
		return 0
	elseif gear < 0 then
		return -stats.ReverseGear * stats.FinalDrive
	end
	return stats.Gears[gear] * stats.FinalDrive
end

-- The engine's rpm when wheels with this spin turn it through this gear.
function Module.getRpm(stats: Stats, gear: number, axleSpin: number): number
	return axleSpin * Module.getRatio(stats, gear) * RPM_PER_SPIN
end

local function getTorque(stats: Stats, rpm: number): number
	local lower = stats.TorqueCurve[1]
	for _, upper in stats.TorqueCurve do
		if rpm <= upper.Rpm then
			local range = math.max(upper.Rpm - lower.Rpm, 1)
			local along = math.max(rpm - lower.Rpm, 0) / range
			return lower.Torque + (upper.Torque - lower.Torque) * along
		end
		lower = upper
	end
	return lower.Torque
end

--[[
	Works out one step of dt seconds. The state that comes back is a new one,
	and nothing that goes in is changed.
]]
function Module.step(state: State, input: Input, stats: Stats, dt: number): (State, Drive)
	local gear = state.Gear
	local shiftSecondsLeft = math.max(state.ShiftSecondsLeft - dt, 0)
	if input.Gear ~= gear and shiftSecondsLeft == 0 then
		gear = input.Gear
		shiftSecondsLeft = stats.ShiftSeconds
	end

	if not input.IsRunning then
		return {
			Rpm = math.max(state.Rpm - STOPPING_RATE * dt, 0),
			Gear = gear,
			ShiftSecondsLeft = shiftSecondsLeft,
		}, {
			Torque = 0,
			Inertia = 0,
		}
	end

	local wheelRpm = Module.getRpm(stats, gear, input.AxleSpin)
	local pedalRpm = stats.IdleRpm + (stats.LaunchRpm - stats.IdleRpm) * input.Throttle
	local isDriving = gear ~= 0 and shiftSecondsLeft == 0 and not input.IsClutchDown

	if isDriving and wheelRpm >= pedalRpm then
		local ratio = Module.getRatio(stats, gear)
		local throttle = input.Throttle
			* math.clamp((stats.LimitRpm - wheelRpm) / LIMITER_RANGE, 0, 1)
		local torque = getTorque(stats, wheelRpm) * throttle * stats.Efficiency
			- stats.Braking * wheelRpm * (1 - throttle)
		return {
			Rpm = wheelRpm,
			Gear = gear,
			ShiftSecondsLeft = shiftSecondsLeft,
		}, {
			Torque = torque * ratio,
			Inertia = stats.Inertia * ratio ^ 2,
		}
	end

	local change = FREE_REV_RATE * dt
	local torque = 0
	if isDriving then
		torque = getTorque(stats, pedalRpm)
			* input.Throttle
			* stats.Efficiency
			* Module.getRatio(stats, gear)
	end
	return {
		Rpm = state.Rpm + math.clamp(pedalRpm - state.Rpm, -change, change),
		Gear = gear,
		ShiftSecondsLeft = shiftSecondsLeft,
	}, {
		Torque = torque,
		Inertia = 0,
	}
end

return Module
