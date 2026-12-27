--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FarmLayout = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/FarmLayout"
)
const Types = require("@game/ServerScriptService/Modules/Shared/Types")
const bringHome = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/bringHome"
)

type PartRecord = Types.PartRecord

-- A farm somewhere on the map, that looks along the map's X
const MIDDLE = CFrame.lookAlong(Vector3.new(500, 20, -300), Vector3.xAxis)
const FIRST = Vector3.new(15, 0.5, -33)
const YARD = {
	Middle = MIDDLE,
	Size = Vector2.new(200, 200),
	Return = MIDDLE:PointToWorldSpace(FIRST),
}

local function thing(id: string, at: string, p: { number }?): PartRecord
	return { u = id, t = "battery_std", at = at, c = 100, p = p }
end

local function expectAt(record: PartRecord, place: Vector3)
	expect(record.at).toBe("world")
	local numbers = record.p :: { number }
	expect((Vector3.new(numbers[1], numbers[2], numbers[3]) - place).Magnitude).toBeLessThan(0.01)
end

describe("bringHome", function()
	it("lays what was away from the farm beside the barn door", function()
		local battery = thing("a.1", "ground", { 1200, 4, 900 })

		bringHome({ battery }, YARD)

		expectAt(battery, FIRST)
	end)

	it("leaves everything on the farm where it is", function()
		local records = {
			thing("a.1", "world", { 3, 1, 4 }),
			thing("a.2", "car:a.9:battery"),
			thing("a.3", "cargo:a.8:1"),
			thing("a.4", "box:a.motor"),
			thing("a.5", "lost"),
		}
		local before = table.clone(records)
		for index, record in records do
			before[index] = table.clone(record)
		end

		bringHome(records, YARD)

		expect(records).toEqual(before)
	end)

	it("gives each thing a place of its own, also what two players held", function()
		local records = {
			thing("a.1", "world", { 15, 0.5, -33 }),
			thing("a.2", "world", { 15, 0.5, -33 }),
		}
		for number = 3, 12 do
			table.insert(records, thing(`a.{number}`, "ground", { number, 0, 0 }))
		end

		bringHome(records, YARD)

		for index, record in records do
			for other = index + 1, #records do
				local a, b = record.p :: { number }, records[other].p :: { number }
				expect(Vector2.new(a[1] - b[1], a[3] - b[3]).Magnitude).toBeGreaterThan(3)
			end
		end
	end)

	it("takes out what is inside a bed, and leaves what lies on it", function()
		local bed = FarmLayout.House * FarmLayout.Beds[1]
		local inside, above = bed * Vector3.new(0.3, 1.2, 1), bed * Vector3.new(0.3, 2.4, 1)
		local wheel = thing("a.1", "world", { inside.X, inside.Y, inside.Z })
		local battery = thing("a.2", "world", { above.X, above.Y, above.Z })

		bringHome({ wheel, battery }, YARD)

		expectAt(wheel, FIRST)
		expectAt(battery, above)
	end)

	it("keeps off a thing that lies there already", function()
		local old = thing("a.1", "world", { 15.6, 1.2, -32.8 })
		local wheel = thing("a.2", "ground", { 0, 0, 0 })

		bringHome({ old, wheel }, YARD)

		expect(old.p).toEqual({ 15.6, 1.2, -32.8 })
		expectAt(wheel, FIRST + Vector3.new(3.5, 0, 0))
	end)
end)
