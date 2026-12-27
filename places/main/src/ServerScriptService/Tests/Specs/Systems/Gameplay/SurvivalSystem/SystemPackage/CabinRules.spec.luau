--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CabinRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/CabinRules"
)

const VAN = 20

local function after(
	air: number,
	engine: CabinRules.Engine,
	outside: number,
	seconds: number
): number
	for _ = 1, seconds do
		air = CabinRules.step(air, outside, engine, VAN, 1)
	end
	return air
end

describe("CabinRules", function()
	it("is hardly warmer than outside until the engine has 60 °C", function()
		local air = after(-20, { IsRunning = true, Temperature = 59 }, -20, 90)
		expect(air).toBeCloseTo(-17, 1)
	end)

	it("reaches the warm value about 20 seconds after the heater is warm", function()
		local early = after(-17, { IsRunning = true, Temperature = 60 }, -20, 5)
		local late = after(-17, { IsRunning = true, Temperature = 60 }, -20, 25)
		expect(early).toBeLessThan(10)
		expect(late).toBeGreaterThan(16)
		expect(late).toBeLessThanOrEqual(VAN)
	end)

	it("gets warm sooner, and warmer in the end, with the heater turned up", function()
		local normal = { IsRunning = true, Temperature = 60 }
		local high = { IsRunning = true, Temperature = 60, IsHeaterHigh = true }

		expect(after(-17, high, -20, 5)).toBeGreaterThan(after(-17, normal, -20, 5) + 5)
		expect(after(-17, high, -20, 60)).toBeCloseTo(VAN + 4, 1)
	end)

	it("can't get more out of a cold engine by turning the heater up", function()
		local engine = { IsRunning = true, Temperature = 59, IsHeaterHigh = true }

		expect(after(-20, engine, -20, 90)).toBeCloseTo(-17, 1)
	end)

	it("cools down slowly after the engine stops, however hot it still is", function()
		local engine = { IsRunning = false, Temperature = 80 }
		expect(after(VAN, engine, -20, 60)).toBeGreaterThan(0)
		expect(after(VAN, engine, -20, 80)).toBeLessThan(0)
		expect(after(VAN, engine, -20, 1200)).toBeCloseTo(-20, 1)
	end)

	it("doesn't heat a cabin on a summer day that is warmer than its heater", function()
		expect(after(26, { IsRunning = true, Temperature = 80 }, 24, 600)).toBeGreaterThan(24)
	end)
end)
