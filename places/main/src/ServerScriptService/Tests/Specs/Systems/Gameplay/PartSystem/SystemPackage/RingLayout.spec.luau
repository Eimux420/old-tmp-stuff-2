--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const RingLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/RingLayout"
)

-- The space for rings on a small phone, and how far apart they have to be.
const LOW, HIGH = Vector2.new(150, 150), Vector2.new(550, 300)
const GAP = 60

local function spread(bolts: { Vector2 }): { Vector2 }
	local places: { Vector2 } = {}
	RingLayout.spread(bolts, GAP, LOW, HIGH, places)
	return places
end

-- How far apart the two nearest rings are.
local function nearestPair(places: { Vector2 }): number
	local nearest = math.huge
	for one = 1, #places do
		for two = one + 1, #places do
			nearest = math.min(nearest, (places[one] - places[two]).Magnitude)
		end
	end
	return nearest
end

describe("RingLayout", function()
	it("leaves rings on their bolts where there is room", function()
		local bolts = { Vector2.new(200, 200), Vector2.new(300, 200), Vector2.new(250, 290) }

		expect(spread(bolts)).toEqual(bolts)
	end)

	it.each({
		{
			Case = "the four nuts of a wheel",
			Bolts = {
				Vector2.new(330, 210),
				Vector2.new(358, 210),
				Vector2.new(358, 238),
				Vector2.new(330, 238),
			},
		},
		{
			-- The most bolts one part has.
			Case = "the eight bolts of a cylinder head",
			Bolts = {
				Vector2.new(308, 211),
				Vector2.new(336, 211),
				Vector2.new(364, 211),
				Vector2.new(392, 211),
				Vector2.new(308, 239),
				Vector2.new(336, 239),
				Vector2.new(364, 239),
				Vector2.new(392, 239),
			},
		},
		{
			Case = "two bolts behind each other",
			Bolts = { Vector2.new(350, 220), Vector2.new(350, 220) },
		},
		{
			Case = "two bolts in a corner of the screen",
			Bolts = { Vector2.new(152, 152), Vector2.new(160, 155) },
		},
		{
			-- Far enough from each other, until the edge pushes them into a row.
			Case = "three bolts over the top edge",
			Bolts = { Vector2.new(433, 84), Vector2.new(365, 84), Vector2.new(400, 147) },
		},
	})("gives $Case rings that a finger can hit one by one", function(row)
		local places = spread(row.Bolts)

		-- A pixel less than the gap is nothing a finger notices.
		expect(nearestPair(places)).toBeGreaterThan(GAP - 1)
	end)

	it("keeps every ring in its space, also for a bolt outside it", function()
		local places = spread({ Vector2.new(20, 900), Vector2.new(900, 20) })

		expect(places).toEqual({ Vector2.new(150, 300), Vector2.new(550, 150) })
	end)
end)
