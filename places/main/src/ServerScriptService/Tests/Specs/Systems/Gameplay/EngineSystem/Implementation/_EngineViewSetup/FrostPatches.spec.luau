--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FrostPatches = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/Implementation/_EngineViewSetup/FrostPatches"
)

const MOST = 0.6
const EYES, WIDE = { 0.17, 0.84 }, 0.22
const ALL = 220

local function covered(cover: number): { FrostPatches.Patch }
	local there = {}
	for _, patch in FrostPatches.place(EYES, WIDE, MOST) do
		if FrostPatches.strength(patch, cover) > 0.5 then
			table.insert(there, patch)
		end
	end
	return there
end

-- How far down the frost comes, as a part of the glass's height, on average and at
-- its lowest between two places of its width
local function depth(cover: number, from: number, to: number): (number, number)
	local sum, count, lowest = 0, 0, 0
	for _, patch in covered(cover) do
		if patch.X >= from and patch.X <= to then
			sum += patch.Y
			count += 1
			lowest = math.max(lowest, patch.Y)
		end
	end
	return if count > 0 then sum / count else 0, lowest
end

describe("FrostPatches", function()
	it("covers the share of the glass that it is asked for", function()
		expect(#covered(0)).toBe(0)
		for _, cover in { 0.1, 0.25, 0.4, 0.6 } do
			expect(#covered(cover) / ALL).toBeGreaterThan(cover - 0.04)
			expect(#covered(cover) / ALL).toBeLessThanOrEqual(cover)
		end
	end)

	it("never has a patch more than the most that can be covered", function()
		expect(#FrostPatches.place(EYES, WIDE, MOST)).toBeLessThanOrEqual(MOST * ALL + 1)
	end)

	it("lets the driver and the passenger see the road through the worst of it", function()
		for _, eye in EYES do
			local _, lowest = depth(MOST, eye - 0.05, eye + 0.05)
			-- The horizon is at half of the glass's height.
			expect(lowest).toBeLessThan(0.45)
		end
		local _, between = depth(MOST, 0.45, 0.55)
		expect(between).toBeGreaterThan(0.75)
	end)

	it("melts from the bottom edge up, everywhere", function()
		for _, part in { { 0, 0.33 }, { 0.33, 0.67 }, { 0.67, 1 } } do
			local before = 1
			for cover = MOST, 0.1, -0.1 do
				local average = depth(cover, part[1], part[2])
				expect(average).toBeLessThan(before)
				before = average
			end
			expect(before).toBeLessThan(0.2)
		end
	end)

	it("brings each patch in softly", function()
		local patch = FrostPatches.place(EYES, WIDE, MOST)[50]

		expect(FrostPatches.strength(patch, patch.From)).toBe(0)
		expect(FrostPatches.strength(patch, patch.From + 0.025)).toBeCloseTo(0.5, 5)
		expect(FrostPatches.strength(patch, patch.From + 0.06)).toBe(1)
	end)

	it("is the same picture every time", function()
		local first = FrostPatches.place(EYES, WIDE, MOST)

		expect(FrostPatches.place(EYES, WIDE, MOST)).toEqual(first)
	end)
end)
