--!strict

const Lighting = game:GetService("Lighting")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

-- Read from the place itself, because Roblox can overrule its file: with the old
-- Technology setting on Future, it turns PrioritizeLightingQuality on by itself.
describe("the light of the place", function()
	it("stands the sun as low as at noon in winter", function()
		local height = math.deg(math.asin(Lighting:GetSunDirection().Y))

		expect(height).toBeGreaterThan(9)
		expect(height).toBeLessThan(11)
	end)

	it("lets the sun and the car lights throw real shadows", function()
		expect(Lighting.GlobalShadows).toBe(true)
		expect(Lighting.LightingStyle).toBe(Enum.LightingStyle.Realistic)
	end)

	it("lets a weak phone give up light before view distance", function()
		expect(Lighting.PrioritizeLightingQuality).toBe(false)
	end)
end)
