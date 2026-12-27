--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HandSway =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandSway")

const FRAME = 1 / 60
const FILTER, GEARBOX = 0.5, 28 -- kg

type Turned = { Most: number, Last: number, After: number }

-- Half a second of turning to the left, and then a second of standing still
local function turnAround(mass: number, frame: number, rate: number): Turned
	local sway = HandSway.new(mass)
	local most = 0
	for _ = 1, 0.5 / frame do
		sway:Update(frame, rate * frame, 0)
		most = math.max(most, math.abs(sway.Behind))
	end
	local last = sway.Behind
	local after = 0
	for _ = 1, 1.5 / frame do
		sway:Update(frame, 0, 0)
		after = math.max(after, sway.Behind)
	end
	expect(math.abs(sway.Behind)).toBeLessThan(math.rad(0.2))
	return { Most = most, Last = last, After = after }
end

describe("a thing in the hands of somebody who turns", function()
	it("stays behind, a heavy one more than a light one", function()
		local heavy = turnAround(GEARBOX, FRAME, 2)
		local light = turnAround(FILTER, FRAME, 2)

		-- The body turns to the left, so the thing is to the right of its place.
		expect(heavy.Last).toBeLessThan(math.rad(-5))
		expect(light.Last).toBeLessThan(0)
		expect(heavy.Most).toBeGreaterThan(2 * light.Most)
	end)

	it("swings a little past its place, and then rests there", function()
		expect(turnAround(GEARBOX, FRAME, 2).After).toBeGreaterThan(math.rad(0.3))
	end)

	it("never stays far behind, however quickly somebody looks around", function()
		for _, frame in { 1 / 144, 1 / 60, 1 / 20, 1 / 8 } do
			expect(turnAround(GEARBOX, frame, 30).Most).toBeLessThanOrEqual(math.rad(12))
		end
	end)
end)

describe("a thing in the hands of somebody who walks", function()
	-- The least and the most that it is below its place in two seconds of walking
	local function walk(mass: number, speed: number): (number, number)
		local sway = HandSway.new(mass)
		for _ = 1, 120 do
			sway:Update(FRAME, 0, speed)
		end
		local least, most = math.huge, 0
		for _ = 1, 120 do
			sway:Update(FRAME, 0, speed)
			local below = sway:At()
			least, most = math.min(least, below), math.max(most, below)
		end
		return least, most
	end

	it("dips with the steps, a heavy one deeper", function()
		local least, most = walk(GEARBOX, 8.4)
		local _, light = walk(FILTER, 12)

		expect(least).toBeLessThan(0.01)
		expect(most).toBeGreaterThan(0.08)
		expect(light).toBeLessThan(0.03)
	end)

	it("is still while they stand", function()
		local least, most = walk(GEARBOX, 0)

		expect(most - least).toBeLessThan(0.001)
	end)
end)

describe("a thing that was just taken", function()
	-- How far below its place it is after so many seconds
	local function after(mass: number, seconds: number): number
		local sway = HandSway.new(mass)
		for _ = 1, seconds / FRAME do
			sway:Update(FRAME, 0, 0)
		end
		return (sway:At())
	end

	it("comes up from below, a heavy one slowly", function()
		expect(after(GEARBOX, 0)).toBeGreaterThan(0.4)
		expect(after(GEARBOX, 0.2)).toBeGreaterThan(0.1)
		expect(after(GEARBOX, 1)).toBeLessThan(0.01)
		expect(after(FILTER, 0.2)).toBeLessThan(0.01)
	end)
end)
