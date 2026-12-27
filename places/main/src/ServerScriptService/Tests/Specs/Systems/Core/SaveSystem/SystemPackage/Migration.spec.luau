--!strict

const HttpService = game:GetService("HttpService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Migration =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/Migration")

const OldSaves = require("../OldSaves")

const SCHEMA = OldSaves.Schema
const BAD_SCHEMAS: { { any } } = { { "none" }, { "2" }, { 0 }, { -1 }, { 1.5 }, { 0 / 0 } }

describe("Migration.run", function()
	for number, text in OldSaves.Texts do
		it(`brings a save of schema {number} up to schema {SCHEMA.Current}`, function()
			local raw = HttpService:JSONDecode(text)

			local result = Migration.run(raw, SCHEMA)

			expect(result).toEqual({
				Status = "Ready",
				Save = OldSaves.Expected,
				IsOlder = number < SCHEMA.Current,
			})
			-- The raw save is what gets put away, so it stays as it was.
			expect(raw).toEqual(HttpService:JSONDecode(text))
		end)
	end

	it("runs every step once, in order", function()
		local ran: { number } = {}
		local steps = {}
		for from = 1, 5 do
			steps[from] = function()
				table.insert(ran, from)
			end
		end

		Migration.run({ schema = 2 }, { Current = 5, Steps = steps, Drawers = SCHEMA.Drawers })

		expect(ran).toEqual({ 2, 3, 4 })
	end)

	it("leaves a save from a newer schema alone", function()
		local result = Migration.run({ schema = 5, cash = 10 }, SCHEMA)

		expect(result).toEqual({ Status = "Newer" })
	end)

	it.each(BAD_SCHEMAS)("turns down a save with the schema %s", function(schema: any)
		local raw = { schema = if schema == "none" then nil else schema, cash = 10 }

		expect(Migration.run(raw, SCHEMA).Status).toBe("Broken")
	end)

	it("turns down a save when a step fails or is missing", function()
		local steps: { [number]: (save: any) -> () } = {
			[1] = function(save)
				save.farm.parts[1].t = "carb_single"
			end,
		}
		local schema = { Current = 3, Steps = steps, Drawers = SCHEMA.Drawers }

		-- Schema 1 without a farm makes the step fail, and nothing leads on from 2.
		expect(Migration.run({ schema = 1 }, schema).Status).toBe("Broken")
		expect(Migration.run({ schema = 2 }, schema)).toEqual({
			Status = "Broken",
			Reason = "no step leads on from schema 2",
		})
	end)
end)
