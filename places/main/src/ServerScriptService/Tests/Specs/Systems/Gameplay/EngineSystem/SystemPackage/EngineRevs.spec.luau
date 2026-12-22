--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const EngineRevs = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/EngineRevs"
)

type State = ColdStart.State

local function engine(phase: ColdStart.Phase, temperature: number, charge: number): State
	local state = ColdStart.new(temperature, charge, { Choke = 0 })
	state.Phase = phase
	return state
end

-- The revs after some seconds, from rpm.
local function revsAfter(state: State, rpm: number, seconds: number): number
	local readings = ColdStart.read(state, "Winter", 1)
	for _ = 1, math.round(seconds * 60) do
		state.RunTime += 1 / 60
		rpm = EngineRevs.step(rpm, state, readings, 0, 0, 1 / 60)
	end
	return rpm
end

describe("EngineRevs", function()
	it("idles faster with the choke out", function()
		expect(EngineRevs.steady(0, 0)).toBe(850)
		expect(EngineRevs.steady(100, 0)).toBe(1200)
	end)

	it("reaches the rev limit at full throttle, with the choke in or out", function()
		expect(EngineRevs.steady(0, 1)).toBe(6200)
		expect(EngineRevs.steady(100, 1)).toBe(6200)
	end)

	it("turns as fast as the wheels make it, and never slower than it idles", function()
		expect(EngineRevs.steady(0, 0.2, 3000)).toBe(3000)
		expect(EngineRevs.steady(100, 1, 400)).toBe(1200)
	end)

	it("turns over more slowly as the battery gets weak", function()
		local full = revsAfter(engine("Cranking", -20, 100), 0, 0.1)
		local weak = revsAfter(engine("Cranking", -20, 40), 0, 0.1)
		expect(full).toBeCloseTo(225)
		expect(weak).toBeCloseTo(112.5)
	end)

	it("revs up when it catches, and then settles", function()
		local state = engine("Running", 20, 100)
		local early = revsAfter(state, 200, 0.4)
		expect(early).toBeGreaterThan(1000)
		expect(revsAfter(state, early, 5)).toBeCloseTo(850, -1)
	end)

	it("stops within a few seconds of a stall", function()
		expect(revsAfter(engine("Stalled", 0, 100), 1200, 2)).toBeLessThan(5)
	end)

	it("runs evenly once it is warm, and worst just before it stalls", function()
		local warm, cold = engine("Running", 60, 100), engine("Running", -20, 100)
		local spluttering = engine("Running", -20, 100)
		spluttering.LeanTime = 0.5
		expect(EngineRevs.unevenness(warm, "Less")).toBe(0)
		expect(EngineRevs.unevenness(cold, "OK")).toBeGreaterThan(0)
		expect(EngineRevs.unevenness(cold, "More")).toBeGreaterThan(
			EngineRevs.unevenness(cold, "OK")
		)
		expect(EngineRevs.unevenness(spluttering, "More")).toBeGreaterThan(
			EngineRevs.unevenness(cold, "More")
		)
	end)
end)
