--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CarGuard = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/CarGuard"
)

-- 130 km/h in m/s, and in studs per second
const TOP_SPEED = 130 / 3.6
const TOP_STUDS = TOP_SPEED / 0.28
const CHECK = 0.1

local guard: CarGuard.CarGuard
local place: number

-- Moves the car this many studs, and says whether the guard lets it.
local function go(studs: number, speed: number?, spin: number?): boolean
	place += studs
	return guard:Check(
		CFrame.new(place, 0, 0),
		Vector3.new(speed or studs / CHECK, 0, 0),
		Vector3.new(0, spin or 0, 0),
		CHECK
	)
end

describe("CarGuard", function()
	beforeEach(function()
		guard = CarGuard.new(CFrame.identity, TOP_SPEED)
		place = 0
	end)

	it("lets a car go at its top speed", function()
		local isFine = true
		for _ = 1, 50 do
			isFine = go(TOP_STUDS * CHECK) and isFine
		end

		expect(isFine).toBe(true)
	end)

	it("lets a slow vehicle go 60 km/h", function()
		guard = CarGuard.new(CFrame.identity, 5)

		expect(go(59 / 3.6 / 0.28 * CHECK)).toBe(true)
		expect(go(61 / 3.6 / 0.28 * CHECK)).toBe(false)
	end)

	it("lets a car catch up after its connection stood still", function()
		for _ = 1, 4 do
			go(0, TOP_STUDS)
		end

		expect(go(TOP_STUDS * 5 * CHECK, TOP_STUDS)).toBe(true)
		expect(go(TOP_STUDS * CHECK)).toBe(true)
	end)

	-- 200 studs at 1,000 studs a second, but with a harmless speed on show
	it("stops a car that jumps, and knows where it was before", function()
		go(5)
		go(100, 50)
		local isFine = go(100, 50)

		expect(isFine).toBe(false)
		expect(guard.GoodFrame.Position.X).toBeLessThan(106)
	end)

	it("stops a car that is too fast at once", function()
		expect(go(5, 1000)).toBe(false)
		expect(guard.GoodFrame.Position.X).toBe(0)
	end)

	it("stops a car that spins like a top for 0.3 seconds", function()
		go(5)

		expect({ go(1, 10, 15), go(1, 10, 15) }).toEqual({ true, true })
		expect(go(1, 10, 15)).toBe(false)
		expect(guard.GoodFrame.Position.X).toBe(5)
	end)

	it("lets a car swing round in a slide now and then", function()
		local answers = {}
		for _ = 1, 10 do
			for _, spin in { 15, 15, 3 } do
				table.insert(answers, go(1, 10, spin))
			end
		end

		expect(table.find(answers, false)).toBe(nil)
	end)

	it.each({ { bad = 0 / 0 }, { bad = math.huge } })(
		"stops a car at $bad",
		function(row: { bad: number })
			expect(go(0, row.bad)).toBe(false)
			expect(go(row.bad, 0)).toBe(false)
			expect(guard.GoodFrame.Position.X).toBe(0)
		end
	)
end)
