--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")

type State = ColdStart.State

const HOLD: ColdStart.Input = { IsStartHeld = true, Throttle = 0, Rpm = 0 }
const HOLD_FULL_THROTTLE: ColdStart.Input = { IsStartHeld = true, Throttle = 1, Rpm = 0 }
const LET_GO: ColdStart.Input = { IsStartHeld = false, Throttle = 0, Rpm = 850 }
const REVVING: ColdStart.Input = { IsStartHeld = false, Throttle = 1, Rpm = 2100 }

local function setupAt(air: number, oil: ColdStart.Oil?, weather: number?): ColdStart.Setup
	return {
		Air = air,
		Oil = oil or "Winter",
		Weather = weather or 1,
		HasChokeHelper = false,
		SoonestCatch = 0,
	}
end

local function never(_chance: number): boolean
	return false
end

-- Dice that catch as soon as catching is possible.
local function lucky(chance: number): boolean
	return chance > 0
end

local function engineAt(temperature: number, charge: number, choke: number): State
	return ColdStart.new(temperature, charge, { Choke = choke })
end

-- The choke that is exactly right for an engine this cold.
local function rightChoke(temperature: number): number
	return math.clamp((20 - temperature) * 2, 0, 100)
end

-- The chance, in whole %, to start within one crank of 15 seconds, read from
-- the chance of every roll.
local function chanceToStart(
	temperature: number,
	charge: number,
	oil: ColdStart.Oil,
	weather: number,
	timeStep: number
): number
	local missed = 1
	local state = engineAt(temperature, charge, rightChoke(temperature))
	for _ = 1, math.round(15 / timeStep) do
		state = ColdStart.step(
			state,
			HOLD,
			setupAt(temperature, oil, weather),
			timeStep,
			function(chance: number)
				missed *= 1 - chance
				return false
			end
		)
	end
	return math.round(100 * (1 - missed))
end

-- An engine at this temperature that has just caught, with the choke right.
local function runningAt(temperature: number, setup: ColdStart.Setup): State
	local state = engineAt(temperature, 100, rightChoke(temperature))
	return ColdStart.step(state, HOLD, setup, 0.5, lucky)
end

describe("ColdStart", function()
	describe("the chance to start in one crank", function()
		it.each({
			{ 0, 100, 100, 100 },
			{ 0, 75, 100, 100 },
			{ 0, 50, 99, 99 },
			{ 0, 30, 73, 73 },
			{ -10, 100, 100, 100 },
			{ -10, 75, 100, 99 },
			{ -10, 50, 97, 89 },
			{ -10, 30, 40, 0 },
			{ -20, 100, 100, 97 },
			{ -20, 75, 99, 71 },
			{ -20, 50, 82, 0 },
			{ -20, 30, 0, 0 },
			{ -30, 100, 99, 0 },
			{ -30, 75, 92, 0 },
			{ -30, 50, 0, 0 },
			{ -30, 30, 0, 0 },
			{ -35, 100, 97, 0 },
			{ -35, 75, 39, 0 },
			{ -35, 50, 0, 0 },
			{ -35, 30, 0, 0 },
		})(
			"at %d degrees with %d%% charge is %d%% on winter oil and %d%% on summer oil",
			function(temperature: number, charge: number, winter: number, summer: number)
				expect(chanceToStart(temperature, charge, "Winter", 1, 0.1)).toBe(winter)
				expect(chanceToStart(temperature, charge, "Summer", 1, 0.1)).toBe(summer)
			end
		)

		it.each({
			{ Sky = "clear", Air = -28, Weather = 1, Chances = { 99, 96, 17 } },
			{ Sky = "cloudy", Air = -17, Weather = 1, Chances = { 100, 100, 89 } },
			{ Sky = "snowfall", Air = -15, Weather = 1, Chances = { 100, 100, 92 } },
			{ Sky = "blizzard", Air = -22, Weather = 0.6, Chances = { 97, 93, 54 } },
			{ Sky = "mild", Air = -6, Weather = 1.2, Chances = { 100, 100, 99 } },
			{ Sky = "cold snap", Air = -35, Weather = 0.7, Chances = { 91, 29, 0 } },
		})("follows the weather: $Sky", function(row)
			local chances = {}
			for _, charge in { 100, 75, 50 } do
				table.insert(chances, chanceToStart(row.Air, charge, "Winter", row.Weather, 0.1))
			end
			expect(chances).toEqual(row.Chances)
		end)

		it("does not depend on how the seconds are split into steps", function()
			local oneStep = chanceToStart(-20, 50, "Winter", 1, 15)
			local frames = chanceToStart(-20, 50, "Winter", 1, 1 / 60)
			expect(oneStep).toBe(82)
			expect(frames).toBe(82)
		end)
	end)

	it("cranks at 0.9 and catches 0.4 times a second at -20 with a full battery", function()
		local readings = ColdStart.read(engineAt(-20, 100, 80), "Winter", 1)
		expect(readings.CanTurn).toBe(true)
		expect(readings.CrankSpeed).toBeCloseTo(0.9)
		expect(readings.CatchChance).toBeCloseTo(0.405)
	end)

	it("stops being able to fire after about 7 seconds with a half-charged battery", function()
		local lastChance = 0
		local time = 0
		local state = engineAt(-20, 50, 80)
		for _ = 1, 30 do
			time += 0.5
			state = ColdStart.step(state, HOLD, setupAt(-20), 0.5, function(chance: number)
				if chance > 0 then
					lastChance = time
				end
				return false
			end)
		end
		expect(lastChance).toBe(7.5)
		expect(state.Phase).toBe("Cranking")
	end)

	it("wants the choke within 15 of twice the degrees below 20", function()
		local chances = {}
		for _, choke in { 65, 64, 50, 49, 35, 34, 0 } do
			local readings = ColdStart.read(engineAt(-20, 100, choke), "Winter", 1)
			table.insert(chances, math.round(100 * readings.CatchChance / 0.405))
		end
		expect(chances).toEqual({ 100, 60, 60, 20, 20, 5, 5 })
	end)

	describe("with a second to turn over first", function()
		local function patientSetup(): ColdStart.Setup
			local setup = setupAt(-20)
			setup.SoonestCatch = 1
			return setup
		end

		it("holds an early catch back until then, and rolls no more dice", function()
			local rolls = 0
			local function first(_chance: number): boolean
				rolls += 1
				return true
			end
			local setup = patientSetup()
			local early = ColdStart.step(engineAt(-20, 100, 80), HOLD, setup, 0.9, first)
			local caught = ColdStart.step(early, HOLD, setup, 0.1, first)
			expect(early.Phase).toBe("Cranking")
			expect(caught.Phase).toBe("Running")
			expect(rolls).toBe(1)
		end)

		it("forgets a catch the driver did not wait for", function()
			local setup = patientSetup()
			local early = ColdStart.step(engineAt(-20, 100, 80), HOLD, setup, 0.6, lucky)
			local letGo = ColdStart.step(early, LET_GO, setup, 0.1, never)
			expect(ColdStart.step(letGo, HOLD, setup, 5, never).Phase).toBe("Cranking")
		end)
	end)

	describe("a cough", function()
		local function coughsIn(state: State, seconds: number): number
			return ColdStart.step(state, HOLD, setupAt(state.Temperature), seconds, never).Coughs
		end

		it("comes with every roll that misses while the choke is close to right", function()
			expect(coughsIn(engineAt(-20, 100, 65), 3)).toBe(6)
			expect(coughsIn(engineAt(-20, 100, 64), 3)).toBe(0)
			expect(coughsIn(engineAt(-20, 100, 96), 3)).toBe(0)
		end)

		it("never comes from a flooded engine, or from one that turns too slowly", function()
			local flooded = engineAt(0, 100, 40)
			flooded.Wetness = 100
			flooded.IsFlooded = true
			expect(coughsIn(flooded, 3)).toBe(0)
			expect(coughsIn(engineAt(-20, 30, 80), 3)).toBe(0)
		end)
	end)

	describe("the battery", function()
		it("only clicks, and loses nothing, when it is too weak to turn the engine", function()
			local state = ColdStart.step(engineAt(-20, 19, 80), HOLD, setupAt(-20), 5, lucky)
			expect(state.Phase).toBe("Clicking")
			expect(state.Charge).toBe(19)
		end)

		it("loses 2% a second of cranking and gets 2% back after a 10 second rest", function()
			local cranked = ColdStart.step(engineAt(0, 100, 40), HOLD, setupAt(0), 5, never)
			local early = ColdStart.step(cranked, LET_GO, setupAt(0), 9.5, never)
			local rested = ColdStart.step(early, LET_GO, setupAt(0), 0.5, never)
			local muchLater = ColdStart.step(rested, LET_GO, setupAt(0), 60, never)
			expect(cranked.Charge).toBeCloseTo(90)
			expect(early.Charge).toBeCloseTo(90)
			expect(rested.Charge).toBeCloseTo(92)
			expect(muchLater.Charge).toBeCloseTo(92)
		end)

		it("recovers the same way after an engine that caught and stalled", function()
			local setup = setupAt(-20)
			local cranked = ColdStart.step(engineAt(-20, 100, 30), HOLD, setup, 3, never)
			local caught = ColdStart.step(cranked, HOLD, setup, 0.5, lucky)
			local stalled = ColdStart.step(caught, LET_GO, setup, 1.1, never)
			local rested = ColdStart.step(stalled, LET_GO, setup, 10, never)
			expect(stalled.Phase).toBe("Stalled")
			expect(rested.Charge - stalled.Charge).toBeCloseTo(2)
		end)

		it("never gets back more than a short crank took", function()
			local tapped = ColdStart.step(engineAt(0, 60, 40), HOLD, setupAt(0), 0.1, never)
			local rested = ColdStart.step(tapped, LET_GO, setupAt(0), 30, never)
			expect(rested.Charge).toBeCloseTo(60)
		end)

		it("charges by 2% a minute at idle and 5% with the engine revving", function()
			local setup = setupAt(-20)
			setup.HasChokeHelper = true
			local caught = runningAt(-20, setup)
			caught.Charge = 50
			local idled = ColdStart.step(caught, LET_GO, setup, 60, never)
			local revved = ColdStart.step(caught, REVVING, setup, 60, never)
			expect(idled.Charge).toBeCloseTo(52)
			expect(revved.Charge).toBeCloseTo(55)
		end)

		it("lets a running engine die below 5%", function()
			local caught = runningAt(0, setupAt(0))
			caught.Charge = 4
			expect(ColdStart.step(caught, LET_GO, setupAt(0), 0.1, never).Phase).toBe("Stalled")
		end)
	end)

	describe("flooding", function()
		-- At 0 degrees a choke of 100 is 60 too far out, so wetness rises by
		-- 12 a second.
		local function floodedEngine(): State
			return ColdStart.step(engineAt(0, 100, 100), HOLD, setupAt(0), 9, never)
		end

		it("comes from cranking with too much choke, and stops the engine catching", function()
			local wet = ColdStart.step(engineAt(0, 100, 100), HOLD, setupAt(0), 8, never)
			local flooded = ColdStart.step(wet, HOLD, setupAt(0), 1, never)
			local cranked = ColdStart.step(flooded, HOLD, setupAt(0), 10, lucky)
			expect(wet.Wetness).toBeCloseTo(96)
			expect(wet.IsFlooded).toBe(false)
			expect(flooded.IsFlooded).toBe(true)
			expect(cranked.Phase).toBe("Cranking")
		end)

		it("never comes from a choke within 15 of what the engine needs", function()
			local state = ColdStart.step(engineAt(0, 100, 55), HOLD, setupAt(0), 30, never)
			expect(state.Wetness).toBe(0)
		end)

		it("dries by itself in about 17 seconds", function()
			local stillWet = ColdStart.step(floodedEngine(), LET_GO, setupAt(0), 16, never)
			local dried = ColdStart.step(stillWet, LET_GO, setupAt(0), 1, never)
			expect(stillWet.IsFlooded).toBe(true)
			expect(dried.IsFlooded).toBe(false)
		end)

		it("clears in about 5 seconds of cranking with the choke in and full throttle", function()
			local flooded = floodedEngine()
			flooded.Choke = 0
			local withoutThrottle = ColdStart.step(flooded, HOLD, setupAt(0), 6, never)
			local cleared = ColdStart.step(flooded, HOLD_FULL_THROTTLE, setupAt(0), 6, never)
			expect(withoutThrottle.IsFlooded).toBe(true)
			expect(cleared.IsFlooded).toBe(false)
		end)
	end)

	describe("after it catches", function()
		it("lets Start spring back until the driver lets go of it", function()
			local caught = runningAt(-20, setupAt(-20))
			caught.Choke = 0
			local stalled = ColdStart.step(caught, HOLD, setupAt(-20), 5, never)
			local letGo = ColdStart.step(stalled, LET_GO, setupAt(-20), 0.1, never)
			local cranked = ColdStart.step(letGo, HOLD, setupAt(-20), 0.1, never)
			expect(caught.Phase).toBe("Running")
			expect(stalled.Phase).toBe("Stalled")
			expect(cranked.Phase).toBe("Cranking")
		end)

		it("splutters for a second and stalls when the choke goes in too soon", function()
			local caught = runningAt(-20, setupAt(-20))
			caught.Choke = 30
			local spluttering = ColdStart.step(caught, LET_GO, setupAt(-20), 0.9, never)
			local stalled = ColdStart.step(spluttering, LET_GO, setupAt(-20), 0.2, never)
			spluttering.Choke = 80
			local saved = ColdStart.step(spluttering, LET_GO, setupAt(-20), 5, never)
			expect(spluttering.Phase).toBe("Running")
			expect(stalled.Phase).toBe("Stalled")
			expect(saved.Phase).toBe("Running")
		end)

		it("no longer stalls from too little choke after 20 seconds", function()
			local warmer =
				ColdStart.step(runningAt(-20, setupAt(-20)), LET_GO, setupAt(-20), 21, never)
			warmer.Choke = 0
			expect(ColdStart.step(warmer, LET_GO, setupAt(-20), 30, never).Phase).toBe("Running")
		end)

		it("warms by half a degree a second to 85, then cools towards the air", function()
			local setup = setupAt(-20)
			local caught = runningAt(-20, setup)
			local minute = ColdStart.step(caught, LET_GO, setup, 60, never)
			local hot = ColdStart.step(caught, LET_GO, setup, 300, never)
			local anHourOff = ColdStart.step(ColdStart.switchOff(hot), LET_GO, setup, 75, never)
			expect(minute.Temperature).toBeCloseTo(10)
			expect(hot.Temperature).toBe(85)
			expect(anHourOff.Phase).toBe("Off")
			expect(anHourOff.Temperature).toBeCloseTo(32.5)
		end)

		it("has a helper that pushes the choke in as the engine warms", function()
			local setup = setupAt(-20)
			setup.HasChokeHelper = true
			local caught = runningAt(-20, setup)
			local warmer = ColdStart.step(caught, LET_GO, setup, 60, never)
			local warm = ColdStart.step(caught, LET_GO, setup, 120, never)
			expect(caught.Choke).toBe(80)
			expect(warmer.Choke).toBeCloseTo(20, 0)
			expect(warm.Choke).toBe(0)
		end)

		it("steams for a minute, and smokes black with the choke left out", function()
			local setup = setupAt(0)
			local caught = runningAt(0, setup)
			caught.Choke = 100
			local soon = ColdStart.step(caught, LET_GO, setup, 30, never)
			local later = ColdStart.step(caught, LET_GO, setup, 62, never)
			expect(ColdStart.smoke(soon, 0)).toBe("White")
			expect(ColdStart.smoke(later, 0)).toBe("Black")
			expect(ColdStart.smoke(ColdStart.switchOff(later), 0)).toBe("None")
		end)
	end)

	describe("the first cold start", function()
		local function firstColdStart(choke: number): State
			return ColdStart.new(-20, 60, { Choke = choke, IsFirstColdStart = true })
		end

		-- Cranks for this long, then lets go.
		local function try(state: State, seconds: number): State
			local cranked = ColdStart.step(state, HOLD, setupAt(-20), seconds, never)
			return ColdStart.step(cranked, LET_GO, setupAt(-20), 0.1, never)
		end

		it("catches on try 1 after 2 seconds with the choke at least half out", function()
			local state = firstColdStart(50)
			expect(ColdStart.step(state, HOLD, setupAt(-20), 1.9, never).Phase).toBe("Cranking")
			expect(ColdStart.step(state, HOLD, setupAt(-20), 2, never).Phase).toBe("Running")
		end)

		it("catches on try 2 with only some choke", function()
			local second = try(firstColdStart(21), 3)
			expect(second.FirstTry).toBe(2)
			expect(try(second, 1.5).Phase).toBe("Running")
		end)

		it("catches on try 3 with no choke at all, and keeps running", function()
			local third = try(try(firstColdStart(0), 3), 3)
			local caught = try(third, 1)
			expect(third.FirstTry).toBe(3)
			expect(caught.Phase).toBe("Running")
			expect(ColdStart.step(caught, LET_GO, setupAt(-20), 60, never).Phase).toBe("Running")
		end)

		it("holds the battery at 50% and never floods", function()
			-- A warm engine needs no choke, so 49 would flood it in 10 seconds.
			local warm = ColdStart.new(20, 30, { Choke = 49, IsFirstColdStart = true })
			local cranked = ColdStart.step(warm, HOLD, setupAt(20), 30, never)
			expect(cranked.Phase).toBe("Cranking")
			expect(cranked.Charge).toBe(50)
			expect(cranked.Wetness).toBe(0)
		end)

		it("goes back to the normal rules once that engine is switched off", function()
			local caught = try(firstColdStart(80), 2)
			expect(ColdStart.switchOff(caught).FirstTry).toBe(0)
		end)
	end)

	describe("the helper lights", function()
		it("colour the battery by what it can still do", function()
			-- At -20 the battery gives half its charge as start power. 40 turns
			-- the engine at full speed, and 18 is just enough to fire.
			local lights = {}
			for _, charge in { 80, 79, 36, 35 } do
				local readings = ColdStart.read(engineAt(-20, charge, 80), "Winter", 1)
				table.insert(lights, readings.BatteryLight)
			end
			expect(lights).toEqual({ "Green", "Yellow", "Yellow", "Red" })
		end)

		it("turn red when the oil is too thick to fire, however full the battery", function()
			local readings = ColdStart.read(engineAt(-26, 100, 92), "Summer", 1)
			expect(readings.CatchChance).toBe(0)
			expect(readings.BatteryLight).toBe("Red")
		end)

		it("never show yellow for a battery that only clicks", function()
			local readings = ColdStart.read(engineAt(20, 9, 0), "Winter", 1)
			expect(readings.CanTurn).toBe(false)
			expect(readings.BatteryLight).toBe("Red")
		end)

		it("say whether the engine wants more choke or less", function()
			local hints = {}
			for _, choke in { 64, 65, 95, 96 } do
				local readings = ColdStart.read(engineAt(-20, 100, choke), "Winter", 1)
				table.insert(hints, readings.ChokeHint)
			end
			expect(hints).toEqual({ "More", "OK", "OK", "Less" })
		end)

		it("warn when the plugs are wet, before they flood", function()
			local state = engineAt(0, 100, 100)
			local lights = {}
			for _ = 1, 3 do
				table.insert(lights, ColdStart.read(state, "Winter", 1).FuelLight)
				state = ColdStart.step(state, HOLD, setupAt(0), 4.5, never)
			end
			expect(lights).toEqual({ "Dry", "Wet", "Flooded" })
		end)
	end)
end)
