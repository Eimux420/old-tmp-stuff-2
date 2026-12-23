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
		expect(farewell("Anna", nil)).toBe("Anna has left. Now you are on your own farm.")
	end)

	it("tells a guest whose farm it is now", function()
		expect(farewell("Anna", "Ben")).toBe("Anna has left. Now you are on Ben's farm.")
	end)
end)
