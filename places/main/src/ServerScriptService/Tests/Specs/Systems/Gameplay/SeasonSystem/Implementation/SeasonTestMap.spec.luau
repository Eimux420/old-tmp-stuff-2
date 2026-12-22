--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SeasonTestMap = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SeasonSystem/Implementation/SeasonTestMap"
)

const Paths = SeasonTestMap.Paths

local function onMap(east: number, south: number, height: number): Vector3
	return SeasonTestMap.toWorld(Vector2.new(east, south), height)
end

describe("SeasonTestMap", function()
	it("has the roads that the summer plan asks for", function()
		expect(SeasonTestMap.getLength(Paths.LoopRoad)).toBeGreaterThan(1450)
		expect(SeasonTestMap.getLength(Paths.FarmLane)).toBeGreaterThan(590)
		expect(SeasonTestMap.getLength(Paths.BogTrack)).toBeGreaterThan(300)
	end)

	it("covers the edge of the ice with the beach everywhere", function()
		for south = -SeasonTestMap.Half, SeasonTestMap.Half, 10 do
			if south < SeasonTestMap.Ramp.From.Y - 4 or south > SeasonTestMap.Ramp.To.Y + 4 then
				local height = SeasonTestMap.getHeight(Vector2.new(0, south))

				expect(height).toBeGreaterThanOrEqual(SeasonTestMap.Ice)
			end
		end
	end)

	it("knows what is on the lake", function()
		expect(SeasonTestMap.isOnLake(onMap(-600, 0, 1))).toBe(true)
		expect(SeasonTestMap.isOnLake(onMap(100, 0, 5))).toBe(false)
		expect(SeasonTestMap.isOnLake(onMap(-1400, 0, 1))).toBe(false)
	end)

	it("counts the jetty as land and the water under it as lake", function()
		local jetty = SeasonTestMap.Jetty
		local middle = (jetty.From + jetty.To) / 2

		expect(SeasonTestMap.isOnLake(onMap(-55, middle.Y, jetty.Top + 3))).toBe(false)
		expect(SeasonTestMap.isOnLake(onMap(-55, middle.Y, 0))).toBe(true)
	end)

	it("lets the ramp come out at the top of the ice", function()
		local ramp = SeasonTestMap.Ramp

		expect(SeasonTestMap.getRampHeight(ramp.Edge)).toBeCloseTo(SeasonTestMap.Ice)
		expect(SeasonTestMap.getRampHeight(ramp.To.X)).toBeCloseTo(SeasonTestMap.Land)
		expect(SeasonTestMap.getRampHeight(ramp.From.X)).toBeLessThan(SeasonTestMap.Water)
	end)
end)
