--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const PartValues = require("@game/ServerScriptService/Modules/Shared/Data/PartValues")

-- The 9 parts file 01, section 3 plugs into the loom, and the 3 upgrades that plug in.
const PLUGGED = {
	"alternator",
	"dash",
	"dist_stock",
	"gauges",
	"headlights",
	"heater",
	"ign_electronic",
	"lightbar",
	"radio",
	"rearlights",
	"starter",
	"wipers",
}

describe("PartValues", function()
	it("gives every part type crk, and pl to the types that plug into the loom", function()
		local plugged = {}
		for id in Parts.Types do
			expect(PartValues.isValid(id, "crk", 1)).toBe(true)
			if PartValues.isValid(id, "pl", 1) then
				table.insert(plugged, id)
			end
		end
		table.sort(plugged)
		expect(plugged).toEqual(PLUGGED)
	end)

	it("lets every extra value start at its value when new", function()
		local count = 0
		for typeId, values in PartValues.ByType do
			expect(Parts.Types[typeId]).toBeDefined()
			for key, value in values do
				expect(value.Key).toBe(key)
				expect(PartValues.isValid(typeId, key, value.Default)).toBe(true)
				count += 1
			end
		end
		expect(count > 0).toBe(true)
	end)

	it("refuses values that are not finite numbers", function()
		expect(PartValues.isValid("oilpan", "oil", "3")).toBe(false)
		expect(PartValues.isValid("oilpan", "oil", nil)).toBe(false)
		expect(PartValues.isValid("oilpan", "oil", true)).toBe(false)
		expect(PartValues.isValid("oilpan", "oil", 0 / 0)).toBe(false)
		expect(PartValues.isValid("oilpan", "oil", math.huge)).toBe(false)
	end)

	it("refuses keys a part type does not have", function()
		expect(PartValues.isValid("block_1300", "oil", 1)).toBe(false)
		expect(PartValues.isValid("no_such_part", "crk", 0)).toBe(false)
	end)

	it("keeps amounts inside their range", function()
		expect(PartValues.isValid("oilpan", "oil", 4.5)).toBe(true)
		expect(PartValues.isValid("oilpan", "oil", 4.6)).toBe(false)
		expect(PartValues.isValid("oilpan", "oil", -0.1)).toBe(false)
		expect(PartValues.isValid("dist_stock", "tim", 3)).toBe(false)
	end)

	it("takes each type's own range when two types share a key", function()
		expect(PartValues.isValid("gearbox_4", "gox", 1.2)).toBe(true)
		expect(PartValues.isValid("axle_rear", "gox", 1.2)).toBe(false)
	end)

	it("takes whole numbers only for switches and counts", function()
		expect(PartValues.isValid("block_1300", "crk", 0.5)).toBe(false)
		expect(PartValues.isValid("block_1300", "crk", 2)).toBe(false)
		expect(PartValues.isValid("headlights", "out", 2)).toBe(true)
		expect(PartValues.isValid("headlights", "out", 1.5)).toBe(false)
		expect(PartValues.isValid("wheel_steel", "tyre", 3)).toBe(true)
		expect(PartValues.isValid("wheel_steel", "tyre", 4)).toBe(false)
	end)

	it("takes only a listed final drive", function()
		expect(PartValues.isValid("axle_rear", "fd", 4.11)).toBe(true)
		expect(PartValues.isValid("axle_rear", "fd", 4)).toBe(false)
	end)

	it("checks the mixture's range but not its step", function()
		expect(PartValues.isValid("carb_single", "mix", 13.9)).toBe(true)
		expect(PartValues.isValid("carb_single", "mix", 17.2)).toBe(false)
	end)

	it("saves every vehicle value except the cabin air", function()
		local saved = {}
		for _, value in PartValues.Vehicle do
			if value.Saved then
				table.insert(saved, value.Key)
			end
		end
		table.sort(saved)
		expect(saved).toEqual({ "frost", "odo", "stk", "sunk", "te" })
	end)
end)
