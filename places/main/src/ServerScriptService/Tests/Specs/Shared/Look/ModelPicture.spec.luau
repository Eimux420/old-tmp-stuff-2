--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ModelPicture = require("@game/ServerScriptService/Modules/Shared/Look/ModelPicture")

describe("distance", function()
	it("should be further away from something larger", function()
		const near = ModelPicture.distance(Vector3.one)
		expect(near).toBeGreaterThan(1)
		expect(ModelPicture.distance(3 * Vector3.one)).toBeCloseTo(3 * near)
	end)
end)

describe("sizeSeen", function()
	const LONG = Vector3.new(0.4, 1.3, 0.1)

	it("should be the size itself for something that isn't turned", function()
		expect(ModelPicture.sizeSeen(CFrame.identity, LONG)).toEqual(LONG)
	end)

	it("should be as wide as something is long that lies on its side", function()
		const seen = ModelPicture.sizeSeen(CFrame.Angles(0, 0, math.pi / 2), LONG)
		expect(seen.X).toBeCloseTo(1.3)
		expect(seen.Y).toBeCloseTo(0.4)
		expect(seen.Z).toBeCloseTo(0.1)
	end)
end)

describe("distanceTo", function()
	it("should be nearer to something long in a wide picture than in a square one", function()
		const seen = Vector3.new(1.3, 0.4, 0.1)
		expect(ModelPicture.distanceTo(seen, 3)).toBeLessThan(ModelPicture.distanceTo(seen, 1))
	end)

	it("should be so far that something high fits, too", function()
		const high, low = Vector3.new(1, 1, 0), Vector3.new(1, 0.2, 0)
		expect(ModelPicture.distanceTo(high, 3)).toBeGreaterThan(ModelPicture.distanceTo(low, 3))
	end)
end)
