--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const isNear =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EngineSystem/SystemPackage/isNear")

describe("isNear", function()
	it("shows what is within its reach", function()
		expect(isNear(99, 100, false)).toBe(true)
		expect(isNear(101, 100, false)).toBe(false)
	end)

	it("keeps what shows a bit longer", function()
		expect(isNear(110, 100, true)).toBe(true)
		expect(isNear(120, 100, true)).toBe(false)
	end)
end)
