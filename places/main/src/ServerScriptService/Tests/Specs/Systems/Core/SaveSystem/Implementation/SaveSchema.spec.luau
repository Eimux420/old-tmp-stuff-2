--!strict

const HttpService = game:GetService("HttpService")
const ServerScriptService = game:GetService("ServerScriptService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FakeCloud =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/FakeCloud")
const SaveKeeper =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveKeeper")
const SaveRules =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveRules")
const SaveSchema =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/SaveSchema")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const Saves = require("@game/ServerScriptService/Tests/Fixtures/Saves")

const KEY = "User_1"
const PART_COUNT = 55

-- Every drawer that a system of the game brings. Its file ends in "Drawer".
local function everyDrawer(): { SaveTypes.Drawer<any> }
	local drawers = {}
	for _, module in ServerScriptService.Modules.Systems:GetDescendants() do
		if module:IsA("ModuleScript") and string.match(module.Name, "Drawer$") then
			table.insert(drawers, (require(module) :: any) :: SaveTypes.Drawer<any>)
		end
	end
	return drawers
end

describe("SaveSchema", function()
	local schema: SaveTypes.Schema

	beforeEach(function()
		schema = { Current = SaveSchema.Current, Steps = SaveSchema.Steps, Drawers = everyDrawer() }
	end)

	-- Saves have these names in them. A line here never changes or goes away. A new
	-- drawer isn't one of them, because the saves before it don't have it.
	it("keeps the drawers that were there with the first real save", function()
		local names: { [string]: string } = {}
		for _, drawer in schema.Drawers do
			if drawer.IsAlwaysThere then
				names[drawer.Name] = drawer.Record
			end
		end

		expect(names).toEqual({
			money = "Player",
			needs = "Player",
			backpack = "Player",
			knowhow = "Player",
			jobs = "Player",
			engine = "Player",
			ids = "Farm",
			parts = "Farm",
			vehicles = "Farm",
			story = "Farm",
		})
	end)

	it("doesn't open a save that has lost one of them", function()
		for _, drawer in schema.Drawers do
			if drawer.IsAlwaysThere then
				local save: any = SaveRules.blank(schema)
				save.player[drawer.Name], save.farms.main[drawer.Name] = nil, nil

				SaveRules.mend(save, schema.Drawers)

				expect(SaveRules.problem(save, schema.Drawers)).toContain(`it has no {drawer.Name}`)
			end
		end
	end)

	it("finds nothing to put right in a farm of today", function()
		local save = HttpService:JSONDecode(Saves[SaveSchema.Current])

		expect(SaveRules.mend(save, schema.Drawers)).toEqual({})
	end)

	it("has a saved farm of every schema", function()
		expect(#Saves).toBe(SaveSchema.Current)
		for number, text in Saves do
			expect(HttpService:JSONDecode(text).schema).toBe(number)
		end
	end)

	for number, text in Saves do
		it(`still opens a farm saved with schema {number}`, function()
			local cloud = FakeCloud.new()
			cloud.Texts[KEY] = text
			local keeper = SaveKeeper.new({ Store = cloud:AddServer().Store, Schema = schema })

			local save = keeper:Open(KEY)

			expect(save).never.toBeNil()
			if save then
				expect(save.schema).toBe(SaveSchema.Current)
				expect(#save.farms.main.parts).toBe(PART_COUNT)
				expect(keeper:Write(KEY)).toBeNil()
			end
		end)
	end

	it("starts a new player with a save that may be stored", function()
		local save = SaveRules.blank(schema)

		expect(save.schema).toBe(SaveSchema.Current)
		expect(save.player.money.cash).toBe(300)
		expect(SaveRules.problem(save, schema.Drawers)).toBeNil()
	end)

	it("gives every new player a save of their own", function()
		SaveRules.blank(schema).farms.main.parts[1] =
			{ u = "k01", t = "carb_single", at = "lost", c = 5 }

		expect(SaveRules.blank(schema).farms.main.parts).toEqual({})
	end)
end)
