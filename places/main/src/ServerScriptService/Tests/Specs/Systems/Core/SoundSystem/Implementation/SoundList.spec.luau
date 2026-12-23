--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SoundList =
	require("@game/ServerScriptService/Modules/Systems/Core/SoundSystem/Implementation/SoundList")

-- The loudest an AudioPlayer can be
const LOUDEST = 3

describe("SoundList", function()
	it("has a clip that can play for every sound", function()
		for _, sound in SoundList.Sounds do
			expect(#sound.Clips).toBeGreaterThan(0)
			expect(sound.AtOnce).toBeGreaterThan(0)
			for _, clip in sound.Clips do
				expect(clip.From).toBeGreaterThanOrEqual(0)
				expect(clip.To).toBeGreaterThan(clip.From)
				expect(clip.Speed).toBeGreaterThan(0)
				expect(clip.Volume).toBeGreaterThan(0)
				expect(clip.Volume).toBeLessThanOrEqual(LOUDEST)
			end
		end
	end)
end)
