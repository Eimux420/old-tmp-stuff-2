--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HandReach =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/HandReach")

const EYES = CFrame.new(4200, 905, -4000) * CFrame.Angles(0, 1.2, 0)
const GOAL = Vector3.new(0, -0.5, -1.7)

describe("HandReach.goalOf", function()
	it("goes the way of something that is further away than an arm", function()
		local place = Vector3.new(1, -3, -4)
		local goal = HandReach.goalOf(EYES, EYES * place)

		expect(goal.Unit:FuzzyEq(place.Unit, 0.001)).toBe(true)
		expect(goal.Magnitude).toBeLessThan(2)
	end)

	it("touches something near with the tips of the fingers", function()
		local goal = HandReach.goalOf(EYES, EYES * Vector3.new(0, 0, -1.8))
		expect(goal.Z).toBeCloseTo(-1.38)
	end)

	it("never comes into the eyes", function()
		local goal = HandReach.goalOf(EYES, EYES * Vector3.new(0, 0, -0.3))
		expect(goal.Z).toBeLessThan(-0.8)
	end)
end)

describe("HandReach.at", function()
	it("goes out, touches, and is back after a third of a second", function()
		local rest = HandReach.Rest
		local first = HandReach.at(0, rest, GOAL) :: Vector3
		expect(first:FuzzyEq(rest, 0.001)).toBe(true)
		expect(HandReach.at(0.12, rest, GOAL)).toEqual(GOAL)
		expect(HandReach.at(0.36, rest, GOAL)).toBeNil()
	end)

	it("never jumps", function()
		local last = HandReach.Rest
		for frame = 1, 33 do
			local at = HandReach.at(frame / 100, HandReach.Rest, GOAL) :: Vector3
			expect((at - last).Magnitude).toBeLessThan(0.45)
			last = at
		end
		expect(last:FuzzyEq(HandReach.Rest, 0.3)).toBe(true)
	end)

	it("goes on from where the hand is when somebody presses again", function()
		local start = Vector3.new(0.4, -1, -1)
		local first = HandReach.at(0, start, GOAL) :: Vector3
		expect(first:FuzzyEq(start, 0.001)).toBe(true)
	end)
end)
