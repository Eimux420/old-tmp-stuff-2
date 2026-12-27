--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ColdStart = require("@game/ServerScriptService/Modules/Shared/Sim/ColdStart")
const CrankDice = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/CrankDice"
)
const EngineTwin = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/EngineTwin"
)

type State = ColdStart.State
type Twin = EngineTwin.Twin

const SETUP: ColdStart.Setup = {
	Air = -20,
	Oil = "Winter",
	Weather = 1,
	HasChokeHelper = false,
	SoonestCatch = 0,
}
const HOLD: ColdStart.Input = { IsStartHeld = true, Throttle = 0, Rpm = 0 }
const LET_GO: ColdStart.Input = { IsStartHeld = false, Throttle = 0, Rpm = 850 }
const FUEL = 25
const FRAME = 1 / 60

local function never(_chance: number): boolean
	return false
end

local function lucky(chance: number): boolean
	return chance > 0
end

local function coldEngine(): State
	return ColdStart.new(-20, 100, { Choke = 80 })
end

local function runningEngine(): State
	return ColdStart.step(coldEngine(), HOLD, SETUP, 0.5, lucky)
end

local function stepFor(
	twin: Twin,
	server: State,
	input: ColdStart.Input,
	seconds: number,
	roll: ColdStart.Roll
): Twin
	for _ = 1, math.round(seconds / FRAME) do
		twin = EngineTwin.step(twin, server, FUEL, input, SETUP, FRAME, roll)
	end
	return twin
end

describe("EngineTwin", function()
	it("catches in the same crank as the server, from the same dice", function()
		for seed = 1, 20 do
			local serverDice, driverDice = CrankDice.new(seed), CrankDice.new(seed)
			serverDice:StartCrank()
			driverDice:StartCrank()
			local server = coldEngine()
			local twin = EngineTwin.new(server)
			for _ = 1, 100 do
				server = ColdStart.step(server, HOLD, SETUP, 0.1, function(chance: number)
					return serverDice:Roll(chance)
				end)
				for _ = 1, 6 do
					twin = EngineTwin.step(
						twin,
						server,
						FUEL,
						HOLD,
						SETUP,
						FRAME,
						function(chance: number)
							return driverDice:Roll(chance)
						end
					)
				end
			end
			expect(twin.State.Phase).toBe(server.Phase)
			expect(twin.State.Rolls).toBe(server.Rolls)
		end
	end)

	it("keeps an engine running while the server's catch is still on its way", function()
		local twin = stepFor(EngineTwin.new(coldEngine()), coldEngine(), HOLD, 1, lucky)
		expect(twin.State.Phase).toBe("Running")
		twin = stepFor(twin, runningEngine(), LET_GO, 3, never)
		expect(twin.State.Phase).toBe("Running")
	end)

	it("stalls when the server never caught", function()
		local twin = stepFor(EngineTwin.new(coldEngine()), coldEngine(), HOLD, 0.5, lucky)
		expect(twin.State.Phase).toBe("Running")
		twin = stepFor(twin, coldEngine(), LET_GO, 2, never)
		expect(twin.State.Phase).toBe("Stalled")
	end)

	it("stalls at once when the tank is empty", function()
		local server = runningEngine()
		local twin = EngineTwin.step(EngineTwin.new(server), server, 0, LET_GO, SETUP, FRAME, never)
		expect(twin.State.Phase).toBe("Stalled")
	end)

	it("joins the server's engine while Start is still held", function()
		local twin = stepFor(EngineTwin.new(coldEngine()), runningEngine(), HOLD, 2, never)
		expect(twin.State.Phase).toBe("Running")
	end)

	it("has the server's engine stopped when only that one caught and Start is let go", function()
		local server = runningEngine()
		local twin = EngineTwin.new(coldEngine())
		local stops = 0
		for _ = 1, math.round(2 / FRAME) do
			twin = EngineTwin.step(twin, server, FUEL, LET_GO, SETUP, FRAME, never)
			stops += if twin.HasToStop then 1 else 0
		end
		expect(stops).toBe(1)
		expect(twin.State.Phase).toBe("Off")
	end)

	it("takes the server's battery and petrol once the crank is over", function()
		local server = coldEngine()
		server.Charge = 60
		server.Wetness = 30
		local twin = EngineTwin.new(coldEngine())
		twin = stepFor(twin, server, HOLD, 1, never)
		expect(twin.State.Charge).toBeCloseTo(98)
		twin = stepFor(twin, server, LET_GO, 0.5, never)
		expect(twin.State.Charge).toBeCloseTo(98)
		twin = stepFor(twin, server, LET_GO, 1, never)
		expect(twin.State.Charge).toBe(60)
		expect(twin.State.Wetness).toBe(30)
	end)

	it("leaves the choke to the driver's hand until the server has had time to follow", function()
		local server = coldEngine()
		local twin = EngineTwin.setChoke(EngineTwin.new(server), 30)
		twin = stepFor(twin, server, LET_GO, 0.5, never)
		expect(twin.State.Choke).toBe(30)
		-- The message never arrived, so the server's choke counts.
		twin = stepFor(twin, server, LET_GO, 1, never)
		expect(twin.State.Choke).toBe(80)
	end)
end)
