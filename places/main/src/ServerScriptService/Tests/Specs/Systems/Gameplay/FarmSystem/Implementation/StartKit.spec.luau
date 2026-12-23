--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeAll = JestGlobals.beforeAll
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const StartKit =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/StartKit")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

const FARM = "abc"
const KETTU = "abc.1"

type Things = typeof(StartKit.getThings(FARM, KETTU, CFrame.identity))

local things: Things

local function find(typeId: string): Things
	local found: Things = {}
	for _, thing in things do
		if thing.Type == typeId then
			table.insert(found, thing)
		end
	end
	return found
end

describe("StartKit", function()
	beforeAll(function()
		things = StartKit.getThings(FARM, KETTU, CFrame.new(100, 7, 50))
	end)

	it("has the 30 parts of file 01", function()
		expect(#things).toBe(30)
		for _, thing in things do
			expect(Parts.Types[thing.Type]).never.toBeNil()
			local at = thing.At
			if typeof(at) == "string" then
				expect(Places.canBeSaved(at)).toBe(true)
			end
		end
	end)

	it("keeps boxes and the stand apart for every farm", function()
		for _, thing in things do
			local at = thing.At
			local place = if typeof(at) == "string" then Places.read(at) else nil
			if place then
				expect(ThingId.farmOf(place.Holder :: string)).toBe(FARM)
			end
		end
	end)

	it("has on the car what is fitted on the day you arrive", function()
		local fitted: { [string]: boolean } = {}
		for _, thing in things do
			local at = thing.At
			local place = if typeof(at) == "string" then Places.read(at) else nil
			if place and place.Kind == "car" then
				expect(place.Holder).toBe(KETTU)
				fitted[place.Spot :: string] = true
			end
		end
		for _, slot in
			{ "corner_fl", "corner_fr", "axle", "heater", "dash", "door_l", "windscreen" }
		do
			expect(fitted[slot]).toBe(true)
		end
		for _, slot in { "bonnet", "door_r", "bumper_f", "headlights", "seat_d", "wheel_steer" } do
			expect(fitted[slot]).toBeNil()
		end
	end)

	it("puts the four wheels and the cracked battery into the barn", function()
		local wheels = find("wheel_steel")
		expect(#wheels).toBe(4)
		for _, wheel in wheels do
			expect(typeof(wheel.At)).toBe("CFrame")
		end
		local battery = find("battery_std")[1]
		expect(typeof(battery.At)).toBe("CFrame")
		expect(battery.Condition).toBe(0)
	end)

	it("has good pistons in the box MOTOR, and something in every box", function()
		local pistons = find("pistons_1300")[1]
		expect(pistons.At).toBe("box:abc.motor")
		expect(pistons.Condition).toBeGreaterThan(0)
		expect(find("radiator")[1].At).toBe("box:abc.body")
		expect(find("seat_front")[1].At).toBe("box:abc.seats")
		expect(find("block_1300")[1].At).toBe("stand:abc.engine:block")
	end)
end)
