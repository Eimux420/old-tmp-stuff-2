--!strict

const exhaustiveMatch = require("@game/ServerScriptService/Modules/Utilities/exhaustiveMatch")

-- °C a second while the engine runs, and the warmest it gets.
const WARM_UP = 0.5
const WARMEST = 85
-- With the engine off, half the gap to the air temperature goes in every
-- in-game hour, which is 75 real seconds by day.
const HALF_GAP_SECONDS = 75

-- The start power that turns the engine at full speed, and the least that
-- turns it at all.
const FULL_SPEED_POWER = 40
const LEAST_POWER = 10
-- A crank of 0.4 can just fire. The allowance covers what many small time
-- steps lose in rounding.
const SLOWEST_FIRING = 0.4 - 1e-6

-- Battery charge, in % a second.
const CRANK_DRAIN = 2
const IDLE_CHARGING = 2 / 60
const FAST_CHARGING = 5 / 60
const FAST_RPM = 2000
const LEAST_RUNNING_CHARGE = 5
-- Seconds without a crank before the battery gets charge back, and the most
-- it gets.
const REST_SECONDS = 10
const REST_GIVES = 2

-- The chance a second to catch when everything is right.
const CATCH_RATE = 0.45
const ROLL_SECONDS = 0.5
const ROUNDING = 1e-9

-- How far from the choke needed still counts as right.
const CHOKE_MARGIN = 15
const FLOODED = 100
const HALF_DRY = 50
-- Wetness a second: what dries by itself, and what cranking with the choke in
-- and full throttle blows out.
const DRYING = 3
const CLEARING = 10
-- A thumb on a pedal seldom reaches exactly 1.
const FULL_THROTTLE = 0.9

-- In its first seconds the engine stalls with the choke this far below what
-- it needs. It splutters for a second first, so the driver can still save it.
const STALL_MARGIN = 40
const STALL_WINDOW = 20
const STALL_SECONDS = 1
-- Black smoke comes with the choke this far out for this long, or while spare
-- petrol from the start burns off.
const SMOKE_MARGIN = 30
const SMOKE_SECONDS = 60
const SMOKE_WETNESS = 10
-- White steam comes for the first minute in cold air.
const STEAM_SECONDS = 60
const STEAM_AIR = 5
-- Choke a second.
const HELPER_SPEED = 10

const FIRST_LEAST_CHARGE = 50
const LAST_FIRST_TRY = 3

export type Oil = "Winter" | "Summer"

--[[
	Clicking: Start is held, but the battery is too weak to turn the engine.
	Stalled: the engine stopped by itself and nobody has cranked it since.
]]
export type Phase = "Off" | "Clicking" | "Cranking" | "Running" | "Stalled"

--[[
	Green: the battery is strong and the engine can fire. Yellow: it is weak,
	but the engine can still fire. Red: too slow to fire, or it only clicks.
]]
export type BatteryLight = "Green" | "Yellow" | "Red"
export type ChokeHint = "More" | "Less" | "OK"
export type FuelLight = "Dry" | "Wet" | "Flooded"
export type Smoke = "None" | "White" | "Black"

export type Setup = {
	Air: number,
	Oil: Oil,
	-- Multiplies the chance to catch: 1 in clear weather, less in a storm.
	Weather: number,
	-- The driving assist that pushes the choke in as the engine warms.
	HasChokeHelper: boolean,
	-- Seconds of cranking before the engine may catch. A lucky roll before
	-- that waits for it, so the odds stay the same and the driver always hears
	-- the engine turn over.
	SoonestCatch: number,
}

export type Input = {
	IsStartHeld: boolean,
	-- 0 to 1.
	Throttle: number,
	-- How fast a running engine turns, which decides how fast it charges.
	Rpm: number,
}

-- Says whether something with this chance, from 0 to 1, happens.
export type Roll = (chance: number) -> boolean

-- What the dashboard and the sounds need of the state.
export type Vitals = {
	-- The engine and its battery share one temperature.
	Temperature: number,
	Charge: number,
	Choke: number,
	-- Petrol on the spark plugs. At 100 they are flooded, until they are half
	-- dry again.
	Wetness: number,
	IsFlooded: boolean,
}

export type State = {
	Phase: Phase,
	Temperature: number,
	Charge: number,
	Choke: number,
	Wetness: number,
	IsFlooded: boolean,
	-- The try, from 1 to 3, of the first cold start. 0 for every later one.
	FirstTry: number,
	-- Start springs back when the engine catches, and does nothing more until
	-- the driver lets go of it.
	IsStartSpent: boolean,
	-- Seconds since the last roll, the crank speed at that time, and the rolls
	-- in this crank.
	RollTime: number,
	RollSpeed: number,
	Rolls: number,
	-- A roll has come up, and the engine waits for SoonestCatch to catch.
	IsCatching: boolean,
	-- How often the engine has fired without catching. It only does so with the
	-- choke close to right, so a cough tells the driver to keep going.
	Coughs: number,
	-- Seconds since the last crank, and the charge taken since the last rest.
	RestTime: number,
	Drained: number,
	-- Seconds since the engine caught, and how long the choke has now been
	-- too far in or too far out for it.
	RunTime: number,
	LeanTime: number,
	RichTime: number,
}

export type Readings = {
	-- False when the starter only clicks.
	CanTurn: boolean,
	-- 0 to 1. Below 0.4 the engine turns but never fires.
	CrankSpeed: number,
	-- For each second of cranking, 0 to 1.
	CatchChance: number,
	BatteryLight: BatteryLight,
	ChokeHint: ChokeHint,
	FuelLight: FuelLight,
}

--[[
	The rules for starting a cold engine and keeping it alive for its first
	minutes: what the cold does to the battery and the oil, how far out the
	choke has to be, the chance to catch, and flooding. The caller brings the
	dice, so the server rolls for real and a spec can read every chance.

	Temperatures are in °C. Charge, choke and wetness run from 0 to 100.
]]
local Module = {}

local function startPower(state: Vitals): number
	return state.Charge * math.clamp(0.8 + 0.015 * state.Temperature, 0.2, 1)
end

-- Oil thickens in the cold, and summer oil far more than winter oil.
local function oilFactor(oil: Oil, temperature: number): number
	if oil == "Winter" then
		return math.clamp(1 + 0.005 * temperature, 0.75, 1)
	elseif oil == "Summer" then
		return math.clamp(1 + 0.025 * temperature, 0.2, 1)
	else
		return exhaustiveMatch(oil)
	end
end

local function crankSpeed(state: Vitals, oil: Oil): number
	return math.min(1, startPower(state) / FULL_SPEED_POWER) * oilFactor(oil, state.Temperature)
end

-- How far out the choke is past what the engine needs, below 0 when it is
-- too far in. The need runs from 0 at 20 °C to 100 at -30 °C.
local function chokeError(state: Vitals): number
	return state.Choke - math.clamp(2 * (20 - state.Temperature), 0, 100)
end

local function mixtureFactor(state: Vitals): number
	local size = math.abs(chokeError(state))
	if size <= CHOKE_MARGIN then
		return 1
	elseif size <= 30 then
		return 0.6
	elseif size <= 45 then
		return 0.2
	else
		return 0.05
	end
end

local function catchChance(state: Vitals, weather: number, speed: number): number
	if state.IsFlooded or speed < SLOWEST_FIRING then
		return 0
	end
	return CATCH_RATE * mixtureFactor(state) * speed * weather
end

local function setWetness(state: State, wetness: number)
	state.Wetness = math.clamp(wetness, 0, FLOODED)
	if state.Wetness >= FLOODED then
		state.IsFlooded = true
	elseif state.Wetness < HALF_DRY then
		state.IsFlooded = false
	end
end

--[[
	The first cold start works within three tries, whatever the player
	does on the third: 2 seconds with the choke at least half out, then 1.5
	seconds with some choke, then 1 second.
]]
local function catchesOnFirstTry(state: State): boolean
	if state.FirstTry == 1 then
		return state.Rolls >= 4 and state.Choke >= 50
	elseif state.FirstTry == 2 then
		return state.Rolls >= 3 and state.Choke > 20
	else
		return state.Rolls >= 2
	end
end

local function catches(state: State, setup: Setup, roll: Roll): boolean
	if state.FirstTry > 0 then
		return catchesOnFirstTry(state)
	end
	return roll(ROLL_SECONDS * catchChance(state, setup.Weather, state.RollSpeed))
end

local function coughs(state: State, setup: Setup): boolean
	return catchChance(state, setup.Weather, state.RollSpeed) > 0
		and math.abs(chokeError(state)) <= CHOKE_MARGIN
end

local function drain(state: State, amount: number)
	local least = if state.FirstTry > 0 then FIRST_LEAST_CHARGE else 0
	local charge = math.max(state.Charge - amount, least)
	state.Drained += math.max(state.Charge - charge, 0)
	state.Charge = charge
end

local function crank(state: State, input: Input, setup: Setup, dt: number, roll: Roll)
	state.RestTime = 0
	if state.FirstTry > 0 then
		state.Charge = math.max(state.Charge, FIRST_LEAST_CHARGE)
	end
	if startPower(state) < LEAST_POWER then
		state.Phase = "Clicking"
		state.RollTime = 0
		return
	end
	if state.Phase ~= "Cranking" then
		state.Phase = "Cranking"
		state.Rolls = 0
		state.IsCatching = false
		state.RollSpeed = crankSpeed(state, setup.Oil)
	end

	drain(state, CRANK_DRAIN * dt)
	local tooFarOut = chokeError(state)
	if tooFarOut > CHOKE_MARGIN and state.FirstTry == 0 then
		setWetness(state, state.Wetness + tooFarOut / 5 * dt)
	elseif state.Choke <= 0 and input.Throttle >= FULL_THROTTLE then
		setWetness(state, state.Wetness - CLEARING * dt)
	end

	state.RollTime += dt
	if state.RollTime < ROLL_SECONDS - ROUNDING then
		return
	end
	state.RollTime = 0
	state.Rolls += 1
	state.IsCatching = state.IsCatching or catches(state, setup, roll)
	if state.IsCatching and state.Rolls * ROLL_SECONDS >= setup.SoonestCatch - ROUNDING then
		state.Phase = "Running"
		state.IsStartSpent = true
		state.RunTime = 0
		state.LeanTime = 0
		state.RichTime = 0
		return
	end
	if coughs(state, setup) then
		state.Coughs += 1
	end
	state.RollSpeed = crankSpeed(state, setup.Oil)
end

local function rest(state: State, setup: Setup, dt: number)
	if state.Phase == "Cranking" and state.FirstTry > 0 then
		state.FirstTry = math.min(state.FirstTry + 1, LAST_FIRST_TRY)
	end
	if state.Phase ~= "Stalled" then
		state.Phase = "Off"
	end
	state.RollTime = 0
	state.Temperature = setup.Air + (state.Temperature - setup.Air) * 0.5 ^ (dt / HALF_GAP_SECONDS)
	setWetness(state, state.Wetness - DRYING * dt)
	state.RestTime += dt
	if state.RestTime >= REST_SECONDS then
		-- Never more than the cranks took, or short presses would charge the
		-- battery for free.
		state.Charge = math.min(state.Charge + math.min(state.Drained, REST_GIVES), 100)
		state.Drained = 0
	end
end

local function stop(state: State, phase: "Off" | "Stalled")
	state.Phase = phase
	state.FirstTry = 0
	state.RestTime = 0
end

local function run(state: State, input: Input, setup: Setup, dt: number)
	state.RunTime += dt
	state.Temperature = math.min(state.Temperature + WARM_UP * dt, WARMEST)
	setWetness(state, state.Wetness - DRYING * dt)
	local charging = if input.Rpm > FAST_RPM then FAST_CHARGING else IDLE_CHARGING
	state.Charge = math.min(state.Charge + charging * dt, 100)

	local tooFarOut = chokeError(state)
	if setup.HasChokeHelper and tooFarOut > 0 then
		state.Choke -= math.min(tooFarOut, HELPER_SPEED * dt)
		tooFarOut = chokeError(state)
	end
	-- The third try of the first cold start can catch with the choke right in, and
	-- that engine has to keep running.
	local canStall = state.RunTime <= STALL_WINDOW and state.FirstTry == 0
	state.LeanTime = if canStall and tooFarOut < -STALL_MARGIN then state.LeanTime + dt else 0
	state.RichTime = if tooFarOut > SMOKE_MARGIN then state.RichTime + dt else 0
	if state.LeanTime >= STALL_SECONDS or state.Charge < LEAST_RUNNING_CHARGE then
		stop(state, "Stalled")
	end
end

local function batteryLight(power: number, speed: number): BatteryLight
	if power < LEAST_POWER or speed < SLOWEST_FIRING then
		return "Red"
	elseif power < FULL_SPEED_POWER then
		return "Yellow"
	else
		return "Green"
	end
end

local function chokeHint(tooFarOut: number): ChokeHint
	if tooFarOut > CHOKE_MARGIN then
		return "Less"
	elseif tooFarOut < -CHOKE_MARGIN then
		return "More"
	else
		return "OK"
	end
end

local function fuelLight(state: Vitals): FuelLight
	if state.IsFlooded then
		return "Flooded"
	elseif state.Wetness >= HALF_DRY then
		return "Wet"
	else
		return "Dry"
	end
end

--[[
	An engine that stands still, with its battery at the same temperature.
	IsFirstColdStart gives it the three easy tries of a crew's first start.
]]
function Module.new(
	temperature: number,
	charge: number,
	options: { Choke: number?, IsFirstColdStart: boolean? }?
): State
	local isFirstColdStart = options ~= nil and options.IsFirstColdStart == true
	return {
		Phase = "Off",
		Temperature = temperature,
		Charge = charge,
		Choke = if options then options.Choke or 0 else 0,
		Wetness = 0,
		IsFlooded = false,
		FirstTry = if isFirstColdStart then 1 else 0,
		IsStartSpent = false,
		RollTime = 0,
		RollSpeed = 0,
		Rolls = 0,
		IsCatching = false,
		Coughs = 0,
		RestTime = 0,
		Drained = 0,
		RunTime = 0,
		LeanTime = 0,
		RichTime = 0,
	}
end

--[[
	The engine after dt more seconds of this input. The result is the same
	however the seconds are split into steps.
]]
function Module.step(state: State, input: Input, setup: Setup, dt: number, roll: Roll): State
	local new = table.clone(state)
	if not input.IsStartHeld then
		new.IsStartSpent = false
	end
	local left = dt
	while left > 0 do
		-- A slice never runs past the next roll.
		local slice = math.min(left, ROLL_SECONDS - new.RollTime)
		if new.Phase == "Running" then
			run(new, input, setup, slice)
		elseif input.IsStartHeld and not new.IsStartSpent then
			crank(new, input, setup, slice, roll)
		else
			rest(new, setup, slice)
		end
		left -= slice
	end
	return new
end

--[[
	The engine once the driver has turned the key off. An engine that isn't
	running stays as it is.
]]
function Module.switchOff(state: State): State
	if state.Phase ~= "Running" then
		return state
	end
	local new = table.clone(state)
	stop(new, "Off")
	return new
end

function Module.read(state: Vitals, oil: Oil, weather: number): Readings
	local power = startPower(state)
	local speed = crankSpeed(state, oil)
	return {
		CanTurn = power >= LEAST_POWER,
		CrankSpeed = speed,
		CatchChance = catchChance(state, weather, speed),
		BatteryLight = batteryLight(power, speed),
		ChokeHint = chokeHint(chokeError(state)),
		FuelLight = fuelLight(state),
	}
end

function Module.smoke(state: State, air: number): Smoke
	if state.Phase ~= "Running" then
		return "None"
	elseif state.RichTime > SMOKE_SECONDS or state.Wetness > SMOKE_WETNESS then
		return "Black"
	elseif state.RunTime <= STEAM_SECONDS and air < STEAM_AIR then
		return "White"
	else
		return "None"
	end
end

return Module
