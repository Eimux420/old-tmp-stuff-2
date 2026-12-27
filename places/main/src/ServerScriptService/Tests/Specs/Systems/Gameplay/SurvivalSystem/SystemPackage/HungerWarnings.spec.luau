--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const HungerWarnings = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/HungerWarnings"
)
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const WarningWords = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudClientService/_WarningWords"
)

const HUNGRY = "You are hungry. Eat from your bag, or buy bread at Mirja's shop in the village."
const SLOW = "You are very hungry. You walk slower. Eat something, or buy food at Mirja's shop."
const LAST = "You are about to faint. Eat something now!"

type Hear = (look: HungerWarnings.Look) -> string?

-- Looks once a second for this long, and gives the words at the end. Something else
-- covers them with isCovered.
local function live(
	hear: Hear,
	hunger: number,
	seconds: number,
	other: { IsRookie: boolean?, IsCovered: boolean? }?
): string?
	const bars = Needs.forNewPlayer()
	bars.Hunger = hunger
	local words: string? = nil
	for _ = 1, seconds do
		words = hear({
			Stage = Needs.hungerStage(bars),
			Hunger = hunger,
			IsRookie = not (other and other.IsRookie == false),
			IsShown = not (other and other.IsCovered),
			Seconds = 1,
		})
	end
	return words
end

describe("HungerWarnings", function()
	it("should tell a new player where food is, before they walk slower", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 41, 1)).toBeNil()
		expect(live(hear, 39, 1)).toBe(HUNGRY)
	end)

	it("should say that to new players only", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 39, 1, { IsRookie = false })).toBeNil()
	end)

	it("should tell everybody why they are slow, and that they are about to faint", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 19, 1, { IsRookie = false })).toBe(SLOW)
		expect(live(hear, 7, 1, { IsRookie = false })).toBe(LAST)
	end)

	it("should take the first two away after 12 seconds, and not say them twice", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 39, 12)).toBe(HUNGRY)
		expect(live(hear, 39, 1)).toBeNil()
		expect(live(hear, 25, 60)).toBeNil()
		expect(live(hear, 19, 12)).toBe(SLOW)
		expect(live(hear, 19, 1)).toBeNil()
	end)

	it("should leave the last one there until they eat", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 7, 1)).toBe(LAST)
		expect(live(hear, 1, 300)).toBe(LAST)
		expect(live(hear, 46, 1)).toBeNil()
	end)

	it("should not say it again to somebody who eats a slice each time", function()
		const hear = HungerWarnings.new()
		live(hear, 39, 13)
		for _ = 1, 3 do
			-- What a slice of rye bread makes of it, until it is used up
			expect(live(hear, 52, 216)).toBeNil()
			expect(live(hear, 39, 13)).toBeNil()
		end
		live(hear, 19, 13)
		expect(live(hear, 32, 216)).toBeNil()
		expect(live(hear, 19, 13)).toBeNil()
	end)

	it("should warn again once they had eaten well", function()
		const hear = HungerWarnings.new()
		live(hear, 39, 13)
		live(hear, 19, 13)
		expect(live(hear, 41, 1)).toBeNil()
		expect(live(hear, 19, 1)).toBe(SLOW)
		expect(live(hear, 60, 1)).toBeNil()
		expect(live(hear, 39, 1)).toBeNil()
		expect(live(hear, 61, 1)).toBeNil()
		expect(live(hear, 39, 1)).toBe(HUNGRY)
	end)

	it("should take somebody who eats for somebody who read it", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 39, 2)).toBe(HUNGRY)
		expect(live(hear, 52, 1)).toBeNil()
		expect(live(hear, 39, 1)).toBeNil()
	end)

	it("should not tell somebody that they are hungry who was hungrier before", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 19, 2)).toBe(SLOW)
		expect(live(hear, 31, 13)).toBeNil()
	end)

	it("should say each time that they are about to faint", function()
		const hear = HungerWarnings.new()
		for _ = 1, 3 do
			expect(live(hear, 7, 1)).toBe(LAST)
			expect(live(hear, 8, 1)).toBeNil()
		end
	end)

	it("should say words again that something else covered", function()
		const hear = HungerWarnings.new()
		expect(live(hear, 19, 60, { IsCovered = true })).toBe(SLOW)
		expect(live(hear, 19, 11)).toBe(SLOW)
		live(hear, 19, 8, { IsCovered = true })
		expect(live(hear, 19, 11)).toBe(SLOW)
		expect(live(hear, 19, 1)).toBeNil()
	end)

	it("should not take a phone that slept for somebody who read it", function()
		const hear = HungerWarnings.new()
		const look: HungerWarnings.Look = {
			Stage = "Starving",
			Hunger = 19,
			IsRookie = true,
			IsShown = true,
			Seconds = 600,
		}
		hear(look)
		expect(hear(look)).toBe(SLOW)
	end)

	it("should begin with a line that the marker pen can write", function()
		for _, words in { HUNGRY, SLOW, LAST } do
			expect(WarningWords.write(words).IsMarker).toBe(true)
		end
	end)
end)
