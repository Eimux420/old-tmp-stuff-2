--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Hud = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartClientService/_Hud"
)
const Theme = require("@game/ServerScriptService/Modules/Shared/Theme")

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

describe("Hud.leaveLeft", function()
	it("is beside the thermometer and the bread at a PC", function()
		expect(Hud.leaveLeft(1022, false)).toBe(Theme.NeedsWidth)
	end)

	it("is at the edge where the small ones stand in the top row", function()
		expect(Hud.leaveLeft(262, true)).toBeLessThanOrEqual(Theme.Edge)
		expect(Hud.leaveLeft(500, false)).toBeLessThanOrEqual(Theme.Edge)
	end)
end)

describe("Hud.stripWidth", function()
	it("grows only for long words", function()
		expect(Hud.stripWidth("Drop wheel")).toBe(210)
		expect(Hud.stripWidth("Drop camshaft and timing chain")).toBeGreaterThan(230)
	end)
end)
