--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SoundRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SoundSystem/SystemPackage/SoundRules")

local function voice(id: string, rank: number, loudness: number, started: number): SoundRules.Voice
	return { Id = id, Rank = rank, Loudness = loudness, Started = started }
end

describe("SoundRules.makeRoom", function()
	it("plays beside the others while there is room", function()
		local mayPlay, leaves =
			SoundRules.makeRoom({ voice("Wind", 1, 1, 0) }, voice("Step", 1, 1, 1), 2, 8)
		expect(mayPlay).toBe(true)
		expect(leaves).toBeNil()
	end)

	it("doesn't play what nobody hears", function()
		expect((SoundRules.makeRoom({}, voice("Step", 1, 0, 1), 2, 8))).toBe(false)
	end)

	it("lets the least important one go when a phone is full", function()
		local voices =
			{ voice("Door", 2, 0.2, 0), voice("Step", 1, 0.9, 1), voice("Bell", 3, 1, 2) }
		local mayPlay, leaves = SoundRules.makeRoom(voices, voice("Click", 3, 1, 3), 3, 3)
		expect(mayPlay).toBe(true)
		expect(leaves).toBe(2)
	end)

	it("keeps the more important ones", function()
		local voices = { voice("Door", 2, 0.2, 0), voice("Bell", 3, 1, 2) }
		expect((SoundRules.makeRoom(voices, voice("Step", 1, 1, 3), 3, 2))).toBe(false)
	end)

	it("takes the place of the quietest of its own kind", function()
		local voices =
			{ voice("Step", 1, 0.8, 0), voice("Step", 1, 0.1, 1), voice("Wind", 1, 0.05, 0) }
		local mayPlay, leaves = SoundRules.makeRoom(voices, voice("Step", 1, 0.5, 2), 2, 8)
		expect(mayPlay).toBe(true)
		expect(leaves).toBe(2)
		expect((SoundRules.makeRoom(voices, voice("Step", 1, 0.05, 2), 2, 8))).toBe(false)
	end)

	it("lets the oldest of equal ones go", function()
		local voices = { voice("Click", 3, 1, 5), voice("Click", 3, 1, 4) }
		local _, leaves = SoundRules.makeRoom(voices, voice("Click", 3, 1, 6), 2, 8)
		expect(leaves).toBe(2)
	end)
end)

describe("SoundRules.loudnessAt", function()
	it("is full when near and silent from far on", function()
		expect(SoundRules.loudnessAt(60, 0)).toBe(1)
		expect(SoundRules.loudnessAt(60, 5)).toBe(1)
		expect(SoundRules.loudnessAt(60, 60)).toBe(0)
		expect(SoundRules.loudnessAt(60, 500)).toBe(0)
	end)

	it("is what the curve of the speaker says", function()
		for distance, loudness in SoundRules.curve(60) do
			expect(SoundRules.loudnessAt(60, distance)).toBeCloseTo(loudness)
		end
	end)
end)

describe("SoundRules.seamAt", function()
	const clip: SoundRules.Clip = { Asset = "", From = 1, To = 11, Volume = 1, Speed = 1 }

	it("is silent where the recording begins again, and full between", function()
		expect(SoundRules.seamAt(clip, 2, 1)).toBe(0)
		expect(SoundRules.seamAt(clip, 2, 2)).toBeCloseTo(0.5)
		expect(SoundRules.seamAt(clip, 2, 6)).toBe(1)
		expect(SoundRules.seamAt(clip, 2, 11)).toBe(0)
	end)

	it("leaves a recording alone that is made for it", function()
		expect(SoundRules.seamAt(clip, 0, 1)).toBe(1)
	end)
end)
