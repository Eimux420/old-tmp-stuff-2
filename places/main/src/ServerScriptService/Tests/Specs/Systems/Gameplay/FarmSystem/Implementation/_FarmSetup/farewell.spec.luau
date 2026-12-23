--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const farewell = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/Implementation/_FarmSetup/farewell"
)

describe("farewell", function()
	it("tells the next owner that they are on their own farm", function()
		expect(farewell("Anna", nil, false)).toBe("Anna has left. Now you are on your own farm.")
	end)

	it("tells a guest whose farm it is now", function()
		expect(farewell("Anna", "Ben", false)).toBe("Anna has left. Now you are on Ben's farm.")
	end)

	it("tells a rider that the friend is back, and that they are at home", function()
		expect(farewell("Anna", nil, true)).toBe(
			"Anna is back, and their farm and van were set up again. Now you are on your own farm."
		)
	end)
end)
