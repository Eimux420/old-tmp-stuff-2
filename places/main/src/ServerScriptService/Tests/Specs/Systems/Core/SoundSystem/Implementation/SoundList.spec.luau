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
	it("has a clip for every sound but Mirja's", function()
		for id, sound in SoundList.Sounds do
			expect(#sound.Clips > 0).toBe(id ~= "MirjaMumble")
		end
	end)

	it("has only clips that can play", function()
		for _, sound in SoundList.Sounds do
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
