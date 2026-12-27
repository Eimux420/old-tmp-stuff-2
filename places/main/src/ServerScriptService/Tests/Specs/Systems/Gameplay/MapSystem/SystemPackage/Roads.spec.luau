--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Roads =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Roads")

const COUNT, APART = 5, 150

describe("Roads.getNearest", function()
	it("gives the nearest place first, however far it is", function()
		local onRoad = Roads.at("Loop", 2000)
		local aside = Vector2.new(-onRoad.Way.Y, onRoad.Way.X)
		for _, studs in { 10, 100, 250 } do
			local place = onRoad.Place + studs * aside
			local spots = Roads.getNearest(place, COUNT, APART)
			expect(#spots).toBe(COUNT)
			local before = 0
			for _, spot in spots do
				local distance = (spot.Place - place).Magnitude
				expect(distance).toBeGreaterThanOrEqual(before)
				before = distance
			end
			expect((spots[1].Place - place).Magnitude).toBeLessThanOrEqual(studs + 5)
		end
	end)

	it("keeps the places apart, and away from the end of a road", function()
		local spots = Roads.getNearest(Roads.at("Loop", 0).Place, COUNT, APART)
		for number, spot in spots do
			expect(spot.Along).toBeGreaterThanOrEqual(60)
			expect(spot.Along).toBeLessThanOrEqual(Roads.getLength(spot.Road) - 60)
			for other = 1, number - 1 do
				expect((spots[other].Place - spot.Place).Magnitude).toBeGreaterThanOrEqual(APART)
			end
		end
	end)
end)
