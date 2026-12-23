--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const pickStore =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/Implementation/pickStore")

const ROBLOX: SaveTypes.Store = {
	Claim = function()
		return nil, nil
	end,
	KeepOriginal = function()
		return false
	end,
}

describe("pickStore", function()
	it("never even loads Roblox's data stores in Studio", function()
		local loads = 0

		local store = pickStore(true, function()
			loads += 1
			return {
				new = function()
					return ROBLOX
				end,
			}
		end)

		expect(loads).toBe(0)
		expect(store).never.toBe(ROBLOX)
	end)

	it("keeps the farms of a published place in the data store Saves", function()
		local name: string? = nil

		local store = pickStore(false, function()
			return {
				new = function(options: { Name: string, IsMock: boolean? })
					name = options.Name
					return ROBLOX
				end,
			}
		end)

		expect(store).toBe(ROBLOX)
		expect(name).toBe("Saves")
	end)
end)
