--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MoneyDrawer = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/Implementation/MoneyDrawer"
)
const SaveRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveRules")
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const TestFarm = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/_SaveTest/TestFarm"
)
const deepCopy = require("@game/ServerScriptService/Modules/Utilities/deepCopy")

type Save = SaveTypes.Save

const NAN = 0 / 0
const DRAWERS: { SaveTypes.Drawer<any> } = { MoneyDrawer, table.unpack(SaveSchema.Drawers) }

local function fullSave(): Save
	return {
		schema = 1,
		player = { money = { cash = 1234.5 } },
		farms = { main = TestFarm.build(Random.new(1995)) },
	}
end

-- A save with a few parts whose values are easy to follow.
local function smallSave(): Save
	return {
		schema = 1,
		player = { money = { cash = 300 } },
		farms = {
			main = {
				ids = { made = 3 },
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
			save.player.money.cash = -0.01
		end,
	},
	{
		"cash",
		function(save)
			save.player.money.cash = NAN
		end,
	},
	{
		"cash",
		function(save)
			save.player.money.cash = math.huge
		end,
	},
	{
		"cash",
		function(save)
			save.player.money.cash = nil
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
		"no player",
		function(save)
			save.player = nil
		end,
	},
	{
		"player: it has no money",
		function(save)
			save.player.money = nil
		end,
	},
	{
		"main farm: it has no ids",
		function(save)
			save.farms.main.ids = nil
		end,
	},
	{
		"ids",
		function(save)
			save.farms.main.ids.made = 1.5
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
		'k01 is at "cargo:v2:5"',
		function(save)
			save.farms.main.parts[1].at = "cargo:v2:5"
		end,
	},
	{
		-- A hand is no place to come back to.
		'k01 is at "hands:12345"',
		function(save)
			save.farms.main.parts[1].at = "hands:12345"
		end,
	},
	{
		"k03 is on the ground without a position",
		function(save)
			save.farms.main.parts[3].at = "ground"
			save.farms.main.parts[3].p = nil
		end,
	},
	{
		"k03 is on the ground without a position",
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
		"position of 5 numbers",
		function(save)
			save.farms.main.parts[3].p = { 1, 2, 3, 90, 5 }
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
		"in its position",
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
				ids = { made = 1 },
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
		expect(SaveRules.problem(fullSave(), DRAWERS)).toBeNil()
		expect(SaveRules.problem(smallSave(), DRAWERS)).toBeNil()
	end)

	it("lets a part be in the back of the van, or on the ground in the village", function()
		local save = smallSave()
		save.farms.main.parts[1].at = "cargo:4ldqpds.2:4"
		save.farms.main.parts[3].at = "ground"

		expect(SaveRules.problem(save, DRAWERS)).toBeNil()
	end)

	it("lets both farms use the same ids", function()
		local save = smallSave()
		save.farms.hardcore = deepCopy(save.farms.main)

		expect(SaveRules.problem(save, DRAWERS)).toBeNil()
	end)

	it.each(BREAKS)("names the mistake: %s", function(words: any, breakIt: any)
		local save = smallSave()
		breakIt(save)

		expect(SaveRules.problem(save, DRAWERS)).toContain(words)
		-- And such a save is never packed.
		local packed, problem = SaveRules.pack(save, DRAWERS)
		expect(packed).toBeNil()
		expect(problem).toContain(words)
	end)
end)

describe("SaveRules.pack", function()
	it("keeps every field of all 55 parts", function()
		local save = fullSave()

		local packed = SaveRules.pack(save, DRAWERS)

		expect(packed).toEqual(save)
	end)

	it("makes a copy, and leaves the live save as it is", function()
		local save = smallSave()
		save.farms.main.parts[1].c = 45.678901

		local packed = SaveRules.pack(save, DRAWERS) :: Save
		packed.farms.main.parts[2].at = "box:c1"

		expect(save.farms.main.parts[1].c).toBe(45.678901)
		expect(save.farms.main.parts[2].at).toBe("lost")
	end)

	it.each(UNSTORABLE)("refuses what Roblox can't store: %s", function(words: any, value: any)
		local save = smallSave()
		local part: any = save.farms.main.parts[1]
		part.pos = value

		local packed, problem = SaveRules.pack(save, DRAWERS)

		expect(packed).toBeNil()
		expect(problem).toBe(words)
	end)

	it("keeps a field the rules don't know", function()
		local save = smallSave()
		local part: any = save.farms.main.parts[1]
		part.tag = { name = "spare", isGift = true }

		expect(SaveRules.pack(save, DRAWERS)).toEqual(save)
	end)

	it("saves two decimals", function()
		local save = smallSave()
		local parts = save.farms.main.parts
		parts[1].c = 45.678901
		parts[2].x = { oil = 3.14159 }
		parts[3].p = { 1.23456, 0, -3.999 }
		save.farms.main.vehicles[1].x.te = -12.3456

		local farm = (SaveRules.pack(save, DRAWERS) :: Save).farms.main

		expect(farm.parts[1].c).toBe(45.68)
		expect(farm.parts[2].x).toEqual({ oil = 3.14 })
		expect(farm.parts[3].p).toEqual({ 1.23, 0, -4 })
		expect(farm.vehicles[1].x.te).toBe(-12.35)
	end)

	it("saves how far a loose thing is turned", function()
		local save = smallSave()
		save.farms.main.parts[3].p = { 1.5, 0, -3, 134.999 }

		local farm = (SaveRules.pack(save, DRAWERS) :: Save).farms.main

		expect(farm.parts[3].p).toEqual({ 1.5, 0, -3, 135 })
	end)

	it("leaves out what is as in a new part", function()
		local save = smallSave()
		local parts = save.farms.main.parts
		parts[1].q = 1
		-- 14.5 is the mixture a new carburettor has.
		parts[1].x = { mix = 14.5 }
		parts[2].x = { oil = 0, dirt = 12 }

		local packed = (SaveRules.pack(save, DRAWERS) :: Save).farms.main.parts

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

		local packed = SaveRules.pack(save, DRAWERS) :: Save

		expect(packed.farms.main.vehicles[1].x).toEqual({ te = -12.5, odo = 48211 })
	end)

	it("loses no part to a hole in the list", function()
		local save = smallSave()
		local parts: { [number]: any } = save.farms.main.parts
		parts[2] = nil

		local packed = (SaveRules.pack(save, DRAWERS) :: Save).farms.main.parts

		expect(#packed).toBe(2)
		expect(packed[1].u).toBe("k01")
		expect(packed[2].u).toBe("k03")
	end)

	it("refuses a drawer's list with a hole, which would lose what comes after it", function()
		local save = smallSave()
		save.farms.main.shelf = { items = { "axe", "matches", "lamp", "rope" } }
		save.farms.main.shelf.items[2] = nil

		local packed, problem = SaveRules.pack(save, DRAWERS)

		expect(packed).toBeNil()
		expect(problem).toContain("save.farms.main.shelf.items")
	end)

	it("turns down a save over 1 MB", function()
		local save = smallSave()
		save.farms.main.parts[1].at = "box:" .. string.rep("1", 1_000_000)

		local packed, problem = SaveRules.pack(save, DRAWERS)

		expect(packed).toBeNil()
		expect(problem).toContain("characters")
	end)
end)

describe("SaveRules.mend", function()
	it("changes nothing in a good save", function()
		local save = fullSave()

		expect(SaveRules.mend(save, DRAWERS)).toEqual({})
		expect(save).toEqual(fullSave())
	end)

	it("takes out the second part with an id, and writes it in the log", function()
		local save = smallSave()
		local copy = deepCopy(save.farms.main.parts[1])
		copy.at = "box:c1"
		table.insert(save.farms.main.parts, copy)

		local notes = SaveRules.mend(save, DRAWERS)

		expect(save).toEqual(smallSave())
		expect(#notes).toBe(1)
		expect(notes[1]).toContain("k01")
		expect(notes[1]).toContain("box:c1")
	end)

	it("moves an extra value into its range", function()
		local save = smallSave()
		save.farms.main.parts[2].x = { oil = 9, dirt = -4 }

		local notes = SaveRules.mend(save, DRAWERS)

		expect(save.farms.main.parts[2].x).toEqual({ oil = 4.5, dirt = 0 })
		expect(#notes).toBe(2)
		expect(SaveRules.problem(save, DRAWERS)).toBeNil()
	end)

	it("drops an extra value that has no place in the range", function()
		local save = smallSave()
		-- fuel is not an oil pan's value, 4 is no final drive, and half a
		-- cracked part does not exist.
		save.farms.main.parts[2].x = { fuel = 10, oil = NAN, dirt = 12 }
		save.farms.main.parts[3].x = { fd = 4, crk = 0.5 }

		local notes = SaveRules.mend(save, DRAWERS)

		expect(save.farms.main.parts[2].x).toEqual({ dirt = 12 })
		expect(save.farms.main.parts[3].x).toBeNil()
		expect(#notes).toBe(4)
		expect(SaveRules.problem(save, DRAWERS)).toBeNil()
	end)

	it("does the same for the values of a vehicle", function()
		local save = smallSave()
		-- oil belongs to a part, and nobody set te half a second after another.
		save.farms.main.vehicles[1].x = { te = 200, odo = -1, stk = 11, oil = 3, tet = 0.5 }

		local notes = SaveRules.mend(save, DRAWERS)

		expect(save.farms.main.vehicles[1].x).toEqual({ te = 130, odo = 0, stk = 11 })
		expect(#notes).toBe(4)
		expect(SaveRules.problem(save, DRAWERS)).toBeNil()
	end)
end)

describe("a system's drawer", function()
	type Stove = { logs: number }

	-- A drawer as a later system brings it.
	const STOVE: SaveTypes.Drawer<Stove> = {
		Record = "Farm",
		Name = "stove",
		Blank = function()
			return { logs = 10 }
		end,
		Problem = function(stove)
			return if stove.logs >= 0 then nil else `the stove has {stove.logs} logs`
		end,
		Shorten = function(stove)
			return { logs = math.floor(stove.logs) }
		end,
		Mend = function(stove)
			if stove.logs <= 10 then
				return stove, {}
			end
			return { logs = 10 }, { `the stove had {stove.logs} logs` }
		end,
	}
	const WITH_STOVE: { SaveTypes.Drawer<any> } = { STOVE, table.unpack(DRAWERS) }

	local function saveWithStove(logs: number): Save
		local save = smallSave()
		save.farms.main.stove = { logs = logs }
		return save
	end

	it("is in the record of a new player", function()
		local blank = SaveRules.blank({ Current = 3, Steps = {}, Drawers = WITH_STOVE })

		expect(blank).toEqual({
			schema = 3,
			player = { money = { cash = 300 } },
			farms = {
				main = { ids = { made = 0 }, parts = {}, vehicles = {}, stove = { logs = 10 } },
			},
		})
	end)

	it("stops the save when its system finds a mistake", function()
		local packed, problem = SaveRules.pack(saveWithStove(-1), WITH_STOVE)

		expect(packed).toBeNil()
		expect(problem).toBe("main farm: the stove has -1 logs")
	end)

	it("is made small by its system, and only in the copy", function()
		local save = saveWithStove(2.5)

		local packed = SaveRules.pack(save, WITH_STOVE) :: Save

		expect(packed.farms.main.stove).toEqual({ logs = 2 })
		expect(save.farms.main.stove).toEqual({ logs = 2.5 })
	end)

	it("is put right by its system when a save loads", function()
		local save = saveWithStove(12)

		expect(SaveRules.mend(save, WITH_STOVE)).toEqual({ "the stove had 12 logs" })
		expect(save.farms.main.stove).toEqual({ logs = 10 })
	end)

	it("comes new into a save from before its system existed", function()
		local save = smallSave()
		save.farms.hardcore = deepCopy(save.farms.main)

		local notes = SaveRules.mend(save, WITH_STOVE)

		expect(save.farms.main.stove).toEqual({ logs = 10 })
		expect((save.farms.hardcore :: any).stove).toEqual({ logs = 10 })
		expect(#notes).toBe(2)
		expect(SaveRules.problem(save, WITH_STOVE)).toBeNil()
	end)

	it("does not come new when every save must have it", function()
		local save: any = smallSave()
		save.farms.main.parts = nil

		SaveRules.mend(save, DRAWERS)

		expect(SaveRules.problem(save, DRAWERS)).toBe("main farm: it has no parts")
	end)

	it("stays as it is on a server that does not know its system", function()
		local save = saveWithStove(3)

		SaveRules.mend(save, DRAWERS)

		expect(SaveRules.pack(save, DRAWERS)).toEqual(save)
	end)
end)
