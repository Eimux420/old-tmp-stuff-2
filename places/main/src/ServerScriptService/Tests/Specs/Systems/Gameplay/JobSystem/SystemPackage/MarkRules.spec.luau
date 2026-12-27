--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MarkRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/MarkRules")

describe("MarkRules", function()
	it("gives way to the button only where the player can post", function()
		expect(MarkRules.shows(8, true, "Walking")).toBe("Button")
		expect(MarkRules.shows(8, true, "Carrying")).toBe("Button")
		expect(MarkRules.shows(9, true, "Walking")).toBe("Mark")
		-- Right behind their back
		expect(MarkRules.shows(3, false, "Walking")).toBe("Mark")
		expect(MarkRules.shows(3, true, "Reading")).toBe("Mark")
	end)

	it("tells somebody in a seat beside the mailbox to get out", function()
		expect(MarkRules.shows(5, true, "Sitting")).toBe("GetOut")
		expect(MarkRules.shows(5, false, "Sitting")).toBe("GetOut")
		expect(MarkRules.shows(30, true, "Sitting")).toBe("Mark")
	end)
end)
