--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const PartWorld = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_PartWorld"
)
const WaitingWork = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_WaitingWork"
)

const HERE = Vector3.new(4000, 900, 4000)

local made: { Instance } = {}

afterEach(function()
	for _, instance in made do
		instance:Destroy()
	end
	table.clear(made)
end)

local function newRoot(): Part
	local root = Instance.new("Part")
	root.Anchored = true
	root.Position = HERE
	root.Parent = workspace
	table.insert(made, root)
	return root
end

-- A car with places at these spots, some of which have their part already, and the
-- broken ones of those.
local function newCar(
	spots: { [string]: Vector3 },
	filled: { string },
	broken: { string }?
): PartWorld.Car
	local root = newRoot()
	local points = {}
	for slotId, at in spots do
		local point = Instance.new("Attachment")
		point.Name = slotId
		point.Position = at
		point.Parent = root
		table.insert(points, point)
	end
	return {
		Uid = "a.kettu",
		Slots = points,
		IsFilled = function(slotId: string): boolean
			return table.find(filled, slotId) ~= nil
		end,
		HasBroken = function(slotId: string): boolean
			return broken ~= nil and table.find(broken, slotId) ~= nil
		end,
		IsHeld = function()
			return false
		end,
		IsCovered = function()
			return false
		end,
	}
end

local function newPart(partType: string, slotId: string, bolts: string): PartWorld.CarPart
	return {
		Uid = `a.{slotId}`,
		Type = partType,
		Model = Instance.new("Model"),
		Root = newRoot(),
		At = `car:a.kettu:{slotId}`,
		CarUid = "a.kettu",
		SlotId = slotId,
		Bolts = bolts,
		IsBroken = false,
	}
end

local function keysOf(places: { WaitingWork.Place }): { string }
	local keys = {}
	for _, place in places do
		table.insert(keys, `{place.Point.Name}{if place.IsLoose then " loose" else ""}`)
	end
	return keys
end

describe("WaitingWork.find", function()
	it("marks loose parts and empty places, and no tight part", function()
		local car = newCar({
			battery = Vector3.new(0, 0, 0),
			seat_d = Vector3.new(4, 0, 0),
			corner_fl = Vector3.new(-4, 0, 0),
		}, { "seat_d", "corner_fl" })
		local parts = {
			newPart("seat_front", "seat_d", "8880"),
			newPart("corner_front", "corner_fl", "88888"),
		}
		expect(keysOf(WaitingWork.find(parts, { car }, HERE))).toEqual({ "seat_d loose", "battery" })
	end)

	it("leaves out a place that needs another part first", function()
		local car = newCar({ wheel_fl = Vector3.zero }, {})
		expect(WaitingWork.find({}, { car }, HERE)).toEqual({})
	end)

	it("gives one mark to places that are close together", function()
		local car = newCar({ pistons = Vector3.zero, cam = Vector3.new(0, 0.5, 0) }, { "block" })
		expect(#WaitingWork.find({}, { car }, HERE)).toBe(1)
	end)

	it("shows only where the part in the hands goes", function()
		local car = newCar({ battery = Vector3.zero, seat_d = Vector3.new(4, 0, 0) }, {})
		local seat = newPart("seat_front", "seat_p", "")
		expect(keysOf(WaitingWork.find({}, { car }, HERE, seat))).toEqual({ "seat_d" })
	end)

	it("shows where a broken part has to come out for the one in the hands", function()
		local car = newCar({ battery = Vector3.zero }, { "battery" }, { "battery" })
		local old, new =
			newPart("battery_std", "battery", "888"), newPart("battery_std", "none", "")
		old.IsBroken = true
		expect(WaitingWork.find({ old }, { car }, HERE)).toEqual({})
		expect(keysOf(WaitingWork.find({ old }, { car }, HERE, new))).toEqual({ "battery loose" })
		-- Two broken ones: nothing is won by changing them.
		new.IsBroken = true
		expect(WaitingWork.find({ old }, { car }, HERE, new)).toEqual({})
	end)

	it("shows nothing from far away", function()
		local car = newCar({ battery = Vector3.zero }, {})
		expect(WaitingWork.find({}, { car }, HERE + Vector3.new(0, 0, 9))).toEqual({})
	end)
end)
