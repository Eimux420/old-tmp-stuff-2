--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Hud = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_Hud"
)

describe("Hud.stripHeight", function()
	it("gives a finger as much as four buttons in a column allow", function()
		expect(Hud.stripHeight(282, true)).toBe(66)
		expect(Hud.stripHeight(2000, true)).toBe(70)
		expect(Hud.stripHeight(100, true)).toBe(48)
	end)

	it("stays low for a mouse", function()
		expect(Hud.stripHeight(2000, false)).toBe(48)
	end)
end)

describe("Hud.stripWidth", function()
	it("grows only for long words", function()
		expect(Hud.stripWidth("Drop wheel")).toBe(210)
		expect(Hud.stripWidth("Drop camshaft and timing chain")).toBeGreaterThan(230)
	end)
end)
