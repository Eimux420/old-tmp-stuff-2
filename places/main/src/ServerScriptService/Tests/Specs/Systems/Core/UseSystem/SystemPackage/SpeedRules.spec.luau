--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SpeedRules =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/SpeedRules")

const HEAVY: SpeedRules.SlowDown = { Factor = 0.8, NoRun = true, NoJump = true }
const TOO_HEAVY: SpeedRules.SlowDown = { Factor = 0.7, NoRun = true, NoJump = true }

type SlowDowns = { [string]: SpeedRules.SlowDown? }

const NUMBERS: SpeedRules.Numbers = {
	Walk = 12,
	Run = 18,
	WalkOnIce = 10,
	Least = 5,
	Loads = { { From = 25, SlowDown = TOO_HEAVY }, { From = 5, SlowDown = HEAVY } },
}

local function speed(isRunning: boolean, isOnIce: boolean, slowDowns: SlowDowns): number
	return SpeedRules.speed(NUMBERS, isRunning, isOnIce, SpeedRules.join(slowDowns))
end

describe("SpeedRules.speed", function()
	it.each({
		{ Case = "walking", IsRunning = false, IsOnIce = false, Speed = 12 },
		{ Case = "running", IsRunning = true, IsOnIce = false, Speed = 18 },
		{ Case = "walking on ice", IsRunning = false, IsOnIce = true, Speed = 10 },
		{ Case = "running on ice", IsRunning = true, IsOnIce = true, Speed = 15 },
	})("is $Speed for a player who is $Case", function(row)
		expect(speed(row.IsRunning, row.IsOnIce, {})).toBeCloseTo(row.Speed)
	end)

	it("is slower with a big part, which also stops running", function()
		expect(speed(false, false, { Hands = HEAVY })).toBeCloseTo(9.6)
		expect(speed(true, false, { Hands = HEAVY })).toBeCloseTo(9.6)
		expect(speed(true, true, { Hands = HEAVY })).toBeCloseTo(8)
	end)

	it("multiplies slow-downs that come together", function()
		local both: SlowDowns = { Hunger = { Factor = 0.85 }, Clothes = { Factor = 0.9 } }

		expect(speed(false, false, both)).toBeCloseTo(12 * 0.85 * 0.9)
		expect(speed(true, false, both)).toBeCloseTo(18 * 0.85 * 0.9)
	end)

	it("never gets so slow that a player seems stuck", function()
		local many: SlowDowns = { A = { Factor = 0.5 }, B = { Factor = 0.5 }, C = { Factor = 0.5 } }

		expect(speed(false, true, many)).toBe(5)
	end)
end)

describe("SpeedRules.join", function()
	it("changes nothing for a player without slow-downs", function()
		expect(SpeedRules.join({})).toEqual({ Factor = 1, NoRun = false, NoJump = false })
	end)

	it("stops running and jumping when one of them does", function()
		local thirst: SpeedRules.SlowDown = { NoRun = true }
		local total = SpeedRules.join({ Thirst = thirst, Hunger = { Factor = 0.85 } })

		expect(total).toEqual({ Factor = 0.85, NoRun = true, NoJump = false })
	end)
end)

describe("SpeedRules.slowDownOf", function()
	it.each({
		{ Weight = 0, Name = "nothing", Expected = nil :: SpeedRules.SlowDown? },
		{ Weight = 4.9, Name = "a small part", Expected = nil },
		{ Weight = 5, Name = "a part for two hands", Expected = HEAVY },
		{ Weight = 24.9, Name = "a front corner", Expected = HEAVY },
		{ Weight = 25, Name = "a part for two players", Expected = TOO_HEAVY },
		{ Weight = 400, Name = "a whole car", Expected = TOO_HEAVY },
	})("knows what $Name of $Weight kg does", function(row)
		expect(SpeedRules.slowDownOf(NUMBERS, row.Weight)).toBe(row.Expected)
	end)
end)
