--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it
const jest = JestGlobals.jest

type Clock = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
))
type Days = typeof(require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobDays"
))

-- A Unix time, while the server's clock shows 07:30
const NOW = 1000000
-- How long the clock takes for an hour of the day
const HOUR_SECONDS = 75

local clock: Clock
local days: Days

beforeEach(function()
	jest.resetModules()
	clock = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockServerService"
	)
	days = require(
		"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobDays"
	)
	clock:Init()
end)

afterEach(function()
	workspace:SetAttribute("ClockZero", nil)
end)

describe("JobDays", function()
	it("counts the seconds until the next 07:00", function()
		local morning, seconds = days.nextMorning()

		expect(morning).toBe(31)
		-- 14.5 slow hours, 8 fast ones, and the hour from 6 to 7
		expect(math.abs(seconds - 1462.5)).toBeLessThan(2)
	end)

	it("has a job for somebody who never did it", function()
		expect(days.areBack(nil, nil, NOW)).toBe(true)
	end)

	it("has a job back at the time in the save", function()
		local memory = { n = 1, back = NOW + 100 }

		expect(days.areBack(memory, nil, NOW + 99)).toBe(false)
		expect(days.areBack(memory, nil, NOW + 100)).toBe(true)
	end)

	it("has it back as well once this server's clock shows the morning", function()
		local memory = { n = 1, back = NOW + 1462 }
		local morning = days.nextMorning()
		expect(days.areBack(memory, morning, NOW)).toBe(false)

		clock:MoveTo(7.1)

		expect(days.areBack(memory, morning, NOW)).toBe(true)
	end)

	it("says the hour of the morning, or the one it is on another server", function()
		local memory = { n = 1, back = NOW + 2 * HOUR_SECONDS }
		local morning = days.nextMorning()

		expect(days.whenBack(memory, morning, NOW)).toBe(morning)
		expect(days.hourAt(days.whenBack(memory, morning, NOW))).toBe("07:00")
		expect(days.hourAt(days.whenBack(memory, nil, NOW))).toBe("09:30")
	end)
end)
