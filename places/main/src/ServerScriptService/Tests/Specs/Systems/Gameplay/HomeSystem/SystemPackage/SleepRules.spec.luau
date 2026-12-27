--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SleepRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/SleepRules"
)

-- 21:00 on the first day, and a warm room
const NIGHT, WARM = 21, 20

describe("SleepRules", function()
	it("is bedtime from 18:00 to 06:00", function()
		for moment, isBedtime in
			{ [17.9] = false, [18] = true, [24] = true, [29.9] = true, [30] = false }
		do
			expect(SleepRules.isBedtime(moment)).toBe(isBedtime)
		end
	end)

	it("wakes everybody up at the next 06:00, before and after midnight", function()
		expect(SleepRules.wakingTime(18)).toBe(30)
		expect(SleepRules.wakingTime(25)).toBe(30)
	end)

	it("never skips a day for somebody who falls asleep in the morning", function()
		expect(SleepRules.wakingTime(30)).toBe(30)
		expect(SleepRules.wakingTime(36)).toBe(36)
	end)

	it("lets a player sleep in a free bed in the evening", function()
		expect(SleepRules.refuse(NIGHT, WARM, false)).toBeNil()
		expect(SleepRules.refuse(NIGHT, 0, false)).toBeNil()
	end)

	it("says why a bed takes nobody now", function()
		expect(SleepRules.refuse(12, WARM, false)).toBe(
			"Too early to sleep. Come back after 18:00."
		)
		expect(SleepRules.refuse(NIGHT, -0.1, false)).toBe("Too cold to sleep. Light the stove.")
		expect(SleepRules.refuse(NIGHT, WARM, true)).toBe("Somebody sleeps in this bed.")
	end)

	it("says on the bed that the stove is out, on a winter night only", function()
		expect(SleepRules.note(NIGHT, "Winter", false)).toBe("the stove is out")
		expect(SleepRules.note(NIGHT, "Winter", true)).toBeNil()
		expect(SleepRules.note(12, "Winter", false)).toBeNil()
		expect(SleepRules.note(NIGHT, "Summer", false)).toBeNil()
	end)

	it("says how many are in bed until all of them are", function()
		expect(SleepRules.waitingWords(1, 3)).toMatch("^1 of 3 in bed%.")
		expect(SleepRules.waitingWords(3, 3)).toBeNil()
	end)
end)
