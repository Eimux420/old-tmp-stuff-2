--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const WindowRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/WindowRules"
)

const WINDOWS = 100

local function count(hour: number): number
	local lit = 0
	for number = 0, WINDOWS - 1 do
		if WindowRules.isLit(number / WINDOWS, hour) then
			lit += 1
		end
	end
	return lit
end

describe("WindowRules", function()
	it("keeps every window dark by day", function()
		for hour = 8.5, 15.4, 0.1 do
			expect(count(hour)).toBe(0)
		end
	end)

	it("lights them one after another at dusk, and all of them by five", function()
		expect(count(15.6)).toBeGreaterThan(0)
		expect(count(16.1)).toBeGreaterThan(count(15.6))
		expect(count(16.1)).toBeLessThan(WINDOWS)
		expect(count(17)).toBe(WINDOWS)
		expect(count(21.9)).toBe(WINDOWS)
	end)

	it("leaves some lit all night", function()
		for _, hour in { 23.9, 0, 0.5, 2, 4, 5.4 } do
			expect(count(hour)).toBeGreaterThanOrEqual(WINDOWS * 0.4)
		end
		expect(count(3)).toBeLessThan(WINDOWS / 2)
	end)

	it("lights more of them again in the morning", function()
		expect(count(7)).toBe(WINDOWS)
		expect(count(8.4)).toBeLessThan(WINDOWS / 2)
	end)

	it("gives a window the same number each time, and another one to the next", function()
		local place = Vector3.new(120.5, 9, -2870)
		expect(WindowRules.getOwn(place)).toBe(WindowRules.getOwn(place))
		expect(WindowRules.getOwn(place)).never.toBe(
			WindowRules.getOwn(place + Vector3.new(17, 0, 0))
		)
	end)
end)
