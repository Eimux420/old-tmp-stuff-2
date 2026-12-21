--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Scheduler = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/Scheduler"
)

describe("Scheduler", function()
	it("runs a loop once its interval has passed, with the time since it last ran", function()
		local scheduler = Scheduler.new()
		local steps: { number } = {}
		scheduler:Every("Needs", 2, function(dt: number)
			table.insert(steps, dt)
		end)

		scheduler:Tick(0.3, 0.3, warn)
		expect(#steps).toBe(0)

		scheduler:Tick(0.3, 0.6, warn)
		expect(#steps).toBe(1)
		expect(steps[1]).toBeCloseTo(0.6)
	end)

	it("keeps running the other loops when one errors, and reports the error", function()
		local scheduler = Scheduler.new()
		local ran = false
		local reports: { string } = {}
		scheduler:Every("Weather", 10, function()
			error("no clouds")
		end)
		scheduler:Every("Needs", 10, function()
			ran = true
		end)

		scheduler:Tick(0.1, 0.1, function(message: string)
			table.insert(reports, message)
		end)

		expect(ran).toBe(true)
		expect(#reports).toBe(1)
		expect(reports[1]).toMatch("Weather")
		expect(reports[1]).toMatch("no clouds")
	end)

	it("reports a failing loop at most once every 10 seconds, with how often it failed", function()
		local scheduler = Scheduler.new()
		local reports: { string } = {}
		local function report(message: string)
			table.insert(reports, message)
		end
		scheduler:Every("Weather", 2, function()
			error("no clouds")
		end)

		-- Frames of half a second, so the loop fails on every frame. The first failure is
		-- reported at once, at 0.5 s.
		local now = 0
		for _ = 1, 20 do
			now += 0.5
			scheduler:Tick(0.5, now, report)
		end
		expect(#reports).toBe(1)

		-- At 10.5 s, 10 seconds after the first report, the 20 failures since it are reported.
		now += 0.5
		scheduler:Tick(0.5, now, report)
		expect(#reports).toBe(2)
		expect(reports[2]).toMatch("20 times")
		expect(reports[2]).toMatch("no clouds")
	end)

	it("runs the loops that are due in the order they were added", function()
		local scheduler = Scheduler.new()
		local order: { string } = {}
		for _, name in { "Weather", "Needs", "Fire" } do
			scheduler:Every(name, 10, function()
				table.insert(order, name)
			end)
		end

		scheduler:Tick(0.1, 0.1, warn)

		expect(order).toEqual({ "Weather", "Needs", "Fire" })
	end)

	it("runs a loop once after a long frame, with all the time since it last ran", function()
		local scheduler = Scheduler.new()
		local steps: { number } = {}
		scheduler:Every("Needs", 2, function(dt: number)
			table.insert(steps, dt)
		end)

		scheduler:Tick(3, 3, warn)

		expect(steps).toEqual({ 3 })
	end)

	it("refuses a name that is already used", function()
		local scheduler = Scheduler.new()
		scheduler:Every("Needs", 2, function() end)

		expect(function()
			scheduler:Every("Needs", 5, function() end)
		end).toThrow("Needs")
	end)

	it("refuses a rate of 0 or less", function()
		local scheduler = Scheduler.new()

		expect(function()
			scheduler:Every("Needs", 0, function() end)
		end).toThrow("Needs")
		expect(function()
			scheduler:Every("Weather", -1, function() end)
		end).toThrow("Weather")
	end)
end)
