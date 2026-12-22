--!strict

-- km/h
const START_SPEED = 50
const STOPPED_SPEED = 0.5

export type State = {
	-- Metres braked since the car went below the start speed, or nil while no
	-- stop is being measured
	Metres: number?,
	-- Metres that the last whole stop took
	LastStop: number?,
}

--[[
	Measures how far a car goes while it brakes from 50 km/h to a standstill.
	Letting go of the brake on the way ends the measurement without a result.
]]
local Module = {}

function Module.newState(): State
	return {
		Metres = nil,
		LastStop = nil,
	}
end

--[[
	Works out one step of dt seconds, with the speed in km/h. The state that
	comes back is a new one, and nothing that goes in is changed.
]]
function Module.step(state: State, speed: number, isBraking: boolean, dt: number): State
	local metres = state.Metres
	if not isBraking then
		metres = nil
	elseif speed > START_SPEED then
		metres = 0
	elseif metres then
		metres += speed / 3.6 * dt
		if speed < STOPPED_SPEED then
			return {
				Metres = nil,
				LastStop = metres,
			}
		end
	end
	return {
		Metres = metres,
		LastStop = state.LastStop,
	}
end

return Module
