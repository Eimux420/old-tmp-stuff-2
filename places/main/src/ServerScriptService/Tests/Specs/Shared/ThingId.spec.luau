--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Remotes = require("@game/ServerScriptService/Modules/Shared/Remotes")
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")

describe("ThingId.farmOfPlayer", function()
	it("gives every player another farm", function()
		expect(ThingId.farmOfPlayer(35)).toBe("z")
		expect(ThingId.farmOfPlayer(36)).toBe("10")
		-- A user id of 2026 has ten or eleven digits.
		expect(ThingId.farmOfPlayer(10_000_000_000)).toBe("4ldqpds")
	end)

	it("keeps the made-up players of Studio's own tests apart from real ones", function()
		expect(ThingId.farmOfPlayer(-1)).toBe("T1")
		expect(ThingId.farmOfPlayer(-2)).toBe("T2")
	end)
end)

describe("ThingId.make", function()
	it("writes the farm and a number of its own", function()
		expect(ThingId.make("4ldqpds", 1)).toBe("4ldqpds.1")
		expect(ThingId.make("4ldqpds", 36)).toBe("4ldqpds.10")
	end)

	it("stays short enough for a message to the server", function()
		local longest = #ThingId.make(ThingId.farmOfPlayer(99_999_999_999), 1_000_000)
		local tooShort = {}

		for _, remote in Remotes.List do
			for _, arg in remote.Args do
				if string.find(arg.Name, "Uid$") and (arg.MaxLength or 0) < longest then
					table.insert(tooShort, `{remote.Name}.{arg.Name}`)
				end
			end
		end

		expect(tooShort).toEqual({})
	end)
end)

describe("ThingId.farmOf", function()
	it("reads the farm out of an id", function()
		expect(ThingId.farmOf("4ldqpds.2z")).toBe("4ldqpds")
		expect(ThingId.farmOf("T1.3")).toBe("T1")
	end)

	it("gives nil for a thing that belongs to no farm", function()
		-- The cars and parts of the test grounds, and a door in the village.
		for _, id in { "v1", "k3f", "shop-door", "", ".3", "T1." } do
			expect(ThingId.farmOf(id)).toBeNil()
		end
	end)
end)
