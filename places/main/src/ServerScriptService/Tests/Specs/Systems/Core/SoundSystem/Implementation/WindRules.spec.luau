--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WindRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SoundSystem/Implementation/WindRules")

local function wind(isIndoors: boolean, isDoorOpen: boolean, isInCar: boolean): WindRules.Wind
	return WindRules.at({
		IsIndoors = isIndoors,
		IsDoorOpen = isDoorOpen,
		IsInCar = isInCar,
		IsSnowing = false,
	})
end

describe("WindRules", function()
	it("gets quiet and dull when the door closes behind you", function()
		local outside = wind(false, false, false)
		local open, shut = wind(true, true, false), wind(true, false, false)
		expect(open.Volume).toBeLessThan(outside.Volume)
		expect(shut.Volume).toBeLessThan(open.Volume / 3)
		expect(shut.Cutoff).toBeLessThan(open.Cutoff)
	end)

	it("doesn't care about doors outdoors", function()
		expect(wind(false, true, false)).toEqual(wind(false, false, false))
	end)

	it("is kept out by a car, also by one in the barn", function()
		expect(wind(false, false, true).Volume).toBeLessThan(wind(false, false, false).Volume)
		expect(wind(true, false, true)).toEqual(wind(true, false, false))
	end)

	it("blows more while it snows", function()
		local snow = WindRules.at({
			IsIndoors = false,
			IsDoorOpen = false,
			IsInCar = false,
			IsSnowing = true,
		})
		expect(snow.Volume).toBeGreaterThan(wind(false, false, false).Volume)
		expect(snow.Volume).toBeLessThanOrEqual(1)
	end)
end)
