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
