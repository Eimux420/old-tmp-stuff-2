--!strict

const HttpService = game:GetService("HttpService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TestFarm = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest/TestFarm"
)

const SEED = 1995
const PART_COUNT = 55

describe("TestFarm", function()
	it("has all 55 parts of the Kettu, each with its own id", function()
		local farm = TestFarm.build(Random.new(SEED))

		local ids: { [string]: boolean } = {}
		for number, part in farm.parts do
			expect(part.t).toBe(TestFarm.Slots[number].Factory)
			ids[part.u] = true
		end
		local count = 0
		for _ in ids do
			count += 1
		end
		expect(#farm.parts).toBe(PART_COUNT)
		expect(count).toBe(PART_COUNT)
	end)

	it("has parts in every kind of place", function()
		local kinds: { [string]: boolean } = {}
		for _, part in TestFarm.build(Random.new(SEED)).parts do
			kinds[string.match(part.at, "^%a+") :: string] = true
		end

		expect(kinds).toEqual({
			car = true,
			stand = true,
			box = true,
			bp = true,
			lost = true,
			world = true,
		})
	end)

	it("changes every part when it is mixed up, and keeps its id and type", function()
		local farm = TestFarm.build(Random.new(SEED))
		local before = TestFarm.build(Random.new(SEED))

		TestFarm.mixUp(farm, Random.new(1978))

		for number, part in farm.parts do
			expect(part).never.toEqual(before.parts[number])
			expect(part.u).toBe(before.parts[number].u)
			expect(part.t).toBe(before.parts[number].t)
		end
	end)
end)

-- What a store does to a save: it keeps JSON text.
describe("a farm as JSON", function()
	it("comes back the same, field by field", function()
		local farm = TestFarm.build(Random.new(SEED))

		local text = HttpService:JSONEncode(farm)

		expect(HttpService:JSONDecode(text)).toEqual(farm)
	end)

	it("has 60 to 100 characters for each part, as file 04 plans", function()
		local parts = TestFarm.build(Random.new(SEED)).parts

		local characters = #HttpService:JSONEncode(parts) / #parts

		expect(characters).toBeGreaterThan(60)
		expect(characters).toBeLessThan(100)
	end)

	it("keeps every condition from 0 to 100 exactly", function()
		local conditions = {}
		for hundredth = 0, 10_000 do
			table.insert(conditions, hundredth / 100)
		end

		local back = HttpService:JSONDecode(HttpService:JSONEncode(conditions))

		local wrong = 0
		for number, condition in conditions do
			if back[number] ~= condition then
				wrong += 1
			end
		end
		expect(wrong).toBe(0)
	end)
end)
