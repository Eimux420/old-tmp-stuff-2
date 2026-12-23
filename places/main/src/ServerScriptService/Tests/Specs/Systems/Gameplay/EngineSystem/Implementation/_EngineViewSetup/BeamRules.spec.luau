--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BeamRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/BeamRules"
)

describe("BeamRules", function()
	it("shows a patch that is soft at both ends and reaches 143 studs", function()
		local stops = BeamRules.Stops
		expect(stops[1].Share).toBe(0)
		expect(stops[#stops].Share).toBe(0)
		expect(stops[#stops].Ahead).toBe(143)
		for number = 2, #stops do
			expect(stops[number].Ahead).toBeGreaterThan(stops[number - 1].Ahead)
			expect(stops[number].Half).toBeGreaterThanOrEqual(stops[number - 1].Half)
		end
	end)

	it("needs no light of Roblox at the speed of the road", function()
		expect(BeamRules.lampShareAt(0)).toBe(1)
		expect(BeamRules.lampShareAt(10)).toBe(1)
		for _, speed in { 30, 50, 70, 120 } do
			expect(BeamRules.lampShareAt(speed)).toBe(0)
		end
	end)

	it("shows the patch at night, and hardly by day", function()
		for _, hour in { 0, 3, 6.9, 17, 23.9 } do
			expect(BeamRules.patchShareAt(hour)).toBe(1)
		end
		for _, hour in { 9, 12, 15 } do
			expect(BeamRules.patchShareAt(hour)).toBeLessThan(0.2)
		end
		local dusk = BeamRules.patchShareAt(16.25)
		expect(dusk).toBeGreaterThan(0.2)
		expect(dusk).toBeLessThan(1)
	end)

	it("lets the light past a trunk or a pole, and not past a house", function()
		expect(BeamRules.isWide(Vector3.new(2, 30, 2))).toBe(false)
		expect(BeamRules.isWide(Vector3.new(0.6, 6, 0.6))).toBe(false)
		expect(BeamRules.isWide(Vector3.new(1, 12, 30))).toBe(true)
		expect(BeamRules.isWide(Vector3.new(30, 12, 40))).toBe(true)
	end)

	it("knows a wall from a hill", function()
		expect(BeamRules.isSteep(Vector3.zAxis)).toBe(true)
		expect(BeamRules.isSteep(Vector3.yAxis)).toBe(false)
		expect(BeamRules.isSteep(Vector3.new(0.6, 0.8, 0))).toBe(false)
	end)
end)
