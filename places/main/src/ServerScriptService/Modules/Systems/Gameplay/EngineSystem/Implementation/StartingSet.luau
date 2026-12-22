--!strict

-- Seconds that the engine has to run before the controls change, so no pedal
-- comes up under a thumb that was on Start.
const RUN_SECONDS = 1
-- km/h, and for how long. An engine that dies on the road leaves the driver the
-- brake and the steering until the van stands.
const STANDING_SPEED = 3
const STILL_SECONDS = 0.5

export type State = {
	-- Whether the driver starts the engine now, and doesn't drive
	IsStarting: boolean,
	-- Seconds that the engine has run, or that the van has stood
	Seconds: number,
}

export type Facts = {
	IsRunning: boolean,
	-- km/h
	Speed: number,
	-- Whether a finger or a key is on Start or on the choke
	IsTouched: boolean,
}

--[[
	Which of the two sets of controls the driver has: the one to start the engine
	or the one to drive. There is never more than one on the screen.
]]
local Module = {}

-- For a driver who has just sat down.
function Module.new(isRunning: boolean): State
	return { IsStarting = not isRunning, Seconds = 0 }
end

function Module.step(state: State, facts: Facts, dt: number): State
	local isRolling = math.abs(facts.Speed) >= STANDING_SPEED
	local isLeaving = if state.IsStarting
		then not facts.IsTouched and (facts.IsRunning or isRolling)
		else not facts.IsRunning and not isRolling
	if not isLeaving then
		return { IsStarting = state.IsStarting, Seconds = 0 }
	end
	local seconds = state.Seconds + dt
	-- A van that rolls needs its brake at once.
	local needed = if not state.IsStarting
		then STILL_SECONDS
		elseif isRolling then 0
		else RUN_SECONDS
	if seconds >= needed then
		return { IsStarting = not state.IsStarting, Seconds = 0 }
	end
	return { IsStarting = state.IsStarting, Seconds = seconds }
end

return Module
