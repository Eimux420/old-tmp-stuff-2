--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const VanRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/SystemPackage/VanRules")

const FARM = Vector3.zero
const OTHER_FARM = Vector3.new(0, 0, 1500)
const VILLAGE = Vector3.new(3500, 0, 0)
const IN_THE_SHOP = VILLAGE + Vector3.new(30, 0, 40)
const AT_HOME = { At = Vector3.new(60, 0, 20), Else = { FARM } }

describe("The van after somebody fainted", function()
	it("comes home when nobody else is out there", function()
		expect(VanRules.isNeeded(VILLAGE, {})).toBe(false)
		expect(VanRules.isNeeded(VILLAGE, { AT_HOME })).toBe(false)
	end)

	it("stays with a friend who is nearer to it than to the farm", function()
		local friend = { At = IN_THE_SHOP, Else = { FARM } }
		expect(VanRules.isNeeded(VILLAGE, { AT_HOME, friend })).toBe(true)
	end)

	it("stays with a friend from another farm who came along in it", function()
		local neighbour = { At = IN_THE_SHOP, Else = { FARM, OTHER_FARM } }
		expect(VanRules.isNeeded(VILLAGE, { neighbour })).toBe(true)
	end)

	it("comes home when that friend has a van of their own there", function()
		local ownVan = IN_THE_SHOP + Vector3.new(10, 0, 0)
		local neighbour = { At = IN_THE_SHOP, Else = { FARM, OTHER_FARM, ownVan } }
		expect(VanRules.isNeeded(VILLAGE, { neighbour })).toBe(false)
	end)

	it("comes home when that friend is at one of the farms", function()
		for _, place in { FARM, OTHER_FARM } do
			local neighbour = { At = place + Vector3.new(20, 0, 5), Else = { FARM, OTHER_FARM } }
			expect(VanRules.isNeeded(VILLAGE, { neighbour })).toBe(false)
		end
	end)
end)
