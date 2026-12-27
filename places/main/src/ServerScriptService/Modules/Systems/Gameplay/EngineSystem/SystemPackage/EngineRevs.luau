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

-- How quickly the revs reach a new speed. After 1 / RISE seconds a third of the
-- way is left.
const RISE = 7
const FALL = 3.5
const STOPPING = 5
-- Wheels move the engine as fast as they turn, so this only hides steps.
const WITH_WHEELS = 14

-- A cold engine idles unevenly, and one with the choke wrong hunts up and down.
const COLD_WOBBLE = 70
const CHOKE_WOBBLE = 260
const SPLUTTER_WOBBLE = 500

--[[
	How fast an engine turns, for its dashboard and its sound. The engine that
	drives the wheels is a separate simulation, and its speed comes in as wheels:
	the rpm that the wheels and the gas make of it, or nil without wheels.
]]
local Module = {}

-- From this temperature on, in °C, the engine runs evenly.
Module.SmoothTemperature = 40

--[[
	The speed a running engine settles at. The choke, 0 to 100, raises the idle,
	and throttle runs from 0 to 1.
]]
function Module.steady(choke: number, throttle: number, wheels: number?): number
	local idle = IDLE_RPM + (CHOKED_IDLE_RPM - IDLE_RPM) * choke / 100
	if wheels then
		return math.max(idle, wheels)
	end
	return idle + (REV_LIMIT - idle) * throttle
end

--[[
	How unevenly the engine runs, in rpm either way: a little while it is cold,
	more with the choke wrong, and most while it splutters before a stall.
]]
function Module.unevenness(state: ColdStart.State, arrow: ColdStart.ChokeArrow): number
	if state.LeanTime > 0 then
		return SPLUTTER_WOBBLE
	end
	local smooth = Module.SmoothTemperature
	local cold = math.clamp((smooth - state.Temperature) / smooth, 0, 1)
	return COLD_WOBBLE * cold + if arrow == "OK" then 0 else CHOKE_WOBBLE * cold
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
	dt: number,
	wheels: number?
): number
	if state.Phase == "Cranking" then
		return CRANK_RPM * readings.CrankSpeed
	end
	local target, rate = 0, STOPPING
	if state.Phase == "Running" then
		target = Module.steady(state.Choke, throttle, wheels)
			+ FLARE_RPM * math.exp(-state.RunTime / FLARE_SECONDS)
			+ wobble * Module.unevenness(state, readings.ChokeArrow)
		if wheels then
			rate = WITH_WHEELS
		else
			rate = if target > rpm then RISE else FALL
		end
	end
	return math.max(target + (rpm - target) * math.exp(-rate * dt), 0)
end

return Module
