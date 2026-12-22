--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SaveRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveRules")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const TestFarm = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest/TestFarm"
)
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

type Save = SaveTypes.Save

const NAN = 0 / 0

local function fullSave(): Save
	return { schema = 1, cash = 1234.5, farms = { main = TestFarm.build(Random.new(1995)) } }
end

-- A save with a few parts whose values are easy to follow.
local function smallSave(): Save
	return {
		schema = 1,
		cash = 300,
		farms = {
			main = {
				parts = {
					{ u = "k01", t = "carb_single", at = "car:v1:carb", b = "8880", c = 45.67 },
					{ u = "k02", t = "oilpan", at = "lost", c = 90, x = { oil = 3.2, dirt = 12 } },
					{ u = "k03", t = "axle_rear", at = "world", c = 100, p = { 1.5, 0, -3 } },
				},
				vehicles = { { v = "v1", k = "kettu", x = { te = -12.5, odo = 48211 } } },
			},
		},
	}
end

type Break = (save: any) -> ()

-- Each one makes a good save bad, with a word its problem has to name.
const BREAKS: { { string | Break } } = {
	{
		"cash",
		function(save)
			save.cash = -0.01
		end,
	},
	{
		"cash",
		function(save)
			save.cash = NAN
		end,
	},
	{
		"cash",
		function(save)
			save.cash = math.huge
		end,
	},
	{
		"cash",
		function(save)
			save.cash = nil
		end,
	},
	{
		"schema",
		function(save)
			save.schema = nil
		end,
	},
	{
		"schema",
		function(save)
			save.schema = 0
		end,
	},
	{
		"main farm",
		function(save)
			save.farms.main = nil
		end,
	},
	{
		"two parts have the id k02",
		function(save)
			save.farms.main.parts[3].u = "k02"
		end,
	},
	{
		"has no id",
		function(save)
			save.farms.main.parts[1].u = nil
		end,
	},
	{
		'k01 is at "nil"',
		function(save)
			save.farms.main.parts[1].at = nil
		end,
	},
	{
		'k01 is at ""',
		function(save)
			save.farms.main.parts[1].at = ""
		end,
	},
	{
		'k01 is at "car:v1"',
		function(save)
			save.farms.main.parts[1].at = "car:v1"
		end,
	},
	{
		"k03 is in the yard without a position",
		function(save)
			save.farms.main.parts[3].p = nil
		end,
	},
	{
		"position of 2 numbers",
		function(save)
			save.farms.main.parts[3].p = { 1, 2 }
		end,
	},
	{
		"unknown type carb_old",
		function(save)
			save.farms.main.parts[1].t = "carb_old"
		end,
	},
	{
		"condition",
		function(save)
			save.farms.main.parts[1].c = NAN
		end,
	},
	{
		"condition",
		function(save)
			save.farms.main.parts[1].c = 100.01
		end,
	},
	{
		"bolts",
		function(save)
			save.farms.main.parts[1].b = "8890"
		end,
	},
	{
		"bolts",
		function(save)
			save.farms.main.parts[1].b = 8880
		end,
	},
	{
		"quality",
		function(save)
			save.farms.main.parts[1].q = 3
		end,
	},
	{
		"oil = 4.51",
		function(save)
			save.farms.main.parts[2].x.oil = 4.51
		end,
	},
	{
		"fuel = 10",
		function(save)
			-- An oil pan holds no petrol.
			save.farms.main.parts[2].x.fuel = 10
		end,
	},
	{
		"studs away",
		function(save)
			save.farms.main.parts[3].p[2] = -math.huge
		end,
	},
	{
		"two vehicles have the id v1",
		function(save)
			table.insert(save.farms.main.vehicles, { v = "v1", k = "van", x = {} })
		end,
	},
	{
		"kettu has no id",
		function(save)
			save.farms.main.vehicles[1].v = nil
		end,
	},
	{
		"no kind",
		function(save)
			save.farms.main.vehicles[1].k = nil
		end,
	},
	{
		"odo = -1",
		function(save)
			save.farms.main.vehicles[1].x.odo = -1
		end,
	},
	{
		"hardcore farm",
		function(save)
			save.farms.hardcore = {
				parts = { { u = "k01", t = "carb_single", at = "lost", c = -1 } },
				vehicles = {},
			}
		end,
	},
}

-- What Roblox's data stores can't hold, and the words for it.
const UNSTORABLE: { { any } } = {
	{ "save.farms.main.parts.1.pos is a Vector3", Vector3.new(1, 2, 3) },
	{ "save.farms.main.parts.1.pos is a function", function() end },
	{ "save.farms.main.parts.1.pos is nan", NAN },
	{ "save.farms.main.parts.1.pos is no readable text", "\255" },
	{ "save.farms.main.parts.1.pos.y is a Vector3", { x = 1, y = Vector3.zero } },
	{ "save.farms.main.parts.1.pos is a list and a dictionary in one", { 1, 2, z = 3 } },
}

describe("SaveRules.problem", function()
	it("finds nothing wrong with a farm that has all 55 parts", function()
		expect(SaveRules.problem(fullSave())).toBeNil()
		expect(SaveRules.problem(smallSave())).toBeNil()
	end)

	it("lets both farms use the same ids", function()
		local save = smallSave()
		save.farms.hardcore = deepCopy(save.farms.main)

		expect(SaveRules.problem(save)).toBeNil()
	end)

	it.each(BREAKS)("names the mistake: %s", function(words: any, breakIt: any)
		local save = smallSave()
		breakIt(save)

		expect(SaveRules.problem(save)).toContain(words)
		-- And such a save is never packed.
		local packed, problem = SaveRules.pack(save)
		expect(packed).toBeNil()
		expect(problem).toContain(words)
	end)
end)

describe("SaveRules.pack", function()
	it("keeps every field of all 55 parts", function()
		local save = fullSave()

		local packed = SaveRules.pack(save)

		expect(packed).toEqual(save)
	end)

	it("makes a copy, and leaves the live save as it is", function()
		local save = smallSave()
		save.farms.main.parts[1].c = 45.678901

		local packed = SaveRules.pack(save) :: Save
		packed.farms.main.parts[2].at = "box:c1"

		expect(save.farms.main.parts[1].c).toBe(45.678901)
		expect(save.farms.main.parts[2].at).toBe("lost")
	end)

	it.each(UNSTORABLE)("refuses what Roblox can't store: %s", function(words: any, value: any)
		local save = smallSave()
		local part: any = save.farms.main.parts[1]
		part.pos = value

		local packed, problem = SaveRules.pack(save)

		expect(packed).toBeNil()
		expect(problem).toBe(words)
	end)

	it("keeps a field the rules don't know", function()
		local save = smallSave()
		local part: any = save.farms.main.parts[1]
		part.tag = { name = "spare", isGift = true }

		expect(SaveRules.pack(save)).toEqual(save)
	end)

	it("saves two decimals", function()
		local save = smallSave()
		local parts = save.farms.main.parts
		parts[1].c = 45.678901
		parts[2].x = { oil = 3.14159 }
		parts[3].p = { 1.23456, 0, -3.999 }
		save.farms.main.vehicles[1].x.te = -12.3456

		local farm = (SaveRules.pack(save) :: Save).farms.main

		expect(farm.parts[1].c).toBe(45.68)
		expect(farm.parts[2].x).toEqual({ oil = 3.14 })
		expect(farm.parts[3].p).toEqual({ 1.23, 0, -4 })
		expect(farm.vehicles[1].x.te).toBe(-12.35)
	end)

	it("leaves out what is as in a new part", function()
		local save = smallSave()
		local parts = save.farms.main.parts
		parts[1].q = 1
		-- 14.5 is the mixture a new carburettor has.
		parts[1].x = { mix = 14.5 }
		parts[2].x = { oil = 0, dirt = 12 }

		local packed = (SaveRules.pack(save) :: Save).farms.main.parts

		expect(packed[1]).toEqual({
			u = "k01",
			t = "carb_single",
			at = "car:v1:carb",
			b = "8880",
			c = 45.67,
		})
		expect(packed[2].x).toEqual({ dirt = 12 })
	end)

	it("leaves out what a vehicle doesn't keep", function()
		local save = smallSave()
		save.farms.main.vehicles[1].x.cab = 18

		local packed = SaveRules.pack(save) :: Save

		expect(packed.farms.main.vehicles[1].x).toEqual({ te = -12.5, odo = 48211 })
	end)

	it("loses no part to a hole in the list", function()
		local save = smallSave()
		local parts: { [number]: any } = save.farms.main.parts
		parts[2] = nil

		local packed = (SaveRules.pack(save) :: Save).farms.main.parts

		expect(#packed).toBe(2)
		expect(packed[1].u).toBe("k01")
		expect(packed[2].u).toBe("k03")
	end)

	it("turns down a save over 1 MB", function()
		local save = smallSave()
		save.farms.main.parts[1].at = "box:" .. string.rep("1", 1_000_000)

		local packed, problem = SaveRules.pack(save)

		expect(packed).toBeNil()
		expect(problem).toContain("characters")
	end)
end)

describe("SaveRules.mend", function()
	it("changes nothing in a good save", function()
		local save = fullSave()

		expect(SaveRules.mend(save)).toEqual({})
		expect(save).toEqual(fullSave())
	end)

	it("takes out the second part with an id, and writes it in the log", function()
		local save = smallSave()
		local copy = deepCopy(save.farms.main.parts[1])
		copy.at = "box:c1"
		table.insert(save.farms.main.parts, copy)

		local notes = SaveRules.mend(save)

		expect(save).toEqual(smallSave())
		expect(#notes).toBe(1)
		expect(notes[1]).toContain("k01")
		expect(notes[1]).toContain("box:c1")
	end)

	it("moves an extra value into its range", function()
		local save = smallSave()
		save.farms.main.parts[2].x = { oil = 9, dirt = -4 }

		local notes = SaveRules.mend(save)

		expect(save.farms.main.parts[2].x).toEqual({ oil = 4.5, dirt = 0 })
		expect(#notes).toBe(2)
		expect(SaveRules.problem(save)).toBeNil()
	end)

	it("drops an extra value that has no place in the range", function()
		local save = smallSave()
		-- fuel is not an oil pan's value, 4 is no final drive, and half a
		-- cracked part does not exist.
		save.farms.main.parts[2].x = { fuel = 10, oil = NAN, dirt = 12 }
		save.farms.main.parts[3].x = { fd = 4, crk = 0.5 }

		local notes = SaveRules.mend(save)

		expect(save.farms.main.parts[2].x).toEqual({ dirt = 12 })
		expect(save.farms.main.parts[3].x).toBeNil()
		expect(#notes).toBe(4)
		expect(SaveRules.problem(save)).toBeNil()
	end)

	it("does the same for the values of a vehicle", function()
		local save = smallSave()
		-- oil belongs to a part, and nobody set te half a second after another.
		save.farms.main.vehicles[1].x = { te = 200, odo = -1, stk = 11, oil = 3, tet = 0.5 }

		local notes = SaveRules.mend(save)

		expect(save.farms.main.vehicles[1].x).toEqual({ te = 130, odo = 0, stk = 11 })
		expect(#notes).toBe(4)
		expect(SaveRules.problem(save)).toBeNil()
	end)
end)
