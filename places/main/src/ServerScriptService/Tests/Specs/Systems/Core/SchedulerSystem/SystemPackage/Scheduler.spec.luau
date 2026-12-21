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

	it("keeps its rate when the frames don't fit its interval", function()
		local scheduler = Scheduler.new()
		local runs = 0
		scheduler:Every("Needs", 4, function()
			runs += 1
		end)

		-- 16 frames of 3/16 s are 3 seconds, which hold 12 runs at 4 a second.
		for frame = 1, 16 do
			scheduler:Tick(3 / 16, frame * 3 / 16, warn)
		end

		expect(runs).toBe(12)
	end)

	it("skips a loop while its step is still running, and reports it", function()
		local scheduler = Scheduler.new()
		local runs = 0
		local reports: { string } = {}
		local function report(message: string)
			table.insert(reports, message)
		end
		scheduler:Every("Hud", 10, function()
			runs += 1
			if runs == 1 then
				coroutine.yield()
			end
		end)

		-- The first step yields, so it has not finished when the next frame comes.
		local frame = coroutine.create(function()
			scheduler:Tick(0.1, 0.1, report)
		end)
		coroutine.resume(frame)
		scheduler:Tick(0.1, 0.2, report)

		expect(runs).toBe(1)
		expect(#reports).toBe(1)
		expect(reports[1]).toMatch("Hud")
		expect(reports[1]).toMatch("yield")
		coroutine.resume(frame)
	end)

	it("spreads loops of the same rate over different frames", function()
		local scheduler = Scheduler.new()
		local firstFrames: { [string]: number } = {}
		local frame = 0
		for _, name in { "Needs", "Heat", "Wetness" } do
			scheduler:Every(name, 1, function()
				if firstFrames[name] == nil then
					firstFrames[name] = frame
				end
			end)
		end

		-- Two seconds at 60 frames a second.
		for _ = 1, 120 do
			frame += 1
			scheduler:Tick(1 / 60, frame / 60, warn)
		end

		local distinct: { [number]: boolean } = {}
		local count = 0
		for _, first in firstFrames do
			if not distinct[first] then
				distinct[first] = true
				count += 1
			end
		end
		expect(count).toBe(3)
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
