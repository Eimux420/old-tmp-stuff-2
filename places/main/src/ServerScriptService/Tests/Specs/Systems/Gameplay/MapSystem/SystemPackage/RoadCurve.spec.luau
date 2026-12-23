--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RoadCurve =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/RoadCurve")

describe("RoadCurve", function()
	it("walks a straight road in even steps, up to its last point", function()
		local steps = RoadCurve.walk({ Vector2.zero, Vector2.new(0, 45) }, 10)

		expect(#steps).toBe(6)
		for index = 1, 5 do
			expect(steps[index].Place.Y).toBeCloseTo(10 * (index - 1))
			expect(steps[index].Along).toBeCloseTo(10 * (index - 1))
			expect(steps[index].Way.Y).toBeCloseTo(1)
		end
		expect(steps[6].Place.Y).toBeCloseTo(45)
		expect(steps[6].Along).toBeCloseTo(45)
	end)

	it("goes through each point of a bend, and never jumps", function()
		local points = { Vector2.zero, Vector2.new(100, 0), Vector2.new(170, 70) }
		local steps = RoadCurve.walk(points, 5)

		for _, point in points do
			local nearest = math.huge
			for _, step in steps do
				nearest = math.min(nearest, (step.Place - point).Magnitude)
			end
			expect(nearest).toBeLessThan(2.6)
		end
		for index = 2, #steps do
			local gap = (steps[index].Place - steps[index - 1].Place).Magnitude
			expect(gap).toBeLessThanOrEqual(5.01)
		end
	end)
end)
