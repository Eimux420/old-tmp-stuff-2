--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")

const EngineClientService = require("../../SystemPackage/EngineClientService")

-- What the lines need to know of an engine.
export type Subject = {
	State: ColdStart.State,
	Setup: ColdStart.Setup,
	Readings: ColdStart.Readings,
	-- Litres of petrol in the tank
	Fuel: number,
}

const OUT_OF_PETROL = "Out of petrol. A jerrycan or your VAN post can help"
const TOO_WEAK = "Click. The battery is too weak to turn the engine"
const FLOODED = "Flooded! Push the choke in, give full gas and hold Start"
const FLOODED_ON_TOUCH = "Flooded! Choke in, hold Start and slide up onto the gas"
const TOO_SLOW = "It turns too slowly to fire in this cold"

--[[
	One line in plain words for each thing the engine does, so nothing is told
	by sound alone. isTouch is whether the driver plays with touch.
]]
local Module = {}

-- The first cold start works however slowly the engine turns.
local function isTooSlow(engine: Subject): boolean
	return engine.Readings.BatteryLight == "Red" and engine.State.FirstTry == 0
end

local function flooded(isTouch: boolean): string
	return if isTouch then FLOODED_ON_TOUCH else FLOODED
end

-- The same as Module.of, for an engine without petrol
local function whileEmpty(
	moment: EngineClientService.Moment,
	last: EngineClientService.Moment?
): string?
	if moment == "Click" then
		return TOO_WEAK
	elseif moment == "Crank" then
		return "The engine turns over, but the tank is empty"
	elseif moment == "LetGo" and last == "Click" then
		return nil
	else
		return OUT_OF_PETROL
	end
end

local function running(engine: Subject): string
	if engine.State.Choke <= 0 then
		return "The engine runs!"
	end
	return if engine.Setup.HasChokeHelper
		then "The engine runs! The choke goes in by itself as it warms up"
		else "The engine runs! Push the choke in as it warms up"
end

local function afterLettingGo(engine: Subject, isTouch: boolean): string
	local readings = engine.Readings
	if engine.State.IsFlooded then
		return flooded(isTouch)
	elseif isTooSlow(engine) then
		return TOO_SLOW
	elseif readings.ChokeArrow == "More" then
		return "No luck. Pull the choke out more"
	elseif readings.ChokeArrow == "Less" then
		return "No luck. Push the choke in a bit"
	else
		return "That was close. Try again and hold it longer"
	end
end

local function afterStalling(engine: Subject): string
	if engine.State.Charge < ColdStart.LeastRunningCharge then
		return "It stalled. The battery is empty"
	elseif engine.Readings.ChokeArrow == "More" then
		return "It stalled. Pull the choke out more"
	else
		return "It stalled. Try again"
	end
end

--[[
	The line for a driver who has just sat down. The engine may be running or
	flooded already.
]]
function Module.onSitting(engine: Subject, isTouch: boolean): string
	local arrow = engine.Readings.ChokeArrow
	if engine.Fuel <= 0 then
		return OUT_OF_PETROL
	elseif engine.State.Phase == "Running" then
		return running(engine)
	elseif engine.State.IsFlooded then
		return flooded(isTouch)
	elseif arrow == "More" then
		return "Pull the choke out, then hold Start"
	elseif arrow == "Less" then
		return "Push the choke in a bit, then hold Start"
	else
		return "Hold Start to start the engine"
	end
end

--[[
	The line for a driver who has moved the choke since the last line, or whose empty
	tank somebody has filled. It is nil while the engine turns or runs and tells its
	own story.
]]
function Module.onChange(engine: Subject, isTouch: boolean): string?
	local phase = engine.State.Phase
	if phase == "Off" or phase == "Stalled" then
		return Module.onSitting(engine, isTouch)
	end
	return nil
end

--[[
	The line for a moment, or nil when the last line still says it best. last is
	what the engine did before this.
]]
function Module.of(
	moment: EngineClientService.Moment,
	last: EngineClientService.Moment?,
	engine: Subject,
	isTouch: boolean
): string?
	if engine.Fuel <= 0 then
		return whileEmpty(moment, last)
	elseif moment == "Click" then
		return TOO_WEAK
	elseif moment == "Crank" then
		if engine.State.IsFlooded then
			return flooded(isTouch)
		end
		return if isTooSlow(engine) then TOO_SLOW else "The engine turns over"
	elseif moment == "Cough" then
		return "It coughs! Keep holding Start"
	elseif moment == "Flood" then
		return flooded(isTouch)
	elseif moment == "Clear" then
		return "The spark plugs are dry. Set the choke and hold Start"
	elseif moment == "LetGo" then
		return if last == "Click" then nil else afterLettingGo(engine, isTouch)
	elseif moment == "Catch" then
		return running(engine)
	elseif moment == "Stall" then
		return afterStalling(engine)
	elseif moment == "SwitchOff" then
		return "Engine off"
	elseif moment == "Renew" then
		return "The engine is cold again. Set the choke and hold Start"
	else
		return exhaustiveMatch(moment)
	end
end

return Module
