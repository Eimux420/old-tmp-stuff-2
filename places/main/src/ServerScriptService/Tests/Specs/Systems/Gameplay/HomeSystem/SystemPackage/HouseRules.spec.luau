--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HouseRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/HouseRules"
)

local function after(house: HouseRules.House, outside: number, seconds: number, isOpen: boolean?)
	for _ = 1, seconds do
		house = HouseRules.step(house, outside, isOpen == true, 1)
	end
	return house
end

local function lit(house: HouseRules.House): HouseRules.House
	local new = HouseRules.addLog(house).House
	assert(new, "a log went in")
	return new
end

-- A house as it is while a fire burns in it
local function warm(): HouseRules.House
	return { Air = 22, Fire = 0, Logs = 10 }
end

describe("HouseRules", function()
	it("starts cold, with the stove out and 10 logs in the woodbox", function()
		expect(HouseRules.new()).toEqual({ Air = 8, Fire = 0, Logs = 10 })
	end)

	it("is warm about a minute after the stove is lit", function()
		local house = after(lit(HouseRules.new()), -20, 60)
		expect(house.Air).toBeGreaterThan(21)
		expect(house.Air).toBeLessThanOrEqual(22)
	end)

	it("cools down on a night of -20 °C as the plan says", function()
		expect(after(warm(), -20, 130).Air).toBeGreaterThan(10)
		expect(after(warm(), -20, 150).Air).toBeLessThan(10)
		expect(after(warm(), -20, 290).Air).toBeGreaterThan(0)
		expect(after(warm(), -20, 330).Air).toBeLessThan(0)
	end)

	it("never gets colder than 4 °C above the air outside", function()
		expect(after(warm(), -20, 7200).Air).toBeCloseTo(-16, 1)
	end)

	it("cools three times as fast with the door open", function()
		local open, shut = after(warm(), -20, 60, true), after(warm(), -20, 180)
		expect(open.Air).toBeCloseTo(shut.Air, 5)
	end)

	it("burns a log for two minutes", function()
		local house = lit(HouseRules.new())
		expect(house.Logs).toBe(9)
		expect(HouseRules.isBurning(after(house, -20, 119))).toBe(true)
		expect(HouseRules.isBurning(after(house, -20, 120))).toBe(false)
	end)

	it("takes up to six logs, and then says no", function()
		local house = HouseRules.new()
		for _ = 1, 6 do
			house = lit(house)
		end
		expect(house).toEqual({ Air = 8, Fire = 720, Logs = 4 })
		expect(HouseRules.addLog(house)).toEqual({ No = "The stove is full." })

		-- Once the first one has burnt down there is room again.
		expect(HouseRules.addLog(after(house, -20, 120)).No).toBeNil()
	end)

	it("says when the woodbox is empty", function()
		expect(HouseRules.addLog({ Air = 8, Fire = 0, Logs = 0 })).toEqual({
			No = "The woodbox is empty. There are new logs in the morning.",
		})
	end)

	it("fills the woodbox and leaves the rest alone", function()
		expect(HouseRules.refill({ Air = 15, Fire = 30, Logs = 2 })).toEqual({
			Air = 15,
			Fire = 30,
			Logs = 10,
		})
	end)

	it("is 15 °C warmer beside the stove, but only while it burns", function()
		expect(HouseRules.exposure({ Air = 20, Fire = 30, Logs = 0 }, true)).toBe(35)
		expect(HouseRules.exposure({ Air = 20, Fire = 30, Logs = 0 }, false)).toBe(20)
		expect(HouseRules.exposure({ Air = 20, Fire = 0, Logs = 0 }, true)).toBe(20)
	end)
end)
