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

	it("lets a car go on after the server itself stood still", function()
		local seconds = 0.85
		local isFine = guard:Check(
			CFrame.new(TOP_STUDS * seconds, 0, 0),
			Vector3.new(TOP_STUDS, 0, 0),
			Vector3.zero,
			seconds
		)

		expect(isFine).toBe(true)
	end)

	-- When the news comes again, the car's speed reads 0 for a moment.
	it("lets a car catch up after its connection was gone for 3 seconds", function()
		for _ = 1, 30 do
			go(0, TOP_STUDS)
		end

		local answers = {}
		for _ = 1, 3 do
			table.insert(answers, go(TOP_STUDS * 11 * CHECK, 0))
		end

		expect(answers).toEqual({ true, true, true })
	end)

	it("lets nobody save up a jump by standing still", function()
		for _ = 1, 100 do
			go(0, 0)
		end

		expect(go(200, 0)).toBe(false)
	end)

	it("lets nobody save up more than 3 seconds by cutting the connection", function()
		for _ = 1, 100 do
			go(0, TOP_STUDS)
		end

		expect(go(700, 0)).toBe(false)
	end)

	it("forgets a lost connection once the car has gone on for a while", function()
		for _ = 1, 30 do
			go(0, TOP_STUDS)
		end
		for _ = 1, 40 do
			go(TOP_STUDS * CHECK)
		end

		expect(go(200, TOP_STUDS)).toBe(false)
	end)

	it("lets a car fall as far as it likes", function()
		local isFine = true
		local height, speed = 0, 0
		for _ = 1, 30 do
			speed += workspace.Gravity * CHECK
			height -= speed * CHECK
			isFine = guard:Check(
				CFrame.new(0, height, 0),
				Vector3.new(0, -speed, 0),
				Vector3.zero,
				CHECK
			) and isFine
		end

		expect(isFine).toBe(true)
	end)

	it("stops a car that flies up", function()
		expect(guard:Check(CFrame.new(0, 90, 0), Vector3.new(0, 900, 0), Vector3.zero, CHECK)).toBe(
			false
		)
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

	it("stops a car at once that spins as no crash can make it", function()
		expect(go(1, 10, 31)).toBe(false)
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
