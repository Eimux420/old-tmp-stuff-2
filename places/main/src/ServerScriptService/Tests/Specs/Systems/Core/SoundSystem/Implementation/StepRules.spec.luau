--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SoundList =
	require("@game/ServerScriptService/Modules/Systems/Core/SoundSystem/Implementation/SoundList")
const StepRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SoundSystem/Implementation/StepRules")

const Material = Enum.Material

describe("StepRules", function()
	it("takes more steps a second and louder ones the faster you go", function()
		expect(18 / StepRules.stride(18)).toBeGreaterThan(12 / StepRules.stride(12))
		expect(StepRules.volume(18)).toBe(1)
		expect(StepRules.volume(8)).toBeLessThan(StepRules.volume(12))
	end)

	it("is silent for somebody who stands", function()
		expect(StepRules.isWalking(0.2)).toBe(false)
		expect(StepRules.isWalking(8)).toBe(true)
	end)

	it("sounds like what is under the feet", function()
		expect(StepRules.soundOn(Material.WoodPlanks, nil)).toBe("StepWood")
		expect(StepRules.soundOn(Material.Snow, nil)).toBe("StepSnow")
		expect(StepRules.soundOn(Material.Concrete, nil)).toBe("StepHard")
	end)

	it("believes our own ground more than its material", function()
		-- Fields are made of grass, with snow painted on them in winter.
		expect(StepRules.soundOn(Material.Grass, "FreshSnow")).toBe("StepSnow")
		expect(StepRules.soundOn(Material.Asphalt, "PackedSnow")).toBe("StepSnow")
		expect(StepRules.soundOn(Material.Asphalt, "DryAsphalt")).toBe("StepHard")
	end)

	it("has a sound in the list for each ground", function()
		for _, material in { Material.Snow, Material.Wood, Material.Concrete } do
			expect(SoundList.Sounds[StepRules.soundOn(material, nil)]).toBeDefined()
		end
	end)
end)
