--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RowPlace = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/DrivingScreen/RowPlace"
)

-- Five small buttons, as on a phone, and five large ones
const SMALL, LARGE = Vector2.new(316, 50), Vector2.new(416, 62)

describe("the free place next to the row of buttons", function()
	it("should be at its left on a phone, clear of the handbrake", function()
		expect(RowPlace.nextTo(SMALL, true, false)).toEqual(Vector2.new(336, 4))
	end)

	it("should be under it on a phone while the engine is being started", function()
		expect(RowPlace.nextTo(SMALL, true, true)).toEqual(Vector2.new(16, 58))
	end)

	it("should always be under it on a larger screen", function()
		expect(RowPlace.nextTo(LARGE, false, false)).toEqual(Vector2.new(16, 70))
		expect(RowPlace.nextTo(LARGE, false, true)).toEqual(Vector2.new(16, 70))
	end)
end)
