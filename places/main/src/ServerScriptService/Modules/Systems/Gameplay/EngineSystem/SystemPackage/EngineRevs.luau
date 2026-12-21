--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

const IDLE_RPM = 850
const CHOKED_IDLE_RPM = 1200
const REV_LIMIT = 6200
-- How fast the starter turns a warm engine with a full battery.
const CRANK_RPM = 250

-- A fresh catch revs up by this much, and settles over about this many seconds.
const FLARE_RPM = 1100
const FLARE_SECONDS = 0.6

-- How quickly the revs move, as the share of the gap that closes in a second.
const RISE = 7
const FALL = 3.5
const STOPPING = 5

-- A cold engine idles unevenly until it is this warm, and one with the choke
-- wrong hunts up and down.
const SMOOTH_TEMPERATURE = 40
const COLD_WOBBLE = 70
const CHOKE_WOBBLE = 260
const SPLUTTER_WOBBLE = 500

--[[
	How fast an engine turns while the car stands still, for its dashboard and
	its sound. The engine that drives the wheels is a separate simulation.
]]
local Module = {}

--[[
	The speed a running engine settles at. The choke, 0 to 100, raises the idle,
	and throttle runs from 0 to 1.
]]
function Module.steady(choke: number, throttle: number): number
	local idle = IDLE_RPM + (CHOKED_IDLE_RPM - IDLE_RPM) * choke / 100
	return idle + (REV_LIMIT - idle) * throttle
end

--[[
	How unevenly the engine runs, in rpm either way: a little while it is cold,
	more with the choke wrong, and most while it splutters before a stall.
]]
function Module.unevenness(state: ColdStart.State, hint: ColdStart.ChokeHint): number
	if state.LeanTime > 0 then
		return SPLUTTER_WOBBLE
	end
	local cold = math.clamp((SMOOTH_TEMPERATURE - state.Temperature) / SMOOTH_TEMPERATURE, 0, 1)
	return COLD_WOBBLE * cold + if hint == "OK" then 0 else CHOKE_WOBBLE * cold
end

--[[
	The speed dt seconds after rpm. wobble runs from -1 to 1 and moves the revs
	by the engine's unevenness.
]]
function Module.step(
	rpm: number,
	state: ColdStart.State,
	readings: ColdStart.Readings,
	throttle: number,
	wobble: number,
	dt: number
): number
	if state.Phase == "Cranking" then
		return CRANK_RPM * readings.CrankSpeed
	end
	local target, rate = 0, STOPPING
	if state.Phase == "Running" then
		target = Module.steady(state.Choke, throttle)
			+ FLARE_RPM * math.exp(-state.RunTime / FLARE_SECONDS)
			+ wobble * Module.unevenness(state, readings.ChokeHint)
		rate = if target > rpm then RISE else FALL
	end
	return math.max(target + (rpm - target) * math.exp(-rate * dt), 0)
end

return Module
