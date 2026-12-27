--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WindscreenRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/WindscreenRules"
)

const COLD_AIR = -10
const OFF: WindscreenRules.Engine = { IsRunning = false, Temperature = 80 }
const COLD_ENGINE: WindscreenRules.Engine = { IsRunning = true, Temperature = 59 }
const WARM_ENGINE: WindscreenRules.Engine = { IsRunning = true, Temperature = 60 }
const HEATER_UP: WindscreenRules.Engine =
	{ IsRunning = true, Temperature = 60, IsHeaterHigh = true }
-- Real seconds of an in-game hour by day
const HOUR = 75

-- The hours of a windscreen after it was looked at once a second for so long
local function after(
	hours: number,
	seconds: number,
	engine: WindscreenRules.Engine,
	air: number?,
	isTaken: boolean?
): number
	for _ = 1, seconds do
		hours = WindscreenRules.step(
			hours,
			air or COLD_AIR,
			engine,
			not isTaken,
			{ Hours = 1 / HOUR, Seconds = 1 }
		)
	end
	return hours
end

describe("WindscreenRules", function()
	it("leaves the glass of a car clear that stood for less than an hour", function()
		expect(WindscreenRules.cover(after(0, HOUR - 1, OFF))).toBe(0)
	end)

	it("freezes the glass over in two hours, and never more than its most", function()
		local half = WindscreenRules.cover(after(0, 1.5 * HOUR, OFF))

		expect(half).toBeCloseTo(WindscreenRules.Most / 2, 1)
		expect(WindscreenRules.cover(after(0, 2 * HOUR + 1, OFF))).toBe(WindscreenRules.Most)
		expect(WindscreenRules.cover(after(0, 20 * HOUR, OFF))).toBe(WindscreenRules.Most)
	end)

	it("freezes the glass over in one step when everybody slept through the night", function()
		local night = { Hours = 8, Seconds = 1 }
		local morning = WindscreenRules.step(0, COLD_AIR, OFF, true, night)

		expect(WindscreenRules.cover(morning)).toBe(WindscreenRules.Most)
	end)

	it("freezes at -2 °C and not above", function()
		expect(after(0, 2 * HOUR, OFF, -2)).toBeGreaterThan(1.9)
		expect(after(0, 2 * HOUR, OFF, -1.9)).toBe(0)
	end)

	it("doesn't freeze over a car that somebody sits in, or whose engine runs", function()
		expect(after(0, 2 * HOUR, OFF, COLD_AIR, true)).toBe(0)
		expect(after(0, 2 * HOUR, COLD_ENGINE)).toBe(0)
	end)

	it("keeps the frost until the heater blows warm", function()
		expect(after(2, 200, COLD_ENGINE, COLD_AIR, true)).toBe(2)
		expect(after(2, 200, OFF, COLD_AIR, true)).toBe(2)
	end)

	it("melts all of the frost in a minute, and in half of one with the heater up", function()
		local clear, frozen = 0, 2

		expect(WindscreenRules.cover(after(frozen, 55, WARM_ENGINE))).toBeGreaterThan(clear)
		expect(WindscreenRules.cover(after(frozen, 61, WARM_ENGINE))).toBe(clear)
		expect(WindscreenRules.cover(after(frozen, 27, HEATER_UP))).toBeGreaterThan(clear)
		expect(WindscreenRules.cover(after(frozen, 31, HEATER_UP))).toBe(clear)
	end)

	it("thaws in air above 0 °C, so nobody has frost in summer", function()
		local spring = after(2, 2 * HOUR + 1, OFF, 1)

		expect(spring).toBe(0)
		expect(after(0, 5 * HOUR, OFF, 15)).toBe(0)
	end)

	it("counts in whole hundredths", function()
		for hours = 0, 2, 0.013 do
			local hundredths = WindscreenRules.cover(hours) * 100
			expect(hundredths).toBeCloseTo(math.round(hundredths), 5)
		end
	end)
end)
