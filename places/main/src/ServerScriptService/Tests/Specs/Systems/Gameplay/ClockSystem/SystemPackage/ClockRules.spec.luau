--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ClockRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ClockSystem/SystemPackage/ClockRules"
)

const MINUTE = 60

-- Real seconds after a server opens, and what its clock shows then. Counted by
-- hand from file 02, section 2.1.
const LATER: { { any } } = {
	{ "at once", 0, 1, "Monday", 7, 30 },
	{ "after an hour of the day", 75, 1, "Monday", 8, 30 },
	{ "when the clock begins to run faster", 14.5 * 75, 1, "Monday", 22, 0 },
	{ "after an hour of the night", 14.5 * 75 + 37.5, 1, "Monday", 23, 0 },
	{ "at midnight", 14.5 * 75 + 2 * 37.5, 2, "Tuesday", 0, 0 },
	{ "when the clock slows down again", 14.5 * 75 + 8 * 37.5, 2, "Tuesday", 6, 0 },
	{ "a whole day later", 25 * MINUTE, 2, "Tuesday", 7, 30 },
	{ "a whole week later", 7 * 25 * MINUTE, 8, "Monday", 7, 30 },
}

-- The hour, and the part of the day it is in (file 02, section 2.2).
const PHASES: { { any } } = {
	{ 0, "Night" },
	{ 6.99, "Night" },
	{ 7, "Dawn" },
	{ 8.49, "Dawn" },
	{ 8.5, "Day" },
	{ 15.49, "Day" },
	{ 15.5, "Dusk" },
	{ 16.99, "Dusk" },
	{ 17, "Night" },
	{ 23.99, "Night" },
}

describe("ClockRules", function()
	it.each(LATER)(
		"shows the right time %s",
		function(_name: any, seconds: any, day: any, weekday: any, hour: any, minute: any)
			local moment = ClockRules.after(ClockRules.Opening, seconds)

			expect(ClockRules.read(moment)).toEqual({
				Day = day,
				Weekday = weekday,
				Hour = hour,
				Minute = minute,
			})
		end
	)

	it("takes 25 real minutes for a day, wherever it starts", function()
		for hour = 0, 23 do
			expect(ClockRules.secondsBetween(hour, hour + 24)).toBeCloseTo(25 * MINUTE)
		end
	end)

	it("counts the seconds back and forth the same way", function()
		for step = 0, 200 do
			local seconds = step * 37
			local moment = ClockRules.after(ClockRules.Opening, seconds)

			expect(ClockRules.secondsBetween(ClockRules.Opening, moment)).toBeCloseTo(seconds)
		end
	end)

	it("finds the next morning", function()
		-- 06:00 and 07:00 on the first day, and 07:00 on the second.
		expect(ClockRules.nextTime(6, 7)).toBeCloseTo(7)
		expect(ClockRules.nextTime(7, 7)).toBeCloseTo(31)
		expect(ClockRules.nextTime(7.5, 7)).toBeCloseTo(31)
		expect(ClockRules.nextTime(24 + 20, 7)).toBeCloseTo(55)
	end)

	it.each(PHASES)("knows the part of the day at %s", function(hour: any, phase: any)
		expect(ClockRules.phaseAt(hour)).toBe(phase)
		-- Two days later as well.
		expect(ClockRules.phaseAt(hour + 48)).toBe(phase)
	end)

	it("has the street lamps on from dusk until the morning is light", function()
		expect(ClockRules.areLampsOn(15.49)).toBe(false)
		expect(ClockRules.areLampsOn(15.5)).toBe(true)
		expect(ClockRules.areLampsOn(24)).toBe(true)
		expect(ClockRules.areLampsOn(8.49)).toBe(true)
		expect(ClockRules.areLampsOn(8.5)).toBe(false)
	end)

	it("is coldest at 05:00 and warmest at 13:00", function()
		expect(ClockRules.airAt(5)).toBeCloseTo(-15)
		expect(ClockRules.airAt(13)).toBeCloseTo(-7)
		-- Read off the table of file 02, section 3.1: 0.4 and 0.8 of the way.
		expect(ClockRules.airAt(9)).toBeCloseTo(-11.8)
		expect(ClockRules.airAt(10)).toBeCloseTo(-10.2)
		-- Between 21:00 and midnight, 0.2 of the way.
		expect(ClockRules.airAt(22.5)).toBeCloseTo(-13.4)
	end)

	it("never jumps from one temperature to another", function()
		for minute = 0, 24 * 60 do
			local now, soon = ClockRules.airAt(minute / 60), ClockRules.airAt((minute + 1) / 60)

			expect(now).toBeGreaterThanOrEqual(-15)
			expect(now).toBeLessThanOrEqual(-7)
			expect(math.abs(soon - now)).toBeLessThan(0.05)
		end
	end)
end)
