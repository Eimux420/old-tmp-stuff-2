--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const pickSpots = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/pickSpots"
)

const SPOTS = { CFrame.new(0, 0, 0), CFrame.new(10, 0, 0), CFrame.new(20, 0, 0) }

describe("pickSpots", function()
	it("picks the nearest spot", function()
		expect(pickSpots({ Vector3.new(19, 0, 500) }, SPOTS)).toEqual({ 3 })
	end)

	it("gives everybody a spot of their own", function()
		local together = { Vector3.zero, Vector3.zero, Vector3.zero }

		expect(pickSpots(together, SPOTS)).toEqual({ 1, 2, 3 })
	end)

	it("lets people share once every spot is taken", function()
		local crowd = { Vector3.zero, Vector3.zero, Vector3.zero, Vector3.new(20, 0, 0) }

		expect(pickSpots(crowd, SPOTS)).toEqual({ 1, 2, 3, 3 })
	end)
end)
