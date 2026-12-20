--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SprayRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SpraySystem/SystemPackage/SprayRules"
)
const SprayTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SpraySystem/SystemPackage/SprayTypes"
)

const SETTINGS: SprayTypes.SpraySettings = {
	MaxRange = 10,
	FullStrengthRange = 2,
	StrengthAtMaxRange = 0.25,
	SpotRadiusNear = 0.5,
	SpotRadiusFar = 2,
	EdgeStrength = 0.3,
	CleanRate = 1,
	AimsPerSecond = 10,
	AimTimeout = 0.5,
	RateLimit = {
		PerSecond = 10,
		Burst = 3,
	},
	RangeSlack = 2,
	ZoneSlack = 0.5,
}

-- The bay zone spans y = 0 to 10, and x and z from -10 to 10.
const BAY_CENTER = Vector3.new(0, 3, 0)
const OUTSIDE_BAY = Vector3.new(30, 3, 0)

type RefusedAim = {
	Case: string,
	Aim: unknown,
	Root: Vector3,
}

const REFUSED_AIMS: { RefusedAim } = {
	{ Case = "not a position", Aim = "here", Root = BAY_CENTER },
	{ Case = "not a number", Aim = Vector3.new(0 / 0, 0, 0), Root = BAY_CENTER },
	{ Case = "from a player outside the bay", Aim = Vector3.new(5, 1, 0), Root = OUTSIDE_BAY },
	{ Case = "beyond range and slack", Aim = Vector3.new(0, 3, 13), Root = BAY_CENTER },
}

local function makeContext(rootPosition: Vector3): SprayTypes.AimContext
	return {
		Nozzle = rootPosition,
		RootPosition = rootPosition,
		ZoneCFrame = CFrame.new(0, 5, 0),
		ZoneSize = Vector3.new(20, 10, 20),
	}
end

describe("SprayRules", function()
	it.each({
		{ Case = "at the nozzle", Distance = 0, Radius = 0.5, Strength = 1 },
		{ Case = "at the end of full strength", Distance = 2, Radius = 0.8, Strength = 1 },
		{ Case = "at max range", Distance = 10, Radius = 2, Strength = 0.25 },
		{ Case = "inside the latency slack", Distance = 12, Radius = 2, Strength = 0.25 },
	})("sizes the spot and its strength $Case", function(row)
		local spot = SprayRules.getSpot(row.Distance, SETTINGS)

		assert(spot, "Expected a spot within range")
		expect(spot.Radius).toBeCloseTo(row.Radius, 5)
		expect(spot.Strength).toBeCloseTo(row.Strength, 5)
		expect(spot.EdgeStrength).toBe(SETTINGS.EdgeStrength)
	end)

	it("sprays nothing past max range and its latency slack", function()
		local spot = SprayRules.getSpot(12.5, SETTINGS)

		expect(spot).toBeNil()
	end)

	it.each(REFUSED_AIMS)("refuses an aim that is $Case", function(row)
		local aim = SprayRules.checkAim(row.Aim, makeContext(row.Root), SETTINGS)

		expect(aim).toBeNil()
	end)

	it("accepts an aim in range from a player in the bay", function()
		local aim = SprayRules.checkAim(Vector3.new(5, 1, 0), makeContext(BAY_CENTER), SETTINGS)

		expect(aim).toEqual(Vector3.new(5, 1, 0))
	end)
end)
