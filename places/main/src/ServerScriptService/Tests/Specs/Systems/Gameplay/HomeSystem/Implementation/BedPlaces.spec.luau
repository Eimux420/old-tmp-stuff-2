--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BedPlaces = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/BedPlaces"
)
const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)

-- Where somebody stands who gets up, from the middle of their bed
const FOOT_OF_BED = Vector3.new(0, 3, -5.2)

describe("BedPlaces.wayOut", function()
	it("shows everybody who gets up the doorway of their own room", function()
		-- The wall between the two rooms with beds
		local between = FarmLayout.InnerWalls[2].Middle.Position.Z
		for _, bed in FarmLayout.Beds do
			local spot = bed * FOOT_OF_BED
			local way = BedPlaces.wayOut(spot)
			expect(((spot + way).Z < between) == (spot.Z < between)).toBe(true)
			-- Away from the bed, and neither up nor down
			expect(way:Dot(bed.LookVector) > 0).toBe(true)
			expect(way.Y).toBeCloseTo(0)
		end
	end)

	it("looks straight ahead from the beds opposite a doorway", function()
		for _, bed in { FarmLayout.Beds[1], FarmLayout.Beds[3] } do
			local way = BedPlaces.wayOut(bed * FOOT_OF_BED)
			expect(way.Unit:Dot(bed.LookVector)).toBeCloseTo(1)
		end
	end)
end)
