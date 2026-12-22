--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EngineSim = require("@game/ServerScriptService/Modules/Shared/Sim/EngineSim")

const STATS: EngineSim.Stats = {
	TorqueCurve = { { Rpm = 1000, Torque = 100 }, { Rpm = 6000, Torque = 100 } },
	IdleRpm = 800,
	LaunchRpm = 2000,
	LimitRpm = 6000,
	Inertia = 0.1,
	Braking = 0.005,
	Gears = { 4, 2 },
	ReverseGear = 4,
	FinalDrive = 5,
	Efficiency = 1,
	ShiftSeconds = 0.25,
}

local function step(
	state: EngineSim.State,
	throttle: number,
	gear: number,
	axleSpin: number,
	dt: number?
): (EngineSim.State, EngineSim.Drive)
	return EngineSim.step(state, {
		IsRunning = true,
		Throttle = throttle,
		Gear = gear,
		IsClutchDown = false,
		AxleSpin = axleSpin,
	}, STATS, dt or 1 / 60)
end

local function stepOff(
	state: EngineSim.State,
	throttle: number,
	gear: number,
	axleSpin: number,
	dt: number?
): (EngineSim.State, EngineSim.Drive)
	return EngineSim.step(state, {
		IsRunning = false,
		Throttle = throttle,
		Gear = gear,
		IsClutchDown = false,
		AxleSpin = axleSpin,
	}, STATS, dt or 1 / 60)
end

describe("EngineSim", function()
	it("keeps idling in first gear while the car stands", function()
		local state = EngineSim.newState(STATS)

		for _ = 1, 120 do
			state = step(state, 0, 1, 0)
		end

		expect(state.Rpm).toBe(800)
	end)

	it.each({
		{ gear = 1, torque = 2000 },
		{ gear = 0, torque = 0 },
		{ gear = -1, torque = -2000 },
	})(
		"gives the axle $torque Nm at full throttle from a stop in gear $gear",
		function(row: { gear: number, torque: number })
			local state = EngineSim.newState(STATS)
			state = step(state, 1, row.gear, 0)

			local _, drive = step(state, 1, row.gear, 0, 1)

			expect(drive.Torque).toBeCloseTo(row.torque)
		end
	)

	it("stops pushing at the rev limit", function()
		-- 6000 rpm is 628.3 rad/s, and first gear turns the engine 20 times for
		-- each turn of the axle.
		local _, drive = step(EngineSim.newState(STATS), 1, 1, 628.4 / 20)

		expect(drive.Torque).toBeLessThanOrEqual(0)
	end)

	it("does not drive during a gear change", function()
		local state = step(EngineSim.newState(STATS), 1, 2, 10)

		local _, during = step(state, 1, 2, 10, 0.2)
		local _, after = step(state, 1, 2, 10, 0.3)

		expect(during.Torque).toBe(0)
		expect(after.Torque).toBeGreaterThan(0)
	end)

	it("holds the car back when the throttle closes at speed", function()
		local _, drive = step(EngineSim.newState(STATS), 0, 1, 20)

		expect(drive.Torque).toBeLessThan(0)
	end)

	it.each({
		{ name = "standing in first gear", gear = 1, axleSpin = 0 },
		{ name = "standing in reverse", gear = -1, axleSpin = 0 },
		{ name = "rolling in first gear", gear = 1, axleSpin = 20 },
	})(
		"gives the axle nothing at full throttle while it is off, $name",
		function(row: { name: string, gear: number, axleSpin: number })
			local state = EngineSim.newState(STATS)
			state = stepOff(state, 1, row.gear, row.axleSpin)

			local _, drive = stepOff(state, 1, row.gear, row.axleSpin, 1)

			expect(drive.Torque).toBe(0)
		end
	)

	it("lets the car roll on while it is off", function()
		local _, drive = stepOff(EngineSim.newState(STATS), 0, 1, 20)

		expect(drive.Torque).toBe(0)
		expect(drive.Inertia).toBe(0)
	end)

	it.each({ { name = "standing", axleSpin = 0 }, { name = "rolling", axleSpin = 20 } })(
		"runs down to a stop once it is off, $name",
		function(row: { name: string, axleSpin: number })
			local after = stepOff(EngineSim.newState(STATS), 0, 1, row.axleSpin, 0.1)
			local later = stepOff(after, 0, 1, row.axleSpin, 1)

			expect(after.Rpm).toBeCloseTo(600)
			expect(later.Rpm).toBe(0)
		end
	)

	it("still changes gears while it is off", function()
		local state = stepOff(EngineSim.newState(STATS), 0, 2, 10)

		expect(state.Gear).toBe(2)
	end)

	it("drives again once it runs again", function()
		local state = stepOff(EngineSim.newState(STATS), 1, 1, 0, 1)

		local after, drive = step(state, 1, 1, 0, 1)

		expect(after.Rpm).toBe(2000)
		expect(drive.Torque).toBeCloseTo(2000)
	end)
end)
