--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

-- Litres that a running engine burns in a minute, and on top of that for every
-- kilometre (file 01, section 13).
const LITRES_A_MINUTE = 0.12
const LITRES_A_KM = 1.1

--[[
	The petrol in the van's tank, in litres: how fast its engine burns it, what an
	engine does without any, and what more of it costs.
]]
local Module = {}

-- A full tank, what a new van has in it, and from where on down its lamp is lit
Module.Tank = 50
Module.New = 25
Module.Low = 6
-- What takes fewer litres than this is full.
Module.Least = 0.5

--[[
	What is left after the engine has run for so many seconds and driven so many
	metres.
]]
function Module.burn(fuel: number, metres: number, seconds: number): number
	local burnt = LITRES_A_MINUTE * seconds / 60 + LITRES_A_KM * metres / 1000
	return math.max(fuel - burnt, 0)
end

-- What so many litres cost, in whole dalers. price is for one of them.
function Module.cost(litres: number, price: number): number
	return math.max(math.round(price * litres), 1)
end

-- An amount of petrol as players read it, such as "16.5 L".
function Module.words(litres: number): string
	return string.format("%g L", math.round(10 * litres) / 10)
end

--[[
	ColdStart.step for an engine with this much petrol. Without any it stalls, and
	it never catches however long somebody cranks it.
]]
function Module.step(
	fuel: number,
	state: ColdStart.State,
	input: ColdStart.Input,
	setup: ColdStart.Setup,
	dt: number,
	roll: ColdStart.Roll
): ColdStart.State
	if fuel > 0 then
		return ColdStart.step(state, input, setup, dt, roll)
	end
	local dry = table.clone(ColdStart.switchOff(state))
	if state.Phase == "Running" then
		dry.Phase = "Stalled"
	end
	-- These two would catch whatever the chance is.
	dry.FirstTry = 0
	dry.IsCatching = false
	local hopeless = table.clone(setup)
	hopeless.Weather = 0
	local new = ColdStart.step(dry, input, hopeless, dt, roll)
	-- No petrol gets to the spark plugs either.
	new.Wetness = math.min(new.Wetness, state.Wetness)
	new.IsFlooded = new.IsFlooded and state.IsFlooded
	return new
end

return Module
