--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ButtonLook = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_ButtonLook"
)
const Icon = require("@game/ServerScriptService/Modules/Shared/Look/Icon")
const UseLooks =
	require("@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseLooks")
const Uses = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseClientService/_Uses"
)

local function newUse(hold: number?, note: string?): Uses.Use
	return {
		Key = "use:stove",
		Place = Instance.new("Part"),
		Text = "Light the stove",
		Note = note,
		Hold = hold,
		Press = function() end,
	}
end

describe("turnOf", function()
	it("should be the same each time for the same thing", function()
		expect(ButtonLook.turnOf("use:stove")).toBe(ButtonLook.turnOf("use:stove"))
	end)

	it("should always be a small turn, and never none", function()
		for number = 1, 50 do
			local turn = math.abs(ButtonLook.turnOf(`prompt:{number}`))
			expect(turn).toBeGreaterThan(0)
			expect(turn).toBeLessThanOrEqual(3)
		end
	end)
end)

describe("noteOf", function()
	it("should be the use's own note", function()
		expect(ButtonLook.noteOf(newUse(nil, "10 logs left"), false)).toBe("10 logs left")
	end)

	it("should be nothing for a tap without a note", function()
		expect(ButtonLook.noteOf(newUse(), true)).toBeNil()
	end)

	it("should say that a button has to be held", function()
		expect(ButtonLook.noteOf(newUse(2), false)).toMatch("^hold ")
	end)

	it("should say it in place of the note after a press that was too short", function()
		expect(ButtonLook.noteOf(newUse(2, "10 logs left"), true)).toMatch("^Hold it for ")
	end)
end)

describe("UseLooks", function()
	it("should have a tape, a scrap and a sign with a picture for each look", function()
		for look: UseLooks.Look in UseLooks.Colours do
			expect(UseLooks.Tapes[look]).toBeDefined()
			expect(UseLooks.Scraps[look]).toBeDefined()
			expect(Icon.Icons[UseLooks.Signs[look]]).toBeDefined()
		end
	end)
end)
