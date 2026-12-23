--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BarnRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/BarnRules")

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")

local function after(air: number, outside: number, isOpen: boolean, seconds: number): number
	for _ = 1, seconds do
		air = BarnRules.step(air, outside, isOpen, 1)
	end
	return air
end

describe("BarnRules", function()
	it("is 6 °C warmer than outside with the door shut", function()
		expect(BarnRules.new(-20)).toBe(-14)
		expect(after(-14, -20, false, 600)).toBe(-14)
	end)

	it("loses most of that in a minute with the door open", function()
		local air = after(-14, -20, true, 60)
		expect(air).toBeLessThan(-17)
		expect(air).toBeGreaterThan(-18)
	end)

	it("gets it back slowly once the door is shut", function()
		expect(after(-18, -20, false, 60)).toBeLessThan(-16)
		expect(after(-18, -20, false, 1200)).toBeCloseTo(-14, 1)
	end)

	it("is 15 °C warmer by the work lamp, and never warm enough to warm up", function()
		expect(BarnRules.exposure(-18, true)).toBe(-3)
		expect(BarnRules.exposure(-18, false)).toBe(-18)
		expect(BarnRules.exposure(0, true)).toBe(10)
		expect(BarnRules.exposure(14, true)).toBe(14)
	end)

	it("lets a new player work five minutes by the lamp with the door open", function()
		-- -20 °C outside, and 40% when they come in
		local bars = Needs.add(Needs.forNewPlayer(), { Warmth = -15 })
		local situation = {
			Exposure = BarnRules.exposure(-18, true),
			ClothingWarmth = 8,
			IsRookie = true,
		}
		for _ = 1, 300 do
			bars = Needs.step(bars, situation, 1)
		end
		expect(bars.Warmth).toBeGreaterThan(15)
		expect(bars.IsFrostnipped).toBe(false)
	end)
end)
