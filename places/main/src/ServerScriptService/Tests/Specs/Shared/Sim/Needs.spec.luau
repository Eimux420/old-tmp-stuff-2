--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")

type Bars = Needs.Bars
type Situation = Needs.Situation

-- The outfits of file 02, section 5.4.
const STARTER, FIRST_UPGRADE, FULL_GEAR = 8, 17, 25

local function barsAt(warmth: number, hunger: number?): Bars
	const full = Needs.add(Needs.forNewPlayer(), { Warmth = 100, Hunger = 100 })
	return Needs.add(full, {
		Warmth = warmth - 100,
		Hunger = (hunger or 100) - 100,
	})
end

local function standingIn(exposure: number, clothing: number?): Situation
	return { Exposure = exposure, ClothingWarmth = clothing or STARTER }
end

local function stepFor(bars: Bars, situation: Situation, seconds: number): Bars
	for _ = 1, seconds do
		bars = Needs.step(bars, situation, 1)
	end
	return bars
end

-- Minutes until a full bar is empty, as the tables of file 02 count them.
local function minutesUntilFrozen(exposure: number, clothing: number): number
	return 100 / -Needs.warmthChange(barsAt(100), standingIn(exposure, clothing))
end

describe("Needs in the cold", function()
	it("empties a full bar in the minutes of the plan's table", function()
		const rows = {
			{ Exposure = -5, Starter = 13, Upgrade = 28, Full = 42 },
			{ Exposure = -15, Starter = 8, Upgrade = 17, Full = 25 },
			{ Exposure = -25, Starter = 6, Upgrade = 12, Full = 18 },
			{ Exposure = -45, Starter = 4, Upgrade = 8, Full = 11 },
		}
		for _, row in rows do
			expect({
				Exposure = row.Exposure,
				Starter = math.round(minutesUntilFrozen(row.Exposure, STARTER)),
				Upgrade = math.round(minutesUntilFrozen(row.Exposure, FIRST_UPGRADE)),
				Full = math.round(minutesUntilFrozen(row.Exposure, FULL_GEAR)),
			}).toEqual(row)
		end
	end)

	it("empties the bar in twice the time at 50 percent, and not at all at 0", function()
		local situation = standingIn(-15)
		situation.ColdPercent = 50
		expect(Needs.emptyBar(stepFor(barsAt(10), situation, 95))).toBeNil()
		expect(Needs.emptyBar(stepFor(barsAt(10), situation, 97))).toBe("Warmth")

		situation.ColdPercent = 0
		expect(stepFor(barsAt(10), situation, 600).Warmth).toBe(10)
	end)

	it("takes 8 minutes at -15 °C in the starter clothes, second by second", function()
		-- Hunger stays above 40% all the time, so it doesn't make it faster.
		const nearlyFrozen = stepFor(barsAt(100), standingIn(-15), 8 * 60 - 2)
		expect(Needs.emptyBar(nearlyFrozen)).toBeNil()
		expect(Needs.emptyBar(stepFor(nearlyFrozen, standingIn(-15), 4))).toBe("Warmth")
	end)

	it("feels colder in the wind, up to 16 °C", function()
		expect(Needs.outdoors(-10, 0)).toBe(-10)
		expect(Needs.outdoors(-10, 5)).toBe(-14)
		expect(Needs.outdoors(-10, 20)).toBe(-26)
		expect(Needs.outdoors(-10, 24)).toBe(-26)
	end)

	it("is faster for a hungry player and slower for a new one", function()
		const usual = Needs.warmthChange(barsAt(100), standingIn(-15))
		expect(Needs.warmthChange(barsAt(100, 39), standingIn(-15))).toBeCloseTo(usual * 1.1)
		expect(Needs.warmthChange(barsAt(100, 40), standingIn(-15))).toBeCloseTo(usual)

		const rookie = standingIn(-15)
		rookie.IsRookie = true
		expect(Needs.warmthChange(barsAt(100), rookie)).toBeCloseTo(usual * 0.7)
	end)

	it("is slower after a hot drink or a hot meal, together at most by 60%", function()
		const usual = Needs.warmthChange(barsAt(100), standingIn(-15))
		local function withBuffs(buffs: { Needs.Buff }): number
			const situation = standingIn(-15)
			situation.Buffs = buffs
			return Needs.warmthChange(barsAt(100), situation)
		end
		expect(withBuffs({ "WarmDrink" })).toBeCloseTo(usual * 0.5)
		expect(withBuffs({ "WellFed" })).toBeCloseTo(usual * 0.85)
		expect(withBuffs({ "WarmDrink", "WellFed" })).toBeCloseTo(usual * 0.4)
	end)

	it("keeps a well dressed player warm while they work hard", function()
		const working = standingIn(-15, FULL_GEAR)
		working.IsWorkingHard = true
		expect(Needs.warmthChange(barsAt(50), working)).toBeCloseTo(1)

		const thinlyDressed = standingIn(-15, STARTER)
		thinlyDressed.IsWorkingHard = true
		expect(Needs.warmthChange(barsAt(50), thinlyDressed)).toBeCloseTo(-7.5)
	end)
end)

describe("Needs in the warm", function()
	it("fills the bar as fast as the plan's table says", function()
		-- Beside the stove, in a heated room, in the Kettu and in the van.
		for exposure, change in { [37] = 66, [22] = 21, [24] = 27, [20] = 15 } do
			expect(Needs.warmthChange(barsAt(30), standingIn(exposure))).toBeCloseTo(change)
		end
	end)

	it("never fills it by more than 80% a minute", function()
		expect(Needs.warmthChange(barsAt(30), standingIn(80))).toBe(80)
	end)

	it("leaves the bar as it is between 10 and 15 °C", function()
		for _, exposure in { 10, 12, 15 } do
			expect(Needs.warmthChange(barsAt(30), standingIn(exposure))).toBeCloseTo(0)
		end
	end)

	it("stops at a full bar", function()
		expect(stepFor(barsAt(99), standingIn(37), 30).Warmth).toBe(100)
	end)
end)

describe("Needs and hunger", function()
	it("lasts 30 minutes, and less with work, running and shivering", function()
		const usual = Needs.hungerChange(barsAt(100), standingIn(20))
		expect(usual).toBeCloseTo(-100 / 30)

		const busy = standingIn(20)
		busy.IsWorkingHard = true
		busy.IsSprinting = true
		expect(Needs.hungerChange(barsAt(34), busy)).toBeCloseTo(usual * 1.5 * 1.25 * 1.5)
	end)

	it("comes up again with food, and not over the top", function()
		expect(Needs.add(barsAt(50, 30), { Hunger = 45, Warmth = 20 })).toEqual(barsAt(70, 75))
		expect(Needs.add(barsAt(50, 80), { Hunger = 45 }).Hunger).toBe(100)
	end)
end)

describe("Needs with a low bar", function()
	it("names the stages at the plan's numbers", function()
		const stages = {}
		for _, warmth in { 100, 50, 49, 35, 34, 1 } do
			table.insert(stages, Needs.warmthStage(barsAt(warmth)))
		end
		expect(stages).toEqual({ "Warm", "Warm", "Chilly", "Chilly", "Shivering", "Shivering" })
		expect(Needs.hungerStage(barsAt(100, 40))).toBe("Fed")
		expect(Needs.hungerStage(barsAt(100, 39))).toBe("Hungry")
		expect(Needs.hungerStage(barsAt(100, 19))).toBe("Starving")
	end)

	it("brings frostnip after 10 seconds below 15%, until warmth is above 50%", function()
		const neither = standingIn(12)
		expect(Needs.warmthStage(stepFor(barsAt(14), neither, 9))).toBe("Shivering")
		const frostnipped = stepFor(barsAt(14), neither, 10)
		expect(Needs.warmthStage(frostnipped)).toBe("Frostnip")
		expect(Needs.warmthStage(Needs.add(frostnipped, { Warmth = 36 }))).toBe("Frostnip")
		expect(Needs.warmthStage(Needs.add(frostnipped, { Warmth = 37 }))).toBe("Warm")
	end)

	it("counts the 10 seconds afresh when the player warms up in between", function()
		const neither = standingIn(12)
		local bars = stepFor(barsAt(14), neither, 9)
		bars = stepFor(Needs.add(bars, { Warmth = 2 }), neither, 1)
		bars = stepFor(Needs.add(bars, { Warmth = -2 }), neither, 9)
		expect(Needs.warmthStage(bars)).toBe("Shivering")
	end)

	it("slows the player down", function()
		expect(Needs.effects(barsAt(35, 20))).toEqual({ Speed = 1, CanSprint = true, WorkTime = 1 })
		expect(Needs.effects(barsAt(34))).toEqual({ Speed = 1, CanSprint = true, WorkTime = 1.3 })
		expect(Needs.effects(barsAt(100, 19))).toEqual({
			Speed = 0.85,
			CanSprint = true,
			WorkTime = 1,
		})

		const worst = Needs.effects(stepFor(barsAt(14, 19), standingIn(12), 10))
		expect(worst.Speed).toBeCloseTo(0.8 * 0.85)
		expect(worst.CanSprint).toBe(false)
		expect(worst.WorkTime).toBe(1.6)
	end)
end)

describe("Needs at the start and after fainting", function()
	it("lets a new player feel the first frost within a minute", function()
		const outdoors = standingIn(Needs.outdoors(-13, 5))
		outdoors.IsRookie = true
		const bars = Needs.forNewPlayer()
		expect(Needs.warmthStage(bars)).toBe("Warm")
		expect(Needs.warmthStage(stepFor(bars, outdoors, 60))).toBe("Chilly")
	end)

	it("lets a new player get hungry in the first ten minutes, and later after a slice", function()
		const indoors = standingIn(20)
		const bars = Needs.forNewPlayer()
		expect(Needs.hungerStage(stepFor(bars, indoors, 10 * 60))).toBe("Fed")
		expect(Needs.hungerStage(stepFor(bars, indoors, 11 * 60))).toBe("Hungry")

		const fed = Needs.add(bars, { Hunger = 12 })
		expect(Needs.hungerStage(stepFor(fed, indoors, 14 * 60))).toBe("Fed")
	end)

	it("gives a player who comes back a full warmth bar and some food", function()
		expect(Needs.afterBreak(barsAt(3, 10))).toEqual(barsAt(100, 60))
		expect(Needs.afterBreak(barsAt(3, 80))).toEqual(barsAt(100, 80))
	end)

	it("brings both bars up to half when a player wakes up at home", function()
		const frozen = stepFor(barsAt(5, 20), standingIn(-45), 60)
		expect(Needs.emptyBar(frozen)).toBe("Warmth")
		expect(Needs.afterFainting(frozen)).toEqual(barsAt(50, 50))
		expect(Needs.emptyBar(barsAt(60, 0))).toBe("Hunger")
		expect(Needs.afterFainting(barsAt(60, 0))).toEqual(barsAt(60, 50))
	end)

	it("leaves the bars it was given as they were", function()
		const bars = barsAt(40, 40)
		Needs.step(bars, standingIn(-15), 5)
		Needs.add(bars, { Warmth = 10 })
		expect(bars).toEqual(barsAt(40, 40))
	end)
end)
