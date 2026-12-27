--!strict

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

const FuelRules = require("./FuelRules")

-- Seconds the server gets to agree that the engine runs, or has stopped. Longer
-- than a slow phone's round trip.
const PATIENCE = 1.5
-- Seconds after a crank before the server's battery and petrol replace the
-- twin's: by then its last values have arrived.
const CALM_SECONDS = 1
-- The driver's own hand on the choke wins, so only a big gap that stays after
-- the hand is gone is put right.
const CHOKE_GAP = 5

export type Twin = {
	State: ColdStart.State,
	-- Seconds since the last crank, and since the driver last moved the choke.
	CalmTime: number,
	ChokeTime: number,
	-- How long the twin and the server have not agreed on whether it runs.
	ApartTime: number,
	-- The driver has let go of a start that failed, but the server's engine
	-- caught. It has to be switched off, or it would start by itself.
	HasToStop: boolean,
}

--[[
	The driver's own copy of the engine. It runs the server's rules with the
	server's dice, so Start is heard at once and not a round trip later. The
	server keeps the last word: when the two disagree for too long the engine
	stalls, which reads as a start that failed.
]]
local Module = {}

function Module.new(server: ColdStart.State): Twin
	return {
		State = table.clone(server),
		CalmTime = CALM_SECONDS,
		ChokeTime = CALM_SECONDS,
		ApartTime = 0,
		HasToStop = false,
	}
end

local function isRunning(state: ColdStart.State): boolean
	return state.Phase == "Running"
end

--[[
	The twin after the driver has set the choke by hand.
]]
function Module.setChoke(twin: Twin, choke: number): Twin
	local new = table.clone(twin)
	new.State = table.clone(twin.State)
	new.State.Choke = choke
	new.ChokeTime = 0
	return new
end

--[[
	The twin after the driver has switched the engine off.
]]
function Module.switchOff(twin: Twin): Twin
	local new = table.clone(twin)
	new.State = ColdStart.switchOff(twin.State)
	return new
end

local function takeSlowValues(state: ColdStart.State, server: ColdStart.State)
	state.Temperature = server.Temperature
	state.Charge = server.Charge
	state.Wetness = server.Wetness
	state.IsFlooded = server.IsFlooded
	state.FirstTry = server.FirstTry
end

--[[
	Whether the last crank is long enough ago for the server's last word on it
	to have arrived.
]]
function Module.isCalm(twin: Twin): boolean
	return twin.CalmTime >= CALM_SECONDS
end

--[[
	The twin after dt more seconds. server is the newest state that has arrived
	from the server, and fuel the litres in the tank there.
]]
function Module.step(
	twin: Twin,
	server: ColdStart.State,
	fuel: number,
	input: ColdStart.Input,
	setup: ColdStart.Setup,
	dt: number,
	roll: ColdStart.Roll
): Twin
	local state = FuelRules.step(fuel, twin.State, input, setup, dt, roll)
	local isApart = isRunning(state) ~= isRunning(server)
	local isCalm = not input.IsStartHeld and not isApart
	local new: Twin = {
		State = state,
		CalmTime = if isCalm then twin.CalmTime + dt else 0,
		ChokeTime = twin.ChokeTime + dt,
		ApartTime = if isApart then twin.ApartTime + dt else 0,
		HasToStop = false,
	}
	local isServerRunning = isRunning(server)
	if new.ApartTime > PATIENCE and isServerRunning and not input.IsStartHeld then
		new.ApartTime = 0
		new.HasToStop = true
	elseif new.ApartTime > PATIENCE then
		local choke = state.Choke
		new = Module.new(server)
		new.State.Choke = choke
		new.State.Phase = if isServerRunning then "Running" else "Stalled"
		-- Start stays spent until the driver lets go, as after any catch.
		new.State.IsStartSpent = input.IsStartHeld
	elseif Module.isCalm(new) then
		takeSlowValues(state, server)
	end
	if new.ChokeTime >= CALM_SECONDS and math.abs(state.Choke - server.Choke) > CHOKE_GAP then
		new.State.Choke = server.Choke
	end
	return new
end

return Module
