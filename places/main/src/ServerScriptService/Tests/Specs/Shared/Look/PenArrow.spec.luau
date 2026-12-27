--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PenArrow = require("@game/ServerScriptService/Modules/Shared/Look/PenArrow")

-- The two ends of a stroke, the first one first
local function endsOf(stroke: PenArrow.Stroke): (Vector2, Vector2)
	local angle = math.rad(stroke.Turn)
	local half = Vector2.new(math.cos(angle), math.sin(angle)) * stroke.Length / 2
	return stroke.Middle - half, stroke.Middle + half
end

local function expectNear(at: Vector2, wanted: Vector2)
	expect((at - wanted).Magnitude).toBeLessThan(0.001)
end

describe("PenArrow.strokes", function()
	const FROM, TO = Vector2.new(20, 200), Vector2.new(120, 160)
	const strokes = PenArrow.strokes(FROM, TO, 15)

	it("draws one line from end to end without a gap", function()
		local last = FROM
		for index = 1, 4 do
			local from, to = endsOf(strokes[index])
			expectNear(from, last)
			last = to
		end
		expectNear(last, TO)
	end)

	it("ends both strokes of the head in the tip", function()
		expect(#strokes).toBe(6)
		for index = 5, 6 do
			local from, to = endsOf(strokes[index])
			expectNear(to, TO)
			expect(strokes[index].Length).toBeCloseTo(15, 3)
			-- They point back along the line, and not past the tip.
			expect((from - TO):Dot(FROM - TO)).toBeGreaterThan(0)
		end
	end)
end)
