--!strict

const HttpService = game:GetService("HttpService")

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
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
const Saves = require("@game/ServerScriptService/Tests/Fixtures/Saves")

const KEY = "User_1"
const PART_COUNT = 55

describe("SaveSchema", function()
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
			local keeper = SaveKeeper.new({ Store = cloud:AddServer().Store, Schema = SaveSchema })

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
		local save = SaveSchema.Blank()

		expect(save.schema).toBe(SaveSchema.Current)
		expect(save.cash).toBe(300)
		expect(SaveRules.problem(save)).toBeNil()
	end)

	it("gives every new player a save of their own", function()
		SaveSchema.Blank().farms.main.parts[1] =
			{ u = "k01", t = "carb_single", at = "lost", c = 5 }

		expect(SaveSchema.Blank().farms.main.parts).toEqual({})
	end)
end)
