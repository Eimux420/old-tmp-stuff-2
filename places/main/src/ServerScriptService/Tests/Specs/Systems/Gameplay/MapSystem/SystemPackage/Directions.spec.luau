--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Directions =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/Directions")

const WEST, EAST = 1, -1

-- Each line as "VILLAGE Ahead"
local function read(lines: { Directions.Line }): { string }
	local texts: { string } = {}
	for _, line in lines do
		table.insert(texts, `{line.Name} {line.Arrow}`)
	end
	return texts
end

describe("Directions", function()
	it("names both farms at the end of the village, the nearest first", function()
		local lines = Directions.onLoop(722, WEST)

		expect(read(lines)).toEqual({ "KOIVURANTA Ahead", "GRANLUND Ahead" })
		expect(lines[1].Distance).toBe("1.3 km")
		expect(Directions.onLoop(722, EAST)).toHaveLength(1)
	end)

	it("points into the lane of farm 1 from both sides", function()
		local along = Directions.getJunction("F1")

		expect(read(Directions.onLoop(along - 80, WEST))).toEqual({
			"KOIVURANTA Right",
			"GRANLUND Ahead",
		})
		expect(read(Directions.onLoop(along + 80, EAST))).toEqual({
			"KOIVURANTA Left",
			"VILLAGE Ahead",
		})
	end)

	it("points into the lane of farm 2, and names nothing behind it", function()
		local along = Directions.getJunction("F2")

		expect(read(Directions.onLoop(along - 80, WEST))).toEqual({ "GRANLUND Left" })
		expect(read(Directions.onLoop(along + 80, EAST))).toEqual({
			"GRANLUND Right",
			"KOIVURANTA Ahead",
			"VILLAGE Ahead",
		})
	end)

	it("sends somebody who leaves a farm the right way", function()
		expect(read(Directions.outOf("F1"))).toEqual({ "VILLAGE Left", "GRANLUND Right" })
		expect(read(Directions.outOf("F2"))).toEqual({ "VILLAGE Right", "KOIVURANTA Right" })
	end)
end)
