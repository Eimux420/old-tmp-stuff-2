--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const GroundCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/SystemPackage/GroundCatalog"
)
const Places = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/_SeasonTest/_Places"
)
const SeasonTestMap = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/SeasonTestMap"
)

-- Half the length and half the width of a Kettu, to its wheels
const HALF_LENGTH = 5
const HALF_WIDTH = 3

describe("the season test's places", function()
	it("has a spot on dry land every few steps along the shore", function()
		local spots = Places.getShore()

		expect(#spots).toBeGreaterThan(150)
		for _, spot in spots do
			expect(SeasonTestMap.isOnLake(spot.Position)).toBe(false)
			expect(spot.Position.Y).toBeGreaterThan(SeasonTestMap.Water)
		end
	end)

	it("rides over one kind of ground at a time, with all four wheels", function()
		local plan = SeasonTestMap.plan()
		for _, ride in Places.getRides() do
			local ground = GroundCatalog.getById(ride.Ground)
			local across = Vector2.new(-ride.Way.Y, ride.Way.X)
			for ahead = -HALF_LENGTH, Places.Roll + HALF_LENGTH, 2 do
				for side = -HALF_WIDTH, HALF_WIDTH, HALF_WIDTH do
					local place = ride.Place + ahead * ride.Way + side * across
					local slot = SeasonTestMap.getSlot(plan, place)

					expect(`{ride.Ground} at {ahead}: {slot}`).toBe(
						`{ride.Ground} at {ahead}: {ground and ground.Slot}`
					)
				end
			end
		end
	end)

	it("rides over every ground but the forest floor", function()
		local isRidden: { [string]: boolean } = {}
		for _, ride in Places.getRides() do
			isRidden[ride.Ground] = true
		end
		for _, ground in GroundCatalog.List do
			local isIt = isRidden[ground.Id] == true

			expect(`{ground.Id} {isIt}`).toBe(`{ground.Id} {ground.Id ~= "ForestFloor"}`)
		end
	end)
end)
