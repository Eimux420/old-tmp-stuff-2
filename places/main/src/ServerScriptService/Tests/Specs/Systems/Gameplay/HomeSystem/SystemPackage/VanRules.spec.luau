--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const VanRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/VanRules")

const FARM = Vector3.zero
const VILLAGE = Vector3.new(3500, 0, 0)

describe("The van after somebody fainted", function()
	it("comes home when nobody else is out there", function()
		expect(VanRules.isNeeded(VILLAGE, FARM, {})).toBe(false)
		expect(VanRules.isNeeded(VILLAGE, FARM, { Vector3.new(60, 0, 20) })).toBe(false)
	end)

	it("stays with a friend who is nearer to it than to the farm", function()
		local inTheShop = VILLAGE + Vector3.new(30, 0, 40)
		expect(VanRules.isNeeded(VILLAGE, FARM, { Vector3.new(60, 0, 20), inTheShop })).toBe(true)
	end)
end)
